import Foundation
import UIKit

final class DataStore: ObservableObject {
    @Published private(set) var items: [Item] = []
    static let shared = DataStore()
    private let fileURL: URL

    private init(filename: String = "items.json") {
        let fm = FileManager.default
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        fileURL = docs.appendingPathComponent(filename)
        load()
    }

    private func load() {
        do {
            let data = try Data(contentsOf: fileURL)
            let decoded = try JSONDecoder().decode([Item].self, from: data)
            items = decoded
        } catch {
            items = [] // first run or error: start empty
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(items)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Error saving items:", error)
        }
    }

    func add(_ item: Item, image: UIImage?) {
        var newItem = item
        if let img = image {
            if let filename = saveImage(img, for: item.id) {
                newItem.photoFilename = filename
            }
        }
        items.append(newItem)
        save()
    }

    func update(_ item: Item) {
        if let idx = items.firstIndex(where: { $0.id == item.id }) {
            items[idx] = item
            save()
        }
    }

    func delete(_ item: Item) {
        items.removeAll { $0.id == item.id }
        deleteImage(for: item.id)
        save()
    }

    // Image helpers
    private func saveImage(_ image: UIImage, for id: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let filename = "\(id.uuidString).jpg"
        let url = documentsURL().appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
            return filename
        } catch {
            print("Error saving image:", error)
            return nil
        }
    }

    func loadImage(for filename: String?) -> UIImage? {
        guard let filename = filename else { return nil }
        let url = documentsURL().appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }

    private func deleteImage(for id: UUID) {
        let filename = "\(id.uuidString).jpg"
        let url = documentsURL().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }

    private func documentsURL() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    func item(forQRString qr: String) -> Item? {
        // expect "inv://item/{uuid}"
        if let uuid = parseUUID(fromQR: qr) {
            return items.first { $0.id == uuid }
        }
        return nil
    }

    private func parseUUID(fromQR qr: String) -> UUID? {
        if qr.hasPrefix("inv://item/") {
            let s = String(qr.dropFirst("inv://item/".count))
            return UUID(uuidString: s)
        }
        return nil
    }
}
