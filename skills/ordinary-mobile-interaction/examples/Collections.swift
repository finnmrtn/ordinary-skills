import SwiftUI

/// Collections: cards regroup under headers. Each card keeps its identity, so
/// it travels to its new slot; a small per-item delay makes the move readable.
struct CollectionsDemo: View {
    struct Card: Identifiable {
        let id: Int
        let group: String
        let tint: Color
    }

    private let cards: [Card] = [
        .init(id: 0, group: "Personal", tint: .purple), .init(id: 1, group: "Work", tint: .orange),
        .init(id: 2, group: "Personal", tint: .blue), .init(id: 3, group: "Work", tint: .green),
        .init(id: 4, group: "Personal", tint: .pink), .init(id: 5, group: "Work", tint: .teal),
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var namespace
    @State private var grouped = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button(grouped ? "Hide Groups" : "Show Groups") {
                    Haptic.step()
                    withAnimation(Motion.resolve(Motion.shared, reduceMotion: reduceMotion)) { grouped.toggle() }
                }
                .buttonStyle(PressStyle())

                if grouped {
                    ForEach(["Personal", "Work"], id: \.self) { name in
                        Text(name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : -6)))
                        grid(cards.filter { $0.group == name })
                    }
                } else {
                    grid(cards)
                }
            }
            .padding(20)
        }
        .background(.white)
    }

    private func grid(_ items: [Card]) -> some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items) { card in
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(card.tint)
                    .frame(height: 96)
                    .matchedGeometryEffect(id: card.id, in: namespace)
                    // 40ms per item. Keep the whole spread under about 300ms.
                    .animation(
                        Motion.resolve(Motion.shared.delay(Double(card.id) * Motion.staggerStep), reduceMotion: reduceMotion),
                        value: grouped
                    )
            }
        }
    }
}

#Preview { CollectionsDemo() }
