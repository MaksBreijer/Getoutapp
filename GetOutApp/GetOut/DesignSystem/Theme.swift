import SwiftUI

extension Color {
    /// Sunshine yellow — primary accent (#FFB300).
    static let sunshine = Color(red: 1.0, green: 0.702, blue: 0.0)
    /// Warm ember orange — secondary accent (#FF5722).
    static let ember = Color(red: 1.0, green: 0.341, blue: 0.133)
    /// Near-black canvas with a hint of warmth.
    static let abyss = Color(red: 0.043, green: 0.035, blue: 0.055)
    /// Slightly raised surface tone for layering on top of `abyss`.
    static let abyssRaised = Color(red: 0.10, green: 0.09, blue: 0.12)
}

/// Leading-dot access (`.foregroundStyle(.ember)`) for the brand colors.
extension ShapeStyle where Self == Color {
    static var sunshine: Color { .sunshine }
    static var ember: Color { .ember }
    static var abyss: Color { .abyss }
    static var abyssRaised: Color { .abyssRaised }
}

extension LinearGradient {
    /// The signature sunrise sweep used for CTAs, icons, and highlights.
    static let sunrise = LinearGradient(
        colors: [.sunshine, .ember],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Hairline stroke for glass edges: bright on top, fading out below.
    static let glassEdge = LinearGradient(
        colors: [.white.opacity(0.28), .white.opacity(0.04)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Font {
    /// Oversized rounded numerals for clocks and stats.
    static func clock(size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
}
