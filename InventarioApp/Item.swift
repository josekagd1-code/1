import Foundation

/// Un objeto guardado en un casillero del almacén, identificado por letra + número (ej. "A12").
struct Item: Identifiable, Codable, Equatable {
    let id: UUID
    var locationLetter: String
    var locationNumber: Int
    var itemDescription: String
    var photoFileName: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        locationLetter: String,
        locationNumber: Int,
        itemDescription: String,
        photoFileName: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.locationLetter = locationLetter
        self.locationNumber = locationNumber
        self.itemDescription = itemDescription
        self.photoFileName = photoFileName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Código de ubicación mostrado al usuario, ej. "A12".
    var locationCode: String {
        "\(locationLetter)\(locationNumber)"
    }

    /// Contenido codificado en el QR único de este ítem.
    var qrPayload: String {
        "inv://item/\(id.uuidString)"
    }
}
