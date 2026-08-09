import CoreData
import Foundation

extension Item {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Item> {
        NSFetchRequest<Item>(entityName: "Item")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var locationLetter: String?
    @NSManaged public var locationNumber: Int32
    @NSManaged public var itemDescription: String?
    @NSManaged public var photoData: Data?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
    @NSManaged public var warehouse: Warehouse?
}

extension Item: Identifiable {
}
