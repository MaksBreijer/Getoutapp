import SwiftUI

// MARK: - Glass card

/// Frosted glass surface: ultra-thin material over the dark canvas, a fine
/// gradient hairline along the edge, and a soft drop shadow for depth.
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(LinearGradient.glassEdge, lineWidth: 1)
                    }
            }
            .shadow(color: .black.opacity(0.45), radius: 22, x: 0, y: 14)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 28) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Sunrise CTA button

/// The primary call-to-action: a capsule filled with the sunrise gradient,
/// glass hairline on top, ember glow underneath.
struct SunriseButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.black)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .background {
                ZStack {
                    Capsule().fill(LinearGradient.sunrise)
                    Capsule().fill(.white.opacity(configuration.isPressed ? 0.22 : 0))
                }
            }
            .overlay {
                Capsule().strokeBorder(.white.opacity(0.25), lineWidth: 1)
            }
            .shadow(color: .ember.opacity(0.45), radius: 18, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == SunriseButtonStyle {
    static var sunrise: SunriseButtonStyle { SunriseButtonStyle() }
}

// MARK: - Icon badge

/// Small rounded-square glass tile holding a gradient SF Symbol — used for
/// feature rows and settings entries.
struct IconBadge: View {
    var systemName: String
    var size: CGFloat = 38

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(LinearGradient.sunrise)
            .frame(width: size, height: size)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: size * 0.32, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                    .strokeBorder(.white.opacity(0.12), lineWidth: 1)
            }
    }
}

// MARK: - Progress dots

/// Onboarding step indicator.
struct ProgressDots: View {
    var count: Int
    var current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? AnyShapeStyle(LinearGradient.sunrise) : AnyShapeStyle(.white.opacity(0.18)))
                    .frame(width: index == current ? 26 : 7, height: 7)
            }
        }
        .animation(.snappy(duration: 0.3), value: current)
    }
}
