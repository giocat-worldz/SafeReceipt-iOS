//
//  SaveReceiptUseCase.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation

protocol SaveReceiptUseCaseProtocol {
    func execute(_ receipt: Receipt) async throws
}

class SaveReceiptUseCase: SaveReceiptUseCaseProtocol {
    private let repository: ReceiptRepositoryProtocol
    private let syncRepository: SyncRepositoryProtocol?
    
    init(repository: ReceiptRepositoryProtocol, syncRepository: SyncRepositoryProtocol? = nil) {
        self.repository = repository
        self.syncRepository = syncRepository
    }
    
    func execute(_ receipt: Receipt) async throws {
        try await repository.saveReceipt(receipt)
        
        // Auto-sync if cloud sync enabled
        if let syncRepo = syncRepository {
            try? await syncRepo.pushToCloud([receipt])
        }
    }
}

protocol DeleteReceiptUseCaseProtocol {
    func execute(id: UUID) async throws
}

class DeleteReceiptUseCase: DeleteReceiptUseCaseProtocol {
    private let repository: ReceiptRepositoryProtocol
    
    init(repository: ReceiptRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(id: UUID) async throws {
        try await repository.deleteReceipt(id: id)
    }
}

protocol GetWarrantiesExpiringUseCaseProtocol {
    func execute(within days: Int) async throws -> [Receipt]
}

class GetWarrantiesExpiringUseCase: GetWarrantiesExpiringUseCaseProtocol {
    private let repository: ReceiptRepositoryProtocol
    
    init(repository: ReceiptRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(within days: Int = 30) async throws -> [Receipt] {
        try await repository.getWarrantiesExpiring(within: days)
    }
}

protocol ExportUserDataUseCaseProtocol {
    func execute() async throws -> Data
}

class ExportUserDataUseCase: ExportUserDataUseCaseProtocol {
    private let receiptRepository: ReceiptRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    
    init(receiptRepository: ReceiptRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.receiptRepository = receiptRepository
        self.userRepository = userRepository
    }
    
    func execute() async throws -> Data {
        let receipts = try await receiptRepository.fetchReceipts()
        let user = try await userRepository.getCurrentUser()
        
        let exportData = GDPRExportData(
            user: user,
            receipts: receipts,
            exportDate: Date()
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601
        
        return try encoder.encode(exportData)
    }
}

struct GDPRExportData: Codable {
    let user: User?
    let receipts: [Receipt]
    let exportDate: Date
}
