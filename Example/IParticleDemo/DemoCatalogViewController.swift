import SwiftUI
import UIKit

/// Hosts the independent UIKit and SwiftUI renderer examples in separate tabs.
final class DemoCatalogViewController: UITabBarController {
    /// Creates both renderer tabs with stable user-facing titles.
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

        viewControllers = [uiKit, swiftUI]
    }
}
