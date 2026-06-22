import SwiftData
import SwiftUI

/// Everyday surface: streak at the top, the alarm list, and entry points for
/// creating alarms and tuning the strictness settings.
struct DashboardView: View {
    @Environment(AppState.self) private var app
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\AlarmItem.hour), SortDescriptor(\AlarmItem.minute)])
    private var alarms: [AlarmItem]
    @Query private var wakeRecords: [WakeRecord]

    @State private var editingAlarm: AlarmItem?
    @State private var showingNewAlarm = false
    @State private var showingSettings = false
    @State private var armError: String?

    var body: some View {
        ZStack {
            MidnightBackground()

            ScrollView {
                VStack(spacing: 20) {
                    header
                    StreakCard(records: wakeRecords)
                    alarmSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }

            addButton
        }
        .sheet(isPresented: $showingNewAlarm) {
            AlarmEditorView(alarm: nil)
        }
        .sheet(item: $editingAlarm) { alarm in
            AlarmEditorView(alarm: alarm)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsSheet()
        }
        .alert("Couldn't arm alarm", isPresented: .init(
            get: { armError != nil },
            set: { if !$0 { armError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(armError ?? "")
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("GetOut")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.5))
            }

            Spacer()

            Button {
                showingSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay { Circle().strokeBorder(.white.opacity(0.12), lineWidth: 1) }
            }
        }
        .padding(.top, 12)
    }

    // MARK: Alarms

    private var alarmSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Alarms")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.leading, 4)

            if alarms.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "alarm.waves.left.and.right.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(LinearGradient.sunrise)
                    Text("No alarms yet")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Create one — your tag is waiting.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.5))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
                .glassCard()
            } else {
                ForEach(alarms) { alarm in
                    alarmRow(alarm)
                }
            }
        }
    }

    private func alarmRow(_ alarm: AlarmItem) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(alarm.timeText)
                    .font(.clock(size: 34))
                    .foregroundStyle(alarm.isEnabled ? AnyShapeStyle(.white) : AnyShapeStyle(.white.opacity(0.35)))

                HStack(spacing: 6) {
                    Text(alarm.label)
                    Text("·")
                    Text(alarm.repeatText)
                }
                .font(.footnote)
                .foregroundStyle(.white.opacity(alarm.isEnabled ? 0.55 : 0.3))
            }

            Spacer()

            Toggle("", isOn: toggleBinding(for: alarm))
                .labelsHidden()
                .tint(.sunshine)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .glassCard(cornerRadius: 24)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onTapGesture { editingAlarm = alarm }
        .contextMenu {
            Button(role: .destructive) {
                delete(alarm)
            } label: {
                Label("Delete Alarm", systemImage: "trash")
            }
        }
    }

    private var addButton: some View {
        VStack {
            Spacer()
            Button {
                showingNewAlarm = true
            } label: {
                Label("New Alarm", systemImage: "plus")
                    .font(.headline.weight(.semibold))
            }
            .buttonStyle(.sunrise)
            .padding(.horizontal, 70)
            .padding(.bottom, 18)
        }
    }

    // MARK: Actions

    private func toggleBinding(for alarm: AlarmItem) -> Binding<Bool> {
        Binding {
            alarm.isEnabled
        } set: { enabled in
            alarm.isEnabled = enabled
            try? context.save()
            Task {
                if enabled {
                    do {
                        try await app.alarmService.arm(alarm)
                    } catch {
                        alarm.isEnabled = false
                        try? context.save()
                        armError = error.localizedDescription
                    }
                } else {
                    app.alarmService.disarm(alarm)
                }
            }
        }
    }

    private func delete(_ alarm: AlarmItem) {
        app.alarmService.disarm(alarm)
        context.delete(alarm)
        try? context.save()
    }
}

// MARK: - Streak card

struct StreakCard: View {
    var records: [WakeRecord]

    private var current: Int { StreakCalculator.currentStreak(records: records) }
    private var best: Int { StreakCalculator.bestStreak(records: records) }

    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(LinearGradient.sunrise)
                    .frame(width: 64, height: 64)
                    .blur(radius: 22)
                    .opacity(current > 0 ? 0.7 : 0.2)

                Image(systemName: "flame.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(current > 0 ? AnyShapeStyle(LinearGradient.sunrise) : AnyShapeStyle(.white.opacity(0.25)))
            }
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text("\(current)")
                        .font(.clock(size: 38))
                        .foregroundStyle(.white)
                    Text(current == 1 ? "day" : "days")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.6))
                }

                Text("Clean-wake streak — first scan, zero snoozes")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.5))

                if best > current {
                    Text("Best: \(best) days")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.sunshine.opacity(0.8))
                }
            }

            Spacer(minLength: 0)
        }
        .padding(20)
        .glassCard()
    }
}
