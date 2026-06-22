import SwiftData
import SwiftUI

/// Create / edit sheet for an alarm: time wheel, label, and weekday chips for
/// one-time vs. weekly repeating schedules (mapped to `Alarm.Schedule`).
struct AlarmEditorView: View {
    /// nil = creating a new alarm.
    var alarm: AlarmItem?

    @Environment(AppState.self) private var app
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var time: Date
    @State private var label: String
    @State private var selectedDays: Set<Weekday>
    @State private var saveError: String?

    init(alarm: AlarmItem?) {
        self.alarm = alarm
        var components = DateComponents()
        components.hour = alarm?.hour ?? 7
        components.minute = alarm?.minute ?? 0
        _time = State(initialValue: Calendar.current.date(from: components) ?? .now)
        _label = State(initialValue: alarm?.label ?? "Wake up")
        _selectedDays = State(initialValue: Set(alarm?.weekdays ?? []))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MidnightBackground(glowIntensity: 0.6)

                ScrollView {
                    VStack(spacing: 18) {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .glassCard(cornerRadius: 24)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Label")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.5))
                            TextField("Wake up", text: $label)
                                .font(.headline)
                                .foregroundStyle(.white)
                        }
                        .padding(18)
                        .glassCard(cornerRadius: 24)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Repeat")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.5))

                            HStack(spacing: 8) {
                                ForEach(Weekday.allCases) { day in
                                    dayChip(day)
                                }
                            }

                            Text(selectedDays.isEmpty
                                 ? "Fires once, at the next \(time.formatted(date: .omitted, time: .shortened))."
                                 : "Repeats weekly. Backup alarms shadow every occurrence.")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.4))
                        }
                        .padding(18)
                        .glassCard(cornerRadius: 24)
                    }
                    .padding(20)
                }
            }
            .navigationTitle(alarm == nil ? "New Alarm" : "Edit Alarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white.opacity(0.7))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .foregroundStyle(.sunshine)
                }
            }
        }
        .presentationDetents([.large])
        .presentationBackground(.ultraThinMaterial)
        .alert("Couldn't schedule", isPresented: .init(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveError ?? "")
        }
    }

    private func dayChip(_ day: Weekday) -> some View {
        let isOn = selectedDays.contains(day)
        return Button {
            if isOn {
                selectedDays.remove(day)
            } else {
                selectedDays.insert(day)
            }
        } label: {
            Text(day.narrowSymbol)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(isOn ? .black : .white.opacity(0.6))
                .frame(width: 38, height: 38)
                .background {
                    if isOn {
                        Circle().fill(LinearGradient.sunrise)
                    } else {
                        Circle().fill(.white.opacity(0.08))
                    }
                }
                .overlay { Circle().strokeBorder(.white.opacity(isOn ? 0 : 0.12), lineWidth: 1) }
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.2), value: isOn)
    }

    private func save() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let target = alarm ?? AlarmItem()
        target.hour = components.hour ?? 7
        target.minute = components.minute ?? 0
        target.label = label.trimmingCharacters(in: .whitespaces)
        target.weekdays = Array(selectedDays).sorted()
        target.isEnabled = true
        if alarm == nil {
            context.insert(target)
        }
        try? context.save()

        Task {
            do {
                try await app.alarmService.arm(target)
                dismiss()
            } catch {
                saveError = error.localizedDescription
            }
        }
    }
}
