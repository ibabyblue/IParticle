import XCTest
@testable import IParticleDemo

/// Verifies the stable names of both independent renderer demos.
final class DemoCatalogTests: XCTestCase {
    /// Confirms both tab titles identify their native rendering technologies.
    func testCatalogNamesBothIndependentRenderers() {
        XCTAssertEqual(DemoScenario.uiKit.title, "UIKit · CAEmitterLayer")
        XCTAssertEqual(DemoScenario.swiftUI.title, "SwiftUI · Canvas")
        XCTAssertEqual(
            DemoScenario.allCases.map(\.title),
            ["UIKit · CAEmitterLayer", "SwiftUI · Canvas", "Celebration", "飘雪"]
        )
    }
}
