import SwiftUI
import AVFoundation

/// Live practice: the camera on the whole screen, with one very large instruction on a
/// solid panel, because the phone stands a few steps away.
struct CoachScreen: View {
    @ObservedObject var cameraManager: CameraPoseManager
    @ObservedObject var coach: ZenkutsuCoach
    private let stance: Stance
    /// The move after this one, offered when this one is finished.
    private let nextStance: Stance?
    private let onStop: () -> Void
    /// Called once each time the move is finished.
    private let onFinish: () -> Void
    /// Starts this move again, or the next one.
    private let onStart: (Stance) -> Void

    private let onFeedback: () -> Void

    @Environment(\.verticalSizeClass) private var height
    @Environment(\.horizontalSizeClass) private var width
    @AccessibilityFocusState private var isStopFocused: Bool

    init(cameraManager: CameraPoseManager, coach: ZenkutsuCoach, stance: Stance, nextStance: Stance?,
         onStop: @escaping () -> Void, onFinish: @escaping () -> Void, onStart: @escaping (Stance) -> Void,
         onFeedback: @escaping () -> Void) {
        self.cameraManager = cameraManager
        self.coach = coach
        self.stance = stance
        self.nextStance = nextStance
        self.onStop = onStop
        self.onFinish = onFinish
        self.onStart = onStart
        self.onFeedback = onFeedback
    }

    private var arabic: Bool { AppText.language == .arabic }
    private var finished: Bool { coach.currentStage == .completed }
    private var isHolding: Bool { coach.holdProgress > 0 && !finished }

    /// The iPhone is sideways, so there is little height.
    private var isSideways: Bool { height == .compact }

    var body: some View {
        ZStack(alignment: .bottom) {
            cameraPicture

            if isSideways {
                // Beside the user instead of under them.
                HStack(spacing: 0) {
                    Color.clear
                    instructionPanel
                }
            } else {
                instructionPanel
            }
        }
        .background(Color.black)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            onStart(stance)
            cameraManager.startSession()
            // VoiceOver begins on Stop, not by reading the whole screen over the coach.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { isStopFocused = true }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            cameraManager.stopSession()
        }
        .onChange(of: finished) { _, isFinished in
            if isFinished { onFinish() }
        }
        // VoiceOver's two-finger double tap, anywhere on the screen.
        .accessibilityAction(.magicTap) { coach.togglePause() }
    }

    /// The camera fills the screen. It never mirrors for Arabic, so left and right stay true.
    private var cameraPicture: some View {
        ZStack {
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
    }

    /// The same height for every instruction, so the panel and its buttons never jump.
    private var instructionHeight: CGFloat { width == .regular ? 220 : 150 }

    private var shownText: String {
        if coach.isPaused { return AppText.string("The coach is paused") }
        #if DEBUG
        // Screenshots in the simulator, which has no camera.
        if CommandLine.arguments.contains("-screenshotCoach") {
            return CoachLines.shown("Move 2. Turn to face left and step your right foot forward into Zenkutsu-dachi.", arabic: arabic)
        }
        #endif
        return CoachLines.shown(coach.statusText, arabic: arabic)
    }

    private var instructionPanel: some View {
        VStack(spacing: 14) {
            stage

            if !coach.isPlacingPhone { timer }

            Text(shownText)
                .font(.system(size: width == .regular ? 72 : 54, weight: .black))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity)
                .frame(minHeight: isSideways ? 0 : instructionHeight,
                       maxHeight: isSideways ? .infinity : instructionHeight)

            if finished { finishedButtons } else { practiceButtons }
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 12)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                .fill(Color.screen)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    /// The time spent on this move. It stops while paused and when the move ends.
    private var timer: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            Label {
                Text(Duration.seconds(coach.report.seconds), format: .time(pattern: .minuteSecond))
                    .monospacedDigit()
            } icon: {
                Image(systemName: "stopwatch.fill")
            }
            .font(.title.weight(.black))
            .foregroundStyle(Color.ink)
            .accessibilityElement(children: .combine)
        }
    }

    /// What is happening now, in words, with a bar under it.
    private var stage: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label {
                stageName
            } icon: {
                if isHolding || finished { Image(systemName: "checkmark.circle.fill") }
            }
            .font(.title3.weight(.heavy))
            .foregroundStyle(Color.ink)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(isHolding || finished ? Color.holdGreen : Color.accent)
                        .frame(width: geo.size.width * stageProgress)
                    Capsule().strokeBorder(Color.outline, lineWidth: 2)
                }
            }
            .frame(height: 18)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var stageName: Text {
        if finished { return Text("Move complete") }
        if coach.isPlacingPhone { return Text("Placing the phone") }
        if isHolding { return Text("Hold") }
        if coach.currentStage == .findBody { return Text("Get ready") }
        return Text("Step \(coach.stepNumber) of \(coach.stepCount)")
    }

    private var stageProgress: Double {
        if finished { return 1 }
        if coach.isPlacingPhone || coach.currentStage == .findBody && !isHolding { return 0 }
        if isHolding { return min(1, coach.holdProgress) }
        return Double(coach.stepNumber) / Double(coach.stepCount)
    }

    private var practiceButtons: some View {
        HStack(spacing: 10) {
            Button("Stop", action: onStop)
                .buttonStyle(FilledButtonStyle())
                .accessibilityHint(Text("Goes back without counting this practice"))
                .accessibilityFocused($isStopFocused)
            Button(coach.isPaused ? "Resume" : "Pause") { coach.togglePause() }
                .buttonStyle(OutlineButtonStyle())
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var finishedButtons: some View {
        VStack(spacing: 10) {
            if coach.passedAStep {
                Button("See feedback", action: onFeedback)
                    .buttonStyle(FilledButtonStyle())
            }
            if let nextStance {
                Button { onStart(nextStance) } label: {
                    Text("Next move: \(AppText.string(nextStance.name))")
                }
                .buttonStyle(FilledButtonStyle())
            } else if stance.next != nil {
                Label("Score 75 or more, with no skipped steps, to open the next move.", systemImage: "lock.fill")
                    .font(.headline)
                    .foregroundStyle(Color.ink)
            }
            HStack(spacing: 10) {
                Button("Practice Again") { onStart(stance) }.buttonStyle(OutlineButtonStyle())
                Button("Done", action: onStop).buttonStyle(OutlineButtonStyle())
            }
            .fixedSize(horizontal: false, vertical: true)
        }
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

        // The picture fills the view (resizeAspectFill), so two sides are cut off.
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

