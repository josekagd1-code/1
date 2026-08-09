import SwiftUI

@main
struct InventarioApp: App {
    @StateObject private var dataStore = DataStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataStore)
                .onOpenURL { url in
                    if let itemID = ItemLink.itemID(from: url.absoluteString) {
                        dataStore.pendingDeepLinkItemID = itemID
                    }
                }
        }
    }
}
