import CoreData

/// Stack de Core Data respaldado por CloudKit (NSPersistentCloudKitContainer), lo que
/// sincroniza automáticamente el inventario entre todos los dispositivos con la misma
/// cuenta de iCloud, sin backend propio.
struct PersistenceController {
    static let shared = PersistenceController()

    /// Identificador del contenedor de iCloud. Debe coincidir con el que configures en
    /// Signing & Capabilities → iCloud → CloudKit (por defecto Xcode propone
    /// "iCloud.<tu-bundle-id>"). Actualízalo antes de ejecutar en un dispositivo real.
    static let cloudKitContainerIdentifier = "iCloud.com.tuempresa.Inventario"

    let container: NSPersistentCloudKitContainer

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "Inventario")

        guard let description = container.persistentStoreDescriptions.first else {
            fatalError("No se encontró la descripción del almacén persistente de 'Inventario.xcdatamodeld'.")
        }

        if inMemory {
            description.url = URL(fileURLWithPath: "/dev/null")
        } else {
            description.cloudKitContainerOptions =
                NSPersistentCloudKitContainerOptions(containerIdentifier: Self.cloudKitContainerIdentifier)
        }

        // Requerido por NSPersistentCloudKitContainer para poder fusionar cambios remotos.
        description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("No se pudo cargar el almacén persistente: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    /// Empuja el esquema local a CloudKit (entorno de desarrollo). Solo hace falta llamarlo
    /// una vez, en un dispositivo real con sesión de iCloud iniciada, antes de la primera
    /// sincronización real; luego se despliega a producción desde el CloudKit Dashboard.
    func initializeCloudKitSchema() throws {
        try container.initializeCloudKitSchema(options: [])
    }
}
