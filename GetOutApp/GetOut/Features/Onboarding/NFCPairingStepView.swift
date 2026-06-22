import SwiftData
import SwiftUI

/// Step 3: pair the master wake-up key. The tag's unique identifier is read
/// over CoreNFC, hashed, and stored in SwiftData. AlarmKit authorization is
/// requested right after pairing so the first alarm can be armed immediately.
struct NFCPairingStepView: View {
    var onFinished: () -> Void

    @Environment(AppState.self) private var app
    @Environment(\.modelContext) private var context
    @State private var scanner = NFCScanController()
    @State private var pairedSuccessfully = false
    @State private var ringsPulsing = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            scanIndicator
                .padding(.bottom, 32)

            Text(pairedSuccessfully ? "Tag paired." : "Pair your wake-up key")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.opacity)

            Text(pairedSuccessfully
                 ? "This tag is now the only thing that can silence your alarms. Keep it far from your bed."
                 : "Stick an NFC tag in your bathroom or kitchen — anywhere that forces you out of bed.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 8)

            if !pairedSuccessfully {
                VStack(alignment: .leading, spacing: 14) {
                    instructionRow(number: "1", text: "Place the tag at its forever spot first.")
                    instructionRow(number: "2", text: "Tap Scan, then hold the top of your iPhone against the tag.")
                    instructionRow(number: "3", text: "GetOut stores only a fingerprint of the tag — it can't be faked from the app.")
                }
                .padding(22)
                .glassCard()
                .padding(.horizontal, 24)
                .padding(.top, 28)
            }

            if case .failed(let message) = scanner.phase {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.ember)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 12)
            }

            Spacer()

            VStack(spacing: 12) {
                if pairedSuccessfully {
                    Button("Enter GetOut", action: completeOnboarding)
                        .buttonStyle(.sunrise)
                } else {
                    Button {
                        scanner.beginScan(prompt: "Hold your iPhone near your wake-up tag.")
                    } label: {
                        Label(
                            scanner.phase == .scanning ? "Scanning…" : "Scan My Tag",
                            systemImage: "wave.3.right.circle.fill"
                        )
                    }
                    .buttonStyle(.sunrise)
                    .disabled(scanner.phase == .scanning)

                    if !scanner.isAvailable {
                        // Simulator / non-NFC hardware escape hatch. Without a
                        // paired tag the takeover screen falls back to its
                        // hold-to-dismiss failsafe.
                        Button("Continue without NFC (no tag paired)", action: completeOnboarding)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .onChange(of: scanner.phase) { _, phase in
            guard case .read(let rawKey) = phase else { return }
            pair(rawKey: rawKey)
        }
        .onAppear { ringsPulsing = true }
        .animation(.snappy(duration: 0.4), value: pairedSuccessfully)
    }

    // MARK: Visuals

    private var scanIndicator: some View {
        ZStack {
            ForEach(0..<3) { ring in
                Circle()
                    .strokeBorder(
                        LinearGradient.sunrise.opacity(pairedSuccessfully ? 0.9 : 0.5),
                        lineWidth: 1.5
                    )
                    .frame(width: 110 + CGFloat(ring) * 44, height: 110 + CGFloat(ring) * 44)
                    .scaleEffect(ringsPulsing ? 1.06 : 0.94)
                    .opacity(ringsPulsing ? 0.25 : 0.7)
                    .animation(
                        .easeInOut(duration: 1.6)
                            .repeatForever(autoreverses: true)
                            .delay(Double(ring) * 0.25),
                        value: ringsPulsing
                    )
            }

            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 104, height: 104)
                .overlay {
                    Circle().strokeBorder(LinearGradient.glassEdge, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.4), radius: 18, y: 10)

            Image(systemName: pairedSuccessfully ? "checkmark.seal.fill" : "sensor.tag.radiowaves.forward.fill")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(LinearGradient.sunrise)
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(height: 210)
    }

    private func instructionRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.black)
                .frame(width: 26, height: 26)
                .background(LinearGradient.sunrise, in: Circle())

            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Actions

    private func pair(rawKey: Data) {
        // Re-pairing replaces the previous master key.
        let existing = (try? context.fetch(FetchDescriptor<PairedTag>())) ?? []
        existing.forEach(context.delete)

        context.insert(PairedTag(keyDigest: PairedTag.digest(of: rawKey)))
        try? context.save()
        pairedSuccessfully = true
    }

    private func completeOnboarding() {
        Task {
            // Best moment to ask: the user just committed to the system.
            _ = await app.alarmService.ensureAuthorized()
            onFinished()
        }
    }
}
