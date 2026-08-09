import SwiftUI

struct EditItemView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var item: Item

    private static let letters = (Character("A")...Character("Z")).map { String($0) }
    private static let numbers = Array(1...200)

    @State private var locationLetter: String
    @State private var locationNumber: Int
    @State private var description: String
    @State private var selectedImage: UIImage?
    @State private var selectedImageData: Data?

    init(item: Item) {
        self.item = item
        _locationLetter = State(initialValue: item.locationLetterValue)
        _locationNumber = State(initialValue: Int(item.locationNumber))
        _description = State(initialValue: item.itemDescriptionValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Ubicación") {
                    Picker("Letra", selection: $locationLetter) {
                        ForEach(Self.letters, id: \.self) { Text($0) }
                    }
                    Picker("Número", selection: $locationNumber) {
                        ForEach(Self.numbers, id: \.self) { Text("\($0)") }
                    }
                }

                Section("Descripción") {
                    TextEditor(text: $description)
                        .frame(minHeight: 100)
                }

                Section("Foto") {
                    PhotoPicker(selectedImage: $selectedImage, selectedImageData: $selectedImageData)
                }
            }
            .navigationTitle("Editar ítem")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { save() }
                        .disabled(description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if selectedImage == nil, let data = item.photoData {
                    selectedImage = UIImage(data: data)
                }
            }
        }
    }

    private func save() {
        item.locationLetter = locationLetter
        item.locationNumber = Int32(locationNumber)
        item.itemDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        if let selectedImageData {
            item.photoData = selectedImageData
        }
        item.updatedAt = Date()

        do {
            try viewContext.save()
            dismiss()
        } catch {
            assertionFailure("No se pudo actualizar el ítem: \(error)")
        }
    }
}
