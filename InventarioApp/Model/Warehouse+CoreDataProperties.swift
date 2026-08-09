import CoreData
import Foundation

extension Warehouse {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Warehouse> {
        NSFetchRequest<Warehouse>(entityName: "Warehouse")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var items: NSSet?
}

extension Warehouse: Identifiable {
}
