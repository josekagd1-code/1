import SwiftUI

struct EditItemView: View {
    @EnvironmentObject private var dataStore: DataStore
    @Environment(\.dismiss) private var dismiss

    private static let letters = (Character("A")...Character("Z")).map { String($0) }
    private static let numbers = Array(1...200)

    let item: Item

    @State private var locationLetter: String
    @State private var locationNumber: Int
    @State private var description: String
    @State private var selectedImage: UIImage?
    @State private var selectedImageData: Data?

    init(item: Item) {
        self.item = item
        _locationLetter = State(initialValue: item.locationLetter)
        _locationNumber = State(initialValue: item.locationNumber)
        _description = State(initialValue: item.itemDescription)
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
                if let fileName = item.photoFileName {
                    selectedImage = dataStore.loadImage(named: fileName)
                }
            }
        }
    }

    private func save() {
        var updated = item
        updated.locationLetter = locationLetter
        updated.locationNumber = locationNumber
        updated.itemDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)

        if let selectedImageData {
            if let oldFileName = item.photoFileName {
                dataStore.deletePhoto(named: oldFileName)
            }
            updated.photoFileName = dataStore.savePhoto(selectedImageData)
        }

        dataStore.updateItem(updated)
        dismiss()
    }
}
