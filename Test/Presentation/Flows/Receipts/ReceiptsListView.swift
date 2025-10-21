//
//  ReceiptsListView.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import SwiftUI
import Combine

struct ReceiptsListView: View {
    @StateObject private var viewModel = ReceiptsListViewModel()
    @State private var searchText = ""
    @State private var showingAddReceipt = false
    
    var body: some View {
        List {
            ForEach(viewModel.filteredReceipts) { receipt in
                NavigationLink {
                    ReceiptDetailView(receipt: receipt)
                } label: {
                    ReceiptRowView(receipt: receipt)
                }
            }
            .onDelete { indexSet in
                viewModel.deleteReceipts(at: indexSet)
            }
        }
        .searchable(text: $searchText, prompt: "Cerca scontrini...")
        .onChange(of: searchText) { oldValue, newValue in
            viewModel.searchReceipts(query: newValue)
        }
        .navigationTitle("Scontrini")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddReceipt = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddReceipt) {
            AddReceiptView()
        }
        .onAppear {
            viewModel.loadReceipts()
        }
    }
}

// MARK: - Receipt Row View
struct ReceiptRowView: View {
    let receipt: Receipt
    
    var body: some View {
        HStack(spacing: 12) {
            // Icona categoria
            Image(systemName: receipt.category.icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            
            // Dettagli
            VStack(alignment: .leading, spacing: 4) {
                Text(receipt.merchantName)
                    .font(.headline)
                
                HStack {
                    Text(receipt.category.localizedName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    if receipt.hasWarranty {
                        Image(systemName: "shield.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                
                Text(receipt.purchaseDate, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Importo
            VStack(alignment: .trailing) {
                Text(String(format: "€%.2f", NSDecimalNumber(decimal: receipt.amount).doubleValue))
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                if let notes = receipt.notes, !notes.isEmpty {
                    Image(systemName: "note.text")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Receipt Detail View (Placeholder)
struct ReceiptDetailView: View {
    let receipt: Receipt
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(receipt.merchantName)
                        .font(.title)
                        .bold()
                    
                    Text(receipt.category.localizedName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Divider()
                
                // Dettagli
                DetailRow(label: "Importo", value: String(format: "€%.2f", NSDecimalNumber(decimal: receipt.amount).doubleValue))
                DetailRow(label: "Data acquisto", value: receipt.purchaseDate.formatted(date: .long, time: .omitted))
                
                if receipt.hasWarranty {
                    DetailRow(label: "Garanzia", value: "Attiva")
                    if let expiryDate = receipt.warrantyExpiryDate {
                        DetailRow(label: "Scadenza garanzia", value: expiryDate.formatted(date: .long, time: .omitted))
                    }
                }
                
                if let notes = receipt.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Note")
                            .font(.headline)
                        Text(notes)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // TODO: Mostra immagini e PDF caricati
            }
            .padding()
        }
        .navigationTitle("Dettagli")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.body)
        }
    }
}

// MARK: - ViewModel
@MainActor
class ReceiptsListViewModel: ObservableObject {
    @Published var receipts: [Receipt] = []
    @Published var filteredReceipts: [Receipt] = []
    
    func loadReceipts() {
        // TODO: Load from repository
        receipts = []
        filteredReceipts = receipts
    }
    
    func searchReceipts(query: String) {
        if query.isEmpty {
            filteredReceipts = receipts
        } else {
            filteredReceipts = receipts.filter { receipt in
                receipt.merchantName.localizedCaseInsensitiveContains(query) ||
                receipt.category.localizedName.localizedCaseInsensitiveContains(query)
            }
        }
    }
    
    func deleteReceipts(at indexSet: IndexSet) {
        // TODO: Delete from repository
        receipts.remove(atOffsets: indexSet)
        filteredReceipts = receipts
    }
}

#Preview {
    NavigationStack {
        ReceiptsListView()
    }
}

