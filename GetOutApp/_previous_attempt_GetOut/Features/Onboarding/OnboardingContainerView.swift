//
//  OnboardingContainerView.swift
//  GetOut
//
//  Hosts the onboarding steps, the progress indicator, and the forward/back
//  navigation chrome. Each step is its own view; this owns the shared model.
//

import SwiftUI
import SwiftData

struct OnboardingContainerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext

    @State private var model: OnboardingViewModel?

    var body: some View {
        Group {
            if let model {
                content(model)
            } else {
                Color.clear
            }
        }
        .task {
            if model == nil {
                model = OnboardingViewModel(context: modelContext)
            }
        }
    }

    @ViewBuilder
    private func content(_ model: OnboardingViewModel) -> some View {
        VStack(spacing: 0) {
            ProgressDots(progress: model.step.progress)
                .padding(.top, 12)
                .padding(.bottom, 8)

            ZStack {
                switch model.step {
                case .welcome:
                    WelcomeView()
                        .transition(stepTransition)
                case .motivation:
                    MotivationCalculatorView(model: model)
                        .transition(stepTransition)
                case .pairing:
                    NFCPairingView(model: model)
                        .transition(stepTransition)
                }
            }
            .frame(maxHeight: .infinity)
            .animation(.spring(response: 0.45, dampingFraction: 0.85), value: model.step)

            footer(model)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }

    @ViewBuilder
    private func footer(_ model: OnboardingViewModel) -> some View {
        VStack(spacing: 12) {
            PrimaryButton(title: primaryTitle(for: model.step), systemImage: primaryIcon(for: model.step)) {
                if model.step == .pairing {
                    appState.completeOnboarding()
                } else {
                    model.advance()
                }
            }
            .disabled(!model.canAdvance)

            if model.step != .welcome {
                Button("Back") { model.goBack() }
                    .font(.subheadline)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    private func primaryTitle(for step: OnboardingViewModel.Step) -> String {
        switch step {
        case .welcome:    return "Get Started"
        case .motivation: return "That's My Number"
        case .pairing:    return "Finish Setup"
        }
    }

    private func primaryIcon(for step: OnboardingViewModel.Step) -> String? {
        switch step {
        case .welcome:    return "arrow.right"
        case .motivation: return "checkmark"
        case .pairing:    return "checkmark.seal.fill"
        }
    }

    private var stepTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }
}

// MARK: - Progress indicator

private struct ProgressDots: View {
    /// 0...1 across all steps.
    var progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.hairline)
                    .frame(height: 6)
                Capsule()
                    .fill(Theme.accentGradient)
                    .frame(width: max(12, geo.size.width * progress), height: 6)
                    .shadow(color: Theme.ember.opacity(0.5), radius: 6)
            }
        }
        .frame(height: 6)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)
    }
}

#Preview {
    ZStack {
        AuroraBackground()
        OnboardingContainerView()
            .environment(AppState())
    }
    .modelContainer(GetOutStore.makeContainer(inMemory: true))
}
