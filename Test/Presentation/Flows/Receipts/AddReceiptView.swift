//
//  AddReceiptView.swift
//  SafeReceipt
//
//  Created by giovanni.catapano on 20/10/25.
//

import SwiftUI
import PhotosUI
import Combine

struct AddReceiptView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddReceiptViewModel()
    @State private var showImagePicker = false
    @State private var showDocumentPicker = false
    @State private var showSourceTypeAlert = false
    @State private var sourceType: UIImagePickerController.SourceType = .camera
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(NSLocalizedString("add_receipt.merchant_name", comment: ""), text: $viewModel.merchantName)
                    
                    Picker(NSLocalizedString("add_receipt.category", comment: ""), selection: $viewModel.category) {
                        ForEach(ReceiptCategory.allCases, id: \.self) { category in
                            Label(category.localizedName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    
                    HStack {
                        Text(NSLocalizedString("add_receipt.amount", comment: ""))
                        Spacer()
                        TextField("0.00", value: $viewModel.amount, format: .currency(code: "EUR"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    DatePicker(NSLocalizedString("add_receipt.date", comment: ""),
                             selection: $viewModel.purchaseDate,
                             displayedComponents: .date)
                }
                
                Section {
                    Toggle(NSLocalizedString("add_receipt.has_warranty", comment: ""), isOn: $viewModel.hasWarranty)
                    
                    if viewModel.hasWarranty {
                        Stepper(value: $viewModel.warrantyDuration, in: 1...120) {
                            Text("\(NSLocalizedString("add_receipt.warranty_duration", comment: "")): \(viewModel.warrantyDuration)")
                        }
                    }
                }
                
                Section {
                    TextEditor(text: $viewModel.notes)
                        .frame(height: 100)
                } header: {
                    Text(NSLocalizedString("add_receipt.notes", comment: ""))
                }
                
                Section {
                    // Menu per scegliere la fonte
                    Button(action: { showSourceTypeAlert = true }) {
                        Label("Aggiungi Documento", systemImage: "doc.badge.plus")
                    }
                    
                    // Mostra anteprime immagini caricate
                    if !viewModel.selectedImages.isEmpty {
                        ForEach(viewModel.selectedImages.indices, id: \.self) { index in
                            HStack {
                                Image(uiImage: viewModel.selectedImages[index])
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 60)
                                    .cornerRadius(8)
                                
                                Spacer()
                                
                                Button(role: .destructive) {
                                    viewModel.selectedImages.remove(at: index)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    
                    // Mostra PDF caricato
                    if let pdfName = viewModel.pdfFileName {
                        HStack {
                            Label(pdfName, systemImage: "doc.fill")
                            Spacer()
                            Button(role: .destructive) {
                                viewModel.removePDF()
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                } header: {
                    Text("Documenti")
                }
            }
            .navigationTitle(NSLocalizedString("add_receipt.title", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog("Scegli la fonte del documento", isPresented: $showSourceTypeAlert) {
                Button("📷 Scatta Foto") {
                    sourceType = .camera
                    showImagePicker = true
                }
                Button("🖼️ Galleria Foto") {
                    sourceType = .photoLibrary
                    showImagePicker = true
                }
                Button("📄 Importa PDF") {
                    showDocumentPicker = true
                }
                Button("Annulla", role: .cancel) {}
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(sourceType: sourceType) { image in
                    viewModel.addImage(image)
                }
            }
            .sheet(isPresented: $showDocumentPicker) {
                DocumentPicker { url in
                    viewModel.addPDF(url)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(NSLocalizedString("common.cancel", comment: "")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(NSLocalizedString("common.save", comment: "")) {
                        Task {
                            await viewModel.saveReceipt()
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
            }
        }
    }
}

@MainActor
class AddReceiptViewModel: ObservableObject {
    @Published var merchantName = ""
    @Published var category: ReceiptCategory = .other
    @Published var amount: Decimal = 0
    @Published var purchaseDate = Date()
    @Published var hasWarranty = false
    @Published var warrantyDuration = 12
    @Published var notes = ""
    @Published var selectedImages: [UIImage] = []
    @Published var pdfURL: URL?
    @Published var pdfFileName: String?
    
    var isValid: Bool {
        !merchantName.isEmpty && amount > 0
    }
    
    func addImage(_ image: UIImage) {
        selectedImages.append(image)
    }
    
    func addPDF(_ url: URL) {
        self.pdfURL = url
        self.pdfFileName = url.lastPathComponent
    }
    
    func removePDF() {
        self.pdfURL = nil
        self.pdfFileName = nil
    }
    
    func saveReceipt() async {
        let receipt = Receipt(
            merchantName: merchantName,
            category: category,
            amount: amount,
            purchaseDate: purchaseDate,
            hasWarranty: hasWarranty,
            warrantyDuration: hasWarranty ? warrantyDuration : nil,
            notes: notes.isEmpty ? nil : notes
        )
        
        // TODO: Save images and PDF
        // TODO: Save via repository
        print("Receipt saved: \(receipt)")
        print("Images count: \(selectedImages.count)")
        if let pdf = pdfFileName {
            print("PDF: \(pdf)")
        }
    }
}

#Preview {
    AddReceiptView()
}

// MARK: - ImagePicker (Fotocamera e Galleria)
struct ImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    let onImagePicked: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - DocumentPicker (Importa PDF)
struct DocumentPicker: UIViewControllerRepresentable {
    let onDocumentPicked: (URL) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            
            // Copia il file nell'app per accesso permanente
            let fileManager = FileManager.default
            let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let destinationURL = documentsURL.appendingPathComponent(url.lastPathComponent)
            
            do {
                // Rimuovi file esistente se presente
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                
                // Copia il nuovo file
                try fileManager.copyItem(at: url, to: destinationURL)
                parent.onDocumentPicked(destinationURL)
            } catch {
                print("Errore durante la copia del PDF: \(error)")
            }
            
            parent.dismiss()
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.dismiss()
        }
    }
}
