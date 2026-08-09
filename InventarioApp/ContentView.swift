import CloudKit
import CoreData
import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var deepLinkRouter: DeepLinkRouter

    @FetchRequest(
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Item.locationLetter, ascending: true),
            NSSortDescriptor(keyPath: \Item.locationNumber, ascending: true)
        ]
    )
    private var items: FetchedResults<Item>

    @State private var searchText = ""
    @State private var showingAddItem = false
    @State private var showingScanner = false
    @State private var showingScanError = false
    @State private var scanErrorMessage = ""
    @State private var navigationPath = NavigationPath()

    @State private var isPreparingShare = false
    @State private var activeShare: CKShare?
    @State private var showingShareSheet = false
    @State private var showingShareError = false
    @State private var shareErrorMessage = ""

    private var filteredItems: [Item] {
        guard !searchText.isEmpty else { return Array(items) }
        return items.filter {
            $0.locationCode.localizedCaseInsensitiveContains(searchText)
                || $0.itemDescriptionValue.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Sin ítems",
                        systemImage: "shippingbox",
                        description: Text("Toca + para agregar el primer objeto al inventario.")
                    )
                } else {
                    List {
                        ForEach(filteredItems, id: \.objectID) { item in
                            NavigationLink(value: item.objectID) {
                                ItemRow(item: item)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $searchText, prompt: "Buscar por casillero o descripción")
            .navigationTitle("Inventario")
            .navigationDestination(for: NSManagedObjectID.self) { objectID in
                if let item = try? viewContext.existingObject(with: objectID) as? Item {
                    ItemDetailView(item: item)
                } else {
                    Text("Ítem no encontrado")
                        .foregroundColor(.secondary)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button {
                        showingScanner = true
                    } label: {
                        Image(systemName: "qrcode.viewfinder")
                    }

                    Button {
                        shareWarehouse()
                    } label: {
                        if isPreparingShare {
                            ProgressView()
                        } else {
                            Image(systemName: "person.2.badge.plus")
                        }
                    }
                    .disabled(isPreparingShare)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddItem = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddItemView()
        }
        .sheet(isPresented: $showingScanner) {
            NavigationStack {
                QRScannerView { code in
                    handleScannedCode(code)
                }
                .navigationTitle("Escanear QR")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cerrar") { showingScanner = false }
                    }
                }
            }
        }
        .alert("QR no reconocido", isPresented: $showingScanError) {
            Button("OK") {}
        } message: {
            Text(scanErrorMessage)
        }
        .sheet(isPresented: $showingShareSheet) {
            if let activeShare {
                CloudSharingView(
                    share: activeShare,
                    container: CKContainer(identifier: PersistenceController.cloudKitContainerIdentifier)
                )
            }
        }
        .alert("No se pudo compartir el almacén", isPresented: $showingShareError) {
            Button("OK") {}
        } message: {
            Text(shareErrorMessage)
        }
        .onChange(of: deepLinkRouter.pendingItemID) { itemID in
            guard let itemID, let item = Item.fetchItem(id: itemID, in: viewContext) else { return }
            navigationPath.append(item.objectID)
            deepLinkRouter.pendingItemID = nil
        }
    }

    private func handleScannedCode(_ code: String) {
        showingScanner = false
        guard let itemID = ItemLink.itemID(from: code),
              let item = Item.fetchItem(id: itemID, in: viewContext) else {
            scanErrorMessage = "Este código QR no corresponde a un ítem del inventario."
            showingScanError = true
            return
        }
        navigationPath.append(item.objectID)
    }

    private func shareWarehouse() {
        isPreparingShare = true
        let warehouse = Warehouse.fetchOrCreateDefault(in: viewContext)
        Task {
            do {
                let share = try await PersistenceController.shared.shareWarehouse(warehouse)
                await MainActor.run {
                    activeShare = share
                    showingShareSheet = true
                    isPreparingShare = false
                }
            } catch {
                await MainActor.run {
                    shareErrorMessage = "Inténtalo de nuevo: \(error.localizedDescription)"
                    showingShareError = true
                    isPreparingShare = false
                }
            }
        }
    }
}

private struct ItemRow: View {
    @ObservedObject var item: Item

    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 4) {
                Text(item.locationCode)
                    .font(.headline)
                Text(item.itemDescriptionValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = item.photoData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.secondarySystemBackground))
                .frame(width: 50, height: 50)
                .overlay(Image(systemName: "photo").foregroundColor(.secondary))
        }
    }
}
