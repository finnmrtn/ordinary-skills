import SwiftUI

/// The trigger becomes the container. A pill in a row grows into the card that
/// holds its actions; the siblings shrink and step aside in the same transaction.
/// Values measured from a recording of a mood tracker: open spring 0.48s with
/// 4% bounce, close 0.43s with 13%, content in after 120ms, out at once.
struct PillExpandDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected: Int?

    private let items: [(name: String, symbol: String, color: Color)] = [
        ("Drained", "battery.25", Color(red: 0.36, green: 0.28, blue: 0.92)),
        ("Low", "cloud", Color(red: 0.10, green: 0.42, blue: 0.95)),
        ("Steady", "circle", Color(red: 0.14, green: 0.62, blue: 0.66)),
        ("Bright", "sun.max", Color(red: 0.86, green: 0.62, blue: 0.05)),
        ("Charged", "bolt", Color(red: 0.96, green: 0.40, blue: 0.14)),
    ]

    var body: some View {
        GeometryReader { geo in
            let mid = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            ZStack {
                Color.black.ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { choose(nil) }

                // Atmosphere: the room takes the selection's colour, slower than
                // the pill, so it reads as a different plane. A gradient, not a blur.
                RadialGradient(
                    colors: [(selected.map { items[$0].color } ?? .white).opacity(selected == nil ? 0.07 : 0.4), .clear],
                    center: .center, startRadius: 0, endRadius: 330
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: reduceMotion ? 0.2 : 0.5), value: selected)

                ForEach(items.indices, id: \.self) { index in
                    pill(index).position(x: xPosition(index, mid: mid.x), y: mid.y)
                }

                Text(selected.map { items[$0].name } ?? "How is your energy?")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .id(selected)
                    .transition(.opacity)
                    .position(x: mid.x, y: mid.y - 176)
                    .allowsHitTesting(false)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func xPosition(_ index: Int, mid: CGFloat) -> CGFloat {
        guard let selected else { return mid + CGFloat(index - 2) * 64 }
        if index == selected { return mid }
        let distance = CGFloat(abs(index - selected))
        return mid + (index < selected ? -1 : 1) * (94 + (distance - 1) * 46)
    }

    private func pill(_ index: Int) -> some View {
        let item = items[index]
        let expanded = selected == index
        let dimmed = selected != nil && !expanded
        // Siblings give way. The two nearest stay as a way back; further ones leave,
        // so nothing is pushed off the edge of a narrow phone.
        let distance = selected.map { abs($0 - index) } ?? 0
        let gone = distance > 2
        let width: CGFloat = expanded ? 134 : dimmed ? 36 : 54
        let height: CGFloat = expanded ? 256 : dimmed ? 62 : 90

        // The surface persists and keeps its colour; only its frame changes.
        // Content sits in overlays, so it can never push the surface's size.
        return RoundedRectangle(cornerRadius: expanded ? 44 : 27, style: .continuous)
            .fill(item.color)
            .saturation(dimmed ? 0.2 : 1)
            .opacity(gone ? 0 : dimmed ? 0.35 : 1)
            .frame(width: width, height: height)
            .overlay {
            Image(systemName: item.symbol)
                .font(.system(size: dimmed ? 13 : 20, weight: .semibold))
                .foregroundStyle(.white.opacity(gone ? 0 : dimmed ? 0.4 : 1))
                .offset(y: expanded ? -84 : 0)
            }
            .overlay {
            VStack(spacing: 14) {
                VStack(spacing: 0) {
                    Text("Add a note").frame(height: 44)
                    Text("Tag it").frame(height: 44)
                }
                .font(.system(size: 14, weight: .medium))
                .frame(width: 106)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                Button { choose(nil) } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(item.color)
                        .frame(width: 52, height: 52)
                        .background(.white, in: Circle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Save \(item.name)")
            }
            .foregroundStyle(.white)
            .offset(y: 28)
            .opacity(expanded ? 1 : 0)
            // The passenger: in late, out at once, so it never shows squeezed.
            .animation(reduceMotion ? nil : .easeOut(duration: expanded ? 0.25 : 0.15).delay(expanded ? 0.12 : 0), value: expanded)
            .allowsHitTesting(expanded)
            .accessibilityHidden(!expanded)
        }
        .contentShape(Rectangle())
        .allowsHitTesting(!gone)
        .accessibilityHidden(gone)
        .onTapGesture { if !expanded { choose(index) } }
        .accessibilityElement(children: expanded ? .contain : .ignore)
        .accessibilityLabel(item.name)
        .accessibilityAddTraits(.isButton)
    }

    private func choose(_ index: Int?) {
        guard index != selected else { return }
        Haptic.select()
        let spring = Animation.spring(duration: index == nil ? 0.43 : 0.48, bounce: index == nil ? 0.13 : 0.04)
        withAnimation(Motion.resolve(spring, reduceMotion: reduceMotion)) { selected = index }
    }
}

#Preview { PillExpandDemo() }
