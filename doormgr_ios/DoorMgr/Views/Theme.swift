import SwiftUI

// UI reference: Awe 1.1.1 (com.huami.awe), inspected from the local IPA.
// Its SwiftUI views use the native iOS 26 Liquid Glass APIs directly:
//   .glassEffect(.regular, in: ...)
//   .glassEffect(.regular.interactive(), in: ...)
//   GlassEffectContainer(spacing: ...) { ... }
//   .buttonStyle(.glass) / .glassProminent
// The visual language is pure black + white content + neutral system glass.
// Do not add colored gradients, fake materials, or tinted glass cards.
enum Theme {
    static let background = Color.black
    static let text = Color.white
    static let secondary = Color.white.opacity(0.62)
    static let tertiary = Color.white.opacity(0.36)
    static let hairline = Color.white.opacity(0.12)
    static let green = Color(red: 0.20, green: 0.82, blue: 0.46)
    static let red = Color(red: 1.00, green: 0.35, blue: 0.35)
    static let orange = Color(red: 1.00, green: 0.68, blue: 0.28)
}

/// Plain row/card press feedback. The glass itself comes from the system.
struct PressableRowStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.62 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
