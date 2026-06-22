//
//  GetOutAlarmMetadata.swift
//  GetOut
//
//  The custom metadata attached to every AlarmKit alarm / Live Activity. It is
//  Codable + Sendable per the `AlarmMetadata` requirement and is shared by the
//  app and (in Phase 2) the Live Activity widget extension.
//

import Foundation
import AlarmKit

/// Travels with the alarm into the Live Activity so the Lock Screen / Dynamic
/// Island and the relaunched app both know which alarm is firing and how it
/// must be cleared (NFC only).
struct GetOutAlarmMetadata: AlarmMetadata {
    /// The owning `AlarmModel.id`, so a relaunched app can restore precisely.
    var alarmModelID: UUID

    /// User-facing label shown on the alert.
    var label: String

    /// Whether clearing this alarm requires the paired NFC tag. Always true in
    /// this app, but explicit so the presentation/intent layer can read it.
    var requiresNFC: Bool

    init(alarmModelID: UUID, label: String, requiresNFC: Bool = true) {
        self.alarmModelID = alarmModelID
        self.label = label
        self.requiresNFC = requiresNFC
    }
}
