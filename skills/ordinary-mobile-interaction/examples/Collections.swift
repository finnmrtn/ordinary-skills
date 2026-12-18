import SwiftUI

/// Collections: cards regroup under headers. Each card keeps its identity, so
/// it travels to its new slot; a small per-item delay makes the move readable.
struct CollectionsDemo: View {
    struct Card: Identifiable {
        let id: Int
        let group: String
        let tint: Color
        let title: String
    }

    private let cards: [Card] = [
        .init(id: 0, group: "Home", tint: Color(red: 0.36, green: 0.30, blue: 0.80), title: "Recipes"),
        .init(id: 1, group: "Studio", tint: Color(red: 0.82, green: 0.42, blue: 0.12), title: "Briefs"),
        .init(id: 2, group: "Home", tint: Color(red: 0.12, green: 0.42, blue: 0.80), title: "Trips"),
        .init(id: 3, group: "Studio", tint: Color(red: 0.12, green: 0.52, blue: 0.36), title: "Invoices"),
        .init(id: 4, group: "Home", tint: Color(red: 0.76, green: 0.22, blue: 0.44), title: "Garden"),
        .init(id: 5, group: "Studio", tint: Color(red: 0.10, green: 0.48, blue: 0.54), title: "Sketches"),
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var namespace
    @State private var grouped = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Notebooks").font(.system(size: 28, weight: .bold))
                    Spacer()
                    Button {
                        Haptic.step()
                        withAnimation(Motion.resolve(Motion.shared, reduceMotion: reduceMotion)) { grouped.toggle() }
                    } label: {
                        // The label keeps its words; only the icon state changes.
                        Label("Group", systemImage: grouped ? "checkmark" : "square.grid.2x2")
                            .font(.system(size: 15, weight: .semibold))
                            .contentTransition(.symbolEffect(.replace))
                            .padding(.horizontal, 14)
                            .frame(height: 44)
                            .background(Color(white: 0.95), in: Capsule())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(grouped ? .isSelected : [])
                }

                if grouped {
                    ForEach(["Home", "Studio"], id: \.self) { name in
                        Text(name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.black.opacity(0.6))
                            .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : -6)))
                        grid(cards.filter { $0.group == name })
                    }
                } else {
                    grid(cards)
                }
            }
            .padding(20)
        }
        .foregroundStyle(.black)
        .background(.white)
    }

    private func grid(_ items: [Card]) -> some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items) { card in
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(card.tint)
                    .frame(height: 96)
                    .overlay(alignment: .bottomLeading) {
                        Text(card.title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(14)
                    }
                    .matchedGeometryEffect(id: card.id, in: namespace)
                    // Shrinking gaps, whole spread under 280ms. Delays are dropped
                    // under Reduce Motion, so the group moves together.
                    .animation(
                        Motion.resolve(Motion.shared.delay(Motion.stagger(card.id)), reduceMotion: reduceMotion),
                        value: grouped
                    )
            }
        }
    }
}

#Preview { CollectionsDemo() }
