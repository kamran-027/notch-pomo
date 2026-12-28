import SwiftUI

// MARK: - Iconic Notch Silhouette

/// Seamless notch geometry with concave top ears that flare smoothly into the MacBook bezel.
struct NotchShape: Shape {
    var topCornerRadius: CGFloat
    var bottomCornerRadius: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(topCornerRadius, bottomCornerRadius) }
        set {
            topCornerRadius = newValue.first
            bottomCornerRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let topR = min(topCornerRadius, rect.width / 4, rect.height / 2)
        let botR = min(bottomCornerRadius, rect.width / 2, rect.height)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))

        // Concave left ear
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topR, y: rect.minY + topR),
            control: CGPoint(x: rect.minX + topR, y: rect.minY)
        )

        // Left wall
        path.addLine(to: CGPoint(x: rect.minX + topR, y: rect.maxY - botR))

        // Bottom-left curve
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topR + botR, y: rect.maxY),
            control: CGPoint(x: rect.minX + topR, y: rect.maxY)
        )

        // Bottom edge
        path.addLine(to: CGPoint(x: rect.maxX - topR - botR, y: rect.maxY))

        // Bottom-right curve
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - topR, y: rect.maxY - botR),
            control: CGPoint(x: rect.maxX - topR, y: rect.maxY)
        )

        // Right wall
        path.addLine(to: CGPoint(x: rect.maxX - topR, y: rect.minY + topR))

        // Concave right ear
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX - topR, y: rect.minY)
        )

        path.closeSubpath()
        return path
    }
}

// MARK: - Cadence Labs Micro Emblem

/// Minimal 3-bar rhythmic pulse mark representing Cadence Labs.
private struct CadenceMark: View {
    var color: Color = .white
    var opacity: Double = 0.55

    var body: some View {
        HStack(alignment: .center, spacing: 1.8) {
            Capsule()
                .fill(color.opacity(opacity * 0.72))
                .frame(width: 2.0, height: 5.5)
            Capsule()
                .fill(color.opacity(opacity))
                .frame(width: 2.0, height: 10.0)
            Capsule()
                .fill(color.opacity(opacity * 0.85))
                .frame(width: 2.0, height: 7.2)
        }
        .accessibilityLabel("Cadence Labs")
    }
}

// MARK: - Tactile Press Feedback

private struct TactileButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.92

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .opacity(configuration.isPressed ? 0.84 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Mini Progress Ring (Collapsed Wing)

private struct MiniProgressRing: View {
    let progress: Double
    let color: Color
    let isRunning: Bool
    let justCompleted: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.16), lineWidth: 2)

            Circle()
                .trim(from: 0, to: max(0.03, progress))
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: progress)

            Circle()
                .fill(color)
                .frame(width: 4.5, height: 4.5)
                .opacity(isRunning ? 1.0 : 0.45)
                .scaleEffect(justCompleted ? 1.35 : 1.0)
                .shadow(color: isRunning ? color.opacity(0.85) : .clear, radius: 4)
        }
        .frame(width: 15, height: 15)
    }
}

// MARK: - Hero Progress Ring (Expanded)

private struct HeroProgressRing: View {
    let progress: Double
    let color: Color
    let isRunning: Bool
    let justCompleted: Bool
    let breathe: Bool

    var body: some View {
        ZStack {
            // Soft radial aura inside fixed bounds
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            color.opacity(isRunning ? (breathe ? 0.24 : 0.12) : 0.07),
                            color.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: 36
                    )
                )
                .frame(width: 72, height: 72)

            // Recessed track
            Circle()
                .stroke(Color.white.opacity(0.10), lineWidth: 4.5)
                .frame(width: 58, height: 58)

            // Progress arc
            Circle()
                .trim(from: 0, to: max(0.004, progress))
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            color.opacity(0.65),
                            color,
                            color.opacity(0.95)
                        ]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 4.5, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 58, height: 58)
                .shadow(color: isRunning ? color.opacity(0.55) : .clear, radius: 5)
                .animation(.linear(duration: 0.22), value: progress)

            // Center state glyph
            Image(systemName: justCompleted ? "checkmark" : (isRunning ? "flame.fill" : "pause.fill"))
                .font(.system(size: isRunning ? 15 : 13, weight: .semibold))
                .foregroundStyle(isRunning || justCompleted ? color : .white.opacity(0.50))
                .scaleEffect(justCompleted ? 1.2 : (isRunning && breathe ? 1.07 : 1.0))
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(width: 72, height: 72)
    }
}

// MARK: - Main Notch View

struct NotchView: View {
    @Bindable var timer: PomodoroTimer
    let metrics: NotchMetrics
    let onQuit: () -> Void

    @State private var isHovering = false
    @State private var isPinnedOpen = false
    @State private var breathe = false
    @State private var collapseWorkItem: DispatchWorkItem?
    @Namespace private var phaseNamespace

    private var isExpanded: Bool {
        isHovering || isPinnedOpen
    }

    private var targetWidth: CGFloat {
        isExpanded ? metrics.expandedWidth : metrics.collapsedWidth
    }

    private var targetHeight: CGFloat {
        isExpanded ? metrics.expandedHeight : metrics.collapsedHeight
    }

    private var topEarRadius: CGFloat {
        metrics.hasNotch ? (isExpanded ? 16 : 6) : 0
    }

    private var bottomCornerRadius: CGFloat {
        isExpanded ? 24 : 13
    }

    /// Account for the concave top ears so content ALWAYS has generous padding from the inner walls.
    private var expandedSidePadding: CGFloat {
        metrics.hasNotch ? (16 + 16) : 22
    }

    private var shape: NotchShape {
        NotchShape(topCornerRadius: topEarRadius, bottomCornerRadius: bottomCornerRadius)
    }

    private var expandAnimation: Animation {
        .spring(response: 0.40, dampingFraction: 0.84, blendDuration: 0.1)
    }

    private var collapseAnimation: Animation {
        .spring(response: 0.30, dampingFraction: 0.92, blendDuration: 0.1)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear

            // Keep both states mounted at stable sizes for zero-jitter, 120Hz liquid morphing.
            ZStack(alignment: .top) {
                collapsedContent
                    .frame(width: metrics.collapsedWidth, height: metrics.collapsedHeight)
                    .opacity(isExpanded ? 0 : 1)
                    .scaleEffect(isExpanded ? 0.92 : 1, anchor: .top)
                    .allowsHitTesting(!isExpanded)

                expandedContent
                    .frame(width: metrics.expandedWidth, height: metrics.expandedHeight, alignment: .top)
                    .opacity(isExpanded ? 1 : 0)
                    .scaleEffect(isExpanded ? 1 : 0.90, anchor: .top)
                    .offset(y: isExpanded ? 0 : -6)
                    .allowsHitTesting(isExpanded)
            }
            .frame(width: targetWidth, height: targetHeight, alignment: .top)
            .background(backgroundSurface)
            .clipShape(shape)
            .contentShape(shape)
            .overlay(
                shape.stroke(
                    timer.justCompleted
                        ? timer.phase.accentColor.opacity(0.9)
                        : Color.white.opacity(isExpanded ? 0.12 : 0.06),
                    lineWidth: timer.justCompleted ? 2.2 : 0.9
                )
            )
            // Soft outer elevation rendered via opacity fade instead of animating path radius every frame
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.black.opacity(0.55))
                    .blur(radius: 14)
                    .offset(y: 6)
                    .frame(width: metrics.expandedWidth - 36, height: metrics.expandedHeight - 16)
                    .opacity(isExpanded ? 1 : 0)
                    .allowsHitTesting(false)
            )
            .onHover { hovering in
                handleHover(hovering)
            }
            .onTapGesture {
                withAnimation(isPinnedOpen ? collapseAnimation : expandAnimation) {
                    isPinnedOpen.toggle()
                }
            }
        }
        .frame(
            width: NotchMetrics.panelWidth,
            height: NotchMetrics.panelHeight,
            alignment: .top
        )
        .preferredColorScheme(.dark)
        .onChange(of: timer.isRunning, initial: true) { _, running in
            if running {
                withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) {
                    breathe = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.35)) {
                    breathe = false
                }
            }
        }
    }

    // MARK: - Surface Material

    private var backgroundSurface: some View {
        ZStack {
            Color.black

            RadialGradient(
                colors: [
                    timer.phase.accentColor.opacity(timer.isRunning ? (breathe ? 0.16 : 0.09) : 0.07),
                    Color.clear
                ],
                center: .bottom,
                startRadius: 10,
                endRadius: 210
            )
            .opacity(isExpanded ? 1 : 0)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.0),
                    Color.white.opacity(0.03)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .opacity(isExpanded ? 1 : 0)
        }
    }

    // MARK: - Collapsed Wings

    private var collapsedContent: some View {
        HStack(spacing: 0) {
            // Left wing: glowing mini ring + crisp minimal branding
            HStack(spacing: 6) {
                MiniProgressRing(
                    progress: timer.progress,
                    color: timer.phase.accentColor,
                    isRunning: timer.isRunning,
                    justCompleted: timer.justCompleted
                )

                Text(timer.isRunning ? timer.phase.label.uppercased() : "POMO")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.9)
                    .foregroundStyle(timer.isRunning ? timer.phase.accentColor.opacity(0.95) : .white.opacity(0.72))
                    .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.leading, metrics.hasNotch ? 14 : 13)
            .frame(maxWidth: .infinity, alignment: .leading)

            // Reserve physical camera housing dead-zone
            if metrics.hasNotch {
                Spacer()
                    .frame(width: metrics.notchWidth)
            }

            // Right wing: Cadence micro mark + crisp monospaced countdown
            HStack(spacing: 6) {
                CadenceMark(
                    color: timer.isRunning ? timer.phase.accentColor : .white,
                    opacity: timer.isRunning ? 0.88 : 0.48
                )

                Text(timer.compactTime)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(timer.isRunning ? .white : .white.opacity(0.68))
                    .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.trailing, metrics.hasNotch ? 14 : 13)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(height: metrics.collapsedHeight)
    }

    // MARK: - Expanded Studio Panel

    private var expandedContent: some View {
        VStack(spacing: 0) {
            // Top bar strictly flanks the physical camera housing — nothing sits in the center dead-zone
            HStack(spacing: 0) {
                // Left ear: short label (never reaches the camera cutout)
                HStack(spacing: 6) {
                    Circle()
                        .fill(timer.phase.accentColor)
                        .frame(width: 5.5, height: 5.5)
                        .opacity(timer.isRunning ? 1.0 : 0.65)
                        .shadow(color: timer.isRunning ? timer.phase.accentColor.opacity(0.8) : .clear, radius: 3)

                    Text(timer.phase.label.uppercased())
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .tracking(1.3)
                        .foregroundStyle(timer.phase.accentColor.opacity(0.95))
                        .fixedSize(horizontal: true, vertical: false)
                }
                .padding(.leading, expandedSidePadding)
                .frame(maxWidth: .infinity, alignment: .leading)

                // Exact physical camera housing dead-zone
                if metrics.hasNotch {
                    Spacer()
                        .frame(width: metrics.notchWidth)
                }

                // Right ear: cycle dots + pin + quit
                HStack(spacing: 10) {
                    HStack(spacing: 3.5) {
                        ForEach(0..<4, id: \.self) { index in
                            let filled = index < (timer.completedFocusSessions % 4)
                            Circle()
                                .fill(filled ? timer.phase.accentColor : Color.white.opacity(0.20))
                                .frame(width: 4, height: 4)
                        }
                    }

                    Button {
                        withAnimation(isPinnedOpen ? collapseAnimation : expandAnimation) {
                            isPinnedOpen.toggle()
                        }
                    } label: {
                        Image(systemName: isPinnedOpen ? "pin.fill" : "pin")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(isPinnedOpen ? timer.phase.accentColor : .white.opacity(0.45))
                    }
                    .buttonStyle(TactileButtonStyle())
                    .help(isPinnedOpen ? "Unpin notch panel" : "Keep notch panel open")

                    Button(action: onQuit) {
                        Image(systemName: "xmark")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(.white.opacity(0.45))
                    }
                    .buttonStyle(TactileButtonStyle())
                    .help("Quit NotchPomo")
                }
                .padding(.trailing, expandedSidePadding)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(height: metrics.notchHeight)
            .padding(.top, 2)

            // Main asymmetric studio layout: ring on left, time + controls on right
            HStack(spacing: 16) {
                HeroProgressRing(
                    progress: timer.progress,
                    color: timer.phase.accentColor,
                    isRunning: timer.isRunning,
                    justCompleted: timer.justCompleted,
                    breathe: breathe
                )

                VStack(alignment: .leading, spacing: 10) {
                    phasePicker

                    HStack(alignment: .center, spacing: 8) {
                        Text(timer.formattedTime)
                            .font(.system(size: 30, weight: .light, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: true, vertical: false)
                            .contentTransition(.numericText(countsDown: true))

                        Spacer(minLength: 6)

                        HStack(spacing: 6) {
                            // Start / Pause
                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.72)) {
                                    timer.toggle()
                                }
                            } label: {
                                Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(.black)
                                    .frame(width: 30, height: 30)
                                    .background(Circle().fill(timer.phase.accentColor))
                                    .shadow(
                                        color: timer.phase.accentColor.opacity(timer.isRunning ? 0.35 : 0.16),
                                        radius: 6,
                                        y: 2
                                    )
                            }
                            .buttonStyle(TactileButtonStyle(pressedScale: 0.88))
                            .help(timer.isRunning ? "Pause" : "Start")

                            // Reset
                            Button {
                                timer.reset()
                            } label: {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.72))
                                    .frame(width: 26, height: 26)
                                    .background(Circle().fill(Color.white.opacity(0.09)))
                            }
                            .buttonStyle(TactileButtonStyle(pressedScale: 0.88))
                            .help("Reset")

                            // Skip
                            Button {
                                withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                                    timer.skip()
                                }
                            } label: {
                                Image(systemName: "forward.end.fill")
                                    .font(.system(size: 9.5, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.72))
                                    .frame(width: 26, height: 26)
                                    .background(Circle().fill(Color.white.opacity(0.09)))
                            }
                            .buttonStyle(TactileButtonStyle(pressedScale: 0.88))
                            .help("Skip phase")
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, expandedSidePadding)
            .padding(.top, 12)

            Spacer(minLength: 4)

            // Whisper-quiet studio signature
            HStack(spacing: 4.5) {
                CadenceMark(color: .white, opacity: 0.36)
                    .scaleEffect(0.72)
                Text("CADENCE LABS")
                    .font(.system(size: 7.5, weight: .semibold, design: .rounded))
                    .tracking(1.6)
                    .foregroundStyle(.white.opacity(0.28))
            }
            .padding(.bottom, 8)
        }
    }

    // MARK: - Sliding Mode Switcher

    private var phasePicker: some View {
        HStack(spacing: 2) {
            ForEach(PomodoroPhase.allCases) { item in
                let isSelected = item == timer.phase
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.80)) {
                        timer.selectPhase(item)
                    }
                } label: {
                    Text(item.label)
                        .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium, design: .rounded))
                        .foregroundStyle(isSelected ? .white : .white.opacity(0.45))
                        .fixedSize(horizontal: true, vertical: false)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Color.white.opacity(0.13))
                                    .overlay(
                                        Capsule()
                                            .stroke(item.accentColor.opacity(0.45), lineWidth: 0.75)
                                    )
                                    .matchedGeometryEffect(id: "ACTIVE_PHASE_PILL", in: phaseNamespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2.5)
        .background(Capsule().fill(Color.white.opacity(0.05)))
    }

    // MARK: - Hover Debounce

    private func handleHover(_ hovering: Bool) {
        collapseWorkItem?.cancel()
        collapseWorkItem = nil

        if hovering {
            withAnimation(expandAnimation) {
                isHovering = true
            }
        } else {
            let work = DispatchWorkItem {
                withAnimation(collapseAnimation) {
                    isHovering = false
                }
            }
            collapseWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16, execute: work)
        }
    }
}
