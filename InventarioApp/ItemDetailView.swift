import SwiftUI

struct ItemDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var item: Item

    @State private var showingEdit = false
    @State private var showingDeleteConfirm = false
    @State private var qrImage: UIImage?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                photoView

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(item.locationCode)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Spacer()
                    }

                    Text(item.itemDescriptionValue)
                        .font(.body)
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

                if let qrImage {
                    VStack(spacing: 8) {
                        Image(uiImage: qrImage)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)

                        ShareLink(
                            item: Image(uiImage: qrImage),
                            preview: SharePreview("QR \(item.locationCode)", image: Image(uiImage: qrImage))
                        ) {
                            Label("Compartir QR", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(item.locationCode)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Editar", systemImage: "pencil") { showingEdit = true }
                    Button("Eliminar", systemImage: "trash", role: .destructive) {
                        showingDeleteConfirm = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditItemView(item: item)
        }
        .confirmationDialog(
            "¿Eliminar este ítem?",
            isPresented: $showingDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Eliminar", role: .destructive) {
                viewContext.delete(item)
                try? viewContext.save()
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
        }
        .task {
            qrImage = QRGenerator.generateQRCode(from: item.qrPayload)
        }
    }

    @ViewBuilder
    private var photoView: some View {
        if let data = item.photoData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: 260)
                .frame(maxWidth: .infinity)
                .clipped()
        } else {
            Rectangle()
                .fill(Color(.secondarySystemBackground))
                .frame(height: 260)
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                )
        }
    }
}
