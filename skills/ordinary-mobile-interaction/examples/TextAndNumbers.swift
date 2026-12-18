import SwiftUI

/// Text and numbers: an amount whose digits and separators slide to new places,
/// an error that slides in without moving anything else, and a button label
/// where only the number changes.
struct TextAndNumbersDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var amount = 0
    @State private var people = 2
    private let limit = 5_000

    private var over: Bool { amount > limit }

    var body: some View {
        VStack(spacing: 0) {
            Text("Dinner budget")
                .font(.system(size: 17))
                .foregroundStyle(.black.opacity(0.6))
                .padding(.top, 24)

            // Fixed height and a scale factor: the amount shrinks to fit and the
            // layout around it never jumps.
            Text(amount.formatted(.currency(code: "EUR").precision(.fractionLength(0))))
                .font(.system(size: 64, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .contentTransition(.numericText(value: Double(amount)))
                .foregroundStyle(over ? Color(red: 0.75, green: 0.15, blue: 0.12) : .black)
                .frame(height: 80)
                .padding(.horizontal, 24)

            // The slot is always there, so the message arriving moves nothing.
            ZStack {
                if over {
                    Text("The most you can set is \(limit.formatted(.currency(code: "EUR").precision(.fractionLength(0))))")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color(red: 0.75, green: 0.15, blue: 0.12))
                        .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 8)))
                }
            }
            .frame(height: 22)

            HStack(spacing: 16) {
                Text("Split between").font(.system(size: 17))
                Spacer()
                stepButton("minus", label: "Fewer people") { change(-1) }.disabled(people <= 1)
                Text("\(people)")
                    .font(.system(size: 17, weight: .semibold))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(people)))
                    .frame(minWidth: 24)
                stepButton("plus", label: "More people") { change(1) }.disabled(people >= 12)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)

            Spacer(minLength: 16)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(1...9, id: \.self) { digit in key("\(digit)") { type(digit) } }
                Color.clear.frame(height: 56)
                key("0") { type(0) }
                key(symbol: "delete.left", label: "Delete") { delete() }
            }
            .padding(.horizontal, 24)

            // Only the number moves. The words on either side stay still.
            Button { Haptic.success() } label: {
                HStack(spacing: 6) {
                    Text("Split between")
                    Text("\(people)")
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(people)))
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(.black.opacity(amount == 0 || over ? 0.3 : 1), in: Capsule())
            }
            .buttonStyle(PressStyle())
            .disabled(amount == 0 || over)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .foregroundStyle(.black)
        .background(.white)
    }

    private func key(_ title: String? = nil, symbol: String? = nil, label: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Group {
                if let symbol { Image(systemName: symbol) } else { Text(title ?? "") }
            }
            .font(.system(size: 24, weight: .medium))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color(white: 0.95), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label ?? title ?? "")
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .frame(width: 44, height: 44)
                .background(Color(white: 0.95), in: Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    // No stagger and a short spring on anything typed: it is used constantly
    // and must keep up with fast fingers.
    private func type(_ digit: Int) {
        guard amount < 1_000_000 else { return }
        Haptic.select()
        withAnimation(Motion.resolve(Motion.digit, reduceMotion: reduceMotion)) { amount = amount * 10 + digit }
    }

    private func delete() {
        Haptic.select()
        withAnimation(Motion.resolve(Motion.digit, reduceMotion: reduceMotion)) { amount /= 10 }
    }

    private func change(_ step: Int) {
        Haptic.select()
        withAnimation(Motion.resolve(Motion.select, reduceMotion: reduceMotion)) { people += step }
    }
}

#Preview { TextAndNumbersDemo() }
