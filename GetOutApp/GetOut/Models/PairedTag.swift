import Foundation
import SwiftData
import CryptoKit

/// The master wake-up key.
///
/// Only a SHA-256 digest of the physical tag's unique identifier is persisted —
/// the raw tag identifier itself never touches disk, so a database dump alone
/// is not enough to forge the wake-up key.
@Model
final class PairedTag {
    @Attribute(.unique) var id: UUID
    var name: String
    var keyDigest: Data
    var pairedAt: Date

    init(name: String = "Wake-Up Tag", keyDigest: Data) {
        self.id = UUID()
        self.name = name
        self.keyDigest = keyDigest
        self.pairedAt = .now
    }

    /// Whether a freshly scanned raw tag identifier matches this paired tag.
    func matches(rawKey: Data) -> Bool {
        keyDigest == PairedTag.digest(of: rawKey)
    }

    static func digest(of rawKey: Data) -> Data {
        Data(SHA256.hash(data: rawKey))
    }
}
