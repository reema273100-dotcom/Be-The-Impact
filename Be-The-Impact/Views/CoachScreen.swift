import SwiftUI
import AVFoundation

struct CoachScreen: View {
    @ObservedObject var cameraManager: CameraPoseManager
    @ObservedObject var coach: ZenkutsuCoach
    /// The move picked in the app. When set, the coach starts at that move
    /// and Practice Again restarts it.
    var stanceNumber: Int? = nil
    @AppStorage(SettingKey.coachLanguage) private var language = CoachLanguage.arabic

    /// The coach works in English; in Arabic its lines are shown in Arabic.
    private func shown(_ english: String) -> String {
        language == .arabic ? CoachArabic.text(for: english) : english
    }

    var body: some View {
        ZStack {
            // 1. Live camera feed
            CameraPreviewView(
                cameraManager: cameraManager,
                session: cameraManager.captureSession,
                isSessionRunning: cameraManager.isSessionRunning
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)
            // The camera and skeleton never mirror for Arabic, so left and right stay true.
            .environment(\.layoutDirection, .leftToRight)

            // 2. Real-time skeleton tracking overlay (Face + Hands + Body)
            SkeletonOverlayView(
                points: coach.bodyPoints,
                bufferSize: coach.bufferSize,
                frontKneeGood: coach.frontKneeGood,
                backKneeGood: coach.backKneeGood,
                frontKneeAngle: coach.frontKneeAngle,
                backKneeAngle: coach.backKneeAngle
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)
            // The camera and skeleton never mirror for Arabic, so left and right stay true.
            .environment(\.layoutDirection, .leftToRight)

            // 3. High-contrast HUD
            VStack(spacing: 14) {
                HStack(spacing: 14) {
                    AngleBadge(
                        title: language == .arabic ? CoachArabic.title(for: coach.leftKneeTitle) : coach.leftKneeTitle,
                        angle: coach.frontKneeAngle,
                        targetHint: language == .arabic ? CoachArabic.hint(for: coach.leftTargetHint) : coach.leftTargetHint,
                        isGood: coach.frontKneeGood && coach.frontKneeAngle > 0
                    )
                    AngleBadge(
                        title: language == .arabic ? CoachArabic.title(for: coach.rightKneeTitle) : coach.rightKneeTitle,
                        angle: coach.backKneeAngle,
                        targetHint: language == .arabic ? CoachArabic.hint(for: coach.rightTargetHint) : coach.rightTargetHint,
                        isGood: coach.backKneeGood && coach.backKneeAngle > 0
                    )
                }
                .environment(\.layoutDirection, .leftToRight)
                .padding(.top, 12)

                Spacer()

                VStack(spacing: 12) {
                    Text(language == .arabic ? CoachArabic.title(for: coach.stageTitle) : coach.stageTitle)
                        .font(.headline.weight(.heavy))
                        .tracking(1.1)
                        .foregroundStyle(coach.isStanceValid ? Color.green : Color.yellow)

                    Text(shown(coach.statusText))
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)

                    ProgressView(value: coach.holdProgress)
                        .tint(coach.isStanceValid ? .green : .yellow)
                        .scaleEffect(x: 1, y: 2.0, anchor: .center)
                        .padding(.horizontal, 8)
                        .accessibilityLabel(Text("Hold progress \(Int(coach.holdProgress * 100)) percent"))

                    Button {
                        if let stanceNumber {
                            coach.start(stanceNumber: stanceNumber)
                        } else {
                            coach.resetLesson()
                        }
                    } label: {
                        Label("Practice Again", systemImage: "arrow.counterclockwise")
                            .font(.headline.bold())
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.top, 4)
                    .accessibilityLabel(stanceNumber == nil ? Text("Practice Again. Resets the lesson back to step 1.") : Text("Practice Again. Starts this move over."))
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.black.opacity(0.84))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(coach.isStanceValid ? Color.green : Color.yellow, lineWidth: 3)
                        )
                )
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 16)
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
}

// MARK: - Live Skeleton & Joint Overlay (Face + Wrists + Thumb/Index/Pinky + Body)
private struct SkeletonOverlayView: View {
    let points: [CGPoint]
    let bufferSize: CGSize
    let frontKneeGood: Bool
    let backKneeGood: Bool
    let frontKneeAngle: Double
    let backKneeAngle: Double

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

                let leftKneePt = mapPoint(points[25], in: geo.size)
                let rightKneePt = mapPoint(points[26], in: geo.size)

                if frontKneeAngle > 0 {
                    KneeTag(angle: frontKneeAngle, isGood: frontKneeGood)
                        .position(x: leftKneePt.x - 42, y: leftKneePt.y - 24)
                }

                if backKneeAngle > 0 {
                    KneeTag(angle: backKneeAngle, isGood: backKneeGood)
                        .position(x: rightKneePt.x + 42, y: rightKneePt.y + 24)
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

private struct KneeTag: View {
    let angle: Double
    let isGood: Bool

    var body: some View {
        Text("\(Int(angle.rounded()))°")
            .font(.caption.weight(.heavy))
            .foregroundStyle(.black)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(isGood ? Color.green : Color.yellow)
            .clipShape(Capsule())
            .shadow(radius: 3)
    }
}

private struct AngleBadge: View {
    let title: String
    let angle: Double
    let targetHint: String
    let isGood: Bool

    var body: some View {
        VStack(spacing: 4) {
            Text(title.uppercased())
                .font(.subheadline.bold())
                .foregroundStyle(.white)

            Text(angle > 0 ? "\(Int(angle.rounded()))°" : "--")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(isGood ? .green : .white)

            Text(targetHint)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isGood ? .green : .white)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.78))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(isGood ? Color.green : Color.clear, lineWidth: 2)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title + ": " + (angle > 0 ? AppText.format("%lld degrees", Int(angle.rounded())) : AppText.string("not detected")) + ". " + targetHint)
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

