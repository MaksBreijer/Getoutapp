//
//  WelcomeView.swift
//  GetOut
//
//  Step 1: a sleek, glassmorphic introduction to what GetOut does and why it's
//  different — the alarm you literally cannot snooze your way out of.
//

import SwiftUI

struct WelcomeView: View {
    @State private var appear = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                hero
                featureList
            }
            .padding(.top, 24)
            .padding(.bottom, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { appear = true } }
    }

    private var hero: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(Theme.accentGradient)
                    .frame(width: 96, height: 96)
                    .blur(radius: 14)
                    .opacity(0.6)
                Image(systemName: "sunrise.fill")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 96, height: 96)
                    .background(Circle().fill(Theme.accentGradient))
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
            }
            .scaleEffect(appear ? 1 : 0.7)

            VStack(spacing: 8) {
                Text("GetOut")
                    .font(.getOutDisplay(46))
                    .foregroundStyle(Theme.textPrimary)
                Text("The alarm you can't snooze.")
                    .font(.title3.weight(.medium))
                    .accentGradientForeground()
            }

            Text("Scan your paired NFC tag to silence the alarm — no swipe, no snooze, no going back to bed.")
                .font(.body)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 16)
    }

    private var featureList: some View {
        VStack(spacing: 14) {
            FeatureRow(
                icon: "wave.3.right.circle.fill",
                title: "Tag-to-wake",
                detail: "Place a tag across the room. You have to get up to scan it."
            )
            FeatureRow(
                icon: "bell.badge.waveform.fill",
                title: "Un-killable alarm",
                detail: "Breaks through Silent & Focus. Keeps ringing even if you force-quit."
            )
            FeatureRow(
                icon: "shield.lefthalf.filled",
                title: "Post-wake focus",
                detail: "Blocks your distraction apps right after you're up."
            )
            FeatureRow(
                icon: "flame.fill",
                title: "Streaks",
                detail: "Build a clean-wake streak — first-tap, no emergency snoozes."
            )
        }
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 24)
    }
}

// MARK: - Feature row

struct FeatureRow: View {
    var icon: String
    var title: String
    var detail: String

    var body: some View {
        GlassCard(cornerRadius: 22, padding: 16) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .accentGradientForeground()
                    .frame(width: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
    }
}

#Preview {
    ZStack {
        AuroraBackground()
        WelcomeView().padding(.horizontal, 24)
    }
}
