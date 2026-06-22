import SwiftData
import SwiftUI

/// Step 2: the motivation calculator. The user admits how long they rot in
/// bed; GetOut shows what that costs per month and year.
struct MotivationCalculatorStepView: View {
    var onContinue: () -> Void

    @Environment(\.modelContext) private var context
    @State private var minutes: Double = 20

    private var hoursPerMonth: Double { minutes * 30 / 60 }
    private var hoursPerYear: Double { minutes * 365 / 60 }
    private var daysPerYear: Double { hoursPerYear / 16 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Be honest.")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("How many minutes do you waste in bed after your alarm goes off?")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 8)

            VStack(spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(Int(minutes))")
                        .font(.clock(size: 76))
                        .foregroundStyle(LinearGradient.sunrise)
                        .contentTransition(.numericText(value: minutes))
                    Text("min")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Slider(value: $minutes.animation(.snappy), in: 5...90, step: 5)
                    .tint(.sunshine)
                    .padding(.horizontal, 8)
            }
            .padding(24)
            .glassCard()
            .padding(.horizontal, 24)
            .padding(.top, 30)

            VStack(spacing: 16) {
                Text("That's time you're giving back to the mattress")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.white.opacity(0.45))
                    .textCase(.uppercase)

                HStack(spacing: 14) {
                    statTile(value: hoursPerMonth, unit: "hours", caption: "every month")
                    statTile(value: hoursPerYear, unit: "hours", caption: "every year")
                    statTile(value: daysPerYear, unit: "days", caption: "reclaimed / yr")
                }
            }
            .padding(22)
            .glassCard()
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()

            Button("Claim My Mornings", action: save)
                .buttonStyle(.sunrise)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
        }
    }

    private func statTile(value: Double, unit: String, caption: String) -> some View {
        VStack(spacing: 2) {
            Text(value, format: .number.precision(.fractionLength(value < 10 ? 1 : 0)))
                .font(.clock(size: 30))
                .foregroundStyle(LinearGradient.sunrise)
                .contentTransition(.numericText(value: value))
            Text(unit)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.8))
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
    }

    private func save() {
        let config = UserConfig.fetchOrCreate(in: context)
        config.minutesWastedInBed = Int(minutes)
        try? context.save()
        onContinue()
    }
}
