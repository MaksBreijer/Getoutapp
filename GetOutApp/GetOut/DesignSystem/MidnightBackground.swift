import SwiftUI

/// The shared dark canvas: a deep near-black base with soft sunrise glows
/// bleeding in from the corners. Every surface in GetOut sits on this.
struct MidnightBackground: View {
    /// Scales the warm glows — the alarm takeover turns this up.
    var glowIntensity: Double = 1.0

    var body: some View {
        ZStack {
            Color.abyss

            Circle()
                .fill(Color.ember.opacity(0.16 * glowIntensity))
                .frame(width: 380, height: 380)
                .blur(radius: 90)
                .offset(x: -150, y: -280)

            Circle()
                .fill(Color.sunshine.opacity(0.10 * glowIntensity))
                .frame(width: 340, height: 340)
                .blur(radius: 100)
                .offset(x: 170, y: 320)

            Circle()
                .fill(Color.ember.opacity(0.07 * glowIntensity))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: 140, y: -120)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    MidnightBackground()
}
