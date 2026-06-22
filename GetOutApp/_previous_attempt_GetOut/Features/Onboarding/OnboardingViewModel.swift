//
//  OnboardingViewModel.swift
//  GetOut
//
//  Drives the three-step onboarding: Welcome → Motivation Calculator → NFC
//  Pairing. Holds transient input and commits results to the `UserProfile`.
//

import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class OnboardingViewModel {

    enum Step: Int, CaseIterable {
        case welcome
        case motivation
        case pairing

        var progress: Double {
            Double(rawValue + 1) / Double(Step.allCases.count)
        }
    }

    private(set) var step: Step = .welcome

    /// Motivation-calculator input: minutes typically wasted in bed.
    var wastedMinutes: Double = 15

    /// Whether a master tag has been successfully paired this session.
    private(set) var didPairTag = false
    private(set) var pairedTagName: String?

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        // Pre-fill from any prior profile value.
        let profile = context.loadOrCreateProfile()
        wastedMinutes = Double(profile.typicalSnoozeMinutes)
        if let existing = context.loadPairedTag() {
            didPairTag = true
            pairedTagName = existing.name
        }
    }

    // MARK: - Navigation

    var canAdvance: Bool {
        switch step {
        case .welcome, .motivation: return true
        case .pairing: return didPairTag
        }
    }

    func advance() {
        guard let next = Step(rawValue: step.rawValue + 1) else { return }
        persistMotivationIfNeeded()
        step = next
    }

    func goBack() {
        guard let prev = Step(rawValue: step.rawValue - 1) else { return }
        step = prev
    }

    // MARK: - Motivation math (mirrors UserProfile, but live on the slider input)

    var savedHoursPerMonth: Double { wastedMinutes * 30 / 60 }
    var savedHoursPerYear: Double { wastedMinutes * 365 / 60 }
    var savedDaysPerYear: Double { savedHoursPerYear / 24 }

    private func persistMotivationIfNeeded() {
        guard step == .motivation else { return }
        let profile = context.loadOrCreateProfile()
        profile.typicalSnoozeMinutes = Int(wastedMinutes.rounded())
        try? context.save()
    }

    // MARK: - Pairing

    /// Records a paired tag from raw scan data. Called by the CoreNFC layer
    /// (Phase 2) and by the debug simulate path.
    func savePairedTag(name: String, identifier: Data, payload: Data?) {
        let salt = TagSecretStore.salt()
        let idHash = PairedTag.hash(identifier, salt: salt)
        let payloadHash = payload.map { PairedTag.hash($0, salt: salt) }

        // Replace any existing master tag — there is only one wake-up key.
        if let existing = context.loadPairedTag() {
            context.delete(existing)
        }
        let tag = PairedTag(name: name, identifierHash: idHash, payloadHash: payloadHash)
        context.insert(tag)
        try? context.save()

        didPairTag = true
        pairedTagName = name
    }

    /// Lets the user discard the current tag and scan a different one. The
    /// stored record is removed only when a replacement is saved, so a cancelled
    /// re-pair leaves the existing key intact.
    func beginRepair() {
        didPairTag = false
        pairedTagName = nil
    }

#if DEBUG
    /// Simulator/dev helper: NFC isn't available in the Simulator, so this lets
    /// the flow be completed without hardware. Real pairing uses CoreNFC.
    func simulatePairing() {
        let fakeID = Data("SIMULATED-TAG-\(UUID().uuidString)".utf8)
        savePairedTag(name: "Simulated Tag", identifier: fakeID, payload: nil)
    }
#endif
}
