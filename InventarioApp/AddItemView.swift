import SwiftUI

struct AddItemView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    private static let letters = (Character("A")...Character("Z")).map { String($0) }
    private static let numbers = Array(1...200)

    @State private var locationLetter = "A"
    @State private var locationNumber = 1
    @State private var description = ""
    @State private var selectedImage: UIImage?
    @State private var selectedImageData: Data?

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
                    HStack {
                        Text("Casillero")
                        Spacer()
                        Text("\(locationLetter)\(locationNumber)")
                            .foregroundColor(.secondary)
                            .fontWeight(.semibold)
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
            .navigationTitle("Nuevo ítem")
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
        }
    }

    private func save() {
        let item = Item(context: viewContext)
        item.id = UUID()
        item.locationLetter = locationLetter
        item.locationNumber = Int32(locationNumber)
        item.itemDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        item.photoData = selectedImageData
        item.createdAt = Date()
        item.updatedAt = Date()
        item.warehouse = Warehouse.fetchOrCreateDefault(in: viewContext)

        do {
            try viewContext.save()
            dismiss()
        } catch {
            assertionFailure("No se pudo guardar el ítem: \(error)")
        }
    }
}
