import CoreData
import Foundation

extension Item {
    var locationLetterValue: String {
        get { locationLetter ?? "A" }
        set { locationLetter = newValue }
    }

    var itemDescriptionValue: String {
        get { itemDescription ?? "" }
        set { itemDescription = newValue }
    }

    /// Código de ubicación mostrado al usuario, ej. "A12".
    var locationCode: String {
        "\(locationLetterValue)\(locationNumber)"
    }

    /// Contenido codificado en el QR único de este ítem.
    var qrPayload: String {
        "inv://item/\(id?.uuidString ?? "")"
    }

    @discardableResult
    static func create(in context: NSManagedObjectContext) -> Item {
        let item = Item(context: context)
        item.id = UUID()
        item.locationLetter = "A"
        item.locationNumber = 1
        item.itemDescription = ""
        item.createdAt = Date()
        item.updatedAt = Date()
        return item
    }

    /// Busca un ítem por su UUID (usado al escanear un QR o abrir un deep link).
    static func fetchItem(id: UUID, in context: NSManagedObjectContext) -> Item? {
        let request: NSFetchRequest<Item> = Item.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }
}
