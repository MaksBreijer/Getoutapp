//
//  TagSecretStore.swift
//  GetOut
//
//  A per-install secret salt used when hashing NFC tag identifiers. Kept in the
//  Keychain (not SwiftData) so the stored tag hashes can't be reproduced from a
//  copied database alone.
//

import Foundation
import Security

enum TagSecretStore {
    private static let service = "app.getout.tag-salt"
    private static let account = "master"

    /// Returns the install's salt, generating and persisting one on first use.
    static func salt() -> Data {
        if let existing = read() { return existing }
        var bytes = [UInt8](repeating: 0, count: 32)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        let salt = status == errSecSuccess ? Data(bytes) : Data(UUID().uuidString.utf8)
        write(salt)
        return salt
    }

    // MARK: - Keychain plumbing

    private static func read() -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    private static func write(_ data: Data) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            // Available after first unlock, never migrated to other devices.
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
}
