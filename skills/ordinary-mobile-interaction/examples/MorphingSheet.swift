import SwiftUI

/// Container morph: one sheet surface whose height changes between steps.
/// The bottom edge and the action stay fixed; only the top edge moves.
struct MorphingSheetDemo: View {
    enum Step: Int, CaseIterable {
        case options, detail, confirm

        var title: String {
            switch self {
            case .options: "Options"
            case .detail: "Backup"
            case .confirm: "Confirm"
            }
        }

        // Known heights keep the example short. In a real screen, measure the
        // content and feed that value into the same animated frame.
        var height: CGFloat {
            switch self {
            case .options: 340
            case .detail: 456
            case .confirm: 282
            }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: Step = .options

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(white: 0.94).ignoresSafeArea()
            Color.black.opacity(Motion.dimOpacity).ignoresSafeArea()
            sheet
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
        }
    }

    private var sheet: some View {
        ZStack(alignment: .top) {
            // Content is keyed by step, so the old step fades out while the new
            // one fades in. The surface underneath is never replaced.
            content
                .id(step)
                .transition(.opacity)
                .frame(maxWidth: .infinity, alignment: .top)

            VStack {
                Spacer(minLength: 0)
                Button(action: advance) {
                    Text(step == .confirm ? "Done" : "Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue, in: Capsule())
                }
                .buttonStyle(PressStyle())
            }
            .padding(24)
        }
        .frame(height: step.height)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(step.title).font(.system(size: 20, weight: .semibold))
            ForEach(0..<rows, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(white: 0.95))
                    .frame(height: 44)
            }
        }
        .padding(24)
    }

    private var rows: Int {
        switch step {
        case .options: 3
        case .detail: 5
        case .confirm: 2
        }
    }

    private func advance() {
        Haptic.step()
        let all = Step.allCases
        let next = all[(step.rawValue + 1) % all.count]
        // One transaction drives both the height and the crossfade.
        withAnimation(Motion.resolve(Motion.sheetResize, reduceMotion: reduceMotion)) {
            step = next
        }
    }
}

/// The stricter form for a two-state morph. A single animated progress value
/// computes the height and both fades, so new text can never arrive ahead of
/// the expanding edge. Drive it with `.animation(_, value: expanded)` outside.
struct ProgressMorph<Small: View, Large: View>: View, Animatable {
    var progress: Double
    var smallHeight: CGFloat
    var largeHeight: CGFloat
    var small: Small
    var large: Large

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let p = min(max(progress, 0), 1)
        ZStack(alignment: .top) {
            small.opacity(max(0, 1 - p * 1.5))      // gone by about two thirds
            large.opacity(min(1, p * 1.35))         // full by about three quarters
        }
        .frame(height: smallHeight + (largeHeight - smallHeight) * p, alignment: .top)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .transaction { $0.animation = nil }
    }
}

#Preview { MorphingSheetDemo() }
