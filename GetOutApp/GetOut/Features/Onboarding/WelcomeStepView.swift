import SwiftUI

/// Step 1: the pitch. Glowing sunrise mark, the promise, and the three
/// mechanics that make GetOut different.
struct WelcomeStepView: View {
    var onContinue: () -> Void

    @State private var markGlowing = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .fill(LinearGradient.sunrise)
                    .frame(width: 120, height: 120)
                    .blur(radius: markGlowing ? 42 : 30)
                    .opacity(markGlowing ? 0.85 : 0.55)

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 110, height: 110)
                    .overlay {
                        Circle().strokeBorder(LinearGradient.glassEdge, lineWidth: 1)
                    }

                Image(systemName: "sunrise.fill")
                    .font(.system(size: 46, weight: .semibold))
                    .foregroundStyle(LinearGradient.sunrise)
            }
            .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: markGlowing)
            .onAppear { markGlowing = true }
            .padding(.bottom, 28)

            Text("GetOut")
                .font(.system(size: 46, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("The alarm you can't talk yourself out of.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.top, 6)

            VStack(spacing: 18) {
                featureRow(
                    icon: "alarm.waves.left.and.right.fill",
                    title: "Unmissable alarms",
                    detail: "System-level alarms that cut through Silent mode and any Focus."
                )
                featureRow(
                    icon: "wave.3.right.circle.fill",
                    title: "One way to stop it",
                    detail: "Only scanning your paired NFC tag — across the room — ends the noise."
                )
                featureRow(
                    icon: "hourglass.circle.fill",
                    title: "Focus Block",
                    detail: "Doomscroll apps stay shielded for your first waking minutes."
                )
            }
            .padding(22)
            .glassCard()
            .padding(.horizontal, 24)
            .padding(.top, 36)

            Spacer()

            Button("Get Started", action: onContinue)
                .buttonStyle(.sunrise)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
        }
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            IconBadge(systemName: icon)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }
}
