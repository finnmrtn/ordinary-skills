import SwiftUI

/// Text and numbers: a count that rolls inside a stable label, an amount whose
/// digits and separators slide to new places, and an error that slides in.
struct TextAndNumbersDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var count = 0
    @State private var amount = 0
    private let limit = 50_000

    private var formatted: String {
        amount.formatted(.number.grouping(.automatic))
    }

    var body: some View {
        VStack(spacing: 28) {
            // Fixed height and a scale factor: the amount shrinks to fit and the
            // layout around it never jumps.
            Text(formatted)
                .font(.system(size: 64, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .contentTransition(.numericText(value: Double(amount)))
                .frame(height: 80)
                .padding(.horizontal, 24)

            ZStack {
                if amount > limit {
                    Text("That is more than the balance")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.red)
                        .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 8)))
                }
            }
            .frame(height: 20)

            HStack(spacing: 12) {
                Button("Type 7") { type(7) }
                Button("Delete") { delete() }
            }
            .buttonStyle(PressStyle())

            Divider().padding(.horizontal, 40)

            // Only the number moves. The words on either side stay still.
            Button { add() } label: {
                HStack(spacing: 6) {
                    Text("Add")
                    if count > 0 {
                        Text("\(count)")
                            .monospacedDigit()
                            .contentTransition(.numericText(value: Double(count)))
                            .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 10)))
                    }
                    Text(count == 1 ? "Wallet" : count == 0 ? "Wallet" : "Wallets")
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .frame(height: 50)
                .background(Color.blue, in: Capsule())
            }
            .buttonStyle(PressStyle())
        }
        .foregroundStyle(.black)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white)
    }

    // No stagger on anything typed: it is used constantly and must keep up.
    private func type(_ digit: Int) {
        Haptic.select()
        guard amount < 100_000_000 else { return }
        withAnimation(Motion.resolve(Motion.digit, reduceMotion: reduceMotion)) { amount = amount * 10 + digit }
    }

    private func delete() {
        Haptic.select()
        withAnimation(Motion.resolve(Motion.digit, reduceMotion: reduceMotion)) { amount /= 10 }
    }

    private func add() {
        Haptic.select()
        withAnimation(Motion.resolve(Motion.select, reduceMotion: reduceMotion)) { count += 1 }
    }
}

#Preview { TextAndNumbersDemo() }
