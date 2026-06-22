//
//  MotivationCalculatorView.swift
//  GetOut
//
//  Step 2: ask how long the user typically wastes in bed after the alarm, then
//  dramatize the reclaimed time as projected saved hours/month and days/year.
//

import SwiftUI

struct MotivationCalculatorView: View {
    @Bindable var model: OnboardingViewModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                header
                slider
                resultCards
            }
            .padding(.top, 24)
            .padding(.bottom, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Text("How long do you linger?")
                .font(.getOutDisplay(30))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
            Text("Minutes you typically waste in bed after your alarm goes off.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var slider: some View {
        GlassCard(elevated: true) {
            VStack(spacing: 18) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(Int(model.wastedMinutes))")
                        .font(.getOutDisplay(72))
                        .accentGradientForeground()
                        .contentTransition(.numericText(value: model.wastedMinutes))
                        .animation(.snappy, value: model.wastedMinutes)
                    Text("min")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(Theme.textSecondary)
                }

                Slider(value: $model.wastedMinutes, in: 1...90, step: 1)
                    .tint(Theme.sunshine)

                HStack {
                    Text("1 min")
                    Spacer()
                    Text("90 min")
                }
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    private var resultCards: some View {
        VStack(spacing: 14) {
            Text("If you GetOut on the first tap, you reclaim:")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 14) {
                MetricCard(
                    value: model.savedHoursPerMonth,
                    unit: "hours",
                    caption: "every month",
                    icon: "calendar"
                )
                MetricCard(
                    value: model.savedHoursPerYear,
                    unit: "hours",
                    caption: "every year",
                    icon: "calendar.circle"
                )
            }

            // The showstopper: full days reclaimed per year.
            GlassCard(cornerRadius: 24, padding: 18, elevated: true) {
                HStack(spacing: 14) {
                    Image(systemName: "sparkles")
                        .font(.title)
                        .accentGradientForeground()
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(model.savedDaysPerYear, format: .number.precision(.fractionLength(1)))
                                .font(.getOutDisplay(34))
                                .accentGradientForeground()
                                .contentTransition(.numericText(value: model.savedDaysPerYear))
                            Text("full days")
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                        }
                        Text("of waking life back, every year.")
                            .font(.footnote)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    Spacer(minLength: 0)
                }
                .animation(.snappy, value: model.savedDaysPerYear)
            }
        }
    }
}

// MARK: - Metric card

private struct MetricCard: View {
    var value: Double
    var unit: String
    var caption: String
    var icon: String

    var body: some View {
        GlassCard(cornerRadius: 22, padding: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Theme.sunshine)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value, format: .number.precision(.fractionLength(0)))
                        .font(.getOutDisplay(34))
                        .foregroundStyle(Theme.textPrimary)
                        .contentTransition(.numericText(value: value))
                    Text(unit)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.textSecondary)
                }
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.snappy, value: value)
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
                MotivationCalculatorView(model: model)
                    .padding(.horizontal, 24)
            }
            .modelContainer(container)
        }
    }
    return Harness()
}
