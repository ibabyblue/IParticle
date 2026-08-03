import SwiftUI
import UIKit
import XCTest
@testable import IParticleAnimator

@available(iOS 16.0, *)
@MainActor
final class IParticleAtmosphereCanvasRendererTests: XCTestCase {
    func testEmptyAtmosphereLeavesCanvasTransparent() throws {
        let image = try render(snapshot(bubbles: [], glowIntensity: 0))

        XCTAssertEqual(pixel(in: image, x: 50, y: 50)[3], 0)
    }

    func testBubbleIsTransparentThroughEightyFivePercentRadiusThenBrightensTowardBoundary() throws {
        let bubble = IParticleAtmosphereBubbleFrameSnapshot(
            position: CGPoint(x: 50, y: 50),
            radius: 40,
            opacity: 1
        )
        let withBubble = try render(snapshot(bubbles: [bubble]))
        let withoutBubble = try render(snapshot(bubbles: []))

        XCTAssertEqual(withBubble.width, 100)
        XCTAssertEqual(withBubble.height, 100)
        let eightyPercentDistance = colorDistance(
            pixel(in: withBubble, x: 82, y: 50),
            pixel(in: withoutBubble, x: 82, y: 50)
        )
        let insideEightyFivePercentDistance = colorDistance(
            pixel(in: withBubble, x: 83, y: 50),
            pixel(in: withoutBubble, x: 83, y: 50)
        )
        let ninetyPercentDistance = colorDistance(
            pixel(in: withBubble, x: 86, y: 50),
            pixel(in: withoutBubble, x: 86, y: 50)
        )
        let ninetyFivePercentDistance = colorDistance(
            pixel(in: withBubble, x: 88, y: 50),
            pixel(in: withoutBubble, x: 88, y: 50)
        )
        let nearBoundaryDistance = colorDistance(
            pixel(in: withBubble, x: 89, y: 50),
            pixel(in: withoutBubble, x: 89, y: 50)
        )

        XCTAssertLessThanOrEqual(
            eightyPercentDistance,
            8,
            "The inner 85 percent of the bubble must remain transparent."
        )
        XCTAssertLessThanOrEqual(insideEightyFivePercentDistance, 8)
        XCTAssertGreaterThan(ninetyPercentDistance, 8)
        XCTAssertGreaterThan(ninetyFivePercentDistance, ninetyPercentDistance)
        XCTAssertGreaterThan(nearBoundaryDistance, ninetyFivePercentDistance)
    }

    private func snapshot(
        bubbles: [IParticleAtmosphereBubbleFrameSnapshot],
        glowIntensity: CGFloat = 1
    ) -> IParticleAtmosphereFrameSnapshot {
        IParticleAtmosphereFrameSnapshot(
            canvasSize: CGSize(width: 100, height: 100),
            glowColor: .init(red: 1, green: 0.2, blue: 0.5),
            glowIntensity: glowIntensity,
            breath: 0.5,
            sparkles: [],
            bubbles: bubbles
        )
    }

    private func render(
        _ snapshot: IParticleAtmosphereFrameSnapshot
    ) throws -> CGImage {
        let content = Canvas { context, _ in
            var context = context
            IParticleAtmosphereCanvasRenderer.draw(snapshot, in: &context)
        }
        .frame(width: snapshot.canvasSize.width, height: snapshot.canvasSize.height)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 1
        return try XCTUnwrap(renderer.cgImage)
    }

    private func pixel(in image: CGImage, x: Int, y: Int) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = CGContext(
            data: &bytes,
            width: image.width,
            height: image.height,
            bitsPerComponent: 8,
            bytesPerRow: image.width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        context?.draw(
            image,
            in: CGRect(x: 0, y: 0, width: image.width, height: image.height)
        )
        let offset = (y * image.width + x) * 4
        return Array(bytes[offset..<(offset + 4)])
    }

    private func colorDistance(_ lhs: [UInt8], _ rhs: [UInt8]) -> Int {
        zip(lhs, rhs).reduce(0) { result, values in
            result + abs(Int(values.0) - Int(values.1))
        }
    }
}
