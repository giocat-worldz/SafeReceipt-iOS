//
//  RootView.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Group {
            if !appState.hasAcceptedGDPR {
                GDPRConsentView(isAccepted: $appState.hasAcceptedGDPR)
            } else if !appState.hasCompletedOnboarding {
                OnboardingView(isOnboardingComplete: $appState.hasCompletedOnboarding)
            } else if !appState.isAuthenticated {
                AuthenticationView(isAuthenticated: $appState.isAuthenticated)
            } else {
                MainTabView()
            }
        }
    }
}

struct AuthenticationView: View {
    @Binding var isAuthenticated: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Sign In")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            // TODO: Implement Sign in with Apple and Email/Password
            Button("Sign in with Apple") {
                isAuthenticated = true
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.black)
            .cornerRadius(16)
            .padding(.horizontal, 32)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
            
            NavigationStack {
                ReceiptsListView()
            }
            .tabItem {
                Label("Receipts", systemImage: "doc.text.fill")
            }
            
            WarrantiesView()
                .tabItem {
                    Label("Warranties", systemImage: "shield.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

struct WarrantiesView: View {
    var body: some View {
        NavigationStack {
            Text("Warranties View")
                .navigationTitle("Warranties")
        }
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Text("Settings View")
                .navigationTitle("Settings")
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppState())
}
