import Foundation
import UIKit

/// Persistencia local simple: los ítems se guardan como JSON y las fotos como
/// archivos JPEG dentro del directorio Documents de la app.
final class DataStore: ObservableObject {
    @Published private(set) var items: [Item] = []

    /// UUID de un ítem pendiente de mostrar tras escanear un QR (deep link).
    @Published var pendingDeepLinkItemID: UUID?

    private let itemsFileName = "items.json"

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var itemsFileURL: URL {
        documentsURL.appendingPathComponent(itemsFileName)
    }

    init() {
        load()
    }

    // MARK: - CRUD

    func addItem(_ item: Item) {
        items.append(item)
        save()
    }

    func updateItem(_ item: Item) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        var updated = item
        updated.updatedAt = Date()
        items[index] = updated
        save()
    }

    func deleteItem(_ item: Item) {
        if let photoFileName = item.photoFileName {
            deletePhoto(named: photoFileName)
        }
        items.removeAll { $0.id == item.id }
        save()
    }

    func item(withID id: UUID) -> Item? {
        items.first { $0.id == id }
    }

    // MARK: - Persistencia de ítems

    private func load() {
        guard let data = try? Data(contentsOf: itemsFileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([Item].self, from: data) {
            items = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(items) else { return }
        try? data.write(to: itemsFileURL, options: .atomic)
    }

    // MARK: - Fotos

    /// Guarda los datos de una foto (JPEG) en Documents y devuelve el nombre de archivo generado.
    @discardableResult
    func savePhoto(_ data: Data) -> String {
        let fileName = "\(UUID().uuidString).jpg"
        let url = documentsURL.appendingPathComponent(fileName)
        try? data.write(to: url, options: .atomic)
        return fileName
    }

    func loadImage(named fileName: String) -> UIImage? {
        let url = documentsURL.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func deletePhoto(named fileName: String) {
        let url = documentsURL.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: url)
    }
}
