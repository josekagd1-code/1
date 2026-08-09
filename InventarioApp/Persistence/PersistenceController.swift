import CloudKit
import CoreData

/// Stack de Core Data respaldado por CloudKit (NSPersistentCloudKitContainer), lo que
/// sincroniza automáticamente el inventario entre todos los dispositivos con la misma
/// cuenta de iCloud, sin backend propio.
///
/// Mantiene dos almacenes persistentes:
/// - `privatePersistentStore`: los datos propios (base de datos privada de CloudKit).
/// - `sharedPersistentStore`: los almacenes que otros usuarios de iCloud compartieron con
///   este dispositivo (base de datos compartida de CloudKit), usados al aceptar un CKShare.
///
/// Es una clase (no struct) porque `privatePersistentStore`/`sharedPersistentStore` se
/// asignan de forma asíncrona dentro del closure de `loadPersistentStores`.
final class PersistenceController {
    static let shared = PersistenceController()

    /// Identificador del contenedor de iCloud. Debe coincidir con el que configures en
    /// Signing & Capabilities → iCloud → CloudKit (por defecto Xcode propone
    /// "iCloud.<tu-bundle-id>"). Actualízalo antes de ejecutar en un dispositivo real.
    static let cloudKitContainerIdentifier = "iCloud.com.tuempresa.Inventario"

    let container: NSPersistentCloudKitContainer

    private(set) var privatePersistentStore: NSPersistentStore!
    private(set) var sharedPersistentStore: NSPersistentStore!

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "Inventario")

        guard let privateStoreDescription = container.persistentStoreDescriptions.first else {
            fatalError("No se encontró la descripción del almacén persistente de 'Inventario.xcdatamodeld'.")
        }

        if inMemory {
            privateStoreDescription.url = URL(fileURLWithPath: "/dev/null")
        }

        // Requerido por NSPersistentCloudKitContainer para poder fusionar cambios remotos.
        privateStoreDescription.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        privateStoreDescription.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)

        let privateOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: Self.cloudKitContainerIdentifier)
        privateOptions.databaseScope = .private
        privateStoreDescription.cloudKitContainerOptions = privateOptions

        // Segundo almacén para los datos que otros usuarios comparten con este dispositivo.
        // No aplica en modo "inMemory" (usado solo para previews/tests).
        var sharedStoreDescription: NSPersistentStoreDescription?
        if !inMemory, let storesURL = privateStoreDescription.url?.deletingLastPathComponent() {
            let sharedDescription = privateStoreDescription.copy() as! NSPersistentStoreDescription
            sharedDescription.url = storesURL.appendingPathComponent("Inventario-shared.sqlite")

            let sharedOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: Self.cloudKitContainerIdentifier)
            sharedOptions.databaseScope = .shared
            sharedDescription.cloudKitContainerOptions = sharedOptions

            container.persistentStoreDescriptions.append(sharedDescription)
            sharedStoreDescription = sharedDescription
        }

        container.loadPersistentStores { storeDescription, error in
            if let error {
                fatalError("No se pudo cargar el almacén persistente: \(error.localizedDescription)")
            }
            guard let url = storeDescription.url else { return }
            if url == privateStoreDescription.url {
                self.privatePersistentStore = self.container.persistentStoreCoordinator.persistentStore(for: url)
            } else if url == sharedStoreDescription?.url {
                self.sharedPersistentStore = self.container.persistentStoreCoordinator.persistentStore(for: url)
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

// MARK: - Compartir el almacén (CKShare)

extension PersistenceController {
    /// El CKShare ya existente para este objeto (por ejemplo, si el almacén ya se compartió
    /// antes), o `nil` si todavía no se ha compartido.
    func existingShare(for object: NSManagedObject) -> CKShare? {
        guard let shares = try? container.fetchShares(matching: [object.objectID]) else {
            return nil
        }
        return shares[object.objectID]
    }

    /// Crea (o reutiliza) el CKShare del almacén para poder invitar a otros usuarios de
    /// iCloud. Al compartir el `Warehouse`, todos los `Item` relacionados con él viajan
    /// automáticamente a la misma zona compartida.
    func shareWarehouse(_ warehouse: Warehouse) async throws -> CKShare {
        if let share = existingShare(for: warehouse) {
            return share
        }
        let (share, _) = try await container.share([warehouse], to: nil)
        share[CKShare.SystemFieldKey.title] = warehouse.nameValue
        return share
    }

    /// Acepta una invitación a un almacén compartido, normalmente recibida al tocar un
    /// enlace de invitación (ver `SceneDelegate.windowScene(_:userDidAcceptCloudKitShareWith:)`).
    ///
    /// Nota: la firma exacta de `acceptShareInvitations` ha variado ligeramente entre
    /// versiones del SDK. Verifica con el autocompletado de Xcode si esta línea no compila
    /// tal cual (algunas versiones devuelven `(metadatas, error)` en vez de `Result`).
    func acceptShareInvitation(_ metadata: CKShare.Metadata) {
        guard let sharedPersistentStore else { return }
        container.acceptShareInvitations(from: [metadata], into: sharedPersistentStore) { result in
            if case .failure(let error) = result {
                print("No se pudo aceptar la invitación al almacén compartido: \(error.localizedDescription)")
            }
        }
    }
}
