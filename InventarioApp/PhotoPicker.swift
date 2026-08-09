import PhotosUI
import SwiftUI

/// Botón que permite elegir una foto de la librería y expone la imagen seleccionada
/// (y sus datos JPEG) para guardarla en el ítem de Core Data.
struct PhotoPicker: View {
    @Binding var selectedImage: UIImage?
    @Binding var selectedImageData: Data?

    @State private var pickerItem: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(12)
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 32))
                    Text("Añadir foto")
                        .font(.subheadline)
                }
                .foregroundColor(.secondary)
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }
        }
        .onChange(of: pickerItem) { newItem in
            Task {
                guard let newItem,
                      let data = try? await newItem.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else {
                    return
                }
                selectedImageData = data
                selectedImage = image
            }
        }
    }
}
