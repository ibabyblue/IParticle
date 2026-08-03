import XCTest
@testable import IParticleAnimator

final class IParticleAtmosphereActivationLedgerTests: XCTestCase {
    func testInitialTrueStartsAndInitialFalseDoesNothing() {
        var active = IParticleAtmosphereActivationLedger()
        XCTAssertEqual(active.observe(true), .start)

        var inactive = IParticleAtmosphereActivationLedger()
        XCTAssertEqual(inactive.observe(false), .none)
    }

    func testTransitionsAndEqualValuesAreIdempotent() {
        var ledger = IParticleAtmosphereActivationLedger()
        XCTAssertEqual(ledger.observe(false), .none)
        XCTAssertEqual(ledger.observe(true), .start)
        XCTAssertEqual(ledger.observe(true), .none)
        XCTAssertEqual(ledger.observe(false), .stop)
    }

    func testLifecycleInvalidationRequiresFreshFalseToTrue() {
        var ledger = IParticleAtmosphereActivationLedger()
        XCTAssertEqual(ledger.observe(true), .start)
        ledger.invalidateActiveValue()
        XCTAssertEqual(ledger.observe(true), .none)
        XCTAssertEqual(ledger.observe(false), .none)
        XCTAssertEqual(ledger.observe(true), .start)
    }
}
