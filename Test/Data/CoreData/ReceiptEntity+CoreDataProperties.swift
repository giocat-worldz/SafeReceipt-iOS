//
//  ReceiptEntity+CoreDataProperties.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation
import CoreData

extension ReceiptEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReceiptEntity> {
        return NSFetchRequest<ReceiptEntity>(entityName: "ReceiptEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var merchantName: String?
    @NSManaged public var category: String?
    @NSManaged public var amount: NSDecimalNumber?
    @NSManaged public var currency: String?
    @NSManaged public var purchaseDate: Date?
    @NSManaged public var hasWarranty: Bool
    @NSManaged public var warrantyDuration: Int16
    @NSManaged public var warrantyExpiryDate: Date?
    @NSManaged public var notes: String?
    @NSManaged public var imageURLs: String?
    @NSManaged public var pdfURL: String?
    @NSManaged public var tags: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
    @NSManaged public var syncedAt: Date?
    @NSManaged public var isDeletedFlag: Bool
}

extension ReceiptEntity: Identifiable {}
