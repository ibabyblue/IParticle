import Foundation

enum DemoScenario: CaseIterable {
    case uiKit
    case swiftUI

    var title: String {
        switch self {
        case .uiKit: return "UIKit · CAEmitterLayer"
        case .swiftUI: return "SwiftUI · Canvas"
        }
    }
}
