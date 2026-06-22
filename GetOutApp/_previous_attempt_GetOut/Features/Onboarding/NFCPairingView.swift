//
//  NFCPairingView.swift
//  GetOut
//
//  Step 3: guided pairing of the user's master NFC tag. This screen owns the
//  guidance UI and success state; the live `NFCTagReaderSession` that captures
//  the tag identifier/payload is implemented in Phase 2 and calls
//  `model.savePairedTag(...)`.
//

import SwiftUI

struct NFCPairingView: View {
    @Bindable var model: OnboardingViewModel

    @State private var isScanning = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 26) {
                header
                scanTarget
                if model.didPairTag {
                    pairedConfirmation
                } else {
                    instructions
                }
            }
            .padding(.top, 24)
            .padding(.bottom, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Text("Pair your wake-up key")
                .font(.getOutDisplay(30))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
            Text("This NFC tag becomes the only thing that can silence your alarm. Put it somewhere you'll have to get up to reach.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Animated scan target

    private var scanTarget: some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .stroke(Theme.accentGradient, lineWidth: 2)
                    .frame(width: 120 + CGFloat(i) * 60, height: 120 + CGFloat(i) * 60)
                    .opacity(isScanning ? 0 : 0.4 - Double(i) * 0.1)
                    .scaleEffect(isScanning ? 1.25 : 1)
                    .animation(
                        isScanning
                            ? .easeOut(duration: 1.2).repeatForever(autoreverses: false).delay(Double(i) * 0.25)
                            : .default,
                        value: isScanning
                    )
            }

            Circle()
                .fill(Theme.glassTint)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1))
                .frame(width: 120, height: 120)

            Image(systemName: model.didPairTag ? "checkmark.seal.fill" : "wave.3.right")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(model.didPairTag ? AnyShapeStyle(Theme.accentGradient) : AnyShapeStyle(Theme.sunshine))
                .symbolEffect(.bounce, value: model.didPairTag)
        }
        .frame(height: 260)
    }

    // MARK: States

    private var instructions: some View {
        VStack(spacing: 16) {
            GlassCard(cornerRadius: 22, padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    InstructionRow(number: 1, text: "Tap the button below to start scanning.")
                    InstructionRow(number: 2, text: "Hold the top of your iPhone to the NFC tag.")
                    InstructionRow(number: 3, text: "Keep this exact tag — it's your only key.")
                }
            }

            Button {
                startScan()
            } label: {
                Label(isScanning ? "Scanning…" : "Scan My Tag", systemImage: "sensor.tag.radiowaves.forward.fill")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Theme.sunshine)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .glassSurface(cornerRadius: 22, strokeOpacity: 0.4)
            }
            .buttonStyle(PressShrinkStyle())
            .disabled(isScanning)

#if DEBUG
            // NFC hardware isn't available in the Simulator. This lets the flow
            // be exercised end-to-end during development; real pairing uses the
            // CoreNFC session added in Phase 2.
            Button("Simulate pairing (dev only)") {
                model.simulatePairing()
            }
            .font(.caption)
            .foregroundStyle(Theme.textTertiary)
#endif
        }
    }

    private var pairedConfirmation: some View {
        GlassCard(cornerRadius: 22, padding: 18, elevated: true) {
            HStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .accentGradientForeground()
                VStack(alignment: .leading, spacing: 3) {
                    Text("Tag paired")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text(model.pairedTagName ?? "Master wake-up key saved.")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 0)
                Button("Re-pair") {
                    model.beginRepair()
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.sunshine)
            }
        }
    }

    // MARK: Actions

    private func startScan() {
        // Phase 2: open an `NFCTagReaderSession`, read the tag's identifier and
        // first NDEF payload, then call `model.savePairedTag(...)`.
        withAnimation { isScanning = true }
        // The Phase-1 build has no live session; surface the scanning animation
        // and rely on the dev simulate path (or real Phase-2 wiring) to complete.
    }
}

// MARK: - Helper rows

private struct InstructionRow: View {
    var number: Int
    var text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.black)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Theme.accentGradient))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    struct Harness: View {
        var body: some View {
            let container = GetOutStore.makeContainer(inMemory: true)
            let model = OnboardingViewModel(context: container.mainContext)
            return ZStack {
                AuroraBackground()
                NFCPairingView(model: model)
                    .padding(.horizontal, 24)
            }
            .modelContainer(container)
        }
    }
    return Harness()
}
