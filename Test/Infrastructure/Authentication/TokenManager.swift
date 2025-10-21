//
//  TokenManager.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation
import Security

class TokenManager {
    private let keychainService = "com.safereceipt.tokens"
    private let accessTokenKey = "accessToken"
    private let refreshTokenKey = "refreshToken"
    
    func saveTokens(accessToken: String, refreshToken: String) throws {
        try saveToKeychain(key: accessTokenKey, value: accessToken)
        try saveToKeychain(key: refreshTokenKey, value: refreshToken)
    }
    
    func getAccessToken() async throws -> String? {
        return try getFromKeychain(key: accessTokenKey)
    }
    
    func getRefreshToken() async throws -> String? {
        return try getFromKeychain(key: refreshTokenKey)
    }
    
    func refreshToken() async throws {
        guard let refreshToken = try await getRefreshToken() else {
            throw TokenError.noRefreshToken
        }
        
        // Call API to refresh token
        let url = URL(string: "https://api.safereceipt.com/v1/auth/refresh-token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["refreshToken": refreshToken]
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw TokenError.refreshFailed
        }
        
        let tokenResponse = try JSONDecoder().decode(TokenResponse.self, from: data)
        try saveTokens(accessToken: tokenResponse.accessToken, refreshToken: tokenResponse.refreshToken)
    }
    
    func clearTokens() {
        try? deleteFromKeychain(key: accessTokenKey)
        try? deleteFromKeychain(key: refreshTokenKey)
    }
    
    // MARK: - Keychain Operations
    
    private func saveToKeychain(key: String, value: String) throws {
        guard let data = value.data(using: .utf8) else {
            throw TokenError.encodingFailed
        }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        
        // Delete existing item
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw TokenError.keychainError(status)
        }
    }
    
    private func getFromKeychain(key: String) throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            if status == errSecItemNotFound {
                return nil
            }
            throw TokenError.keychainError(status)
        }
        
        return value
    }
    
    private func deleteFromKeychain(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw TokenError.keychainError(status)
        }
    }
}

struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
}

enum TokenError: LocalizedError {
    case noRefreshToken
    case refreshFailed
    case encodingFailed
    case keychainError(OSStatus)
    
    var errorDescription: String? {
        switch self {
        case .noRefreshToken: return "No refresh token available"
        case .refreshFailed: return "Failed to refresh token"
        case .encodingFailed: return "Failed to encode token"
        case .keychainError(let status): return "Keychain error: \(status)"
        }
    }
}
