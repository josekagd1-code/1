# Inventario iOS - Prototipo

Este repositorio contiene un prototipo de una app iOS (Swift + SwiftUI) para gestionar un inventario/almacén. Funcionalidades incluidas:

- Crear ítems con ubicación (letra + número, ej. "A12"), descripción y foto.
- Generar un código QR único por ítem (formato `inv://item/{uuid}`).
- Escanear códigos QR con la cámara para abrir directamente el detalle del ítem.
- Abrir un ítem tocando su QR desde fuera de la app (deep link `inv://item/{uuid}`).
- Editar y eliminar ítems.
- Buscar ítems por casillero o descripción.
- Compartir la imagen del QR (para imprimir una etiqueta, por ejemplo).
- Persistencia con **Core Data + CloudKit** (`NSPersistentCloudKitContainer`): el inventario
  se sincroniza automáticamente entre todos los dispositivos con la misma cuenta de iCloud,
  sin necesidad de backend propio. Las fotos se guardan como Binary Data con almacenamiento
  externo, así que CloudKit las sincroniza como CKAsset de forma eficiente.

## Puesta en marcha

1. Abre Xcode → File → New → Project → App (Interface: SwiftUI, Language: Swift).
2. Arrastra la carpeta `InventarioApp/` de este repo al proyecto (asegúrate de que los archivos y la carpeta `Model/Inventario.xcdatamodeld` se copien y se añadan al target). Elimina el `ContentView.swift` y el archivo `@main App` que Xcode genera por defecto, ya que este prototipo trae los suyos.
3. En el target → pestaña **Info**, añade:
   - `Privacy - Camera Usage Description` (`NSCameraUsageDescription`): "Usamos la cámara para escanear códigos QR"
   - `Privacy - Photo Library Usage Description` (`NSPhotoLibraryUsageDescription`): "Acceso a fotos para seleccionar imagen del objeto"
   - Un **URL Type** con el esquema `inv` (para que el sistema abra la app al tocar un enlace `inv://item/{uuid}`, por ejemplo desde un lector de QR externo o una nota).
4. En el target → pestaña **Signing & Capabilities**, añade:
   - **iCloud** → activa el servicio **CloudKit** y crea/selecciona un contenedor (por ejemplo `iCloud.com.tuempresa.Inventario`).
   - **Background Modes** → activa **Remote notifications** (permite que Core Data reciba las notificaciones push silenciosas de CloudKit y fusione cambios remotos aunque la app esté en segundo plano).
5. Abre `InventarioApp/Persistence/PersistenceController.swift` y actualiza la constante `cloudKitContainerIdentifier` para que coincida **exactamente** con el identificador del contenedor que creaste en el paso anterior.
6. Compila y ejecuta en un **dispositivo real** (o un simulador) con sesión de iCloud iniciada (Ajustes → tu Apple ID). La primera vez que guardes un ítem, `NSPersistentCloudKitContainer` crea automáticamente el esquema en el entorno de **Development** de CloudKit; puedes verificarlo en [CloudKit Dashboard](https://icloud.developer.apple.com/dashboard/). Antes de publicar la app, despliega ese esquema a **Production** desde el Dashboard.
7. Para probar la sincronización, instala la app en dos dispositivos (o un dispositivo + simulador) con la misma cuenta de iCloud: los ítems creados en uno deben aparecer en el otro en segundos.
8. La creación de ítems, el listado, el QR y la sincronización funcionan en el simulador; para probar el **escaneo con cámara** necesitas un dispositivo real (el simulador no tiene cámara).

## Archivos incluidos (`InventarioApp/`)

- `InventarioApp.swift` — punto de entrada de la app; inyecta el `NSManagedObjectContext` y maneja el deep link `inv://item/{uuid}`.
- `DeepLinkRouter.swift` — publica el UUID del ítem cuando la app se abre desde un enlace externo.
- `ItemLink.swift` — construye/parsea el esquema `inv://item/{uuid}`.
- `Model/Inventario.xcdatamodeld` — modelo de datos de Core Data (entidad `Item`).
- `Model/Item+CoreDataClass.swift`, `Model/Item+CoreDataProperties.swift` — clase `NSManagedObject` generada (codegen manual) para la entidad `Item`.
- `Model/Item+Extensions.swift` — helpers del ítem: `locationCode`, `qrPayload`, creación y búsqueda por UUID.
- `Persistence/PersistenceController.swift` — stack de Core Data + CloudKit (`NSPersistentCloudKitContainer`).
- `QRGenerator.swift` — genera la imagen del QR a partir del payload del ítem.
- `QRScannerView.swift` — escáner de QR con AVFoundation.
- `PhotoPicker.swift` — selector de fotos (PhotosUI).
- `ContentView.swift` — lista/búsqueda de ítems vía `@FetchRequest`, acceso a escanear y agregar.
- `AddItemView.swift` — formulario para crear un ítem nuevo.
- `EditItemView.swift` — formulario para editar un ítem existente.
- `ItemDetailView.swift` — detalle del ítem: foto, descripción, su QR (compartible) y eliminación.

## Notas sobre el modelo de Core Data

Para que `NSPersistentCloudKitContainer` pueda sincronizar correctamente, el esquema sigue las
reglas que exige CloudKit:

- Todos los atributos son opcionales (o tienen valor por defecto, como `locationNumber`).
- No hay restricciones de unicidad ni relaciones ordenadas (CloudKit no las soporta).
- La foto (`photoData`) usa **Allows External Storage** para que Core Data la guarde fuera del
  SQLite y CloudKit la sincronice como `CKAsset` en vez de un blob dentro del registro.

Si en Xcode necesitas modificar el modelo (añadir un atributo, por ejemplo), hazlo desde el
editor gráfico de `Inventario.xcdatamodeld`; luego actualiza `Item+CoreDataProperties.swift` y
`Item+Extensions.swift` a mano, ya que el codegen está en modo manual (`codeGenerationType="none"`)
para que el proyecto compile igual sin depender de que Xcode regenere esos archivos.

## Próximos pasos sugeridos

- Añadir export CSV / generación de hojas de etiquetas QR en PDF para imprimir.
- Añadir autenticación y permisos por usuario si varias personas van a usar el almacén.
- Compartir un mismo almacén entre varios usuarios de iCloud distintos con `CKShare`
  (`NSPersistentCloudKitContainer` lo soporta, pero requiere una `NSPersistentCloudKitContainer.ShareStore` adicional y UI de invitación).
- Soportar múltiples fotos por ítem y categorías/etiquetas de búsqueda.

Si quieres que adapte el prototipo (compartir almacén entre usuarios, export CSV, UI/UX) o que
prepare un proyecto Xcode completo (`.xcodeproj`) listo para abrir, dímelo y lo preparo.
