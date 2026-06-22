import SwiftData
import SwiftUI

/// The blocking full-screen surface shown while an alarm session is live —
/// whether it's actively ringing, snoozing, or was escaped and is awaiting a
/// verified scan after a relaunch. There is no close button: the surface only
/// goes away when `AlarmService.awaitingVerification` flips false, and only a
/// matching NFC scan (or the no-tag failsafe) can flip it.
struct AlarmTakeoverView: View {
    @Environment(AppState.self) private var app
    @Environment(\.modelContext) private var context
    @Query private var pairedTags: [PairedTag]
    @Query private var configs: [UserConfig]

    @State private var scanner = NFCScanController()
    @State private var pulsing = false
    @State private var wrongTag = false
    @State private var firstScanFailed = false
    @State private var holdProgress: Double = 0

    private var config: UserConfig? { configs.first }
    private var isRinging: Bool { app.alarmService.alertingAlarmID != nil }
    private var snoozesLeft: Int {
        max(0, (config?.maxEmergencySnoozes ?? 0) - app.alarmService.snoozesUsedThisSession)
    }

    var body: some View {
        ZStack {
            MidnightBackground(glowIntensity: pulsing ? 2.6 : 1.6)
                .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulsing)

            VStack(spacing: 0) {
                Spacer()

                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    Text(timeline.date.formatted(date: .omitted, time: .shortened))
                        .font(.clock(size: 64))
                        .foregroundStyle(.white)
                }

                Text(headline)
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient.sunrise)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)

                Text(subheadline)
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .padding(.top, 10)

                Spacer()

                scanButton
                    .padding(.bottom, 18)

                if wrongTag {
                    Text("That's not your tag.")
                        .font(.headline)
                        .foregroundStyle(.ember)
                        .transition(.opacity)
                }

                if case .failed(let message) = scanner.phase {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                }

                Spacer()

                bottomControls
                    .padding(.bottom, 40)
            }
        }
        .onAppear { pulsing = true }
        .onChange(of: scanner.phase) { _, phase in
            guard case .read(let rawKey) = phase else { return }
            verify(rawKey: rawKey)
        }
        .animation(.snappy(duration: 0.3), value: wrongTag)
        // No dismiss gestures, no toolbar, no escape. Leaving the app instead
        // doesn't help: the session stays unverified and the backups/guards
        // keep firing at the system level.
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    private var headline: String {
        if app.alarmService.isSnoozing { return "SNOOZING." }
        if app.alarmService.wasRestoredMidAlarm { return "NOT SO FAST." }
        return "GET OUT."
    }

    private var subheadline: String {
        if app.alarmService.isSnoozing {
            return "Five minutes. The alarm is coming back — scan the tag to end it for real."
        }
        if app.alarmService.wasRestoredMidAlarm {
            return "This alarm was never verified. Scan your tag to clear it."
        }
        return "Walk to your tag and scan it. That's the only off switch."
    }

    // MARK: Scan button

    private var scanButton: some View {
        Button {
            scanner.beginScan(prompt: "Hold your iPhone against your wake-up tag.")
        } label: {
            ZStack {
                Circle()
                    .fill(LinearGradient.sunrise)
                    .frame(width: 170, height: 170)
                    .blur(radius: pulsing ? 38 : 22)
                    .opacity(0.75)

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 168, height: 168)
                    .overlay { Circle().strokeBorder(LinearGradient.glassEdge, lineWidth: 1.5) }

                VStack(spacing: 8) {
                    Image(systemName: "wave.3.right.circle.fill")
                        .font(.system(size: 54, weight: .semibold))
                        .foregroundStyle(LinearGradient.sunrise)
                    Text(scanner.phase == .scanning ? "Scanning…" : "Scan Tag")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            }
            .scaleEffect(pulsing ? 1.04 : 0.97)
            .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulsing)
        }
        .buttonStyle(.plain)
        .disabled(scanner.phase == .scanning)
        .sensoryFeedback(.error, trigger: wrongTag) { _, new in new }
        .sensoryFeedback(.success, trigger: app.alarmService.awaitingVerification) { old, new in old && !new }
    }

    // MARK: Bottom controls

    @ViewBuilder
    private var bottomControls: some View {
        if pairedTags.isEmpty {
            // Failsafe: no master key on record (fresh install, simulator).
            // A deliberate 5-second hold replaces the scan.
            holdToDismissButton
        } else if isRinging && snoozesLeft > 0 {
            Button {
                app.alarmService.emergencySnooze()
            } label: {
                Label("Emergency snooze · \(snoozesLeft) left", systemImage: "zzz")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 22)
            }
            .glassCard(cornerRadius: 22)
        } else if config?.isHardcore == true && isRinging {
            Text("Hardcore mode — no exits.")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.35))
        }
    }

    private var holdToDismissButton: some View {
        Text("Hold 5s to dismiss (no tag paired)")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white.opacity(0.75))
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .background {
                GeometryReader { proxy in
                    Capsule()
                        .fill(LinearGradient.sunrise.opacity(0.35))
                        .frame(width: proxy.size.width * holdProgress)
                }
            }
            .glassCard(cornerRadius: 24)
            .onLongPressGesture(minimumDuration: 5, maximumDistance: 60) {
                completeDismissal(firstScanSuccess: false)
            } onPressingChanged: { pressing in
                withAnimation(.linear(duration: pressing ? 5 : 0.25)) {
                    holdProgress = pressing ? 1 : 0
                }
            }
    }

    // MARK: Verification

    private func verify(rawKey: Data) {
        guard pairedTags.contains(where: { $0.matches(rawKey: rawKey) }) else {
            wrongTag = true
            firstScanFailed = true
            scanner.reset()
            Task {
                try? await Task.sleep(for: .seconds(2))
                wrongTag = false
            }
            return
        }
        completeDismissal(firstScanSuccess: !firstScanFailed)
    }

    private func completeDismissal(firstScanSuccess: Bool) {
        let snoozesUsed = app.alarmService.snoozesUsedThisSession
        let ringing = isRinging

        Task {
            await app.alarmService.verifiedDismiss(in: context)

            context.insert(WakeRecord(
                firstScanSuccess: firstScanSuccess,
                emergencySnoozesUsed: snoozesUsed,
                clearedWhileRinging: ringing
            ))
            try? context.save()

            // The reward for getting up: the doomscroll apps stay locked.
            if let config, config.focusBlockEnabled {
                app.focusShield.beginBlock(
                    selection: config.shieldedSelection,
                    minutes: config.focusBlockMinutes
                )
            }
        }
    }
}
