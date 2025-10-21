//
//  ReceiptEntity+CoreDataClass.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation
import CoreData

@objc(ReceiptEntity)
public class ReceiptEntity: NSManagedObject {
    func toDomain() -> Receipt? {
        guard let id = id,
              let merchantName = merchantName,
              let categoryRaw = category,
              let category = ReceiptCategory(rawValue: categoryRaw),
              let currency = currency,
              let purchaseDate = purchaseDate else {
            return nil
        }
        
        let imageURLsArray = imageURLs?.components(separatedBy: ",").filter { !$0.isEmpty } ?? []
        let tagsArray = tags?.components(separatedBy: ",").filter { !$0.isEmpty } ?? []
        
        return Receipt(
            id: id,
            merchantName: merchantName,
            category: category,
            amount: amount! as Decimal,
            currency: currency,
            purchaseDate: purchaseDate,
            hasWarranty: hasWarranty,
            warrantyDuration: warrantyDuration > 0 ? Int(warrantyDuration) : nil,
            notes: notes,
            imageURLs: imageURLsArray,
            pdfURL: pdfURL,
            tags: tagsArray,
            createdAt: createdAt ?? Date(),
            updatedAt: updatedAt ?? Date(),
            syncedAt: syncedAt,
            isDeleted: isDeletedFlag
        )
    }
    
    func update(from receipt: Receipt) {
        self.id = receipt.id
        self.merchantName = receipt.merchantName
        self.category = receipt.category.rawValue
        self.amount = NSDecimalNumber(decimal: receipt.amount)
        self.currency = receipt.currency
        self.purchaseDate = receipt.purchaseDate
        self.hasWarranty = receipt.hasWarranty
        self.warrantyDuration = Int16(receipt.warrantyDuration ?? 0)
        self.warrantyExpiryDate = receipt.warrantyExpiryDate
        self.notes = receipt.notes
        self.imageURLs = receipt.imageURLs.joined(separator: ",")
        self.pdfURL = receipt.pdfURL
        self.tags = receipt.tags.joined(separator: ",")
        self.createdAt = receipt.createdAt
        self.updatedAt = receipt.updatedAt
        self.syncedAt = receipt.syncedAt
        self.isDeletedFlag = receipt.isDeleted
    }
}
