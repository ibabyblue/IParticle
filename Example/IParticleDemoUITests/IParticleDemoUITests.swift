import XCTest
import UIKit

/// Exercises public controls and visible rendering in the offline demo app.
final class IParticleDemoUITests: XCTestCase {
    /// Both snow scenes animate above the same stage and stop without leaving pixels behind.
    func testSnowPreviewRendersBothOverlaysAndStops() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--snow-preview"]
        app.launch()
        let toggle = app.buttons["snow.playback"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))
        toggle.tap()
        let stage = app.otherElements["snow.stage"]
        let empty = stage.screenshot()
        for scene in ["星光飘雪", "纵深飘雪"] {
            app.segmentedControls.buttons[scene].tap()
            toggle.tap()
            pause(for: 0.5)
            let first = stage.screenshot()
            pause(for: 0.3)
            let second = stage.screenshot()
            XCTAssertGreaterThan(try changedPixelCount(before: empty, after: first), 300)
            XCTAssertGreaterThan(try changedPixelCount(before: first, after: second), 300)
            toggle.tap()
            XCTAssertLessThan(try changedPixelCount(before: empty, after: stage.screenshot()), 50)
        }
    }

    /// The celebration visibly renders, permits replay through its overlay, and clears.
    func testCelebrationRendersAndFinishes() throws {
        let app = XCUIApplication()
        app.launch()
        let tab = app.tabBars.buttons["Celebration"]
        XCTAssertTrue(tab.waitForExistence(timeout: 3))
        tab.tap()
        let play = app.buttons["celebration.play"]
        XCTAssertTrue(play.waitForExistence(timeout: 3))
        let before = app.screenshot()
        let initialAttachment = XCTAttachment(screenshot: before)
        initialAttachment.name = "Celebration - before playback"
        initialAttachment.lifetime = .keepAlways
        add(initialAttachment)
        play.tap()
        pause(for: 1.5)
        let bloom = app.screenshot()
        let attachment = XCTAttachment(screenshot: bloom)
        attachment.name = "Celebration - overlapping fireworks"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTAssertGreaterThan(try changedPixelCount(before: before, after: bloom, excludingStatusBar: true), 1000)
        XCTAssertEqual(try dimmedWhitePixelFraction(before: before, after: before), 0)
        let fraction = try dimmedWhitePixelFraction(before: before, after: bloom)
        let measurement = XCTAttachment(string: "Dimmed white-pixel fraction: \(fraction)")
        measurement.lifetime = .keepAlways
        add(measurement)
        XCTAssertGreaterThan(fraction, 0.7)
        play.tap()
        pause(for: 4.6)
        XCTAssertLessThan(try changedPixelCount(before: before, after: app.screenshot(), excludingStatusBar: true), 100)
    }

    /// Waits for a visible animation phase without blocking the main run loop.
    private func pause(for duration: TimeInterval) {
        let elapsed = expectation(description: "animation phase elapsed")
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { elapsed.fulfill() }
        wait(for: [elapsed], timeout: duration + 2)
    }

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

    /// Counts changed RGB pixels, optionally excluding the independently changing status bar.
    private func changedPixelCount(
        before: XCUIScreenshot,
        after: XCUIScreenshot,
        excludingStatusBar: Bool = false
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
        let firstRow = excludingStatusBar ? Int(Double(beforeImage.height) * 0.1) : 0
        for index in stride(from: firstRow * beforeImage.width * 4, to: beforeBytes.count, by: 4) {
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

    /// Measures broad background dimming independently of sparse particle changes.
    private func dimmedWhitePixelFraction(before: XCUIScreenshot, after: XCUIScreenshot) throws -> Double {
        let original = try XCTUnwrap(UIImage(data: before.pngRepresentation)?.cgImage)
        let current = try XCTUnwrap(UIImage(data: after.pngRepresentation)?.cgImage)
        let a = try rgbaBytes(from: original)
        let b = try rgbaBytes(from: current)
        var white = 0
        var dimmed = 0
        for index in stride(from: original.width * original.height / 10 * 4, to: a.count, by: 4) {
            if a[index] > 245 && a[index + 1] > 245 && a[index + 2] > 245 {
                white += 1
                if (120...239).contains(b[index]) && (120...239).contains(b[index + 1])
                    && (120...239).contains(b[index + 2]) { dimmed += 1 }
            }
        }
        return Double(dimmed) / Double(max(1, white))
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
