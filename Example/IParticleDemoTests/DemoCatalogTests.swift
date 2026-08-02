import XCTest
@testable import IParticleDemo

final class DemoCatalogTests: XCTestCase {
    func testCatalogNamesBothIndependentRenderers() {
        XCTAssertEqual(
            DemoScenario.allCases.map(\.title),
            ["UIKit · CAEmitterLayer", "SwiftUI · Canvas"]
        )
    }
}
