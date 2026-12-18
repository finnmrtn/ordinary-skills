import SwiftUI
import UIKit

/// Shared motion values. Springs marked "measured" were matched frame by frame to
/// reference recordings of a shipped iOS app; the rest are starting points to tune.
enum Motion {
    /// A sheet changing height inside the same container. Measured, about 20 frames.
    static let sheetResize = Animation.spring(response: 0.36, dampingFraction: 0.86)
    /// A sheet growing into a much larger one. Measured.
    static let sheetGrow = Animation.spring(response: 0.5, dampingFraction: 0.78)
    /// A context menu opening from its trigger corner. Measured.
    static let menu = Animation.spring(response: 0.35, dampingFraction: 0.8)
    /// A selection ring, checkbox or chip. Measured range 0.22 to 0.25 / 0.75 to 0.85.
    static let select = Animation.spring(response: 0.24, dampingFraction: 0.85)
    /// A digit typed into an amount. Measured.
    static let digit = Animation.spring(response: 0.24, dampingFraction: 0.9)
    /// A dragged surface returning to rest. Measured.
    static let settle = Animation.spring(response: 0.3, dampingFraction: 0.85)
    /// A shared element travelling between two layouts. Starting point.
    static let shared = Animation.spring(response: 0.42, dampingFraction: 0.84)
    /// Only for a physical metaphor: something thrown, dropped or landing. Starting point.
    static let bouncy = Animation.spring(response: 0.35, dampingFraction: 0.6)
    /// Backdrop dim.
    static let dim = Animation.easeOut(duration: 0.2)
    /// What every animation becomes under Reduce Motion: a short fade, no travel.
    static let reduced = Animation.easeOut(duration: 0.12)

    static let staggerStep = 0.04
    static let pushScale = 0.95
    static let dimOpacity = 0.3

    /// Delay for item `index` in a group that arrives or regroups once. The gaps
    /// shrink (70, 52, 39, 30ms...) and the whole group stays under 280ms, so a
    /// long list never makes its last item wait, and it does not tick like a metronome.
    static func stagger(_ index: Int) -> Double {
        0.28 * (1 - pow(0.75, Double(max(index, 0))))
    }

    static func resolve(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? reduced : animation
    }
}

/// Press feedback that starts on touch down: scale 0.97, opacity 0.72, 120ms ease-out.
struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.72 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// One haptic per step, fired on the same frame as the state change.
enum Haptic {
    static func step() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
