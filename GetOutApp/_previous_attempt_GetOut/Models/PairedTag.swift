//
//  PairedTag.swift
//  GetOut
//
//  The user's "master wake-up key" — a paired NFC tag. We never store anything
//  that could clone the tag; we persist a salted hash of its stable identifier
//  plus a hash of its first NDEF payload, and match against those at scan time.
//

import Foundation
import SwiftData
import CryptoKit

@Model
final class PairedTag {
    @Attribute(.unique) var id: UUID

    /// Friendly name the user gives the tag ("Bathroom", "Kitchen Mug").
    var name: String

    /// SHA-256 of the tag's hardware identifier, salted per install. Used as the
    /// primary match. Stored hex-encoded.
    var identifierHash: String

    /// SHA-256 of the tag's first NDEF payload, if it had one. Optional because
    /// not every tag is NDEF-formatted; the identifier hash is the real key.
    var payloadHash: String?

    var createdAt: Date

    init(name: String, identifierHash: String, payloadHash: String? = nil) {
        self.id = UUID()
        self.name = name
        self.identifierHash = identifierHash
        self.payloadHash = payloadHash
        self.createdAt = .now
    }
}

// MARK: - Hashing helpers

extension PairedTag {
    /// Hashes a raw tag identifier (and optional payload) the same way pairing
    /// does, so scan-time comparison is apples-to-apples.
    ///
    /// The salt is a per-install secret kept out of SwiftData (see
    /// ``TagSecretStore``) so a leaked database alone cannot be used to forge
    /// matches offline.
    static func hash(_ data: Data, salt: Data) -> String {
        var hasher = SHA256()
        hasher.update(data: salt)
        hasher.update(data: data)
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    /// Constant-time-ish comparison of two precomputed hex hashes.
    func matches(identifierHash candidateID: String, payloadHash candidatePayload: String?) -> Bool {
        // Identifier is the authoritative key.
        guard identifierHash == candidateID else { return false }
        // If we recorded a payload hash, require it too; otherwise identifier is enough.
        if let payloadHash {
            return payloadHash == candidatePayload
        }
        return true
    }
}
