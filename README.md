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
- **Compartir el almacén con otros usuarios de iCloud** (`CKShare`, botón "👥" en la barra
  superior): invita a otras personas (por enlace, Mensajes, Mail, etc.) para que vean y editen
  el mismo inventario en tiempo real desde sus propios iPhone.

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
- `InventarioApp.swift` — punto de entrada de la app; inyecta el `NSManagedObjectContext`, registra el `AppDelegate` y maneja el deep link `inv://item/{uuid}`.
- `AppDelegate.swift` / `SceneDelegate.swift` — puente a UIKit necesario solo para recibir la aceptación de invitaciones a un almacén compartido (`userDidAcceptCloudKitShareWith`).
- `CloudSharingView.swift` — envuelve el `UICloudSharingController` nativo (invitar, ver participantes, dejar de compartir).
- `DeepLinkRouter.swift` — publica el UUID del ítem cuando la app se abre desde un enlace externo.
- `ItemLink.swift` — construye/parsea el esquema `inv://item/{uuid}`.
- `Model/Inventario.xcdatamodeld` — modelo de datos de Core Data (entidades `Item` y `Warehouse`).
- `Model/Item+CoreDataClass.swift`, `Model/Item+CoreDataProperties.swift` — clase `NSManagedObject` generada (codegen manual) para la entidad `Item`.
- `Model/Item+Extensions.swift` — helpers del ítem: `locationCode`, `qrPayload`, creación y búsqueda por UUID.
- `Model/Warehouse+CoreDataClass.swift`, `Model/Warehouse+CoreDataProperties.swift` — clase `NSManagedObject` generada (codegen manual) para la entidad `Warehouse`, el objeto raíz que se comparte.
- `Model/Warehouse+Extensions.swift` — obtiene o crea el almacén por defecto.
- `Persistence/PersistenceController.swift` — stack de Core Data + CloudKit (`NSPersistentCloudKitContainer`), con almacén privado + compartido, y las operaciones de compartir/aceptar invitación.
- `QRGenerator.swift` — genera la imagen del QR a partir del payload del ítem.
- `QRScannerView.swift` — escáner de QR con AVFoundation.
- `PhotoPicker.swift` — selector de fotos (PhotosUI).
- `ContentView.swift` — lista/búsqueda de ítems vía `@FetchRequest`, acceso a escanear, agregar y compartir el almacén.
- `AddItemView.swift` — formulario para crear un ítem nuevo (queda asociado al almacén por defecto).
- `EditItemView.swift` — formulario para editar un ítem existente.
- `ItemDetailView.swift` — detalle del ítem: foto, descripción, su QR (compartible) y eliminación.

## Compartir el almacén entre usuarios (CKShare)

En vez de compartir ítem por ítem, todos los ítems cuelgan de un único objeto `Warehouse`
("Mi almacén", creado automáticamente con el primer ítem) y es **ese** objeto el que se
comparte: al compartirlo, todos sus ítems relacionados viajan con él a la zona compartida de
CloudKit, y los que crees después también se añaden automáticamente en cuanto quedan
relacionados con el almacén.

Cómo probarlo:

1. Toca el botón **👥 (person.2.badge.plus)** en la barra superior. La primera vez se crea el
   `CKShare` y se abre la hoja nativa de iOS para compartir (`UICloudSharingController”): ahí
   eliges cómo invitar (Mensajes, Mail, copiar enlace...) y qué permisos das (lectura/escritura).
2. La persona invitada abre el enlace en su iPhone (con la app instalada) y acepta. Eso dispara
   `SceneDelegate.windowScene(_:userDidAcceptCloudKitShareWith:)`, que llama a
   `PersistenceController.acceptShareInvitation(_:)` para añadir el almacén compartido a su
   almacén persistente "compartido" local.
3. Puede tardar unos segundos en aparecer tras aceptar (CloudKit sincroniza de forma
   asíncrona); si no aparece de inmediato, cierra y vuelve a abrir la app.
4. Volviendo a tocar el botón 👥 puedes reabrir la misma hoja para añadir más gente, cambiar
   permisos o dejar de compartir.

⚠️ La API de compartir de `NSPersistentCloudKitContainer` (`acceptShareInvitations`, en
`PersistenceController.swift`) es una de las esquinas menos documentadas de CloudKit y su
firma exacta ha variado entre versiones de Xcode/iOS. No pude compilar este proyecto en este
entorno (no hay toolchain de Swift), así que **verifica esa función con el autocompletado de
Xcode** al abrir el proyecto: si no compila tal cual, ajusta el tipo del closure de finalización
según lo que te proponga Xcode — el resto de la lógica (crear el share, aceptar la invitación,
mover los ítems junto con el almacén) no cambia.

## Notas sobre el modelo de Core Data

Para que `NSPersistentCloudKitContainer` pueda sincronizar correctamente, el esquema sigue las
reglas que exige CloudKit:

- Todos los atributos son opcionales (o tienen valor por defecto, como `locationNumber`).
- No hay restricciones de unicidad ni relaciones ordenadas (CloudKit no las soporta); la
  relación `Item.warehouse` ↔ `Warehouse.items` usa regla de borrado `Nullify` en ambos
  sentidos (CloudKit no admite `Deny`).
- La foto (`photoData`) usa **Allows External Storage** para que Core Data la guarde fuera del
  SQLite y CloudKit la sincronice como `CKAsset` en vez de un blob dentro del registro.

Si en Xcode necesitas modificar el modelo (añadir un atributo, por ejemplo), hazlo desde el
editor gráfico de `Inventario.xcdatamodeld`; luego actualiza `Item+CoreDataProperties.swift` y
`Item+Extensions.swift` a mano, ya que el codegen está en modo manual (`codeGenerationType="none"`)
para que el proyecto compile igual sin depender de que Xcode regenere esos archivos.

## Próximos pasos sugeridos

- Añadir export CSV / generación de hojas de etiquetas QR en PDF para imprimir.
- Mostrar en la UI quién tiene acceso al almacén y con qué permisos (hoy solo se ve al tocar 👥, vía la hoja nativa de iOS).
- Soportar varios almacenes (hoy todos los ítems cuelgan de uno solo, "Mi almacén").
- Soportar múltiples fotos por ítem y categorías/etiquetas de búsqueda.

Si quieres que adapte el prototipo (export CSV, varios almacenes, UI/UX), dímelo y lo preparo.
