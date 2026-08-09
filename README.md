# Inventario iOS - Prototipo

Este repositorio contiene un prototipo de una app iOS (Swift + SwiftUI) para gestionar un inventario/almacén. Funcionalidades incluidas:

- Crear ítems con ubicación (letra + número, ej. "A12"), descripción y foto.
- Generar un código QR único por ítem (formato `inv://item/{uuid}`).
- Escanear códigos QR con la cámara para abrir directamente el detalle del ítem.
- Abrir un ítem tocando su QR desde fuera de la app (deep link `inv://item/{uuid}`).
- Editar y eliminar ítems (borra también la foto asociada).
- Buscar ítems por casillero o descripción.
- Compartir la imagen del QR (para imprimir una etiqueta, por ejemplo).
- Persistencia local simple (JSON en Documents + imágenes JPEG en Documents).

## Puesta en marcha

1. Abre Xcode → File → New → Project → App (Interface: SwiftUI, Language: Swift).
2. Arrastra la carpeta `InventarioApp/` de este repo al proyecto (asegúrate de que los archivos se copien y se añadan al target). Elimina el `ContentView.swift` y el archivo `@main App` que Xcode genera por defecto, ya que este prototipo trae los suyos.
3. En el target → pestaña **Info**, añade:
   - `Privacy - Camera Usage Description` (`NSCameraUsageDescription`): "Usamos la cámara para escanear códigos QR"
   - `Privacy - Photo Library Usage Description` (`NSPhotoLibraryUsageDescription`): "Acceso a fotos para seleccionar imagen del objeto"
   - Un **URL Type** con el esquema `inv` (para que el sistema abra la app al tocar un enlace `inv://item/{uuid}`, por ejemplo desde un lector de QR externo o una nota).
4. Compila y ejecuta. La creación de ítems, el listado y la generación de QR funcionan en el simulador; para probar el **escaneo con cámara** necesitas un dispositivo real.

## Archivos incluidos (`InventarioApp/`)

- `InventarioApp.swift` — punto de entrada de la app; maneja el deep link `inv://item/{uuid}`.
- `Item.swift` — modelo del ítem (ubicación, descripción, foto, payload del QR).
- `ItemLink.swift` — construye/parsea el esquema `inv://item/{uuid}`.
- `DataStore.swift` — persistencia local (JSON + fotos en Documents).
- `QRGenerator.swift` — genera la imagen del QR a partir del payload del ítem.
- `QRScannerView.swift` — escáner de QR con AVFoundation.
- `PhotoPicker.swift` — selector de fotos (PhotosUI).
- `ContentView.swift` — lista/búsqueda de ítems, acceso a escanear y agregar.
- `AddItemView.swift` — formulario para crear un ítem nuevo.
- `EditItemView.swift` — formulario para editar un ítem existente.
- `ItemDetailView.swift` — detalle del ítem: foto, descripción y su QR (compartible).

## Próximos pasos sugeridos

- Migrar a Core Data + CloudKit para sincronizar el inventario entre varios dispositivos/usuarios.
- Añadir export CSV / generación de hojas de etiquetas QR en PDF para imprimir.
- Añadir autenticación y permisos por usuario si varias personas van a usar el almacén.
- Soportar múltiples fotos por ítem y categorías/etiquetas de búsqueda.

Si quieres que adapte el prototipo (Core Data, export CSV, UI/UX) o que prepare un proyecto Xcode completo (`.xcodeproj`) listo para abrir, dímelo y lo preparo.
