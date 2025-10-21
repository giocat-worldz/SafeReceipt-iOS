//
//  Receipt.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation

struct Receipt: Identifiable, Codable, Equatable {
    typealias Category = ReceiptCategory
    
    let id: UUID
    var merchantName: String
    var category: ReceiptCategory
    var amount: Decimal
    var currency: String
    var purchaseDate: Date
    var hasWarranty: Bool
    var warrantyDuration: Int? // Mesi
    var warrantyExpiryDate: Date?
    var notes: String?
    var imageURLs: [String]
    var pdfURL: String?
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var syncedAt: Date?
    var isDeleted: Bool
    
    // Alias per compatibilità con altre parti del codice
    var warrantyEndDate: Date? { warrantyExpiryDate }
    
    init(
        id: UUID = UUID(),
        merchantName: String,
        category: ReceiptCategory,
        amount: Decimal,
        currency: String = "EUR",
        purchaseDate: Date,
        hasWarranty: Bool = false,
        warrantyDuration: Int? = nil,
        notes: String? = nil,
        imageURLs: [String] = [],
        pdfURL: String? = nil,
        tags: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        syncedAt: Date? = nil,
        isDeleted: Bool = false
    ) {
        self.id = id
        self.merchantName = merchantName
        self.category = category
        self.amount = amount
        self.currency = currency
        self.purchaseDate = purchaseDate
        self.hasWarranty = hasWarranty
        self.warrantyDuration = warrantyDuration
        self.notes = notes
        self.imageURLs = imageURLs
        self.pdfURL = pdfURL
        self.tags = tags
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.syncedAt = syncedAt
        self.isDeleted = isDeleted
        
        if hasWarranty, let duration = warrantyDuration {
            self.warrantyExpiryDate = Calendar.current.date(
                byAdding: .month,
                value: duration,
                to: purchaseDate
            )
        }
    }
    
    var isWarrantyExpiring: Bool {
        guard let expiryDate = warrantyExpiryDate else { return false }
        let thirtyDaysFromNow = Calendar.current.date(byAdding: .day, value: 30, to: Date())!
        return expiryDate <= thirtyDaysFromNow && expiryDate > Date()
    }
    
    var warrantyStatus: WarrantyStatus {
        guard let expiryDate = warrantyExpiryDate else { return .none }
        
        if expiryDate < Date() { return .expired }
        
        let monthsRemaining = Calendar.current.dateComponents([.month], from: Date(), to: expiryDate).month ?? 0
        
        if monthsRemaining > 6 { return .active }
        if monthsRemaining > 1 { return .expiringSoon }
        return .expiringCritical
    }
}

enum ReceiptCategory: String, Codable, CaseIterable {
    case electronics = "electronics"
    case appliances = "appliances"
    case furniture = "furniture"
    case clothing = "clothing"
    case automotive = "automotive"
    case healthcare = "healthcare"
    case groceries = "groceries"
    case entertainment = "entertainment"
    case travel = "travel"
    case other = "other"
    
    var icon: String {
        switch self {
        case .electronics: return "laptopcomputer"
        case .appliances: return "washer"
        case .furniture: return "sofa"
        case .clothing: return "tshirt"
        case .automotive: return "car"
        case .healthcare: return "cross.case"
        case .groceries: return "cart"
        case .entertainment: return "tv"
        case .travel: return "airplane"
        case .other: return "tag"
        }
    }
    
    var localizedName: String {
        NSLocalizedString("category.\(rawValue)", comment: "")
    }
}

enum WarrantyStatus {
    case none
    case active
    case expiringSoon
    case expiringCritical
    case expired
    
    var color: String {
        switch self {
        case .none: return "gray"
        case .active: return "green"
        case .expiringSoon: return "yellow"
        case .expiringCritical: return "orange"
        case .expired: return "red"
        }
    }
}
