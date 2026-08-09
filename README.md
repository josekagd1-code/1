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

El repositorio ya incluye un proyecto Xcode listo para abrir: **`Inventario.xcodeproj`** (target
`Inventario`, app solo para iPhone, iOS 17+). No hace falta crear un proyecto nuevo ni arrastrar
archivos.

1. Abre `Inventario.xcodeproj` con Xcode.
2. Selecciona el proyecto en el navegador → target `Inventario` → pestaña **Signing & Capabilities**:
   - En **Signing**, elige tu **Team** (necesario para ejecutar en un dispositivo real; el bundle ID por defecto es `com.tuempresa.Inventario`, cámbialo por uno único tuyo si hace falta).
   - La capacidad **iCloud** ya está declarada en `InventarioApp/InventarioApp.entitlements` con el servicio **CloudKit** y el contenedor `iCloud.com.tuempresa.Inventario`, y **Background Modes → Remote notifications** también está activado. Si cambias el bundle ID, actualiza también el contenedor iCloud (en Xcode y en el paso 3) para que coincidan.
3. Abre `InventarioApp/Persistence/PersistenceController.swift` y actualiza la constante `cloudKitContainerIdentifier` para que coincida **exactamente** con el contenedor de iCloud que uses.
4. Compila y ejecuta (⌘R) en un **dispositivo real** (o un simulador) con sesión de iCloud iniciada (Ajustes → tu Apple ID). La primera vez que guardes un ítem, `NSPersistentCloudKitContainer` crea automáticamente el esquema en el entorno de **Development** de CloudKit; puedes verificarlo en [CloudKit Dashboard](https://icloud.developer.apple.com/dashboard/). Antes de publicar la app, despliega ese esquema a **Production** desde el Dashboard.
5. Para probar la sincronización, instala la app en dos dispositivos (o un dispositivo + simulador) con la misma cuenta de iCloud: los ítems creados en uno deben aparecer en el otro en segundos.
6. La creación de ítems, el listado, el QR y la sincronización funcionan en el simulador; para probar el **escaneo con cámara** necesitas un dispositivo real (el simulador no tiene cámara).

Permisos y esquema de URL (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, y el
`CFBundleURLTypes` con el esquema `inv`) ya están configurados en `InventarioApp/Info.plist`; no
requieren pasos adicionales.

## Archivos incluidos

- `Inventario.xcodeproj` — proyecto de Xcode (target `Inventario`, iPhone, iOS 17+) con todos los archivos ya añadidos y esquema compartido para compilar/ejecutar directamente.
- `InventarioApp/Info.plist` — permisos de cámara/fotos y el esquema de URL `inv://`.
- `InventarioApp/InventarioApp.entitlements` — capacidad iCloud/CloudKit y Background Modes.
- `InventarioApp/Assets.xcassets` — catálogo de recursos (AppIcon y AccentColor, ambos vacíos por ahora; puedes reemplazarlos).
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

Si quieres que adapte el prototipo (compartir almacén entre usuarios, export CSV, UI/UX), dímelo y
lo preparo.
