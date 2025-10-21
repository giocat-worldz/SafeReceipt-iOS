//
//  APIClient.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation

protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
    func upload(_ endpoint: APIEndpoint, data: Data) async throws -> UploadResponse
}

class APIClient: APIClientProtocol {
    private let baseURL: String
    private let session: URLSession
    private let tokenManager: TokenManager
    
    init(baseURL: String = "https://api.safereceipt.com/v1", tokenManager: TokenManager) {
        self.baseURL = baseURL
        self.tokenManager = tokenManager
        
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 300
        self.session = URLSession(configuration: configuration)
    }
    
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let request = try await buildRequest(endpoint)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(T.self, from: data)
            
        case 401:
            // Token expired, try to refresh
            try await tokenManager.refreshToken()
            return try await self.request(endpoint)
            
        case 403:
            throw APIError.forbidden
            
        case 404:
            throw APIError.notFound
            
        default:
            throw APIError.serverError(httpResponse.statusCode)
        }
    }
    
    func upload(_ endpoint: APIEndpoint, data: Data) async throws -> UploadResponse {
        var request = try await buildRequest(endpoint)
        request.httpBody = data
        
        let (responseData, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.uploadFailed
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(UploadResponse.self, from: responseData)
    }
    
    private func buildRequest(_ endpoint: APIEndpoint) async throws -> URLRequest {
        guard let url = URL(string: baseURL + endpoint.path) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add JWT token
        if let token = try? await tokenManager.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Add body if needed
        if let body = endpoint.body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        
        return request
    }
}

enum APIEndpoint {
    case login(email: String, password: String)
    case register(email: String, password: String)
    case refreshToken(refreshToken: String)
    case syncPull(since: Date?)
    case syncPush(receipts: [Receipt])
    case uploadImage(receiptId: UUID, imageData: Data)
    case validateSubscription(receipt: String)
    case exportData
    case deleteAccount
    
    var path: String {
        switch self {
        case .login: return "/auth/login"
        case .register: return "/auth/register"
        case .refreshToken: return "/auth/refresh-token"
        case .syncPull: return "/sync/pull"
        case .syncPush: return "/sync/push"
        case .uploadImage(let receiptId, _): return "/receipts/\(receiptId)/image"
        case .validateSubscription: return "/subscription/validate"
        case .exportData: return "/gdpr/export"
        case .deleteAccount: return "/gdpr/delete-account"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .login, .register, .refreshToken, .syncPush, .uploadImage, .validateSubscription:
            return .post
        case .syncPull, .exportData:
            return .get
        case .deleteAccount:
            return .delete
        }
    }
    
    var body: Encodable? {
        switch self {
        case .login(let email, let password):
            return ["email": email, "password": password]
        case .register(let email, let password):
            return ["email": email, "password": password]
        case .refreshToken(let token):
            return ["refreshToken": token]
        case .syncPush(let receipts):
            return ["receipts": receipts]
        case .validateSubscription(let receipt):
            return ["receipt": receipt]
        default:
            return nil
        }
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case forbidden
    case notFound
    case serverError(Int)
    case uploadFailed
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return NSLocalizedString("error.invalid_url", comment: "")
        case .invalidResponse: return NSLocalizedString("error.invalid_response", comment: "")
        case .forbidden: return NSLocalizedString("error.forbidden", comment: "")
        case .notFound: return NSLocalizedString("error.not_found", comment: "")
        case .serverError(let code): return NSLocalizedString("error.server_error", comment: "") + " (\(code))"
        case .uploadFailed: return NSLocalizedString("error.upload_failed", comment: "")
        case .decodingError: return NSLocalizedString("error.decoding", comment: "")
        }
    }
}

struct UploadResponse: Codable {
    let url: String
    let key: String
}
