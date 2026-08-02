import SwiftUI
import XCTest
@testable import IParticleAnimator

@MainActor
final class IParticleAnimatorAPITests: XCTestCase {
    func testModifierAcceptsGenericEquatableTrigger() {
        _ = Text("Chat")
            .particleAnimation(.riseAndBurst(), trigger: UUID())
    }

    func testModelAddsPlanOnlyAfterPostInitialChange() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 1)
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.observe(trigger: 1, effect: .riseAndBurst())
        XCTAssertEqual(model.activePlanCount, 0)

        model.observe(trigger: 2, effect: .riseAndBurst())
        XCTAssertEqual(model.activePlanCount, 1)
    }

    func testZeroSizeEventsRetainOrderAndFlushOnce() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.observe(
            trigger: 1,
            effect: .riseAndBurst(.init(burstParticleCountRange: 11...11))
        )
        model.observe(
            trigger: 2,
            effect: .riseAndBurst(.init(burstParticleCountRange: 19...19))
        )
        XCTAssertEqual(model.pendingEffectCount, 2)

        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.updateCanvasSize(CGSize(width: 320, height: 640))

        XCTAssertEqual(model.pendingEffectCount, 0)
        XCTAssertEqual(model.activeParticleCounts, [11, 19])
    }

    func testMaterialSizeChangeClearsPlansAndExpiryTasks() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.observe(trigger: 1, effect: .riseAndBurst())
        XCTAssertEqual(model.activePlanCount, 1)
        XCTAssertEqual(model.expiryTaskCount, 1)

        model.updateCanvasSize(CGSize(width: 322, height: 640))

        XCTAssertEqual(model.activePlanCount, 0)
        XCTAssertEqual(model.expiryTaskCount, 0)
    }

    func testClearCancelsPendingAndActiveState() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.observe(trigger: 1, effect: .riseAndBurst())
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.observe(trigger: 2, effect: .riseAndBurst())

        model.clear()

        XCTAssertEqual(model.pendingEffectCount, 0)
        XCTAssertEqual(model.activePlanCount, 0)
        XCTAssertEqual(model.expiryTaskCount, 0)
    }

    func testDisablingReduceMotionDoesNotResumeWhileSceneIsInactive() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.setSceneActive(false)
        model.setReduceMotionEnabled(true)

        model.setReduceMotionEnabled(false)
        model.observe(trigger: 1, effect: .riseAndBurst())

        XCTAssertTrue(model.isPaused)
        XCTAssertEqual(model.activePlanCount, 0)
    }

    func testGeometryChangeDoesNotClearLifecyclePause() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.setReduceMotionEnabled(true)

        model.updateCanvasSize(CGSize(width: 322, height: 640))

        XCTAssertTrue(model.isPaused)
    }
}
