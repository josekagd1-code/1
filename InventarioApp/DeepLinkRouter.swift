import Foundation

/// Publica el UUID de un ítem cuando la app se abre desde un enlace `inv://item/{uuid}`,
/// para que ContentView navegue hasta su detalle.
final class DeepLinkRouter: ObservableObject {
    @Published var pendingItemID: UUID?
}
