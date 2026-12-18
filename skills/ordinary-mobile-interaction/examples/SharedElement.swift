import SwiftUI

/// Shared element: a list row becomes a centred pill on the next screen.
/// The row itself travels; everything else fades or slides around it.
struct SharedElementDemo: View {
    struct Asset: Identifiable, Equatable {
        let id: Int
        let name: String
        let tint: Color
    }

    private let assets = [
        Asset(id: 0, name: "Savings", tint: .blue),
        Asset(id: 1, name: "Travel", tint: .orange),
        Asset(id: 2, name: "Rent", tint: .green),
        Asset(id: 3, name: "Gifts", tint: .pink),
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var namespace
    @State private var selected: Asset?

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if let asset = selected {
                detail(asset)
            } else {
                list
            }
        }
    }

    private var list: some View {
        VStack(spacing: 4) {
            ForEach(assets) { asset in
                Button { open(asset) } label: {
                    HStack(spacing: 12) {
                        badge(asset)
                        Text(asset.name).font(.system(size: 17, weight: .medium))
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
            Spacer()
        }
        .foregroundStyle(.black)
        .padding(.top, 24)
        // Rows that are not travelling leave with a plain fade.
        .transition(.opacity)
    }

    private func detail(_ asset: Asset) -> some View {
        VStack(spacing: 20) {
            badge(asset)
            Text("0")
                .font(.system(size: 64, weight: .semibold))
                .transition(.opacity)
            Spacer()
            Button("Back") { close() }
                .buttonStyle(PressStyle())
                .padding(.bottom, 24)
        }
        .foregroundStyle(.black)
        .padding(.top, 80)
        // The keypad area arrives from the bottom edge, after the badge has left.
        .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 24)))
    }

    /// The same view in both layouts, tied together by one id in one namespace.
    private func badge(_ asset: Asset) -> some View {
        HStack(spacing: 8) {
            Circle().fill(asset.tint).frame(width: 28, height: 28)
        }
        .padding(6)
        .background(asset.tint.opacity(0.15), in: Capsule())
        .matchedGeometryEffect(id: asset.id, in: namespace)
    }

    private func open(_ asset: Asset) {
        Haptic.step()
        withAnimation(Motion.resolve(Motion.shared, reduceMotion: reduceMotion)) { selected = asset }
    }

    private func close() {
        Haptic.step()
        withAnimation(Motion.resolve(Motion.shared, reduceMotion: reduceMotion)) { selected = nil }
    }
}

#Preview { SharedElementDemo() }
