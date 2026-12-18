import SwiftUI

/// Scrubbing a chart. The cursor tracks the finger exactly; only the numbers and
/// the direction arrow animate. Measured from a recording of a wallet app:
/// numbers roll on ease-out 0.22s, the arrow turns on spring(0.28, 0.88), the
/// colour changes over 0.4s, one selection haptic per step.
struct ChartScrubDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index: Int?

    /// Pass a step to open in the scrubbing state, for previews and checks.
    init(scrubbingAt step: Int? = nil) { _index = State(initialValue: step) }

    private let values: [Double] = (0..<48).map { step in
        let x = Double(step)
        return 62 + 14 * sin(x / 6) + 7 * sin(x / 2.3 + 1) + x * 0.25
    }
    private var shown: Double { values[index ?? values.count - 1] }
    private var change: Double { (shown - values[0]) / values[0] * 100 }
    private var up: Bool { change >= 0 }
    private var roll: Animation? { reduceMotion ? nil : .easeOut(duration: 0.22) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Resting heart rate").font(.system(size: 17)).foregroundStyle(.black.opacity(0.6))
            HStack(alignment: .firstTextBaseline) {
                Text("\(Int(shown.rounded())) bpm")
                    .font(.system(size: 34, weight: .bold))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: shown))
                    .animation(roll, value: shown)
                Spacer()
                HStack(spacing: 4) {
                    // One arrow that turns. Two swapped icons would blink.
                    Image(systemName: "arrow.up")
                        .font(.system(size: 15, weight: .bold))
                        .rotationEffect(.degrees(up ? 0 : 180))
                        .animation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.88), value: up)
                    Text(String(format: "%.1f%%", abs(change)))
                        .font(.system(size: 17, weight: .semibold))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: abs(change)))
                        .animation(roll, value: change)
                }
                .foregroundStyle(up ? Color(red: 0.8, green: 0.25, blue: 0.2) : Color(red: 0.1, green: 0.55, blue: 0.35))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: up)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(up ? "Up" : "Down") \(String(format: "%.1f", abs(change))) percent")
            }
            .padding(.top, 4)

            Text(index.map { "Day \($0 + 1)" } ?? "Last 48 days")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.black.opacity(0.5))
                .padding(.top, 2)

            chart.frame(height: 220).padding(.top, 28)
            Spacer()
        }
        .foregroundStyle(.black)
        .padding(24)
        .background(.white)
    }

    private var chart: some View {
        GeometryReader { geo in
            let size = geo.size
            let cursor = index.map { point($0, in: size) }
            ZStack(alignment: .topLeading) {
                // The whole line steps back while scrubbing; the part up to the cursor stays.
                line(in: size)
                    .stroke(.black.opacity(index == nil ? 1 : 0.12), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.28), value: index == nil)
                if let cursor {
                    Rectangle().fill(.black.opacity(0.08)).frame(width: 1, height: size.height).position(x: cursor.x, y: size.height / 2)
                    line(in: size)
                        .stroke(.black, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                        .mask(alignment: .leading) { Rectangle().frame(width: max(cursor.x, 0)) }
                    Circle().fill(.black).frame(width: 12, height: 12)
                        .overlay { Circle().stroke(.white, lineWidth: 2) }
                        .position(cursor)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let fraction = min(max(value.location.x / max(size.width, 1), 0), 1)
                        let next = Int((fraction * Double(values.count - 1)).rounded())
                        // No animation on position. One haptic per step, on the same frame.
                        if next != index {
                            Haptic.select()
                            index = next
                        }
                    }
                    .onEnded { _ in withAnimation(roll) { index = nil } }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Resting heart rate, last 48 days")
            .accessibilityValue("\(Int(shown.rounded())) beats per minute")
            .accessibilityAdjustableAction { direction in
                let current = index ?? values.count - 1
                index = min(max(current + (direction == .increment ? 1 : -1), 0), values.count - 1)
            }
        }
    }

    private func point(_ step: Int, in size: CGSize) -> CGPoint {
        let low = values.min() ?? 0, high = values.max() ?? 1
        return CGPoint(
            x: CGFloat(step) / CGFloat(values.count - 1) * size.width,
            y: size.height - CGFloat((values[step] - low) / (high - low)) * size.height
        )
    }

    private func line(in size: CGSize) -> Path {
        Path { path in
            for step in values.indices {
                let next = point(step, in: size)
                if step == 0 { path.move(to: next) } else { path.addLine(to: next) }
            }
        }
    }
}

#Preview("Rest") { ChartScrubDemo() }
#Preview("Scrubbing") { ChartScrubDemo(scrubbingAt: 21) }
