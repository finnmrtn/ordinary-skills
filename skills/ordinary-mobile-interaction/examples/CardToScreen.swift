import SwiftUI

/// Card becomes the screen. One surface is resized between its slot in the feed
/// and the full screen; a drag down shrinks it with the finger before it closes.
/// Values measured from a recording of an app store's featured card:
/// feed blur 7, dim 16%, drag scale up to -18%, dismiss past 95pt or a flick.
struct CardToScreenDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false
    @State private var drag: CGFloat = 0
    @State private var slot = CGRect.zero

    var body: some View {
        GeometryReader { geo in
            let screen = CGSize(
                width: geo.size.width,
                height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            )
            // Preview the outcome during the gesture: the card shrinks toward its slot.
            let pull = reduceMotion ? 0 : min(drag / screen.height, 0.18)
            let width = expanded ? screen.width : slot.width
            // Linked values: the feed's blur and dim are derived from the same drag,
            // so they are always exactly as far along as the card is.
            let held = 1 - pull / 0.18

            ZStack(alignment: .topLeading) {
                Color(white: 0.95)
                // The background acknowledges the foreground, in the same transaction.
                feed(top: geo.safeAreaInsets.top)
                    .blur(radius: expanded ? 7 * held : 0)
                    .accessibilityHidden(expanded)
                Color.black.opacity(expanded ? 0.16 * held : 0).allowsHitTesting(false)

                card(width: width)
                    .frame(width: width, height: expanded ? screen.height : slot.height, alignment: .top)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: expanded ? (drag > 0 ? 24 : 0) : 18, style: .continuous))
                    .shadow(color: .black.opacity(expanded ? 0.16 : 0.08), radius: 14, y: 9)
                    .scaleEffect(1 - pull)
                    .offset(x: expanded ? 0 : slot.minX, y: (expanded ? 0 : slot.minY) + drag * 0.12)
                    .opacity(slot == .zero ? 0 : 1)
                    // At rest the feed owns touches, so it still scrolls under the card.
                    .allowsHitTesting(expanded)
                    .gesture(expanded ? dismissDrag : nil)

                // Shared chrome leaves in the same transaction and returns on close.
                tabBar(bottom: geo.safeAreaInsets.bottom)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .offset(y: expanded ? 140 : 0)

                Button { close(thrown: false) } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black.opacity(0.65))
                        .frame(width: 30, height: 30)
                        .background(.regularMaterial, in: Circle())
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Close")
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, 10)
                .padding(.top, geo.safeAreaInsets.top + 4)
                .opacity(expanded && drag == 0 ? 1 : 0)
                .animation(.easeInOut(duration: 0.16), value: expanded && drag == 0)
            }
            .frame(width: screen.width, height: screen.height)
            .coordinateSpace(name: "screen")
            .onPreferenceChange(SlotKey.self) { slot = $0 }
            .offset(y: -geo.safeAreaInsets.top)
        }
    }

    private var dismissDrag: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                // 1:1 while held. No animation here, the finger is the animation.
                drag = max(0, value.translation.height)
            }
            .onEnded { value in
                // Distance or velocity commits; a short fast flick counts.
                if drag > 95 || (drag > 45 && value.predictedEndTranslation.height > 210) {
                    close(thrown: true)
                } else {
                    withAnimation(Motion.resolve(.spring(response: 0.46, dampingFraction: 0.78), reduceMotion: reduceMotion)) { drag = 0 }
                }
            }
    }

    private func open() {
        Haptic.step()
        withAnimation(Motion.resolve(Motion.sheetGrow, reduceMotion: reduceMotion)) { expanded = true }
    }

    private func close(thrown: Bool) {
        Haptic.step()
        // Back to wherever the slot is now. A drag applied force, so it may land
        // with a little bounce. A button press applied none, so it settles flat.
        let spring = thrown ? Motion.sheetGrow : Animation.spring(response: 0.5, dampingFraction: 0.92)
        withAnimation(Motion.resolve(spring, reduceMotion: reduceMotion)) {
            expanded = false
            drag = 0
        }
    }

    private func card(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                // Fixed-size artwork inside a changing frame: it re-crops, never stretches.
                Artwork()
                    .frame(width: 560, height: 560)
                    .frame(width: max(width, 1), height: expanded ? max(width, 1) : max(slot.height, 1))
                    .clipped()
                VStack(alignment: .leading, spacing: 4) {
                    Text("FIELD NOTES").font(.system(size: 12, weight: .semibold)).opacity(0.7)
                    Text("A slower morning").font(.system(size: 26, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(20)
            }
            // Content the card never showed arrives as a passenger.
            VStack(alignment: .leading, spacing: 16) {
                Text("Start with one thing you can finish before the kettle boils.")
                    .font(.system(size: 19, weight: .semibold))
                Text("The rest of the day tends to follow the first ten minutes. Keep them small, keep them yours, and leave the phone where it is until the cup is empty.")
                    .font(.system(size: 17))
                    .foregroundStyle(.black.opacity(0.6))
            }
            .foregroundStyle(.black)
            .padding(20)
            .opacity(expanded ? 1 : 0)
        }
    }

    private func feed(top: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Today").font(.system(size: 34, weight: .bold))
                Button(action: open) {
                    Color.clear
                        .frame(height: 300)
                        .background {
                            GeometryReader { proxy in
                                Color.clear.preference(key: SlotKey.self, value: proxy.frame(in: .named("screen")))
                            }
                        }
                }
                .accessibilityLabel("Open A slower morning")
                ForEach(0..<3) { index in
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.white)
                        .frame(height: 120)
                        .overlay(alignment: .leading) {
                            Text(["Evening list", "Weekend walk", "Small repairs"][index])
                                .font(.system(size: 17, weight: .semibold))
                                .padding(20)
                        }
                }
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 20)
            .padding(.top, top + 12)
            .padding(.bottom, 140)
        }
        .scrollDisabled(expanded)
    }

    private func tabBar(bottom: CGFloat) -> some View {
        HStack {
            ForEach(["doc.text", "square.grid.2x2", "magnifyingglass"], id: \.self) { symbol in
                Image(systemName: symbol).font(.system(size: 21)).frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.black.opacity(0.7))
        .padding(.top, 12)
        .padding(.bottom, max(bottom, 16))
        .background(.regularMaterial)
        .accessibilityHidden(true)
    }
}

private struct SlotKey: PreferenceKey {
    static let defaultValue = CGRect.zero
    // Siblings report the default; keep the one real frame.
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if next != .zero { value = next }
    }
}

private struct Artwork: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.98, green: 0.62, blue: 0.35), Color(red: 0.75, green: 0.25, blue: 0.38)], startPoint: .top, endPoint: .bottom)
            Circle().fill(.white.opacity(0.85)).frame(width: 150).offset(x: 60, y: -60)
            Ellipse().fill(Color(red: 0.42, green: 0.14, blue: 0.3)).frame(width: 700, height: 260).offset(y: 230)
            Ellipse().fill(Color(red: 0.55, green: 0.18, blue: 0.32)).frame(width: 520, height: 220).offset(x: -160, y: 190)
        }
        .accessibilityHidden(true)
    }
}

#Preview { CardToScreenDemo() }
