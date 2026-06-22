//
//  GlassComponents.swift
//  GetOut
//
//  The glassmorphism toolkit: frosted cards, hairline borders, accent glows,
//  and the primary call-to-action button. Built on `.ultraThinMaterial` over
//  dark backgrounds to match Apple's first-party material language.
//

import SwiftUI

// MARK: - Glass surface modifier

private struct GlassSurface: ViewModifier {
    var cornerRadius: CGFloat
    var strokeOpacity: Double
    var elevated: Bool

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: shape)
            .overlay(shape.fill(Theme.glassTint))
            .overlay(
                // Fine inner border that catches light along the top edge.
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(strokeOpacity),
                            Color.white.opacity(strokeOpacity * 0.25),
                            Color.clear,
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            )
            .shadow(
                color: .black.opacity(elevated ? 0.45 : 0.25),
                radius: elevated ? 24 : 12,
                x: 0,
                y: elevated ? 14 : 8
            )
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }
}

extension View {
    /// Wraps content in a frosted glass surface with a hairline border and shadow.
    func glassSurface(
        cornerRadius: CGFloat = 28,
        strokeOpacity: Double = 0.5,
        elevated: Bool = false
    ) -> some View {
        modifier(GlassSurface(
            cornerRadius: cornerRadius,
            strokeOpacity: strokeOpacity,
            elevated: elevated
        ))
    }
}

// MARK: - GlassCard

/// A padded frosted container for grouped content.
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 28
    var padding: CGFloat = 20
    var elevated: Bool = false
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(cornerRadius: cornerRadius, elevated: elevated)
    }
}

// MARK: - Accent gradient text

extension View {
    /// Fills text/shapes with the signature yellow→orange accent gradient.
    func accentGradientForeground() -> some View {
        self.foregroundStyle(Theme.accentGradient)
    }
}

// MARK: - Primary button

/// The app's main call to action: a tactile, accent-gradient capsule with a
/// subtle glow and press animation.
struct PrimaryButton: View {
    var title: String
    var systemImage: String?
    var isLoading: Bool = false
    var action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .tint(.black)
                } else if let systemImage {
                    Image(systemName: systemImage)
                        .font(.headline)
                }
                Text(title)
                    .font(.headline.weight(.semibold))
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Capsule().fill(Theme.accentGradient)
            )
            .overlay(
                Capsule().strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
            )
            .shadow(color: Theme.ember.opacity(isEnabled ? 0.45 : 0), radius: 18, y: 8)
            .opacity(isEnabled ? 1 : 0.45)
        }
        .buttonStyle(PressShrinkStyle())
        .disabled(isLoading)
    }
}

/// A secondary, glass-only button for tertiary actions ("Skip", "Not now").
struct GhostButton: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .glassSurface(cornerRadius: 22, strokeOpacity: 0.3)
        }
        .buttonStyle(PressShrinkStyle())
    }
}

/// Shared press animation: a quick, springy shrink.
struct PressShrinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        AuroraBackground()
        VStack(spacing: 20) {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Frosted")
                        .font(.title2.bold())
                        .foregroundStyle(Theme.textPrimary)
                    Text("Glassmorphic surface over a dark sunrise.")
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            PrimaryButton(title: "Get Out of Bed", systemImage: "sunrise.fill") {}
            GhostButton(title: "Maybe later") {}
        }
        .padding()
    }
}
