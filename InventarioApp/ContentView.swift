import SwiftUI

struct ContentView: View {
    @StateObject private var store = DataStore.shared
    @State private var showingAdd = false
    @State private var showingScanner = false
    @State private var scannedItem: Item?

    var body: some View {
        NavigationView {
            List {
                ForEach(store.items) { item in
                    NavigationLink(destination: DetailView(item: item)) {
                        HStack {
                            if let ui = store.loadImage(for: item.photoFilename) {
                                Image(uiImage: ui).resizable().scaledToFill().frame(width: 60, height: 60).clipped().cornerRadius(6)
                            } else {
                                Rectangle().fill(Color.gray.opacity(0.3)).frame(width: 60, height: 60).cornerRadius(6)
                            }
                            VStack(alignment: .leading) {
                                Text(item.location).font(.headline)
                                Text(item.description).font(.subheadline).lineLimit(1)
                            }
                        }
                    }
                }
                .onDelete { idx in
                    idx.map { store.delete(store.items[$0]) }
                }
            }
            .navigationTitle("Inventario")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button(action: { showingScanner = true }) { Image(systemName: "qrcode.viewfinder") }
                    Button(action: { showingAdd = true }) { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddItemView { newItem, image in
                    store.add(newItem, image: image)
                }
            }
            .sheet(isPresented: $showingScanner) {
                ScannerSheet { qr in
                    showingScanner = false
                    if let it = store.item(forQRString: qr) {
                        scannedItem = it
                    } else {
                        // optionally show alert: not found
                    }
                }
            }
            .background(
                NavigationLink("", destination: Group { if let it = scannedItem { DetailView(item: it) } else { EmptyView() } }, isActive: Binding(get: { scannedItem != nil }, set: { if !$0 { scannedItem = nil } }))
            )
        }
    }
}

struct ScannerSheet: View {
    var onFound: (String) -> Void
    @Environment(\.presentationMode) var mode
    var body: some View {
        VStack {
            QRScannerView { qr in
                onFound(qr)
                mode.wrappedValue.dismiss()
            }
            .edgesIgnoringSafeArea(.all)
            Button("Cerrar") { mode.wrappedValue.dismiss() }.padding()
        }
    }
}

struct DetailView: View {
    let item: Item
    var body: some View {
        VStack(spacing: 16) {
            if let img = DataStore.shared.loadImage(for: item.photoFilename) {
                Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: 300)
            }
            Text(item.location).font(.title)
            Text(item.description).padding()
            Image(uiImage: QRGenerator.makeQRCode(from: item.qrString)).interpolation(.none).resizable().frame(width: 220, height: 220)
            Spacer()
        }.padding()
    }
}
