import SwiftUI

// MARK: - Palette

enum Theme {
    static let background = Color(red: 0.018, green: 0.025, blue: 0.055)
    static let backgroundSoft = Color(red: 0.035, green: 0.050, blue: 0.105)
    static let panel = Color(red: 0.071, green: 0.090, blue: 0.145)
    static let panelHighlight = Color(red: 0.125, green: 0.165, blue: 0.270)
    static let stroke = Color.white.opacity(0.10)
    static let text = Color(red: 0.965, green: 0.975, blue: 0.997)
    static let muted = Color(red: 0.655, green: 0.700, blue: 0.800)
    static let dim = Color(red: 0.430, green: 0.480, blue: 0.590)
    static let accent = Color(red: 0.330, green: 0.720, blue: 1.000)
    static let accent2 = Color(red: 0.680, green: 0.470, blue: 1.000)
    static let cyan = Color(red: 0.300, green: 0.900, blue: 0.920)
    static let green = Color(red: 0.270, green: 0.910, blue: 0.650)
    static let red = Color(red: 1.000, green: 0.410, blue: 0.500)
    static let amber = Color(red: 1.000, green: 0.720, blue: 0.340)
}

/// Card / button tint used by the native liquid-glass controls.
enum GlassTint: String, CaseIterable, Codable, Identifiable {
    case ocean
    case violet
    case mint
    case amber
    case rose

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ocean: return "海蓝"
        case .violet: return "星紫"
        case .mint: return "薄荷"
        case .amber: return "琥珀"
        case .rose: return "玫瑰"
        }
    }

    var primary: Color {
        switch self {
        case .ocean: return Color(red: 0.300, green: 0.720, blue: 1.000)
        case .violet: return Color(red: 0.640, green: 0.470, blue: 1.000)
        case .mint: return Color(red: 0.250, green: 0.900, blue: 0.680)
        case .amber: return Color(red: 1.000, green: 0.680, blue: 0.300)
        case .rose: return Color(red: 1.000, green: 0.430, blue: 0.640)
        }
    }

    var secondary: Color {
        switch self {
        case .ocean: return Color(red: 0.300, green: 0.920, blue: 0.900)
        case .violet: return Color(red: 0.940, green: 0.480, blue: 0.900)
        case .mint: return Color(red: 0.270, green: 0.720, blue: 0.980)
        case .amber: return Color(red: 1.000, green: 0.430, blue: 0.360)
        case .rose: return Color(red: 0.700, green: 0.450, blue: 1.000)
        }
    }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [primary, secondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Animated backdrop

/// Soft moving colour fields behind the glass. The native SwiftUI glass
/// surfaces sample this backdrop through their materials, so the highlights
/// change as the light moves.
struct LiquidBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drift = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.020, green: 0.032, blue: 0.075),
                    Color(red: 0.028, green: 0.040, blue: 0.092),
                    Color(red: 0.014, green: 0.020, blue: 0.048)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Theme.accent.opacity(0.50))
                .frame(width: 390, height: 390)
                .blur(radius: 112)
                .offset(x: drift ? -145 : -105, y: drift ? -330 : -285)

            Circle()
                .fill(Theme.accent2.opacity(0.42))
                .frame(width: 360, height: 360)
                .blur(radius: 108)
                .offset(x: drift ? 160 : 120, y: drift ? 280 : 230)

            Circle()
                .fill(Theme.green.opacity(0.19))
                .frame(width: 300, height: 300)
                .blur(radius: 104)
                .offset(x: drift ? -130 : -95, y: drift ? 330 : 380)

            RadialGradient(
                colors: [Color.white.opacity(0.10), Color.clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 460
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 13).repeatForever(autoreverses: true)) {
                drift = true
            }
        }
    }
}

// MARK: - Liquid glass surface

/// Multi-layer material used by every glass control:
/// blurred backdrop material + tinted glass body + radial lens highlight.
struct LiquidGlassSurface: View {
    let radius: CGFloat
    let tint: Color
    var prominence: Double = 0

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        ZStack {
            shape.fill(.ultraThinMaterial)

            shape.fill(
                LinearGradient(
                    colors: [
                        tint.opacity(0.16 + prominence * 0.34),
                        Color.white.opacity(0.055 + prominence * 0.045),
                        Color.black.opacity(0.16)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            shape.fill(
                RadialGradient(
                    colors: [
                        Color.white.opacity(0.24 + prominence * 0.10),
                        Color.white.opacity(0.03),
                        Color.clear
                    ],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: 210
                )
            )
        }
    }
}

/// Refraction-style bright rim + a thin specular line along the top edge.
struct LiquidGlassRim: View {
    let radius: CGFloat
    let tint: Color
    var prominence: Double = 0

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        ZStack {
            shape.strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.68),
                        Color.white.opacity(0.13),
                        tint.opacity(0.44 + prominence * 0.20)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )

            shape
                .inset(by: 1.4)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.14),
                            tint.opacity(0.20),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )

            VStack {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.78),
                                Color.white.opacity(0.0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)
                    .padding(.horizontal, radius * 0.65)
                    .padding(.top, 1)
                Spacer()
            }
        }
        .allowsHitTesting(false)
    }
}

struct LiquidGlassModifier: ViewModifier {
    var radius: CGFloat = 28
    var tint: Color = Theme.accent
    var prominence: Double = 0
    var shadow: Bool = true

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(
                LiquidGlassSurface(radius: radius, tint: tint, prominence: prominence)
            )
            .clipShape(shape)
            .overlay(
                LiquidGlassRim(radius: radius, tint: tint, prominence: prominence)
            )
            .shadow(color: Color.black.opacity(shadow ? 0.34 : 0), radius: 24, x: 0, y: 14)
            .shadow(color: tint.opacity(shadow ? 0.16 + prominence * 0.20 : 0), radius: 26, x: 0, y: 10)
    }
}

extension View {
    func liquidGlass(
        radius: CGFloat = 28,
        tint: Color = Theme.accent,
        prominence: Double = 0,
        shadow: Bool = true
    ) -> some View {
        modifier(
            LiquidGlassModifier(
                radius: radius,
                tint: tint,
                prominence: prominence,
                shadow: shadow
            )
        )
    }
}

// MARK: - Glass button style

/// Pressable glass control inspired by the spring scale / swell behaviour of
/// the referenced liquid-glass button set. Keeps its highlight and tint while
/// compressing on touch.
struct GlassPressStyle: ButtonStyle {
    var tint: Color = Theme.accent
    var radius: CGFloat = 24
    var prominence: Double = 0
    var minHeight: CGFloat = 52
    var horizontalPadding: CGFloat = 18
    var fillWidth: Bool = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Theme.text)
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: fillWidth ? .infinity : nil, minHeight: minHeight)
            .background(
                LiquidGlassSurface(radius: radius, tint: tint, prominence: prominence)
            )
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                LiquidGlassRim(radius: radius, tint: tint, prominence: prominence)
            )
            .shadow(
                color: Color.black.opacity(configuration.isPressed ? 0.14 : 0.28),
                radius: configuration.isPressed ? 7 : 16,
                x: 0,
                y: configuration.isPressed ? 3 : 9
            )
            .shadow(
                color: tint.opacity(configuration.isPressed ? 0.10 : 0.22 + prominence * 0.18),
                radius: configuration.isPressed ? 8 : 18,
                x: 0,
                y: configuration.isPressed ? 3 : 10
            )
            .scaleEffect(configuration.isPressed ? 0.965 : 1.0)
            .brightness(configuration.isPressed ? 0.06 : 0)
            .opacity(isEnabled ? 1.0 : 0.42)
            .animation(.spring(response: 0.28, dampingFraction: 0.68), value: configuration.isPressed)
            .contentShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

/// Subtle spring compression for whole-card navigation links.
struct GlassCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1.0)
            .brightness(configuration.isPressed ? 0.035 : 0)
            .animation(.spring(response: 0.32, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

// MARK: - Small glass accessories

/// Capsule status chip used on cards and detail headers.
struct GlassBadge: View {
    let text: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
            Text(text)
                .font(.system(size: 11.5, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(tint.opacity(0.15)))
        .overlay(Capsule().stroke(tint.opacity(0.34), lineWidth: 1))
    }
}
