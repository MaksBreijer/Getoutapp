//
//  Backgrounds.swift
//  GetOut
//
//  Reusable atmospheric backgrounds: the dark page base plus an animated
//  sunrise glow that gives the app its warm, premium depth.
//

import SwiftUI

/// The standard page background — dark gradient with a soft, slowly breathing
/// sunrise glow anchored to the top. Drop this in an `.background` or a `ZStack`.
struct AuroraBackground: View {
    /// Set false for screens where motion would distract (e.g. the alarm screen).
    var animated: Bool = true

    @State private var breathe = false

    var body: some View {
        ZStack {
            Theme.pageBackground
                .ignoresSafeArea()

            Theme.sunriseGlow
                .ignoresSafeArea()
                .scaleEffect(breathe ? 1.08 : 0.94, anchor: .top)
                .opacity(breathe ? 0.9 : 0.65)
                .blur(radius: 4)
                .animation(
                    animated
                        ? .easeInOut(duration: 6).repeatForever(autoreverses: true)
                        : nil,
                    value: breathe
                )

            // A second, off-center ember bloom for asymmetric warmth.
            Circle()
                .fill(Theme.ember.opacity(0.18))
                .frame(width: 360, height: 360)
                .blur(radius: 120)
                .offset(x: 140, y: -220)
                .opacity(breathe ? 0.8 : 0.5)
                .animation(
                    animated
                        ? .easeInOut(duration: 7).repeatForever(autoreverses: true)
                        : nil,
                    value: breathe
                )
        }
        .onAppear { if animated { breathe = true } }
    }
}

#Preview {
    AuroraBackground()
}
