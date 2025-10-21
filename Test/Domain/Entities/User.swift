//
//  User.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    var email: String
    var appleId: String?
    var displayName: String?
    var subscriptionTier: SubscriptionTier
    var subscriptionExpiryDate: Date?
    var gdprConsent: GDPRConsent
    var createdAt: Date
    var lastSyncAt: Date?
    
    var isPremium: Bool {
        guard let expiryDate = subscriptionExpiryDate else { return false }
        return subscriptionTier != .free && expiryDate > Date()
    }
    
    var canUploadReceipts: Bool {
        isPremium
    }
    
    var maxReceiptsAllowed: Int {
        isPremium ? Int.max : 10
    }
}

enum SubscriptionTier: String, Codable {
    case free = "free"
    case monthly = "monthly"
    case yearly = "yearly"
    
    var productId: String {
        switch self {
        case .free: return ""
        case .monthly: return "com.safereceipt.premium.monthly"
        case .yearly: return "com.safereceipt.premium.yearly"
        }
    }
    
    var localizedName: String {
        NSLocalizedString("subscription.\(rawValue)", comment: "")
    }
}

struct GDPRConsent: Codable {
    var essential: Bool = true // Always true
    var cloudSync: Bool = false
    var analytics: Bool = false
    var marketing: Bool = false
    var timestamp: Date
    var ipAddressHash: String?
    
    init(
        essential: Bool = true,
        cloudSync: Bool = false,
        analytics: Bool = false,
        marketing: Bool = false,
        timestamp: Date = Date(),
        ipAddressHash: String? = nil
    ) {
        self.essential = essential
        self.cloudSync = cloudSync
        self.analytics = analytics
        self.marketing = marketing
        self.timestamp = timestamp
        self.ipAddressHash = ipAddressHash
    }
}
