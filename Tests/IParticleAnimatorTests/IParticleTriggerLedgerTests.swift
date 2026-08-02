import XCTest
@testable import IParticleAnimator

final class IParticleTriggerLedgerTests: XCTestCase {
    func testFirstObservationDoesNotPlay() {
        var ledger = IParticleTriggerLedger<Int>()
        XCTAssertFalse(ledger.observe(1))
    }

    func testEqualObservationDoesNotReplay() {
        var ledger = IParticleTriggerLedger<Int>()
        _ = ledger.observe(1)
        XCTAssertFalse(ledger.observe(1))
    }

    func testEveryDistinctObservationRequestsOnePlayback() {
        var ledger = IParticleTriggerLedger<Int>()
        _ = ledger.observe(1)
        XCTAssertTrue(ledger.observe(2))
        XCTAssertTrue(ledger.observe(3))
    }
}
