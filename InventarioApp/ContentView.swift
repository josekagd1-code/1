import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var dataStore: DataStore

    @State private var searchText = ""
    @State private var showingAddItem = false
    @State private var showingScanner = false
    @State private var showingScanError = false
    @State private var scanErrorMessage = ""
    @State private var navigationPath = NavigationPath()

    private var filteredItems: [Item] {
        let sorted = dataStore.items.sorted {
            ($0.locationLetter, $0.locationNumber) < ($1.locationLetter, $1.locationNumber)
        }
        guard !searchText.isEmpty else { return sorted }
        return sorted.filter {
            $0.locationCode.localizedCaseInsensitiveContains(searchText)
                || $0.itemDescription.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if dataStore.items.isEmpty {
                    ContentUnavailableView(
                        "Sin ítems",
                        systemImage: "shippingbox",
                        description: Text("Toca + para agregar el primer objeto al inventario.")
                    )
                } else {
                    List {
                        ForEach(filteredItems) { item in
                            NavigationLink(value: item.id) {
                                ItemRow(item: item)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $searchText, prompt: "Buscar por casillero o descripción")
            .navigationTitle("Inventario")
            .navigationDestination(for: UUID.self) { id in
                if let item = dataStore.item(withID: id) {
                    ItemDetailView(item: item)
                } else {
                    Text("Ítem no encontrado")
                        .foregroundColor(.secondary)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingScanner = true
                    } label: {
                        Image(systemName: "qrcode.viewfinder")
                    }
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
        .onChange(of: dataStore.pendingDeepLinkItemID) { itemID in
            guard let itemID else { return }
            navigationPath.append(itemID)
            dataStore.pendingDeepLinkItemID = nil
        }
    }

    private func handleScannedCode(_ code: String) {
        showingScanner = false
        guard let itemID = ItemLink.itemID(from: code), dataStore.item(withID: itemID) != nil else {
            scanErrorMessage = "Este código QR no corresponde a un ítem del inventario."
            showingScanError = true
            return
        }
        navigationPath.append(itemID)
    }
}

private struct ItemRow: View {
    @EnvironmentObject private var dataStore: DataStore
    let item: Item

    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 4) {
                Text(item.locationCode)
                    .font(.headline)
                Text(item.itemDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let fileName = item.photoFileName, let image = dataStore.loadImage(named: fileName) {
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
