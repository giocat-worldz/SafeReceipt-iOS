//
//  AppState.swift
//  SafeReceipt
//
//  Created by Clean Architecture Generator
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AppState: ObservableObject {
    // MARK: - Published Properties
    
    /// Indica se l'utente ha accettato il GDPR
    @Published var hasAcceptedGDPR: Bool {
        didSet {
            UserDefaults.standard.set(hasAcceptedGDPR, forKey: "hasAcceptedGDPR")
        }
    }
    
    /// Indica se l'onboarding è stato completato
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
//    : Call to main actor-isolated initializer 'init()' in a synchronous nonisolated context
    /// Indica se l'utente è autenticato
    @Published var isAuthenticated: Bool = false
    
    /// Utente corrente
    @Published var currentUser: User?
    
    /// Token JWT corrente
    @Published var authToken: String?
    
    /// Indica se è in corso una sincronizzazione
    @Published var isSyncing: Bool = false
    
    /// Messaggio di errore globale
    @Published var errorMessage: String?
    
    /// Indica se mostrare il messaggio di errore
    @Published var showError: Bool = false
    
    // MARK: - Dependencies
    private let tokenManager: TokenManager
    private let gdprManager: GDPRManager
    
    // MARK: - Initialization
    
    init() {
        self.tokenManager = TokenManager()
        self.gdprManager = GDPRManager()
        
        // Carica lo stato salvato
        self.hasAcceptedGDPR = UserDefaults.standard.bool(forKey: "hasAcceptedGDPR")
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        
        // Inizializza lo stato di autenticazione
        Task { @MainActor in
            await self.checkAuthenticationStatus()
        }
    }
    
    // MARK: - Public Methods
    
    /// Accetta i consensi GDPR
    func acceptGDPR(consents: GDPRConsent) {
        gdprManager.saveConsent(consents)
        hasAcceptedGDPR = true
    }
    
    /// Completa l'onboarding
    func completeOnboarding() {
        hasCompletedOnboarding = true
    }
    
    /// Effettua il login
    func login(user: User, token: String, refreshToken: String) async {
        self.currentUser = user
        self.authToken = token
        self.isAuthenticated = true
        
        // Salva i token nel TokenManager
        try? tokenManager.saveTokens(accessToken: token, refreshToken: refreshToken)
    }
    
    /// Effettua il logout
    func logout() async {
        self.currentUser = nil
        self.authToken = nil
        self.isAuthenticated = false
        
        // Rimuovi i token dal TokenManager
        tokenManager.clearTokens()
    }
    
    /// Mostra un errore
    func showError(_ message: String) {
        self.errorMessage = message
        self.showError = true
    }
    
    /// Resetta lo stato dell'app (per delete account)
    func resetAppState() {
        hasAcceptedGDPR = false
        hasCompletedOnboarding = false
        currentUser = nil
        authToken = nil
        isAuthenticated = false
        
        UserDefaults.standard.removeObject(forKey: "hasAcceptedGDPR")
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
    }
    
    // MARK: - Private Methods
    
    private func checkAuthenticationStatus() async {
        // Verifica se esiste un token salvato
        do {
            if let token = try await tokenManager.getAccessToken() {
                self.authToken = token
                self.isAuthenticated = true
                
                // TODO: Verifica la validità del token chiamando l'API
                // Se il token è scaduto, effettua il refresh o il logout
            }
        } catch {
            // Se c'è un errore nel recuperare il token, l'utente non è autenticato
            self.isAuthenticated = false
        }
    }
}
