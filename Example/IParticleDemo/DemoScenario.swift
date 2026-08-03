import Foundation

/// The two independent package renderer demos shown in the tab bar.
enum DemoScenario: CaseIterable {
    /// The imperative UIKit and Core Animation renderer.
    case uiKit
    /// The declarative SwiftUI Canvas renderer.
    case swiftUI

    /// The stable user-facing tab title.
    var title: String {
        switch self {
        case .uiKit: return "UIKit · CAEmitterLayer"
        case .swiftUI: return "SwiftUI · Canvas"
        }
    }
}
