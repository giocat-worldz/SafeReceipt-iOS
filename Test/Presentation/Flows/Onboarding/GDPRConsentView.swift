//
//  GDPRConsentView.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import SwiftUI
import Combine

struct GDPRConsentView: View {
    @StateObject private var viewModel = GDPRConsentViewModel()
    @Binding var isAccepted: Bool
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text(NSLocalizedString("gdpr.title", comment: ""))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(NSLocalizedString("gdpr.intro", comment: ""))
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Consent toggles
                VStack(spacing: 16) {
                    ConsentToggleRow(
                        title: NSLocalizedString("gdpr.essential.title", comment: ""),
                        description: NSLocalizedString("gdpr.essential.description", comment: ""),
                        isOn: .constant(true),
                        isRequired: true
                    )
                    
                    ConsentToggleRow(
                        title: NSLocalizedString("gdpr.cloud_sync.title", comment: ""),
                        description: NSLocalizedString("gdpr.cloud_sync.description", comment: ""),
                        isOn: $viewModel.cloudSync,
                        isRequired: false
                    )
                    
                    ConsentToggleRow(
                        title: NSLocalizedString("gdpr.analytics.title", comment: ""),
                        description: NSLocalizedString("gdpr.analytics.description", comment: ""),
                        isOn: $viewModel.analytics,
                        isRequired: false
                    )
                    
                    ConsentToggleRow(
                        title: NSLocalizedString("gdpr.marketing.title", comment: ""),
                        description: NSLocalizedString("gdpr.marketing.description", comment: ""),
                        isOn: $viewModel.marketing,
                        isRequired: false
                    )
                }
                .padding(.horizontal)
                
                // Legal links
                HStack(spacing: 16) {
                    Link(NSLocalizedString("gdpr.privacy_policy", comment: ""), 
                         destination: URL(string: "https://safereceipt.com/privacy")!)
                        .font(.footnote)
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Link(NSLocalizedString("gdpr.terms_of_service", comment: ""), 
                         destination: URL(string: "https://safereceipt.com/terms")!)
                        .font(.footnote)
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 12) {
                    Button(action: {
                        viewModel.acceptAll()
                        isAccepted = true
                    }) {
                        Text(NSLocalizedString("gdpr.accept_all", comment: ""))
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.blue)
                            .cornerRadius(16)
                    }
                    
                    Button(action: {
                        viewModel.saveConsent()
                        isAccepted = true
                    }) {
                        Text(NSLocalizedString("gdpr.customize", comment: ""))
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(16)
                    }
                    
                    Button(action: {
                        viewModel.rejectOptional()
                        isAccepted = true
                    }) {
                        Text(NSLocalizedString("gdpr.reject_optional", comment: ""))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
    }
}

struct ConsentToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool
    let isRequired: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title)
                        .font(.headline)
                    
                    if isRequired {
                        Text("Required")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                }
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .disabled(isRequired)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

@MainActor
class GDPRConsentViewModel: ObservableObject {
    @Published var cloudSync = false
    @Published var analytics = false
    @Published var marketing = false
    
    private let gdprManager = GDPRManager()
    
    func acceptAll() {
        cloudSync = true
        analytics = true
        marketing = true
        saveConsent()
    }
    
    func rejectOptional() {
        cloudSync = false
        analytics = false
        marketing = false
        saveConsent()
    }
    
    func saveConsent() {
        let consent = GDPRConsent(
            essential: true,
            cloudSync: cloudSync,
            analytics: analytics,
            marketing: marketing
        )
        gdprManager.saveConsent(consent)
    }
}

#Preview {
    GDPRConsentView(isAccepted: .constant(false))
}
