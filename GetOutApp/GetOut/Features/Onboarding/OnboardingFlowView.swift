import SwiftData
import SwiftUI

/// Three-step setup: welcome → motivation calculator → NFC tag pairing.
/// Completion flips `UserConfig.hasCompletedOnboarding`, which swaps the root
/// surface over to the dashboard.
struct OnboardingFlowView: View {
    enum Step: Int, CaseIterable {
        case welcome, calculator, pairing
    }

    @Environment(\.modelContext) private var context
    @State private var step: Step = .welcome

    var body: some View {
        ZStack {
            MidnightBackground()

            VStack(spacing: 0) {
                ProgressDots(count: Step.allCases.count, current: step.rawValue)
                    .padding(.top, 16)

                Group {
                    switch step {
                    case .welcome:
                        WelcomeStepView { advance(to: .calculator) }
                    case .calculator:
                        MotivationCalculatorStepView { advance(to: .pairing) }
                    case .pairing:
                        NFCPairingStepView { finish() }
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            }
        }
        .animation(.snappy(duration: 0.45), value: step)
    }

    private func advance(to next: Step) {
        step = next
    }

    private func finish() {
        let config = UserConfig.fetchOrCreate(in: context)
        config.hasCompletedOnboarding = true
        try? context.save()
    }
}

#Preview {
    OnboardingFlowView()
        .environment(AppState())
        .modelContainer(for: [AlarmItem.self, PairedTag.self, WakeRecord.self, UserConfig.self], inMemory: true)
        .preferredColorScheme(.dark)
}
