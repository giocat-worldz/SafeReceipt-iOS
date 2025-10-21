//
//  GDPRManager.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import Foundation

class GDPRManager {
    private let userDefaults = UserDefaults.standard
    private let consentKey = "gdpr_consent"
    private let consentHistoryKey = "gdpr_consent_history"
    
    func hasAcceptedGDPR() -> Bool {
        return userDefaults.object(forKey: consentKey) != nil
    }
    
    func saveConsent(_ consent: GDPRConsent) {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(consent) {
            userDefaults.set(encoded, forKey: consentKey)
            
            // Save to history
            var history = getConsentHistory()
            history.append(consent)
            if let historyEncoded = try? encoder.encode(history) {
                userDefaults.set(historyEncoded, forKey: consentHistoryKey)
            }
        }
    }
    
    func getCurrentConsent() -> GDPRConsent? {
        guard let data = userDefaults.data(forKey: consentKey) else { return nil }
        let decoder = JSONDecoder()
        return try? decoder.decode(GDPRConsent.self, from: data)
    }
    
    func getConsentHistory() -> [GDPRConsent] {
        guard let data = userDefaults.data(forKey: consentHistoryKey) else { return [] }
        let decoder = JSONDecoder()
        return (try? decoder.decode([GDPRConsent].self, from: data)) ?? []
    }
    
    func updateConsent(cloudSync: Bool? = nil, analytics: Bool? = nil, marketing: Bool? = nil) {
        var consent = getCurrentConsent() ?? GDPRConsent()
        
        if let cloudSync = cloudSync { consent.cloudSync = cloudSync }
        if let analytics = analytics { consent.analytics = analytics }
        if let marketing = marketing { consent.marketing = marketing }
        
        consent.timestamp = Date()
        saveConsent(consent)
    }
    
    func clearAllConsents() {
        userDefaults.removeObject(forKey: consentKey)
        userDefaults.removeObject(forKey: consentHistoryKey)
    }
}
