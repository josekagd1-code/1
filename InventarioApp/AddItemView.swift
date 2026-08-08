import SwiftUI

struct AddItemView: View {
    @Environment(\.presentationMode) var mode
    @State private var location = ""
    @State private var descriptionText = ""
    @State private var image: UIImage?
    @State private var showingPicker = false

    var onSave: (Item, UIImage?) -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Ubicación")) {
                    TextField("Ej. A-12", text: $location)
                }
                Section(header: Text("Descripción")) {
                    TextField("Descripción del casillero", text: $descriptionText)
                }
                Section {
                    if let ui = image {
                        Image(uiImage: ui).resizable().scaledToFit().frame(height: 200)
                    }
                    Button("Seleccionar foto") { showingPicker = true }
                }
            }
            .navigationTitle("Nuevo Ítem")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        let item = Item(location: location, description: descriptionText)
                        onSave(item, image)
                        mode.wrappedValue.dismiss()
                    }.disabled(location.isEmpty || descriptionText.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { mode.wrappedValue.dismiss() }
                }
            }
            .sheet(isPresented: $showingPicker) {
                PhotoPicker(image: $image)
            }
        }
    }
}
