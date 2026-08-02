import SwiftUI
import UIKit

final class DemoCatalogViewController: UITabBarController {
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
