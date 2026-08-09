import CoreData
import Foundation

extension Warehouse {
    var nameValue: String {
        get { name ?? "Mi almacén" }
        set { name = newValue }
    }

    /// Devuelve el almacén existente (propio o compartido por otro usuario); si todavía no hay
    /// ninguno, crea el almacén por defecto. Todos los ítems cuelgan de este objeto, que es la
    /// unidad que se comparte con otros usuarios de iCloud vía CKShare: al compartir el
    /// almacén, todos sus ítems relacionados viajan con él.
    static func fetchOrCreateDefault(in context: NSManagedObjectContext) -> Warehouse {
        let request: NSFetchRequest<Warehouse> = Warehouse.fetchRequest()
        request.fetchLimit = 1
        if let existing = (try? context.fetch(request))?.first {
            return existing
        }
        let warehouse = Warehouse(context: context)
        warehouse.id = UUID()
        warehouse.name = "Mi almacén"
        try? context.save()
        return warehouse
    }
}
