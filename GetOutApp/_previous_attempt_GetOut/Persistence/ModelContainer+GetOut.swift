//
//  ModelContainer+GetOut.swift
//  GetOut
//
//  Central SwiftData container configuration and small fetch helpers.
//

import Foundation
import SwiftData

enum GetOutStore {
    /// All persisted model types live in one local store.
    static let schema = Schema([
        AlarmModel.self,
        PairedTag.self,
        UserProfile.self,
        WakeEvent.self,
    ])

    /// The shared on-device container. We keep persistence local-only for now;
    /// alarms and the master NFC key are intentionally not synced to iCloud.
    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // A failure here means the on-disk schema is unreadable. Rather than
            // crash a user's alarm app, fall back to an in-memory store so the UI
            // still launches; the failure is surfaced for logging.
            assertionFailure("Failed to create ModelContainer: \(error)")
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            // swiftlint:disable:next force_try
            return try! ModelContainer(for: schema, configurations: [fallback])
        }
    }
}

// MARK: - Profile helpers

extension ModelContext {
    /// Returns the singleton ``UserProfile``, creating and inserting it on first run.
    func loadOrCreateProfile() -> UserProfile {
        let targetID = UserProfile.singletonID
        let descriptor = FetchDescriptor<UserProfile>(
            predicate: #Predicate { $0.id == targetID }
        )
        if let existing = try? fetch(descriptor).first {
            return existing
        }
        let profile = UserProfile()
        insert(profile)
        try? save()
        return profile
    }

    /// Convenience for the (currently single) paired master tag.
    func loadPairedTag() -> PairedTag? {
        let descriptor = FetchDescriptor<PairedTag>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try? fetch(descriptor).first
    }

    func enabledAlarms() -> [AlarmModel] {
        let descriptor = FetchDescriptor<AlarmModel>(
            predicate: #Predicate { $0.isEnabled },
            sortBy: [SortDescriptor(\.hour), SortDescriptor(\.minute)]
        )
        return (try? fetch(descriptor)) ?? []
    }
}
