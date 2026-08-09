import Foundation

/// Utilidad para construir y leer el esquema de enlace usado en los códigos QR: inv://item/{uuid}
enum ItemLink {
    static func itemID(from code: String) -> UUID? {
        guard let url = URL(string: code),
              url.scheme == "inv",
              url.host == "item" else {
            return nil
        }
        let uuidString = url.lastPathComponent
        return UUID(uuidString: uuidString)
    }
}
