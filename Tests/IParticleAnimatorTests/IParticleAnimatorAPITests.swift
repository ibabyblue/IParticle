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

    func testModifierAcceptsBoolAtmosphereActivation() {
        _ = Text("Chat").particleAnimation(.atmosphere(), trigger: true)
    }

    func testInitialTrueAtmosphereStartsWhenGeometryBecomesPositive() {
        let model = IParticleAnimatorModel<Bool>(initialTrigger: true)
        model.observeInitialBool(trigger: true, effect: .atmosphere())
        XCTAssertNil(model.atmospherePlan)

        model.updateCanvasSize(CGSize(width: 320, height: 640))
        XCTAssertNotNil(model.atmospherePlan)
    }

    func testFalseStopsAtmosphereWithoutTouchingTransientPlans() {
        let model = IParticleAnimatorModel<Bool>(initialTrigger: false)
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.observeBool(trigger: true, effect: .atmosphere())
        model.observe(trigger: true, effect: .riseAndBurst())
        model.observe(trigger: false, effect: .riseAndBurst())
        model.observeBool(trigger: false, effect: .atmosphere())

        XCTAssertNil(model.atmospherePlan)
        XCTAssertEqual(model.activePlanCount, 1)
    }

    func testEqualTrueDoesNotReplaceAtmospherePlan() throws {
        let model = activeAtmosphereModel()
        let id = try XCTUnwrap(model.atmospherePlan?.id)

        model.observeBool(trigger: true, effect: .atmosphere())

        XCTAssertEqual(model.atmospherePlan?.id, id)
    }

    func testSizeChangeKeepsAtmosphereSeedButClearsTransientPlans() throws {
        let model = activeAtmosphereModel()
        let seed = try XCTUnwrap(model.atmospherePlan?.seed)
        model.observe(trigger: false, effect: .riseAndBurst())

        model.updateCanvasSize(CGSize(width: 322, height: 640))

        XCTAssertEqual(model.atmospherePlan?.seed, seed)
        XCTAssertEqual(model.activePlanCount, 0)
    }

    func testLifecycleRecoveryRequiresFreshFalseToTrue() {
        let model = activeAtmosphereModel()
        model.setSceneActive(false)
        model.setSceneActive(true)
        XCTAssertNil(model.atmospherePlan)

        model.observeBool(trigger: true, effect: .atmosphere())
        XCTAssertNil(model.atmospherePlan)
        model.observeBool(trigger: false, effect: .atmosphere())
        model.observeBool(trigger: true, effect: .atmosphere())
        XCTAssertNotNil(model.atmospherePlan)
    }

    func testGenericNonBoolAtmosphereIsNoOp() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.updateCanvasSize(CGSize(width: 320, height: 640))

        model.observe(trigger: 1, effect: .atmosphere())

        XCTAssertNil(model.atmospherePlan)
    }

    func testBoolRiseAndBurstRetainsDistinctEventSemantics() {
        let model = IParticleAnimatorModel<Bool>(initialTrigger: false)
        model.updateCanvasSize(CGSize(width: 320, height: 640))

        model.observeBool(trigger: true, effect: .riseAndBurst())

        XCTAssertEqual(model.activePlanCount, 1)
    }

    func testReduceMotionRecoveryAlsoRequiresFreshFalseToTrue() {
        let model = activeAtmosphereModel()
        model.setReduceMotionEnabled(true)
        model.setReduceMotionEnabled(false)
        XCTAssertNil(model.atmospherePlan)

        model.observeBool(trigger: true, effect: .atmosphere())
        XCTAssertNil(model.atmospherePlan)
        model.observeBool(trigger: false, effect: .atmosphere())
        model.observeBool(trigger: true, effect: .atmosphere())
        XCTAssertNotNil(model.atmospherePlan)
    }

    func testRenderableStateIncludesEitherPlanFamily() {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        XCTAssertFalse(model.hasRenderablePlans)
        model.updateCanvasSize(CGSize(width: 320, height: 640))

        model.observe(trigger: 1, effect: .riseAndBurst())

        XCTAssertTrue(model.hasRenderablePlans)
    }

    private func activeAtmosphereModel() -> IParticleAnimatorModel<Bool> {
        let model = IParticleAnimatorModel<Bool>(initialTrigger: false)
        model.updateCanvasSize(CGSize(width: 320, height: 640))
        model.observeBool(trigger: true, effect: .atmosphere())
        return model
    }
}
