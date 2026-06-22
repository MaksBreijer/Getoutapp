import FamilyControls
import SwiftData
import SwiftUI

/// Strictness controls: emergency snooze budget, the post-alarm Focus Block,
/// and re-pairing of the master tag.
struct SettingsSheet: View {
    @Environment(AppState.self) private var app
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var configs: [UserConfig]
    @Query private var pairedTags: [PairedTag]

    @State private var scanner = NFCScanController()
    @State private var showingAppPicker = false
    @State private var selection = FamilyActivitySelection()
    @State private var screenTimeDenied = false

    private var config: UserConfig? { configs.first }

    var body: some View {
        NavigationStack {
            ZStack {
                MidnightBackground(glowIntensity: 0.6)

                ScrollView {
                    VStack(spacing: 18) {
                        snoozeSection
                        focusBlockSection
                        tagSection
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(.sunshine)
                }
            }
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
        .familyActivityPicker(isPresented: $showingAppPicker, selection: $selection)
        .onAppear { selection = config?.shieldedSelection ?? FamilyActivitySelection() }
        .onChange(of: selection) { _, newValue in
            config?.shieldedSelection = newValue
            try? context.save()
        }
        .onChange(of: scanner.phase) { _, phase in
            guard case .read(let rawKey) = phase else { return }
            repair(rawKey: rawKey)
        }
    }

    // MARK: Emergency snoozes

    private var snoozeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "zzz", title: "Emergency Snoozes")

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(config?.isHardcore == true ? "Hardcore mode" : "\(config?.maxEmergencySnoozes ?? 1) per alarm")
                        .font(.headline)
                        .foregroundStyle(config?.isHardcore == true ? .ember : .white)
                    Text(config?.isHardcore == true
                         ? "No exits. The tag or nothing."
                         : "Each one pauses the alarm for 5 minutes — and breaks your streak.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.5))
                }

                Spacer()

                Stepper(
                    "",
                    value: Binding(
                        get: { config?.maxEmergencySnoozes ?? 1 },
                        set: { config?.maxEmergencySnoozes = $0; try? context.save() }
                    ),
                    in: 0...3
                )
                .labelsHidden()
            }
        }
        .padding(20)
        .glassCard(cornerRadius: 24)
    }

    // MARK: Focus block

    private var focusBlockSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "hourglass", title: "Post-Alarm Focus Block")

            Toggle(isOn: Binding(
                get: { config?.focusBlockEnabled ?? false },
                set: { enable in
                    if enable {
                        Task {
                            if await app.focusShield.requestAuthorization() {
                                config?.focusBlockEnabled = true
                            } else {
                                screenTimeDenied = true
                            }
                            try? context.save()
                        }
                    } else {
                        config?.focusBlockEnabled = false
                        try? context.save()
                    }
                }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Shield apps after waking")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Starts the moment your scan clears the alarm.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
            .tint(.sunshine)

            if screenTimeDenied {
                Text("Screen Time permission was declined. Enable it in Settings → Screen Time.")
                    .font(.caption)
                    .foregroundStyle(.ember)
            }

            if config?.focusBlockEnabled == true {
                Picker("Duration", selection: Binding(
                    get: { config?.focusBlockDuration ?? .thirtyMinutes },
                    set: { config?.focusBlockDuration = $0; try? context.save() }
                )) {
                    ForEach(FocusBlockDuration.allCases) { duration in
                        Text(duration.label).tag(duration)
                    }
                }
                .pickerStyle(.segmented)

                Button {
                    showingAppPicker = true
                } label: {
                    HStack {
                        Text("Apps to block")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white)
                        Spacer()
                        Text(blockedSummary)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.5))
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.3))
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .glassCard(cornerRadius: 24)
    }

    private var blockedSummary: String {
        let selection = config?.shieldedSelection ?? FamilyActivitySelection()
        let count = selection.applicationTokens.count + selection.categoryTokens.count
        return count == 0 ? "None" : "\(count) selected"
    }

    // MARK: Paired tag

    private var tagSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "sensor.tag.radiowaves.forward.fill", title: "Wake-Up Key")

            if let tag = pairedTags.first {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tag.name)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Paired \(tag.pairedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    Spacer()
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(LinearGradient.sunrise)
                }
            } else {
                Text("No tag paired — alarms fall back to hold-to-dismiss.")
                    .font(.footnote)
                    .foregroundStyle(.ember)
            }

            Button {
                scanner.beginScan(prompt: "Hold your iPhone near the new wake-up tag.")
            } label: {
                Label(pairedTags.isEmpty ? "Pair a Tag" : "Re-Pair Tag", systemImage: "wave.3.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.sunshine)
            }
            .buttonStyle(.plain)

            if case .failed(let message) = scanner.phase {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.ember)
            }
        }
        .padding(20)
        .glassCard(cornerRadius: 24)
    }

    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 10) {
            IconBadge(systemName: icon, size: 30)
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.5))
                .textCase(.uppercase)
        }
    }

    private func repair(rawKey: Data) {
        pairedTags.forEach(context.delete)
        context.insert(PairedTag(keyDigest: PairedTag.digest(of: rawKey)))
        try? context.save()
        scanner.reset()
    }
}
