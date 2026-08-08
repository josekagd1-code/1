import Foundation

struct Item: Identifiable, Codable {
    let id: UUID
    var location: String   // e.g., "A-12" or "B3"
    var description: String
    var photoFilename: String? // stored in Documents
    var createdAt: Date

    init(id: UUID = UUID(), location: String, description: String, photoFilename: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.location = location
        self.description = description
        self.photoFilename = photoFilename
        self.createdAt = createdAt
    }

    var qrString: String {
        return "inv://item/\(id.uuidString)"
    }
}
