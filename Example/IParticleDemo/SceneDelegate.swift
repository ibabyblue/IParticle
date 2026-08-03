import UIKit

/// Owns the demo window and installs the two-tab catalog root.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    /// The active application window for this scene.
    var window: UIWindow?

    /// Connects a window scene to the renderer catalog without network work.
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = DemoCatalogViewController()
        window.makeKeyAndVisible()
        self.window = window
    }
}
