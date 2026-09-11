import SwiftUI
import UIKit

/// Hosts the independent UIKit and SwiftUI renderer examples in separate tabs.
final class DemoCatalogViewController: UITabBarController {
    /// Creates renderer tabs and a dedicated celebration preview.
    override func viewDidLoad() {
        super.viewDidLoad()

        let uiKit = UIKitParticleDemoViewController()
        uiKit.tabBarItem = UITabBarItem(
            title: DemoScenario.uiKit.title,
            image: UIImage(systemName: "sparkles"),
            selectedImage: UIImage(systemName: "sparkles")
        )

        let swiftUI = UIHostingController(rootView: SwiftUIParticleDemoView())
        swiftUI.tabBarItem = UITabBarItem(
            title: DemoScenario.swiftUI.title,
            image: UIImage(systemName: "scribble.variable"),
            selectedImage: UIImage(systemName: "scribble.variable")
        )

        let celebration = UIHostingController(rootView: CelebrationDemoView())
        celebration.tabBarItem = UITabBarItem(
            title: DemoScenario.celebration.title,
            image: UIImage(systemName: "star.circle"),
            selectedImage: UIImage(systemName: "star.circle")
        )

        viewControllers = [uiKit, swiftUI, celebration]
        if ProcessInfo.processInfo.arguments.contains("--celebration-preview") {
            selectedIndex = 2
        }
    }
}
