import Foundation
import Combine
@preconcurrency import AVFoundation
import UIKit
import MediaPipeTasksVision

nonisolated final class PoseInferenceWorker: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    private var poseLandmarker: PoseLandmarker?
    private var lastTimestampMs: Int = 0
    private var isProcessing: Bool = false
    private var latestBufferSize: CGSize = CGSize(width: 480, height: 640)
    private let lock = NSLock()
    private let onPoseDetected: @Sendable ([NormalizedLandmark], [Landmark], CGSize) -> Void

    init(
        modelPath: String,
        onPoseDetected: @escaping @Sendable ([NormalizedLandmark], [Landmark], CGSize) -> Void,
        onError: @escaping @Sendable (String) -> Void
    ) {
        self.onPoseDetected = onPoseDetected
        super.init()

        let options = PoseLandmarkerOptions(
            baseOptions: BaseOptions(modelAssetPath: modelPath, delegate: .cpu),
            runningMode: .liveStream,
            numPoses: 1,
            minPoseDetectionConfidence: 0.5,
            minPosePresenceConfidence: 0.5,
            minTrackingConfidence: 0.5,
            liveStreamResultHandler: { [weak self] result, _ in
                guard let self else { return }
                self.lock.lock()
                let currentSize = self.latestBufferSize
                self.isProcessing = false
                self.lock.unlock()

                if case .success(let poseResult) = result,
                   let firstPose2D = poseResult.landmarks.first,
                   let firstPose3D = poseResult.worldLandmarks.first {
                    self.onPoseDetected(firstPose2D, firstPose3D, currentSize)
                }
            }
        )

        do {
            self.poseLandmarker = try PoseLandmarker(options: options)
        } catch {
            onError("Failed to initialize PoseLandmarker: \(error.localizedDescription)")
        }
    }

    private func finishProcessing() {
        lock.lock()
        isProcessing = false
        lock.unlock()
    }

    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let poseLandmarker else { return }

        let currentMs = Int(CACurrentMediaTime() * 1000)

        lock.lock()
        // If a frame never comes back, carry on after 2 seconds instead of waiting forever.
        let sinceLast = currentMs - lastTimestampMs
        guard sinceLast >= 80, !isProcessing || sinceLast >= 2000 else {
            lock.unlock()
            return
        }
        isProcessing = true
        lastTimestampMs = currentMs

        if let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) {
            latestBufferSize = CGSize(
                width: CVPixelBufferGetWidth(pixelBuffer),
                height: CVPixelBufferGetHeight(pixelBuffer)
            )
        }
        lock.unlock()

        // Capture connection already rotates buffers to match device orientation (portrait or sideways)
        do {
            let mpImage = try MPImage(sampleBuffer: sampleBuffer, orientation: .up)
            try poseLandmarker.detectAsync(image: mpImage, timestampInMilliseconds: currentMs)
        } catch {
            finishProcessing()
        }
    }
}

private final class CameraSessionController: @unchecked Sendable {
    let captureSession = AVCaptureSession()
    let videoOutput = AVCaptureVideoDataOutput()
    /// One queue for every practice, so the last camera has stopped before the next starts.
    private static let sharedQueue = DispatchQueue(label: "com.katacoach.camera.queue", qos: .userInitiated)
    let sessionQueue = CameraSessionController.sharedQueue

    func updateCaptureAngle(_ angle: CGFloat) {
        sessionQueue.async {
            guard let captureConnection = self.videoOutput.connection(with: .video),
                  captureConnection.isVideoRotationAngleSupported(angle) else { return }
            captureConnection.videoRotationAngle = angle
        }
    }

    func stop() {
        sessionQueue.async {
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
        }
    }

    func start(
        worker: PoseInferenceWorker?,
        onStateChanged: @escaping @Sendable (Bool) -> Void,
        onError: @escaping @Sendable (String) -> Void
    ) {
        sessionQueue.async {
            if self.captureSession.isRunning {
                onStateChanged(true)
                return
            }

            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                    ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: camera) else {
                onError("Could not access iPhone camera.")
                return
            }

            self.captureSession.beginConfiguration()
            self.captureSession.automaticallyConfiguresApplicationAudioSession = false

            if self.captureSession.canSetSessionPreset(.vga640x480) {
                self.captureSession.sessionPreset = .vga640x480
            } else {
                self.captureSession.sessionPreset = .high
            }

            for existingInput in self.captureSession.inputs {
                self.captureSession.removeInput(existingInput)
            }
            for existingOutput in self.captureSession.outputs {
                self.captureSession.removeOutput(existingOutput)
            }

            if self.captureSession.canAddInput(input) {
                self.captureSession.addInput(input)
            }

            self.videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
            self.videoOutput.alwaysDiscardsLateVideoFrames = true
            self.videoOutput.setSampleBufferDelegate(worker, queue: self.sessionQueue)

            if self.captureSession.canAddOutput(self.videoOutput) {
                self.captureSession.addOutput(self.videoOutput)
            }

            self.captureSession.commitConfiguration()
            self.captureSession.startRunning()

            onStateChanged(self.captureSession.isRunning)
        }
    }
}

@MainActor
final class CameraPoseManager: ObservableObject {
    var captureSession: AVCaptureSession { sessionController.captureSession }
    let coach = ZenkutsuCoach()

    @Published var isSessionRunning: Bool = false

    private let sessionController = CameraSessionController()
    private var inferenceWorker: PoseInferenceWorker?
    private weak var previewLayer: AVCaptureVideoPreviewLayer?
    private var rotationCoordinator: AVCaptureDevice.RotationCoordinator?
    private var previewRotationObservation: NSKeyValueObservation?
    private var captureRotationObservation: NSKeyValueObservation?

    init() {
        setupPoseLandmarker()
    }

    private func setupPoseLandmarker() {
        guard let modelPath = Bundle.main.path(forResource: "pose_landmarker_lite", ofType: "task")
                ?? Bundle.main.path(forResource: "pose_landmarker_full", ofType: "task") else {
            coach.statusText = "Error: pose_landmarker model not found in bundle."
            return
        }

        let coachRef = coach
        inferenceWorker = PoseInferenceWorker(
            modelPath: modelPath,
            onPoseDetected: { landmarks2D, worldLandmarks3D, bufferSize in
                coachRef.process(landmarks: landmarks2D, worldLandmarks: worldLandmarks3D, bufferSize: bufferSize)
            },
            onError: { errorMessage in
                Task { @MainActor in
                    coachRef.statusText = errorMessage
                }
            }
        )
    }

    /// Dynamically updates both preview and capture buffer orientation whenever the phone rotates (portrait or sideways)
    @discardableResult
    func attachPreviewLayer(_ layer: AVCaptureVideoPreviewLayer) -> Bool {
        self.previewLayer = layer

        guard let deviceInput = captureSession.inputs.first as? AVCaptureDeviceInput else {
            return false
        }

        let coordinator = AVCaptureDevice.RotationCoordinator(device: deviceInput.device, previewLayer: layer)
        self.rotationCoordinator = coordinator

        applyPreviewAngle(coordinator.videoRotationAngleForHorizonLevelPreview, to: layer)
        sessionController.updateCaptureAngle(coordinator.videoRotationAngleForHorizonLevelCapture)

        previewRotationObservation?.invalidate()
        previewRotationObservation = coordinator.observe(\.videoRotationAngleForHorizonLevelPreview, options: [.new]) { [weak self] coord, _ in
            let angle = coord.videoRotationAngleForHorizonLevelPreview
            Task { @MainActor [weak self] in
                guard let self, let currentLayer = self.previewLayer else { return }
                self.applyPreviewAngle(angle, to: currentLayer)
            }
        }

        captureRotationObservation?.invalidate()
        captureRotationObservation = coordinator.observe(\.videoRotationAngleForHorizonLevelCapture, options: [.new]) { [weak self] coord, _ in
            let angle = coord.videoRotationAngleForHorizonLevelCapture
            Task { @MainActor [weak self] in
                self?.sessionController.updateCaptureAngle(angle)
            }
        }

        return true
    }

    private func applyPreviewAngle(_ angle: CGFloat, to layer: AVCaptureVideoPreviewLayer) {
        if let connection = layer.connection,
           connection.isVideoRotationAngleSupported(angle) {
            connection.videoRotationAngle = angle
        }
    }

    func startSession() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndRunSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor [weak self] in
                    if granted {
                        self?.configureAndRunSession()
                    } else {
                        self?.coach.statusText = "Camera access denied. Enable it in Settings."
                    }
                }
            }
        default:
            // After the coach's opening line, so this message is the one that stays.
            DispatchQueue.main.async {
                self.coach.statusText = "Camera access unavailable. Check iPhone Settings."
            }
        }
    }

    func stopSession() {
        coach.endPractice()
        previewRotationObservation?.invalidate()
        captureRotationObservation?.invalidate()
        rotationCoordinator = nil
        isSessionRunning = false
        sessionController.stop()
    }

    private func configureAndRunSession() {
        let coachRef = coach
        sessionController.start(
            worker: inferenceWorker,
            onStateChanged: { [weak self] running in
                Task { @MainActor [weak self] in
                    self?.isSessionRunning = running
                    self?.coach.isCameraRunning = running
                }
            },
            onError: { errorMessage in
                Task { @MainActor in
                    coachRef.statusText = errorMessage
                }
            }
        )
    }
}
