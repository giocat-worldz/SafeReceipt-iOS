//
//  DashboardView.swift
//  SafeReceipt
//
//  Created by Clean Architecture Generator
//

import SwiftUI
import Combine

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var showingAddReceipt = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    summarySection
                    warrantySection
                    recentReceiptsSection
                }
                .padding()
            }
            .navigationTitle("dashboard_title")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddReceipt = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddReceipt) {
                AddReceiptView()
            }
            .onAppear {
                viewModel.loadDashboardData()
            }
        }
    }
    
    private var summarySection: some View {
        VStack(spacing: 16) {
            Text("dashboard_summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 16) {
                SummaryCard(
                    title: "dashboard_total_receipts",
                    value: "\(viewModel.totalReceipts)",
                    icon: "doc.text.fill",
                    color: .blue
                )
                
                SummaryCard(
                    title: "dashboard_this_month",
                    value: String(format: "€%.2f", NSDecimalNumber(decimal: viewModel.monthlySpending).doubleValue),
                    icon: "eurosign.circle.fill",
                    color: .green
                )
            }
            
            HStack(spacing: 16) {
                SummaryCard(
                    title: "dashboard_warranties_active",
                    value: "\(viewModel.activeWarranties)",
                    icon: "shield.fill",
                    color: .orange
                )
                
                SummaryCard(
                    title: "dashboard_expiring_soon",
                    value: "\(viewModel.expiringWarranties)",
                    icon: "exclamationmark.triangle.fill",
                    color: .red
                )
            }
        }
    }
    
    private var warrantySection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("dashboard_warranties_expiring")
                    .font(.headline)
                Spacer()
                NavigationLink("dashboard_see_all") {
                    Text("Warranties List")
                }
                .font(.subheadline)
            }
            
            if viewModel.expiringWarrantiesList.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.green)
                    Text("dashboard_no_expiring_warranties")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                ForEach(viewModel.expiringWarrantiesList.prefix(3)) { receipt in
                    WarrantyCard(receipt: receipt)
                }
            }
        }
    }
    
    private var recentReceiptsSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("dashboard_recent_receipts")
                    .font(.headline)
                Spacer()
                NavigationLink("dashboard_see_all") {
                    ReceiptsListView()
                }
                .font(.subheadline)
            }
            
            if viewModel.recentReceipts.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "doc.text.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.gray)
                    Text("dashboard_no_receipts")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                ForEach(viewModel.recentReceipts.prefix(5)) { receipt in
                    ReceiptRow(receipt: receipt)
                }
            }
        }
    }
}

// MARK: - Summary Card Component
struct SummaryCard: View {
    let title: LocalizedStringKey
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .bold()
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Warranty Card Component
struct WarrantyCard: View {
    let receipt: Receipt
    
    private var daysRemaining: Int {
        guard let warrantyEndDate = receipt.warrantyEndDate else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: warrantyEndDate).day ?? 0
    }
    
    private var warrantyColor: Color {
        if daysRemaining <= 7 {
            return .red
        } else if daysRemaining <= 30 {
            return .orange
        } else {
            return .yellow
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(warrantyColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(receipt.merchantName)
                    .font(.subheadline)
                    .bold()
                
                Text(receipt.category.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(daysRemaining) giorni")
                    .font(.caption)
                    .bold()
                    .foregroundStyle(warrantyColor)
                
                if let endDate = receipt.warrantyEndDate {
                    Text(endDate, style: .date)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Receipt Row Component
struct ReceiptRow: View {
    let receipt: Receipt
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: receipt.category.icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(receipt.merchantName)
                    .font(.subheadline)
                    .bold()
                
                Text(receipt.purchaseDate, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text(String(format: "€%.2f", NSDecimalNumber(decimal: receipt.amount).doubleValue))
                .font(.subheadline)
                .bold()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - ViewModel
@MainActor
class DashboardViewModel: ObservableObject {
    @Published var totalReceipts: Int = 0
    @Published var monthlySpending: Decimal = 0.0
    @Published var activeWarranties: Int = 0
    @Published var expiringWarranties: Int = 0
    @Published var expiringWarrantiesList: [Receipt] = []
    @Published var recentReceipts: [Receipt] = []
    
    func loadDashboardData() {
        // TODO: Implement with real data from repository
        totalReceipts = 0
        monthlySpending = 0.0
        activeWarranties = 0
        expiringWarranties = 0
        expiringWarrantiesList = []
        recentReceipts = []
    }
}

#Preview {
    DashboardView()
}
