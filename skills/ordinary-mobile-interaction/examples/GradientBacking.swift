import SwiftUI

/// Gradient backing: a soft, slowly drifting colour field behind a hero moment.
/// It is drawn with radial gradients on a Canvas, so there is no live blur to pay for.
struct GradientBacking: View {
    var colors: [Color]
    var animated = true

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !animated)) { timeline in
            let time = animated ? timeline.date.timeIntervalSinceReferenceDate : 0
            Canvas { context, size in
                let side = max(size.width, size.height)
                for (index, color) in colors.enumerated() {
                    // Each blob has its own slow period (11 to 20s) and phase, so the
                    // field never visibly repeats and nothing moves in step.
                    let i = Double(index)
                    let period = 11.0 + i * 4.5
                    let angle = time / period * 2 * .pi + i * 2.1
                    let center = CGPoint(
                        x: size.width * (0.5 + 0.28 * cos(angle)),
                        y: size.height * (0.42 + 0.22 * sin(angle * 0.8 + i))
                    )
                    let radius = side * (0.55 + 0.08 * sin(angle * 0.5))
                    let shading = GraphicsContext.Shading.radialGradient(
                        Gradient(colors: [color.opacity(0.85), color.opacity(0)]),
                        center: center, startRadius: 0, endRadius: radius
                    )
                    context.fill(Path(CGRect(origin: .zero, size: size)), with: shading)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Gradient wash: the plain screen itself changes into the hero screen. One hue
/// comes down from the top and fades out before the text, with a bright haze
/// under the hero. `reach` runs 0 to 1 and is animatable, so the wash arrives in
/// the same transaction as the hero.
struct GradientWash: View, Animatable {
    var color: Color
    var reach: Double
    var breathing = true

    var animatableData: Double {
        get { reach }
        set { reach = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                // The colour is solid at the top and gone by 78% of the height at
                // full reach, so the words and the button sit on the plain surface.
                LinearGradient(
                    stops: [
                        .init(color: color, location: 0),
                        .init(color: color.opacity(0.9), location: 0.45 * reach),
                        .init(color: color.opacity(0), location: max(0.02, 0.78 * reach)),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                // The haze under the hero. It breathes 4% over 4 seconds, which is
                // the only movement in the background once the screen has arrived.
                TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !breathing)) { timeline in
                    let time = breathing ? timeline.date.timeIntervalSinceReferenceDate : 0
                    let scale = 1 + 0.04 * sin(time / 4 * 2 * .pi)
                    RadialGradient(
                        colors: [.white.opacity(0.85), .white.opacity(0)],
                        center: UnitPoint(x: 0.5, y: 0.6),
                        startRadius: 0, endRadius: proxy.size.width * 0.75 * scale
                    )
                }
                .opacity(reach)
            }
        }
        .accessibilityHidden(true)
    }
}

/// A hero screen that arrives in order: backing, then the hero object, then the
/// words, then the action. Afterwards only the backing, the float and the hint move.
struct GradientBackingDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var floating = false
    @State private var hint = 0
    var style: Style = .wash
    enum Style { case wash, drift }

    private let hints = ["Hello there", "Ask me anything", "I remember what matters"]
    private let palette: [Color] = [
        Color(red: 0.45, green: 0.72, blue: 1.0),
        Color(red: 0.62, green: 0.58, blue: 1.0),
        Color(red: 0.55, green: 0.90, blue: 0.95),
    ]

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            // The backing fades in over the plain screen. It is slower than
            // everything in front of it, so it reads as the room changing.
            Group {
                if style == .wash {
                    GradientWash(color: Color(red: 0.16, green: 0.5, blue: 0.98), reach: shown ? 1 : 0, breathing: !reduceMotion)
                } else {
                    GradientBacking(colors: palette, animated: !reduceMotion).opacity(shown ? 1 : 0)
                }
            }
                .ignoresSafeArea()
                .animation(.easeInOut(duration: reduceMotion ? 0.2 : 0.8), value: shown)

            VStack(spacing: 0) {
                Spacer()
                Text(hints[hint])
                    .font(.system(size: 15, weight: .medium))
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background(.white.opacity(0.9), in: Capsule())
                    .id(hint)
                    .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 8)))
                    .opacity(shown ? 1 : 0)
                    .padding(.bottom, 20)

                Circle()
                    .fill(RadialGradient(
                        colors: [.white, Color(red: 0.55, green: 0.70, blue: 1.0)],
                        center: UnitPoint(x: 0.35, y: 0.3), startRadius: 4, endRadius: 110
                    ))
                    .frame(width: 150, height: 150)
                    .shadow(color: Color(red: 0.3, green: 0.4, blue: 0.9).opacity(0.3), radius: 24, y: 16)
                    .offset(y: floating ? -6 : 6)
                    .scaleEffect(shown || reduceMotion ? 1 : 0.6)
                    .opacity(shown ? 1 : 0)
                    .animation(Motion.resolve(.spring(response: 0.5, dampingFraction: 0.78).delay(0.15), reduceMotion: reduceMotion), value: shown)
                    .accessibilityHidden(true)

                Spacer()

                VStack(spacing: 10) {
                    Text("Meet your guide").font(.system(size: 28, weight: .bold))
                    Text("A short line that says what it does for you.")
                        .font(.system(size: 17))
                        .foregroundStyle(.black.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .entrance(shown, order: 0, reduceMotion: reduceMotion)

                Button {
                    Haptic.step()
                } label: {
                    Text("Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(.black, in: Capsule())
                }
                .buttonStyle(PressStyle())
                .padding(.top, 28)
                .entrance(shown, order: 1, reduceMotion: reduceMotion)
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .task {
            shown = true
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) { floating = true }
            // Cancelled automatically when the view goes away, so nothing loops off screen.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2.6))
                guard !Task.isCancelled else { break }
                withAnimation(.easeOut(duration: 0.3)) { hint = (hint + 1) % hints.count }
            }
        }
    }
}

private extension View {
    /// Rises 16pt with opacity, after the hero has landed. 90ms between groups.
    func entrance(_ shown: Bool, order: Int, reduceMotion: Bool) -> some View {
        self
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 16)
            .animation(
                Motion.resolve(Motion.shared.delay(0.35 + Double(order) * 0.09), reduceMotion: reduceMotion),
                value: shown
            )
    }
}

#Preview("Wash") { GradientBackingDemo() }
#Preview("Drift") { GradientBackingDemo(style: .drift) }
