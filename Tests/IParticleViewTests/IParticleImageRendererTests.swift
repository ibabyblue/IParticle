import UIKit
import XCTest
@testable import IParticleView

final class IParticleImageRendererTests: XCTestCase {
    func testBuiltInShapesRenderVisiblePixels() throws {
        let renderer = IParticleImageRenderer()

        for shape in [IParticleShape.heart, .circle, .star] {
            let image = renderer.image(
                for: shape,
                fallback: .circle,
                color: .rose,
                size: 24
            )

            XCTAssertEqual(image.size, CGSize(width: 24, height: 24))
            XCTAssertGreaterThan(try alphaPixelCount(in: image), 0)
        }
    }

    func testValidSymbolRendersVisiblePixels() throws {
        let image = IParticleImageRenderer().image(
            for: .systemSymbol(name: "sparkles"),
            fallback: .circle,
            color: .pink,
            size: 24
        )

        XCTAssertGreaterThan(try alphaPixelCount(in: image), 0)
    }

    func testInvalidSymbolUsesCircleFallback() throws {
        let renderer = IParticleImageRenderer()
        let invalid = renderer.image(
            for: .systemSymbol(name: "iparticle.invalid.symbol"),
            fallback: .circle,
            color: .purple,
            size: 24
        )
        let circle = renderer.image(
            for: .circle,
            fallback: .heart,
            color: .purple,
            size: 24
        )

        XCTAssertEqual(invalid.pngData(), circle.pngData())
        XCTAssertGreaterThan(try alphaPixelCount(in: invalid), 0)
    }

    private func alphaPixelCount(in image: UIImage) throws -> Int {
        let cgImage = try XCTUnwrap(image.cgImage)
        let width = cgImage.width
        let height = cgImage.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(
            CGContext(
                data: &bytes,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        )
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return stride(from: 3, to: bytes.count, by: 4).reduce(into: 0) {
            if bytes[$1] > 0 { $0 += 1 }
        }
    }
}
