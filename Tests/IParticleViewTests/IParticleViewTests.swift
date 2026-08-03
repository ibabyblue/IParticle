import QuartzCore
import UIKit
import XCTest
@testable import IParticleView

@MainActor
final class IParticleViewTests: XCTestCase {
    func testPlayCreatesEmitterAfterLaunch() async throws {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        _ = mounted.view.play(
            .riseAndBurst(.init(launchDurationRange: 0.1...0.1))
        )

        try await Task.sleep(nanoseconds: 180_000_000)

        XCTAssertEqual(mounted.view.activePlaybackCount, 1)
        XCTAssertTrue(mounted.view.containsEmitterPlayback)
    }

    func testStopIsIdempotentAndLeavesOtherPlaybackRunning() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        let first = mounted.view.play(.riseAndBurst())
        _ = mounted.view.play(.riseAndBurst())

        mounted.view.stop(first)
        mounted.view.stop(first)

        XCTAssertEqual(mounted.view.activePlaybackCount, 1)
    }

    func testStopAllRemovesEveryPlayback() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        _ = mounted.view.play(.riseAndBurst())
        _ = mounted.view.play(.riseAndBurst())

        mounted.view.stopAll()

        XCTAssertEqual(mounted.view.activePlaybackCount, 0)
    }

    func testReduceMotionMakesPlaybackANoOp() {
        let motion = IParticleMotionAccessibilityStub(isReduceMotionEnabled: true)
        let view = IParticleView(motionAccessibility: motion)
        view.frame = CGRect(x: 0, y: 0, width: 320, height: 640)

        _ = view.play(.riseAndBurst())

        XCTAssertEqual(view.activePlaybackCount, 0)
        XCTAssertEqual(view.pendingPlaybackCount, 0)
    }

    func testZeroBoundsRequestsFlushInOrder() {
        let view = IParticleView(
            motionAccessibility: IParticleMotionAccessibilityStub()
        )
        let first = view.play(.riseAndBurst(.init(burstParticleCountRange: 21...21)))
        let second = view.play(.riseAndBurst(.init(burstParticleCountRange: 29...29)))
        XCTAssertEqual(view.pendingPlaybackIDs, [first.id, second.id])

        view.frame = CGRect(x: 0, y: 0, width: 320, height: 640)
        view.layoutIfNeeded()

        XCTAssertEqual(view.pendingPlaybackCount, 0)
        XCTAssertEqual(view.activePlaybackIDs, [first.id, second.id])
    }

    func testMaterialSizeChangeClearsActiveEffects() {
        let view = IParticleView(
            frame: CGRect(x: 0, y: 0, width: 320, height: 640),
            motionAccessibility: IParticleMotionAccessibilityStub()
        )
        _ = view.play(.riseAndBurst())

        view.frame.size.width = 322
        view.layoutIfNeeded()

        XCTAssertEqual(view.activePlaybackCount, 0)
    }

    func testLeavingWindowClearsActiveEffects() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        _ = mounted.view.play(.riseAndBurst())

        mounted.view.removeFromSuperview()

        XCTAssertEqual(mounted.view.activePlaybackCount, 0)
    }

    func testEmitterUsesThreeConfiguredCellRoles() {
        let recipe = fixtureRecipe(particleCount: 24)
        let renderer = IParticleRiseAndBurstRenderer()
        let emitter = renderer.makeEmitterLayer(recipe: recipe)

        XCTAssertEqual(emitter.emitterShape, .point)
        XCTAssertEqual(emitter.emitterMode, .points)
        XCTAssertEqual(emitter.emitterCells?.count, 3)
        XCTAssertEqual(emitter.emitterCells?[0].emissionRange, .pi * 2)
        XCTAssertEqual(emitter.emitterCells?[0].yAcceleration, 240)
        XCTAssertLessThan(emitter.emitterCells?[0].alphaSpeed ?? 0, 0)
    }

    func testDefaultLaunchUsesVisiblyCurvedPath() throws {
        let recipe = fixtureRecipe(particleCount: 24)
        let renderer = IParticleRiseAndBurstRenderer()
        let host = CALayer()
        host.bounds = CGRect(x: 0, y: 0, width: 320, height: 640)
        let record = renderer.start(
            playback: IParticlePlayback(),
            recipe: recipe,
            in: host,
            completion: { _ in }
        )
        defer { record.cancel() }

        let launchLayer = try XCTUnwrap(record.containerLayer.sublayers?.first)
        let group = try XCTUnwrap(
            launchLayer.animation(forKey: "IParticle.launch") as? CAAnimationGroup
        )
        let position = try XCTUnwrap(
            group.animations?.compactMap { $0 as? CAKeyframeAnimation }.first
        )
        let path = try XCTUnwrap(position.path)

        XCTAssertGreaterThan(path.boundingBoxOfPath.width, 20)
    }

    func testLaunchDoesNotContainScaleAnimation() throws {
        let recipe = fixtureRecipe(particleCount: 24)
        let renderer = IParticleRiseAndBurstRenderer()
        let host = CALayer()
        host.bounds = CGRect(x: 0, y: 0, width: 320, height: 640)
        let record = renderer.start(
            playback: IParticlePlayback(),
            recipe: recipe,
            in: host,
            completion: { _ in }
        )
        defer { record.cancel() }

        let launchLayer = try XCTUnwrap(record.containerLayer.sublayers?.first)
        let group = try XCTUnwrap(
            launchLayer.animation(forKey: "IParticle.launch") as? CAAnimationGroup
        )

        XCTAssertFalse(
            group.animations?.contains { $0.value(forKeyPath: "keyPath") as? String == "transform.scale" } ?? true
        )
    }

    func testDefaultLaunchUsesFastEntryEaseOutTiming() throws {
        let recipe = fixtureRecipe(particleCount: 24)
        let renderer = IParticleRiseAndBurstRenderer()
        let host = CALayer()
        host.bounds = CGRect(x: 0, y: 0, width: 320, height: 640)
        let record = renderer.start(
            playback: IParticlePlayback(),
            recipe: recipe,
            in: host,
            completion: { _ in }
        )
        defer { record.cancel() }

        let launchLayer = try XCTUnwrap(record.containerLayer.sublayers?.first)
        let group = try XCTUnwrap(
            launchLayer.animation(forKey: "IParticle.launch") as? CAAnimationGroup
        )
        let position = try XCTUnwrap(
            group.animations?.compactMap { $0 as? CAKeyframeAnimation }.first
        )
        let timing = try XCTUnwrap(position.timingFunction)
        var controlPoint = [Float](repeating: 0, count: 2)
        timing.getControlPoint(at: 1, values: &controlPoint)

        XCTAssertEqual(controlPoint[0], 0, accuracy: 0.001)
        XCTAssertEqual(controlPoint[1], 0, accuracy: 0.001)
    }

    func testBurstAddsOnlyEmitterWithoutCircularFlash() async throws {
        let recipe = fixtureRecipe(
            particleCount: 24,
            launchDurationRange: 0.1...0.1
        )
        let renderer = IParticleRiseAndBurstRenderer()
        let host = CALayer()
        host.bounds = CGRect(x: 0, y: 0, width: 320, height: 640)
        let record = renderer.start(
            playback: IParticlePlayback(),
            recipe: recipe,
            in: host,
            completion: { _ in }
        )
        defer { record.cancel() }

        try await Task.sleep(nanoseconds: 180_000_000)

        let burstLayers = record.containerLayer.sublayers ?? []
        XCTAssertEqual(burstLayers.count, 1)
        XCTAssertTrue(burstLayers[0] is CAEmitterLayer)
        XCTAssertFalse(burstLayers.contains { $0 is CAShapeLayer })
    }

    func testAtmospherePlaybackRunsUntilStopped() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        let playback = mounted.view.play(.atmosphere())

        XCTAssertEqual(mounted.view.activePlaybackIDs, [playback.id])
        mounted.view.stop(playback)
        XCTAssertTrue(mounted.view.activePlaybackIDs.isEmpty)
    }

    func testResizeRebuildsAtmosphereWithoutChangingPlaybackIdentity() throws {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        let playback = mounted.view.play(.atmosphere())

        mounted.view.frame.size.width = 322
        mounted.view.layoutIfNeeded()

        XCTAssertEqual(mounted.view.activePlaybackIDs, [playback.id])
        let container = try XCTUnwrap(mounted.view.layer.sublayers?.last)
        XCTAssertEqual(container.bounds.width, 322, accuracy: 0.001)
    }

    func testResizeCancelsTransientButRetainsAtmosphere() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        let atmosphere = mounted.view.play(.atmosphere())
        _ = mounted.view.play(.riseAndBurst())

        mounted.view.frame.size.width = 322
        mounted.view.layoutIfNeeded()

        XCTAssertEqual(mounted.view.activePlaybackIDs, [atmosphere.id])
    }

    func testAtmosphereDoesNotEnableInteractionOrInstallGestures() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        _ = mounted.view.play(.atmosphere())

        XCTAssertFalse(mounted.view.isUserInteractionEnabled)
        XCTAssertTrue(mounted.view.gestureRecognizers?.isEmpty ?? true)
    }

    func testTwoAtmospheresRemainIndependent() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        let first = mounted.view.play(.atmosphere())
        let second = mounted.view.play(.atmosphere())

        XCTAssertEqual(mounted.view.activePlaybackIDs, [first.id, second.id])
        mounted.view.stop(first)
        XCTAssertEqual(mounted.view.activePlaybackIDs, [second.id])
    }

    func testStopAllClearsEveryAtmosphere() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        _ = mounted.view.play(.atmosphere())
        _ = mounted.view.play(.atmosphere())

        mounted.view.stopAll()

        XCTAssertTrue(mounted.view.activePlaybackIDs.isEmpty)
        XCTAssertTrue(mounted.view.pendingPlaybackIDs.isEmpty)
    }

    func testZeroBoundsQueuesAtmosphereUntilLayout() {
        let view = IParticleView(
            motionAccessibility: IParticleMotionAccessibilityStub()
        )
        let playback = view.play(.atmosphere())
        XCTAssertEqual(view.pendingPlaybackIDs, [playback.id])

        view.frame = CGRect(x: 0, y: 0, width: 320, height: 640)
        view.layoutIfNeeded()

        XCTAssertTrue(view.pendingPlaybackIDs.isEmpty)
        XCTAssertEqual(view.activePlaybackIDs, [playback.id])
    }

    func testLeavingWindowClearsAtmosphere() {
        let mounted = makeMountedView(size: CGSize(width: 320, height: 640))
        _ = mounted.view.play(.atmosphere())

        mounted.view.removeFromSuperview()

        XCTAssertTrue(mounted.view.activePlaybackIDs.isEmpty)
        XCTAssertTrue(mounted.view.pendingPlaybackIDs.isEmpty)
    }

    func testReduceMotionPreventsAtmospherePlayback() {
        let motion = IParticleMotionAccessibilityStub(isReduceMotionEnabled: true)
        let view = IParticleView(
            frame: CGRect(x: 0, y: 0, width: 320, height: 640),
            motionAccessibility: motion
        )

        _ = view.play(.atmosphere())

        XCTAssertTrue(view.activePlaybackIDs.isEmpty)
        XCTAssertTrue(view.pendingPlaybackIDs.isEmpty)
    }

    func testDisablingReduceMotionDoesNotRecreateAtmosphere() {
        let motion = IParticleMotionAccessibilityStub()
        let view = IParticleView(
            frame: CGRect(x: 0, y: 0, width: 320, height: 640),
            motionAccessibility: motion
        )
        _ = view.play(.atmosphere())

        motion.isReduceMotionEnabled = true
        NotificationCenter.default.post(
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
        motion.isReduceMotionEnabled = false
        NotificationCenter.default.post(
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )

        XCTAssertTrue(view.activePlaybackIDs.isEmpty)
        XCTAssertTrue(view.pendingPlaybackIDs.isEmpty)
    }

    private func makeMountedView(size: CGSize) -> (window: UIWindow, view: IParticleView) {
        let window = UIWindow(frame: CGRect(origin: .zero, size: size))
        let view = IParticleView(
            frame: window.bounds,
            motionAccessibility: IParticleMotionAccessibilityStub()
        )
        window.addSubview(view)
        window.isHidden = false
        view.layoutIfNeeded()
        return (window, view)
    }

    private func fixtureRecipe(
        particleCount: Int,
        launchDurationRange: ClosedRange<TimeInterval>? = nil
    ) -> IParticleEmitterRecipe {
        var random = IParticleFixedRandomSource(value: 0.5)
        return IParticleEmitterRecipe.make(
            configuration: IParticleRiseAndBurstConfiguration(
                launchDurationRange: launchDurationRange ?? (0.6...0.9),
                burstParticleCountRange: particleCount...particleCount
            ).resolved,
            canvasSize: CGSize(width: 320, height: 640),
            random: &random
        )
    }
}

private final class IParticleMotionAccessibilityStub: IParticleMotionAccessibilityProviding {
    var isReduceMotionEnabled: Bool

    init(isReduceMotionEnabled: Bool = false) {
        self.isReduceMotionEnabled = isReduceMotionEnabled
    }
}

private struct IParticleFixedRandomSource: IParticleRandomSource {
    let value: CGFloat

    mutating func nextUnitInterval() -> CGFloat { value }
}
