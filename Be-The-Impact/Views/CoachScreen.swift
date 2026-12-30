import SwiftUI
import AVFoundation

struct CoachScreen: View {
    @ObservedObject var cameraManager: CameraPoseManager
    @ObservedObject var coach: ZenkutsuCoach
    /// The move picked in the app. When set, the coach starts at that move
    /// and Practice Again restarts it.
    var stanceNumber: Int? = nil
    /// Big Stop button during practice; Done once the move is finished.
    var onStop: () -> Void = {}
    @AppStorage(SettingKey.coachLanguage) private var language = CoachLanguage.arabic

    private var arabic: Bool { language == .arabic }
    private var finished: Bool { coach.currentStage == .completed }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Live camera feed and skeleton. They never mirror for Arabic,
            // so left and right stay true.
            Group {
                CameraPreviewView(
                    cameraManager: cameraManager,
                    session: cameraManager.captureSession,
                    isSessionRunning: cameraManager.isSessionRunning
                )
                SkeletonOverlayView(
                    points: coach.bodyPoints,
                    bufferSize: coach.bufferSize,
                    frontKneeGood: coach.frontKneeGood,
                    backKneeGood: coach.backKneeGood
                )
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
            .environment(\.layoutDirection, .leftToRight)

            instructionPanel
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            cameraManager.startSession()
            if let stanceNumber { coach.start(stanceNumber: stanceNumber) }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            cameraManager.stopSession()
        }
    }

    private var shownStatus: String {
        #if DEBUG
        // Screenshots in the simulator, which has no camera.
        if CommandLine.arguments.contains("-screenshotCoach") {
            return "Move 2. Turn to face left and step your right foot forward into Zenkutsu-dachi."
        }
        #endif
        return coach.statusText
    }

    /// One short instruction, one "that's right, hold" signal, one big button.
    private var instructionPanel: some View {
        VStack(spacing: 18) {
            holdSignal

            Text(CoachLines.shown(shownStatus, arabic: arabic))
                .font(.system(size: 34, weight: .heavy))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                // No live re-reading: the coach says each instruction, and VoiceOver
                // reading the changing text too is what made them overlap.

            if finished {
                Button {
                    if let stanceNumber { coach.start(stanceNumber: stanceNumber) } else { coach.resetLesson() }
                } label: {
                    Label("Practice Again", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(FilledButtonStyle(fill: .chip, text: .ink))

                Button("Done", action: onStop)
                    .buttonStyle(FilledButtonStyle())
            } else {
                Button(action: onStop) {
                    Label("Stop", systemImage: "stop.fill")
                }
                .buttonStyle(FilledButtonStyle())
                .accessibilityHint(Text("Saves this practice and goes back"))
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                .fill(Color.screen)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    /// Green and full when the pose is right and held; otherwise a plain track.
    private var holdSignal: some View {
        HStack(spacing: 14) {
            Image(systemName: coach.isStanceValid || finished ? "checkmark.circle.fill" : "figure.stand")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(coach.isStanceValid || finished ? Color.green : Color.ink)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.chip)
                    Capsule()
                        .fill(Color.green)
                        .frame(width: geo.size.width * (finished ? 1 : coach.holdProgress))
                }
            }
            .frame(height: 18)
            .environment(\.layoutDirection, arabic ? .rightToLeft : .leftToRight)
        }
        // The coach says "that's right, hold" out loud; a percentage that VoiceOver
        // keeps reading would talk over it.
        .accessibilityHidden(true)
    }
}

// MARK: - Live Skeleton & Joint Overlay (Face + Wrists + Thumb/Index/Pinky + Body)
private struct SkeletonOverlayView: View {
    let points: [CGPoint]
    let bufferSize: CGSize
    let frontKneeGood: Bool
    let backKneeGood: Bool

    private let connections: [(Int, Int)] = [
        // Face contour (ears -> eyes -> nose -> mouth)
        (8, 6), (6, 5), (5, 4), (4, 0), (0, 1), (1, 2), (2, 3), (3, 7),
        (10, 9),
        // Shoulders & Arms
        (11, 12),
        (11, 13), (13, 15),
        (12, 14), (14, 16),
        // Left Hand: Wrist (15) -> Pinky (17), Index (19), Thumb (21)
        (15, 17), (15, 19), (15, 21), (17, 19),
        // Right Hand: Wrist (16) -> Pinky (18), Index (20), Thumb (22)
        (16, 18), (16, 20), (16, 22), (18, 20),
        // Torso & Hips
        (11, 23), (12, 24),
        (23, 24),
        // Legs & Feet
        (23, 25), (25, 27), (27, 29), (27, 31),
        (24, 26), (26, 28), (28, 30), (28, 32)
    ]

    var body: some View {
        GeometryReader { geo in
            if points.count >= 33 {
                Canvas { context, size in
                    for (startIdx, endIdx) in connections {
                        let p1 = mapPoint(points[startIdx], in: size)
                        let p2 = mapPoint(points[endIdx], in: size)

                        var path = Path()
                        path.move(to: p1)
                        path.addLine(to: p2)

                        let isHandOrFace = (startIdx <= 10 || (startIdx >= 15 && startIdx <= 22))
                        context.stroke(
                            path,
                            with: .color(isHandOrFace ? .mint.opacity(0.95) : .cyan.opacity(0.9)),
                            style: StrokeStyle(lineWidth: isHandOrFace ? 3 : 4, lineCap: .round)
                        )
                    }

                    for idx in 0..<33 {
                        let pt = mapPoint(points[idx], in: size)
                        let isHighlightedKnee = (idx == 25 || idx == 26)
                        let isFaceDot = (idx <= 10)
                        let isFingerDot = (idx >= 17 && idx <= 22)

                        let radius: CGFloat
                        if isHighlightedKnee {
                            radius = 11
                        } else if isFaceDot || isFingerDot {
                            radius = 4.5
                        } else {
                            radius = 6.5
                        }

                        let fillColor: Color
                        if idx == 25 {
                            fillColor = frontKneeGood ? .green : .yellow
                        } else if idx == 26 {
                            fillColor = backKneeGood ? .green : .yellow
                        } else if isFingerDot {
                            fillColor = .orange
                        } else if isFaceDot {
                            fillColor = .mint
                        } else {
                            fillColor = .white
                        }

                        let circle = Path(ellipseIn: CGRect(
                            x: pt.x - radius,
                            y: pt.y - radius,
                            width: radius * 2,
                            height: radius * 2
                        ))

                        context.fill(circle, with: .color(fillColor))
                        context.stroke(circle, with: .color(.black.opacity(0.8)), lineWidth: 1.5)
                    }
                }

            }
        }
    }

    private func mapPoint(_ normalized: CGPoint, in viewSize: CGSize) -> CGPoint {
        let fallbackAspect: CGFloat = viewSize.width > viewSize.height ? (640.0 / 480.0) : (480.0 / 640.0)
        let bufferAspect: CGFloat = bufferSize.height > 0 ? (bufferSize.width / bufferSize.height) : fallbackAspect
        let viewAspect = viewSize.width / max(viewSize.height, 1)

        var scaleX: CGFloat = 1.0
        var scaleY: CGFloat = 1.0

        if viewAspect < bufferAspect {
            scaleX = bufferAspect / viewAspect
        } else {
            scaleY = viewAspect / bufferAspect
        }

        let mirroredX = 1.0 - normalized.x
        let mappedX = (mirroredX - 0.5) * scaleX + 0.5
        let mappedY = (normalized.y - 0.5) * scaleY + 0.5

        return CGPoint(
            x: mappedX * viewSize.width,
            y: mappedY * viewSize.height
        )
    }
}

private struct CameraPreviewView: UIViewRepresentable {
    let cameraManager: CameraPoseManager
    let session: AVCaptureSession
    let isSessionRunning: Bool

    func makeUIView(context: Context) -> PreviewContainerView {
        let view = PreviewContainerView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        view.onReadyToAttach = { layer in
            cameraManager.attachPreviewLayer(layer)
        }
        return view
    }

    func updateUIView(_ uiView: PreviewContainerView, context: Context) {
        if uiView.previewLayer.session !== session {
            uiView.previewLayer.session = session
        }
        uiView.isSessionRunning = isSessionRunning
        uiView.tryAttachCoordinator()
    }
}

private final class PreviewContainerView: UIView {
    var isSessionRunning: Bool = false
    var onReadyToAttach: ((AVCaptureVideoPreviewLayer) -> Bool)?
    private var didAttach: Bool = false

    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        tryAttachCoordinator()
    }

    func tryAttachCoordinator() {
        guard !didAttach,
              isSessionRunning,
              bounds.width > 0,
              bounds.height > 0 else { return }
        if onReadyToAttach?(previewLayer) == true {
            didAttach = true
        }
    }
}

