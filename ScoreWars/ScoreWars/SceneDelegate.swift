import AppTrackingTransparency
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Create window
        let window = UIWindow(windowScene: windowScene)

        // Create root view controller with navigation
        let sovereignPortal = SovereignPortalController()
        let navigationController = UINavigationController(rootViewController: sovereignPortal)
        navigationController.setNavigationBarHidden(true, animated: false)

        // Configure navigation controller appearance
        configureNavigationAppearance(navigationController)

        window.rootViewController = navigationController
        window.makeKeyAndVisible()

        self.window = window
    }

    private func configureNavigationAppearance(_ navigationController: UINavigationController) {
        // Enable swipe back gesture
        navigationController.interactivePopGestureRecognizer?.isEnabled = true

        // Configure for iOS 15+
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithTransparentBackground()
            navigationController.navigationBar.standardAppearance = appearance
            navigationController.navigationBar.scrollEdgeAppearance = appearance
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
    }
}
