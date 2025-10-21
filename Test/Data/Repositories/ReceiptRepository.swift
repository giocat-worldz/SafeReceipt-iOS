//
//  ReceiptRepository.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation
import CoreData

class ReceiptRepository: ReceiptRepositoryProtocol {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func fetchReceipts() async throws -> [Receipt] {
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isDeletedFlag == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ReceiptEntity.purchaseDate, ascending: false)]
        
        let entities = try context.fetch(request)
        return entities.compactMap { $0.toDomain() }
    }
    
    func fetchReceipt(id: UUID) async throws -> Receipt? {
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@ AND isDeletedFlag == NO", id as CVarArg)
        request.fetchLimit = 1
        
        guard let entity = try context.fetch(request).first else { return nil }
        return entity.toDomain()
    }
    
    func saveReceipt(_ receipt: Receipt) async throws {
        let entity = ReceiptEntity(context: context)
        entity.update(from: receipt)
        
        try context.save()
    }
    
    func updateReceipt(_ receipt: Receipt) async throws {
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", receipt.id as CVarArg)
        request.fetchLimit = 1
        
        guard let entity = try context.fetch(request).first else {
            throw RepositoryError.notFound
        }
        
        entity.update(from: receipt)
        try context.save()
    }
    
    func deleteReceipt(id: UUID) async throws {
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        guard let entity = try context.fetch(request).first else {
            throw RepositoryError.notFound
        }
        
        entity.isDeletedFlag = true
        entity.updatedAt = Date()
        
        try context.save()
    }
    
    func searchReceipts(query: String) async throws -> [Receipt] {
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "isDeletedFlag == NO AND (merchantName CONTAINS[cd] %@ OR notes CONTAINS[cd] %@)",
            query, query
        )
        
        let entities = try context.fetch(request)
        return entities.compactMap { $0.toDomain() }
    }
    
    func filterReceipts(category: ReceiptCategory?, dateRange: DateInterval?) async throws -> [Receipt] {
        var predicates: [NSPredicate] = [NSPredicate(format: "isDeletedFlag == NO")]
        
        if let category = category {
            predicates.append(NSPredicate(format: "category == %@", category.rawValue))
        }
        
        if let dateRange = dateRange {
            predicates.append(NSPredicate(
                format: "purchaseDate >= %@ AND purchaseDate <= %@",
                dateRange.start as NSDate,
                dateRange.end as NSDate
            ))
        }
        
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ReceiptEntity.purchaseDate, ascending: false)]
        
        let entities = try context.fetch(request)
        return entities.compactMap { $0.toDomain() }
    }
    
    func getWarrantiesExpiring(within days: Int) async throws -> [Receipt] {
        let today = Date()
        let futureDate = Calendar.current.date(byAdding: .day, value: days, to: today)!
        
        let request = ReceiptEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "isDeletedFlag == NO AND hasWarranty == YES AND warrantyExpiryDate >= %@ AND warrantyExpiryDate <= %@",
            today as NSDate,
            futureDate as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ReceiptEntity.warrantyExpiryDate, ascending: true)]
        
        let entities = try context.fetch(request)
        return entities.compactMap { $0.toDomain() }
    }
}

enum RepositoryError: LocalizedError {
    case notFound
    case saveFailed
    case invalidData
    
    var errorDescription: String? {
        switch self {
        case .notFound: return NSLocalizedString("error.not_found", comment: "")
        case .saveFailed: return NSLocalizedString("error.save_failed", comment: "")
        case .invalidData: return NSLocalizedString("error.invalid_data", comment: "")
        }
    }
}
