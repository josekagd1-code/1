# InventarioApp

Este directorio contiene los archivos fuente del prototipo SwiftUI para la app de inventario.

Ejecución rápida:

1. Abre Xcode y crea un nuevo proyecto App (SwiftUI).
2. Copia los archivos dentro de `InventarioApp/` al grupo de tu proyecto en Xcode.
3. En Info.plist añade:
   - Privacy - Camera Usage Description (NSCameraUsageDescription): "Usamos la cámara para escanear códigos QR"
   - Privacy - Photo Library Usage Description (NSPhotoLibraryUsageDescription): "Acceso a fotos para seleccionar imagen del objeto"
4. Ejecuta en simulador para probar la mayoría de funciones. Para el escáner QR prueba en un dispositivo real.

Notas:
- La persistencia es simple: un archivo `items.json` se guarda en el directorio Documents de la app y las imágenes se almacenan como JPG con el UUID del item.
- Para sincronización entre dispositivos considera migrar a Core Data + CloudKit.
