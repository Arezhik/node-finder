import XCTest
@testable import NodeFinderCore

final class NodeRuleTests: XCTestCase {
    func testFlatPairThenRiseReturnsSecondCharge() {
        let result = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2805, count: 5),
            step(43.6, fps: 2820, count: 5),
        ])
        XCTAssertEqual(result.matches.count, 1)
        let match = result.matches[0]
        XCTAssertEqual(match.nodeCharge, 43.3)
        XCTAssertEqual(match.firstCharge, 43.0)
        XCTAssertEqual(match.riseCharge, 43.6)
        XCTAssertEqual(match.flatPairMeans.first, 2800)
        XCTAssertEqual(match.flatPairMeans.second, 2805)
        XCTAssertEqual(match.riseMean, 2820)
        XCTAssertEqual(result.suggestion, match)
    }

    func testFlatBoundaryIsInclusive() {
        let exact = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2810, count: 5),
            step(43.6, fps: 2830, count: 5),
        ])
        XCTAssertEqual(exact.matches.map(\.nodeCharge), [43.3])

        let over = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2810.1, count: 5),
            step(43.6, fps: 2830, count: 5),
        ])
        XCTAssertTrue(over.matches.isEmpty)
        XCTAssertNil(over.suggestion)
    }

    func testRiseBoundaryIsStrict() {
        let exact = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2800, count: 5),
            step(43.6, fps: 2810, count: 5),
        ])
        XCTAssertTrue(exact.matches.isEmpty)

        let over = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2800, count: 5),
            step(43.6, fps: 2810.1, count: 5),
        ])
        XCTAssertEqual(over.matches.map(\.nodeCharge), [43.3])
        XCTAssertEqual(over.suggestion?.riseMean, 2810.1)
    }

    func testSteadyFifteenFPSTrendIsRejected() {
        let result = evaluateNodeRule(steps: [
            step(42.0, fps: 2800, count: 5),
            step(42.3, fps: 2815, count: 5),
            step(42.6, fps: 2830, count: 5),
            step(42.9, fps: 2845, count: 5),
        ])
        XCTAssertTrue(result.matches.isEmpty)
        XCTAssertNil(result.suggestion)
    }

    func testGentleEightFPSTrendIsRejected() {
        // 2800, 2808, 2816, 2824. Each pair is flat (8 <= 10) but the next step
        // never rises more than 10 above the higher mean of the pair.
        let result = evaluateNodeRule(steps: [
            step(42.0, fps: 2800, count: 5),
            step(42.3, fps: 2808, count: 5),
            step(42.6, fps: 2816, count: 5),
            step(42.9, fps: 2824, count: 5),
        ])
        XCTAssertTrue(result.matches.isEmpty)
        XCTAssertNil(result.suggestion)
    }

    func testFlatWithNoRise() {
        let result = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2805, count: 5),
            step(43.6, fps: 2808, count: 5),
        ])
        XCTAssertTrue(result.matches.isEmpty)
    }

    func testRiseBeforeFlat() {
        let result = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2820, count: 5),
            step(43.6, fps: 2825, count: 5),
        ])
        XCTAssertTrue(result.matches.isEmpty)
    }

    func testUnsortedInputIsSortedFirst() {
        let result = evaluateNodeRule(steps: [
            step(43.6, fps: 2820, count: 5),
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2804, count: 5),
        ])
        XCTAssertEqual(result.matches.map(\.nodeCharge), [43.3])
        XCTAssertEqual(result.suggestion?.firstCharge, 43.0)
        XCTAssertEqual(result.suggestion?.riseCharge, 43.6)
    }

    func testExcludedColdBoreLeavingFourShotsStillQualifies() {
        // Five readings, one cold-bore the shooter excluded. Four remain, which
        // meets the default of 3. The excluded 2600 does not pull the mean.
        let coldBore = ChargeStep(charge: 43.0, shots: [
            ShotSample(fps: 2800),
            ShotSample(fps: 2800),
            ShotSample(fps: 2800),
            ShotSample(fps: 2800),
            ShotSample(fps: 2600, isExcluded: true),
        ])
        let result = evaluateNodeRule(steps: [
            coldBore,
            step(43.3, fps: 2806, count: 5),
            step(43.6, fps: 2825, count: 5),
        ])
        XCTAssertEqual(result.matches.map(\.nodeCharge), [43.3])
        XCTAssertEqual(result.suggestion?.flatPairMeans.first, 2800)
    }

    func testTwoIncludedShotsAreSkippedAndBreakAdjacency() {
        // Charge 2 has only two included shots, so it does not qualify and the
        // ladder is not compressed. Charges 1, 3, and 4 are not a consecutive window.
        let result = evaluateNodeRule(steps: [
            step(1, fps: 2800, count: 5),
            step(2, fps: 2800, count: 2),
            step(3, fps: 2800, count: 5),
            step(4, fps: 2900, count: 5),
        ])
        XCTAssertTrue(result.matches.isEmpty)
        XCTAssertNil(result.suggestion)
    }

    func testTwoMatchesSuggestsLowestCharge() {
        let result = evaluateNodeRule(steps: [
            step(41.0, fps: 2800, count: 5),
            step(41.3, fps: 2805, count: 5),
            step(41.6, fps: 2820, count: 5),
            step(41.9, fps: 2822, count: 5),
            step(42.2, fps: 2840, count: 5),
        ])
        XCTAssertEqual(result.matches.map(\.nodeCharge), [41.3, 41.9])
        XCTAssertEqual(result.suggestion?.nodeCharge, 41.3)
    }

    func testFewerThanThreeSteps() {
        XCTAssertTrue(evaluateNodeRule(steps: []).matches.isEmpty)
        XCTAssertTrue(evaluateNodeRule(steps: [step(43.0, fps: 2800, count: 5)]).matches.isEmpty)
        let two = evaluateNodeRule(steps: [
            step(43.0, fps: 2800, count: 5),
            step(43.3, fps: 2800, count: 5),
        ])
        XCTAssertTrue(two.matches.isEmpty)
        XCTAssertNil(two.suggestion)
    }

    func testCustomSettings() {
        let steps = [
            step(43.0, fps: 2800, count: 4),
            step(43.3, fps: 2808, count: 4),
            step(43.6, fps: 2824, count: 4),
        ]
        let defaults = evaluateNodeRule(steps: steps)
        XCTAssertEqual(defaults.matches.map(\.nodeCharge), [43.3])

        let tighterFlat = evaluateNodeRule(
            steps: steps,
            settings: NodeRuleSettings(flatWithinFPS: 5)
        )
        XCTAssertTrue(tighterFlat.matches.isEmpty)

        let higherRise = evaluateNodeRule(
            steps: steps,
            settings: NodeRuleSettings(riseOverFPS: 20)
        )
        XCTAssertTrue(higherRise.matches.isEmpty)

        let fiveShotMinimum = evaluateNodeRule(
            steps: steps,
            settings: NodeRuleSettings(minShots: 5)
        )
        XCTAssertTrue(fiveShotMinimum.matches.isEmpty)
    }

    private func step(_ charge: Double, fps: Double, count: Int) -> ChargeStep {
        ChargeStep(
            charge: charge,
            shots: (0..<count).map { _ in ShotSample(fps: fps) }
        )
    }
}
