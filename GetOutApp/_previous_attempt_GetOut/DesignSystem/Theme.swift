//
//  Theme.swift
//  GetOut
//
//  Centralized color, gradient, and typography tokens. The app is dark-first
//  with sunshine-yellow → warm-orange accents.
//

import SwiftUI

extension Color {
    /// Hex initializer supporting "RRGGBB" and "AARRGGBB".
    init(hex: String) {
        let raw = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&value)

        let a, r, g, b: UInt64
        switch raw.count {
        case 8: (a, r, g, b) = (value >> 24 & 0xFF, value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF)
        case 6: (a, r, g, b) = (255, value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF)
        default: (a, r, g, b) = (255, 255, 255, 255)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

/// Design tokens for GetOut. Use these instead of literal colors so the look
/// stays consistent and is trivial to retune.
enum Theme {
    // MARK: Accents
    static let sunshine = Color(hex: "FFB300")   // primary yellow accent
    static let ember = Color(hex: "FF5722")      // warm orange accent
    static let amber = Color(hex: "FF8A1F")      // midpoint, for single-color fills

    // MARK: Surfaces (dark-first)
    static let backdrop = Color(hex: "07080C")        // near-black page background
    static let backdropRaised = Color(hex: "0E1118")  // slightly lifted background
    static let glassTint = Color.white.opacity(0.06)  // frost tint over glass
    static let hairline = Color.white.opacity(0.12)   // fine inner border

    // MARK: Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let textTertiary = Color.white.opacity(0.38)

    // MARK: Gradients
    /// The signature accent gradient (yellow → orange).
    static let accentGradient = LinearGradient(
        colors: [sunshine, ember],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// A soft radial "sunrise" glow used behind hero content.
    static let sunriseGlow = RadialGradient(
        colors: [ember.opacity(0.35), sunshine.opacity(0.10), .clear],
        center: .top,
        startRadius: 0,
        endRadius: 520
    )

    /// Deep page background gradient with a faint warm horizon.
    static let pageBackground = LinearGradient(
        colors: [backdrop, backdropRaised, Color(hex: "120B06")],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Typography

extension Font {
    /// Rounded, slightly condensed display face for hero numbers and titles.
    static func getOutDisplay(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
