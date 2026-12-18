import SwiftUI

/// Travelling status. The button the user pressed becomes the progress ring, and
/// when the work is done the ring travels to the tab where the result lives.
/// Measured from a recording of a wallet app: button collapses in about 250ms,
/// ring turns at about 510 degrees a second, travel takes about 320ms.
struct TravellingStatusDemo: View {
    enum Phase { case idle, working, done }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var space
    @State private var phase = Phase.idle

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 8) {
                Text(phase == .idle ? "Send 24 photos" : phase == .working ? "Sending" : "Sent")
                    .font(.system(size: 28, weight: .bold))
                    .contentTransition(.opacity)
                Text(phase == .done ? "Find it under Activity." : "To the shared album, Lisbon.")
                    .font(.system(size: 17))
                    .foregroundStyle(.black.opacity(0.6))
                    .contentTransition(.opacity)
            }
            Spacer()

            // The slot keeps its height, so nothing below it jumps.
            ZStack {
                switch phase {
                case .idle:
                    Button(action: start) {
                        Text("Send")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background { Capsule().fill(.black).matchedGeometryEffect(id: "status", in: space) }
                    }
                    .buttonStyle(PressStyle())
                case .working:
                    Ring(spinning: !reduceMotion, tint: .black)
                        .frame(width: 40, height: 40)
                        .matchedGeometryEffect(id: "status", in: space)
                        .accessibilityLabel("Sending")
                case .done:
                    Button("Send again", action: reset)
                        .font(.system(size: 17, weight: .medium))
                        .frame(height: 52)
                        .transition(.opacity)
                }
            }
            .frame(height: 52)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)

            HStack {
                tab("house", label: "Home")
                tab("clock", label: "Activity", badge: phase == .done)
                tab("person", label: "You")
            }
            .padding(.top, 10)
            .background(.white)
            .overlay(alignment: .top) { Color.black.opacity(0.08).frame(height: 1) }
        }
        .foregroundStyle(.black)
        .background(Color(white: 0.97))
    }

    private func tab(_ symbol: String, label: String, badge: Bool = false) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).font(.system(size: 21))
                .overlay(alignment: .topTrailing) {
                    if badge {
                        // Same element, new place: it lands on the icon where the result is.
                        Image(systemName: "checkmark")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 16, height: 16)
                            .background { Circle().fill(.black).matchedGeometryEffect(id: "status", in: space) }
                            .overlay { Circle().stroke(.white, lineWidth: 2) }
                            .offset(x: 8, y: -5)
                            .accessibilityLabel("One new item")
                    }
                }
            Text(label).font(.system(size: 11, weight: .medium))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 49)
    }

    private func start() {
        Haptic.step()
        withAnimation(Motion.resolve(.spring(response: 0.3, dampingFraction: 0.86), reduceMotion: reduceMotion)) { phase = .working }
        Task {
            // Stands in for the real work. The animation does not depend on its length.
            try? await Task.sleep(for: .seconds(1.8))
            guard phase == .working else { return }
            Haptic.success()
            withAnimation(Motion.resolve(Motion.shared, reduceMotion: reduceMotion)) { phase = .done }
        }
    }

    private func reset() {
        withAnimation(Motion.resolve(Motion.sheetResize, reduceMotion: reduceMotion)) { phase = .idle }
    }
}

private struct Ring: View {
    var spinning: Bool
    var tint: Color

    var body: some View {
        TimelineView(.animation(paused: !spinning)) { timeline in
            let angle = spinning ? timeline.date.timeIntervalSinceReferenceDate * 510 : 0
            ZStack {
                Circle().stroke(tint.opacity(0.15), lineWidth: 4)
                Circle().trim(from: 0, to: 0.24)
                    .stroke(tint, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(angle.truncatingRemainder(dividingBy: 360)))
            }
        }
    }
}

#Preview { TravellingStatusDemo() }
