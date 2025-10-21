//
//  EncryptionService.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation
import CryptoKit

class EncryptionService {
    private let keychainService = "com.safereceipt.encryption"
    private let masterKeyTag = "masterKey"
    
    // Generate master key from user password
    func deriveMasterKey(from password: String, salt: Data) throws -> SymmetricKey {
        let passwordData = Data(password.utf8)
        let derivedKey = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: passwordData),
            salt: salt,
            outputByteCount: 32
        )
        return derivedKey
    }
    
    // Generate random salt
    func generateSalt() -> Data {
        var salt = Data(count: 32)
        _ = salt.withUnsafeMutableBytes { bytes in
            SecRandomCopyBytes(kSecRandomDefault, 32, bytes.baseAddress!)
        }
        return salt
    }
    
    // Encrypt receipt data
    func encrypt(_ receipt: Receipt, with key: SymmetricKey) throws -> Data {
        let encoder = JSONEncoder()
        let plainData = try encoder.encode(receipt)
        
        let sealedBox = try AES.GCM.seal(plainData, using: key)
        
        guard let combined = sealedBox.combined else {
            throw EncryptionError.encryptionFailed
        }
        
        return combined
    }
    
    // Decrypt receipt data
    func decrypt(_ encryptedData: Data, with key: SymmetricKey) throws -> Receipt {
        let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
        let decryptedData = try AES.GCM.open(sealedBox, using: key)
        
        let decoder = JSONDecoder()
        return try decoder.decode(Receipt.self, from: decryptedData)
    }
    
    // Encrypt image data (ChaCha20-Poly1305 for larger files)
    func encryptImage(_ imageData: Data, with key: SymmetricKey) throws -> Data {
        let sealedBox = try ChaChaPoly.seal(imageData, using: key)
        return sealedBox.combined
    }
    
    // Decrypt image data
    func decryptImage(_ encryptedData: Data, with key: SymmetricKey) throws -> Data {
        let sealedBox = try ChaChaPoly.SealedBox(combined: encryptedData)
        return try ChaChaPoly.open(sealedBox, using: key)
    }
    
    // Save master key to keychain (protected by biometrics)
    func saveMasterKey(_ key: SymmetricKey) throws {
        let keyData = key.withUnsafeBytes { Data($0) }
        
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: masterKeyTag,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Add biometric protection
        let access = SecAccessControlCreateWithFlags(
            nil,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            .biometryCurrentSet,
            nil
        )
        query[kSecAttrAccessControl as String] = access
        
        // Delete existing
        SecItemDelete(query as CFDictionary)
        
        // Add new
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw EncryptionError.keychainError(status)
        }
    }
    
    // Retrieve master key from keychain
    func getMasterKey() throws -> SymmetricKey {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: masterKeyTag,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let keyData = result as? Data else {
            throw EncryptionError.keychainError(status)
        }
        
        return SymmetricKey(data: keyData)
    }
    
    // Hash sensitive data (for GDPR compliance)
    func hashData(_ data: String) -> String {
        let inputData = Data(data.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
}

enum EncryptionError: LocalizedError {
    case encryptionFailed
    case decryptionFailed
    case keychainError(OSStatus)
    case invalidKey
    
    var errorDescription: String? {
        switch self {
        case .encryptionFailed: return NSLocalizedString("error.encryption_failed", comment: "")
        case .decryptionFailed: return NSLocalizedString("error.decryption_failed", comment: "")
        case .keychainError(let status): return "Keychain error: \(status)"
        case .invalidKey: return NSLocalizedString("error.invalid_key", comment: "")
        }
    }
}
