# Inventario iOS - Prototipo

Este repositorio contiene un prototipo de una app iOS (Swift + SwiftUI) para gestionar un inventario/almacén. Funcionalidades incluidas:

- Crear ítems con ubicación (letra + número), descripción y foto.
- Generar un código QR único por ítem (formato inv://item/{uuid}).
- Escanear códigos QR para abrir el detalle del ítem.
- Persistencia local simple (JSON en Documents + imágenes en Documents).

Ejecución:
1. Abre Xcode y crea un nuevo proyecto (App) o abre los archivos en un proyecto existente.
2. Asegúrate de usar SwiftUI y Swift.
3. Añade estos keys en Info.plist:
   - Privacy - Camera Usage Description (NSCameraUsageDescription): "Usamos la cámara para escanear códigos QR"
   - Privacy - Photo Library Usage Description (NSPhotoLibraryUsageDescription): "Acceso a fotos para seleccionar imagen del objeto"
4. Ejecuta en un simulador para probar creación/listado/QR. Para probar el escáner QR usa un dispositivo real.

Archivos incluidos (en la rama `inventario-prototipo`):
- InventarioApp/Item.swift
- InventarioApp/DataStore.swift
- InventarioApp/QRGenerator.swift
- InventarioApp/QRScannerView.swift
- InventarioApp/PhotoPicker.swift
- InventarioApp/ContentView.swift
- InventarioApp/AddItemView.swift

Próximos pasos sugeridos:
- Migrar a Core Data + CloudKit para sincronización entre dispositivos.
- Añadir export CSV / generación de etiquetas PDF.
- Añadir autenticación y permisos por usuario.

Si quieres que adapte el prototipo (Core Data, export CSV, UI/UX) o que cree un proyecto Xcode completo, dímelo y lo preparo.
