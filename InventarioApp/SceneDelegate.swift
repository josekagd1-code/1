import CloudKit
import UIKit

/// Recibe el evento del sistema cuando el usuario acepta una invitación a un almacén
/// compartido (por ejemplo, al tocar el enlace de invitación en Mensajes o Mail).
final class SceneDelegate: NSObject, UIWindowSceneDelegate {
    func windowScene(
        _ windowScene: UIWindowScene,
        userDidAcceptCloudKitShareWith cloudKitShareMetadata: CKShare.Metadata
    ) {
        PersistenceController.shared.acceptShareInvitation(cloudKitShareMetadata)
    }
}
