import XCTest
import UIKit

/// Exercises public controls and visible rendering in the offline demo app.
final class IParticleDemoUITests: XCTestCase {
    /// Triggers transient and atmosphere controls in both renderer tabs.
    func testBothIndependentRendererExamplesCanTrigger() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["UIKit · CAEmitterLayer"].waitForExistence(timeout: 3))
        app.buttons["uikit.play"].tap()
        XCTAssertTrue(app.buttons["uikit.atmosphere.start"].waitForExistence(timeout: 3))
        app.buttons["uikit.atmosphere.start"].tap()
        app.buttons["uikit.atmosphere.stop"].tap()

        app.tabBars.buttons["SwiftUI · Canvas"].tap()
        XCTAssertTrue(app.staticTexts["SwiftUI · Canvas"].waitForExistence(timeout: 3))
        app.buttons["swiftui.play"].tap()
        XCTAssertTrue(app.switches["swiftui.atmosphere.active"].waitForExistence(timeout: 3))
        app.switches["swiftui.atmosphere.active"].tap()
    }

    /// Confirms a SwiftUI transient trigger materially changes rendered pixels.
    func testSwiftUIPlayRendersVisibleAnimation() throws {
        let app = XCUIApplication()
        app.launch()
        app.tabBars.buttons["SwiftUI · Canvas"].tap()
        XCTAssertTrue(app.buttons["swiftui.play"].waitForExistence(timeout: 3))
        let before = app.screenshot()

        app.buttons["swiftui.play"].tap()
        let animationBegan = expectation(description: "animation began")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            animationBegan.fulfill()
        }
        wait(for: [animationBegan], timeout: 2)
        let after = app.screenshot()

        XCTAssertGreaterThan(
            try changedPixelCount(before: before, after: after),
            100,
            "The SwiftUI Canvas did not render a visible launch after its trigger changed."
        )
    }

    /// Counts pixels whose combined RGB change exceeds the visibility threshold.
    private func changedPixelCount(
        before: XCUIScreenshot,
        after: XCUIScreenshot
    ) throws -> Int {
        let beforeUIImage = try XCTUnwrap(UIImage(data: before.pngRepresentation))
        let afterUIImage = try XCTUnwrap(UIImage(data: after.pngRepresentation))
        let beforeImage = try XCTUnwrap(beforeUIImage.cgImage)
        let afterImage = try XCTUnwrap(afterUIImage.cgImage)
        XCTAssertEqual(beforeImage.width, afterImage.width)
        XCTAssertEqual(beforeImage.height, afterImage.height)

        let beforeBytes = try rgbaBytes(from: beforeImage)
        let afterBytes = try rgbaBytes(from: afterImage)
        var count = 0
        for index in stride(from: 0, to: beforeBytes.count, by: 4) {
            let redDifference = abs(
                Int(beforeBytes[index]) - Int(afterBytes[index])
            )
            let greenDifference = abs(
                Int(beforeBytes[index + 1]) - Int(afterBytes[index + 1])
            )
            let blueDifference = abs(
                Int(beforeBytes[index + 2]) - Int(afterBytes[index + 2])
            )
            let difference = redDifference + greenDifference + blueDifference
            if difference > 48 { count += 1 }
        }
        return count
    }

    /// Renders one screenshot image into deterministic premultiplied RGBA bytes.
    private func rgbaBytes(from image: CGImage) throws -> [UInt8] {
        var bytes = [UInt8](
            repeating: 0,
            count: image.width * image.height * 4
        )
        let context = try XCTUnwrap(
            CGContext(
                data: &bytes,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: image.width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        )
        context.draw(
            image,
            in: CGRect(x: 0, y: 0, width: image.width, height: image.height)
        )
        return bytes
    }
}
