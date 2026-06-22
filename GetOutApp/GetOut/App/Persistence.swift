import Foundation
import SwiftData

/// Owns the single SwiftData stack shared by the UI and the services.
@MainActor
enum Persistence {
    static let container: ModelContainer = {
        let schema = Schema([
            AlarmItem.self,
            PairedTag.self,
            WakeRecord.self,
            UserConfig.self,
        ])
        do {
            return try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema)])
        } catch {
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }()
}
