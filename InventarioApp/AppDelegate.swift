import UIKit

/// Puente a UIKit necesario únicamente para poder registrar un `SceneDelegate` que reciba
/// la aceptación de invitaciones a un almacén compartido (`userDidAcceptCloudKitShareWith`),
/// algo que el ciclo de vida `App`/`Scene` de SwiftUI no expone directamente.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}
