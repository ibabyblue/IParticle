import UIKit
import XCTest
@testable import IParticleView

@MainActor
final class IParticleSnowTests: XCTestCase {
    func testTransparentSnowPlaybacksResizeAndStopIndependently() throws {
        let view = IParticleView(frame: .zero, motionAccessibility: MotionEnabled())
        let twinkling = view.play(.twinklingSnow())
        let perspective = view.play(.perspectiveSnow())
        XCTAssertEqual(view.pendingPlaybackIDs, [twinkling.id, perspective.id])
        view.frame.size = CGSize(width: 344, height: 744)
        view.layoutIfNeeded()
        XCTAssertEqual(view.activePlaybackIDs, [twinkling.id, perspective.id])
        let layers = try XCTUnwrap(view.layer.sublayers)
        XCTAssertEqual(layers.count, 2)
        XCTAssertTrue(layers.allSatisfy { !$0.isOpaque && $0.backgroundColor == nil })
        XCTAssertFalse(view.isUserInteractionEnabled)
        view.frame.size.width = 400
        view.layoutIfNeeded()
        XCTAssertEqual(view.activePlaybackIDs, [twinkling.id, perspective.id])
        XCTAssertTrue(layers.allSatisfy { $0.bounds.width == 400 })
        view.stop(twinkling)
        XCTAssertEqual(view.activePlaybackIDs, [perspective.id])
        XCTAssertNil(layers[0].superlayer)
        view.stopAll()
        XCTAssertNil(layers[1].superlayer)
    }

    func testPerspectiveStartsAcrossCanvasAndRenewsSnowAtADistance() {
        let size = CGSize(width: 344, height: 744)
        let field = IParticlePerspectiveSnowField(size: size, seed: 42)
        XCTAssertEqual(field.particles.filter { $0.kind == .snow }.count, 500)
        XCTAssertEqual(field.particles.count, 501)
        XCTAssertEqual(field.particles.filter { $0.kind == .heart }.count, 1)
        XCTAssertTrue(field.particles.contains { $0.depth > 0.95 && $0.y > size.height / 2 })
        let starting = field.particles
        for _ in 0..<60 { field.advance(seconds: 1.0 / 60) }
        XCTAssertTrue(zip(starting, field.particles).contains { $0.depth > 0.9 && $1.depth < 0.3 })
        XCTAssertTrue(zip(starting, field.particles).contains { $0.y < $1.y && $0.depth < $1.depth })
        XCTAssertEqual(field.particles.count, starting.count)
    }

    func testTwinklingConfettiAppearsBetweenSnowOnlyIntervals() {
        XCTAssertEqual(IParticleTwinklingSnowField.confettiOpacity(at: 0), 0)
        XCTAssertEqual(IParticleTwinklingSnowField.confettiOpacity(at: 2.4), 1)
        XCTAssertEqual(IParticleTwinklingSnowField.confettiOpacity(at: 5.5), 0)
        XCTAssertEqual(IParticleTwinklingSnowField.confettiOpacity(at: 5.628 + 2.4), 1)
    }

    func testInwardStarColumnsTwinkleIndependentlyInRenderedFrames() throws {
        let field = IParticleTwinklingSnowField(seed: 42, sprites: .shared)
        // Isolate each star's center on the reference-sized canvas at its crest and trough.
        func brightness(_ x: CGFloat, _ y: CGFloat, frame: Int) throws -> Double {
            var bytes = [UInt8](repeating: 0, count: 5 * 5 * 4)
            let ctx = try XCTUnwrap(CGContext(data: &bytes, width: 5, height: 5, bitsPerComponent: 8,
                                              bytesPerRow: 20, space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            ctx.translateBy(x: 2 - x, y: 2 - y)
            field.draw(in: ctx, size: CGSize(width: 626, height: 1350),
                       elapsed: CGFloat(frame) * 0.067, sprites: .shared)
            return stride(from: 3, to: bytes.count, by: 4).map { Double(bytes[$0]) }.reduce(0, +) / 25
        }
        let rightCrest = try brightness(467, 194, frame: 35)
        let rightTrough = try brightness(467, 197, frame: 40)
        let leftTrough = try brightness(123, 598, frame: 36)
        let leftCrest = try brightness(123, 601, frame: 41)
        XCTAssertGreaterThan(rightCrest - rightTrough, 40)
        XCTAssertGreaterThan(leftCrest - leftTrough, 40)
    }

    private final class MotionEnabled: IParticleMotionAccessibilityProviding {
        let isReduceMotionEnabled = false
    }
}
