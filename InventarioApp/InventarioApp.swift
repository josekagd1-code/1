import SwiftUI

@main
struct InventarioApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    let persistenceController = PersistenceController.shared
    @StateObject private var deepLinkRouter = DeepLinkRouter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(deepLinkRouter)
                .onOpenURL { url in
                    if let itemID = ItemLink.itemID(from: url.absoluteString) {
                        deepLinkRouter.pendingItemID = itemID
                    }
                }
        }
    }
}
