//
//  ReceiptRepositoryProtocol.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation

protocol ReceiptRepositoryProtocol {
    func fetchReceipts() async throws -> [Receipt]
    func fetchReceipt(id: UUID) async throws -> Receipt?
    func saveReceipt(_ receipt: Receipt) async throws
    func updateReceipt(_ receipt: Receipt) async throws
    func deleteReceipt(id: UUID) async throws
    func searchReceipts(query: String) async throws -> [Receipt]
    func filterReceipts(category: ReceiptCategory?, dateRange: DateInterval?) async throws -> [Receipt]
    func getWarrantiesExpiring(within days: Int) async throws -> [Receipt]
}

protocol UserRepositoryProtocol {
    func getCurrentUser() async throws -> User?
    func saveUser(_ user: User) async throws
    func updateGDPRConsent(_ consent: GDPRConsent) async throws
    func deleteUser() async throws
}

protocol SyncRepositoryProtocol {
    func syncToCloud() async throws
    func pullFromCloud() async throws -> [Receipt]
    func pushToCloud(_ receipts: [Receipt]) async throws
    func getSyncStatus() async -> SyncStatus
}

enum SyncStatus {
    case idle
    case syncing
    case success(Date)
    case failed(Error)
}
