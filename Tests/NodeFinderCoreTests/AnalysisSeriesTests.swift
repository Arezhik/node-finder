import XCTest
@testable import NodeFinderCore

final class AnalysisSeriesTests: XCTestCase {
    func testSortsByChargeThenIDAndDropsNilCharge() {
        let steps = [
            step("b", charge: 41, fps: [2800, 2800]),
            step("a", charge: 41, fps: [2700, 2700]),
            step("c", charge: 40, fps: [2600, 2600]),
            step("dropped", charge: nil, fps: [3000, 3000], groupSize: 0.4),
        ]

        let points = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: nil,
            suggestedNodeID: nil
        )

        XCTAssertEqual(points.map(\.id), ["c", "a", "b"])
        XCTAssertEqual(points.map(\.charge), [40, 41, 41] as [Double])
        XCTAssertEqual(points.map(\.value), [2600, 2700, 2800] as [Double?])
        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: steps), 3)
    }

    func testExcludedShotsAreLeftOutOfChartValues() {
        let steps = [
            step(
                "kept",
                charge: 41.5,
                fps: [2700, 2710, 2720],
                excluded: [3000],
                groupSize: 0.5
            )
        ]

        let fps = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        let sd = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .sd,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        let es = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .es,
            calledNodeID: nil,
            suggestedNodeID: nil
        )

        XCTAssertEqual(fps.map(\.value), [2710] as [Double?])
        XCTAssertEqual(sd.map(\.value), [10] as [Double?])
        XCTAssertEqual(es.map(\.value), [20] as [Double?])
    }

    func testAllShotsExcludedYieldsNilVelocityAndSpread() {
        let steps = [
            step("gone", charge: 41, fps: [], excluded: [2700, 2800], groupSize: 0.3)
        ]

        let fps = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: "gone",
            suggestedNodeID: nil
        )
        let es = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .es,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        let group = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .group,
            calledNodeID: nil,
            suggestedNodeID: nil
        )

        XCTAssertEqual(fps, [point("gone", charge: 41, value: nil, segment: 0, isNode: true)])
        XCTAssertEqual(es.map(\.value), [nil])
        XCTAssertEqual(group.map(\.value), [0.3])
        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: steps), 0)
        XCTAssertFalse(AnalysisSeries.metricHasData(points: fps))
        XCTAssertTrue(AnalysisSeries.metricHasData(points: group))
    }

    func testSDIsNilUnderTwoKeptShots() {
        let steps = [
            step("one", charge: 41, fps: [2750], excluded: [2900])
        ]

        let fps = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        let sd = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .sd,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        let es = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .es,
            calledNodeID: nil,
            suggestedNodeID: nil
        )

        XCTAssertEqual(fps.map(\.value), [2750] as [Double?])
        XCTAssertEqual(sd.map(\.value), [nil] as [Double?])
        XCTAssertEqual(es.map(\.value), [0] as [Double?])
        XCTAssertFalse(AnalysisSeries.metricHasData(points: sd))
        XCTAssertTrue(
            AnalysisSeries.ampSDPoints(steps: steps, ampFlagLbf: 40).isEmpty
        )
    }

    func testBlankGroupSizeIsNotPlotted() {
        let steps = [
            step("blank", charge: 41, fps: [2700, 2700], groupSize: nil),
            step("zero", charge: 42, fps: [2700, 2700], groupSize: 0),
        ]

        let points = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .group,
            calledNodeID: nil,
            suggestedNodeID: nil
        )

        XCTAssertEqual(
            points,
            [
                point("blank", charge: 41, value: nil, segment: 0, isNode: false),
                point("zero", charge: 42, value: 0, segment: 1, isNode: false),
            ]
        )
    }

    func testSegmentIncrementsAfterEachMissingValue() {
        let steps = [
            step("a", charge: 40, fps: [2700, 2700], groupSize: 0.5),
            step("b", charge: 41, fps: [], groupSize: nil),
            step("c", charge: 42, fps: [2800], groupSize: 0.2),
            step("d", charge: 43, fps: [2900, 2910], groupSize: nil),
        ]

        let fps = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        XCTAssertEqual(fps.map(\.segment), [0, 0, 1, 1])
        XCTAssertEqual(fps.map(\.value), [2700, nil, 2800, 2905] as [Double?])

        let sd = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .sd,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        XCTAssertEqual(sd.map(\.id), ["a", "b", "c", "d"])
        XCTAssertEqual(sd.map(\.segment), [0, 0, 1, 2])
        XCTAssertNil(sd[1].value)
        XCTAssertNil(sd[2].value)
        XCTAssertNotNil(sd[0].value)
        XCTAssertNotNil(sd[3].value)

        let group = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .group,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        XCTAssertEqual(group.map(\.segment), [0, 0, 1, 1])
        XCTAssertEqual(group.map(\.value), [0.5, nil, 0.2, nil] as [Double?])
    }

    func testIsNodeUsesCalledIDThenSuggestedThenNone() {
        let steps = [
            step("called", charge: 41, fps: [2700, 2700]),
            step("suggested", charge: 42, fps: [2710, 2710]),
            step("other", charge: 43, fps: [2720, 2720]),
        ]

        let called = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: "called",
            suggestedNodeID: "suggested"
        )
        XCTAssertEqual(called.map(\.isNode), [true, false, false])

        let unmatchedCalled = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: "missing",
            suggestedNodeID: "suggested"
        )
        XCTAssertEqual(unmatchedCalled.map(\.isNode), [false, false, false])

        let suggested = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: nil,
            suggestedNodeID: "suggested"
        )
        XCTAssertEqual(suggested.map(\.isNode), [false, true, false])

        let none = AnalysisSeries.ladderPoints(
            steps: steps,
            metric: .fps,
            calledNodeID: nil,
            suggestedNodeID: nil
        )
        XCTAssertEqual(none.map(\.isNode), [false, false, false])
    }

    func testNodeBandUsesCalledChargeWhenItMatches() {
        let steps = flatThenRise()
        let band = AnalysisSeries.nodeBand(
            steps: steps,
            calledNodeCharge: 41.7,
            suggestedNodeCharge: 99
        )

        XCTAssertEqual(
            band,
            NodeBand(firstCharge: 41.4, nodeCharge: 41.7, riseCharge: 42.0)
        )
        XCTAssertEqual(
            AnalysisSeries.nodeBand(
                steps: steps,
                calledNodeCharge: 41.7 + 0.0005,
                suggestedNodeCharge: nil
            ),
            band
        )
        XCTAssertNil(
            AnalysisSeries.nodeBand(
                steps: steps,
                calledNodeCharge: 41.7 + 0.002,
                suggestedNodeCharge: 41.7
            )
        )
    }

    func testNodeBandIsNilWhenCalledChargeMatchesNoNode() {
        let band = AnalysisSeries.nodeBand(
            steps: flatThenRise(),
            calledNodeCharge: 41.4,
            suggestedNodeCharge: 41.7
        )
        XCTAssertNil(band)
    }

    func testNodeBandFallsBackToSuggestedCharge() {
        let band = AnalysisSeries.nodeBand(
            steps: flatThenRise(),
            calledNodeCharge: nil,
            suggestedNodeCharge: 41.7
        )
        XCTAssertEqual(
            band,
            NodeBand(firstCharge: 41.4, nodeCharge: 41.7, riseCharge: 42.0)
        )
    }

    func testNodeBandIsNilWhenRuleFindsNoMatch() {
        let rising = [
            step("a", charge: 41.4, fps: [2700, 2700, 2700]),
            step("b", charge: 41.7, fps: [2720, 2720, 2720]),
            step("c", charge: 42.0, fps: [2740, 2740, 2740]),
        ]
        XCTAssertNil(
            AnalysisSeries.nodeBand(
                steps: rising,
                calledNodeCharge: 41.7,
                suggestedNodeCharge: 41.7
            )
        )
        XCTAssertNil(
            AnalysisSeries.nodeBand(
                steps: [step("only", charge: 41.7, fps: [2700, 2700, 2700])],
                calledNodeCharge: nil,
                suggestedNodeCharge: nil
            )
        )
    }

    func testAmpSDPointsUseMaxPeakAndFlagThreshold() {
        let steps = [
            step("no-sd", charge: 40, fps: [2700], ampPeaks: [80]),
            step("no-peak", charge: 41, fps: [2700, 2700], ampPeaks: []),
            step("nil-charge", charge: nil, fps: [2700, 2700], ampPeaks: [90]),
            step("above", charge: 39, fps: [2700, 2700], ampPeaks: [60, 10]),
            step("at", charge: 42, fps: [2700, 2710], ampPeaks: [40, 50]),
            step("below", charge: 43, fps: [2700, 2700], ampPeaks: [49, 10]),
        ]

        let atFifty = AnalysisSeries.ampSDPoints(steps: steps, ampFlagLbf: 50)
        XCTAssertEqual(atFifty.map(\.id), ["above", "at", "below"])
        XCTAssertEqual(atFifty.map(\.maxAmp), [60, 50, 49] as [Double])
        XCTAssertEqual(atFifty.map(\.flagged), [true, true, false])
        XCTAssertEqual(atFifty.map(\.charge), [39, 42, 43] as [Double])
        XCTAssertEqual(atFifty[0].sd, 0 as Double)
        XCTAssertGreaterThan(atFifty[1].sd, 0)

        let custom = AnalysisSeries.ampSDPoints(steps: steps, ampFlagLbf: 60)
        XCTAssertEqual(custom.map(\.flagged), [true, false, false])

        let abovePeak = AnalysisSeries.ampSDPoints(steps: steps, ampFlagLbf: 61)
        XCTAssertEqual(abovePeak.map(\.flagged), [false, false, false])
    }

    func testHasEnoughToPlotRequiresTwoStepsWithAMean() {
        let none: [AnalysisStepInput] = []
        let one = [step("only", charge: 41, fps: [2700])]
        let nilCharge = [
            step("kept", charge: 41, fps: [2700]),
            step("blank", charge: nil, fps: [2800, 2800]),
        ]
        let oneKept = [
            step("kept", charge: 41, fps: [2700]),
            step("out", charge: 42, fps: [], excluded: [2800]),
        ]
        let two = [
            step("a", charge: 41, fps: [2700]),
            step("b", charge: 42, fps: [2800, 2800]),
        ]

        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: none), 0)
        XCTAssertFalse(AnalysisSeries.hasEnoughToPlot(steps: none))
        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: one), 1)
        XCTAssertFalse(AnalysisSeries.hasEnoughToPlot(steps: one))
        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: nilCharge), 1)
        XCTAssertFalse(AnalysisSeries.hasEnoughToPlot(steps: nilCharge))
        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: oneKept), 1)
        XCTAssertFalse(AnalysisSeries.hasEnoughToPlot(steps: oneKept))
        XCTAssertEqual(AnalysisSeries.plottedStepCount(steps: two), 2)
        XCTAssertTrue(AnalysisSeries.hasEnoughToPlot(steps: two))
    }

    func testMetricHasData() {
        XCTAssertFalse(AnalysisSeries.metricHasData(points: []))
        XCTAssertFalse(
            AnalysisSeries.metricHasData(points: [
                point("a", charge: 41, value: nil, segment: 0, isNode: false)
            ])
        )
        XCTAssertTrue(
            AnalysisSeries.metricHasData(points: [
                point("a", charge: 41, value: nil, segment: 0, isNode: false),
                point("b", charge: 42, value: 2700, segment: 1, isNode: false),
            ])
        )
    }

    func testCaptionQuotesFlatPairAndRise() {
        XCTAssertNil(AnalysisCaption.make(band: nil))
        XCTAssertEqual(
            AnalysisCaption.make(
                band: NodeBand(firstCharge: 41.4, nodeCharge: 41.7, riseCharge: 42.0)
            ),
            "41.4 and 41.7 stay close, then 42.0 rises. That flat is the node."
        )
    }

    private func flatThenRise() -> [AnalysisStepInput] {
        [
            step("low", charge: 41.4, fps: [2700, 2700, 2700]),
            step("node", charge: 41.7, fps: [2700, 2700, 2700]),
            step("rise", charge: 42.0, fps: [2720, 2720, 2720]),
        ]
    }

    private func step(
        _ id: String,
        charge: Double?,
        fps: [Double],
        excluded: [Double] = [],
        groupSize: Double? = nil,
        ampPeaks: [Double] = []
    ) -> AnalysisStepInput {
        let shots = fps.map { ShotSample(fps: $0) }
            + excluded.map { ShotSample(fps: $0, isExcluded: true) }
        return AnalysisStepInput(
            id: id,
            charge: charge,
            shots: shots,
            groupSize: groupSize,
            ampPeaks: ampPeaks
        )
    }

    private func point(
        _ id: String,
        charge: Double,
        value: Double?,
        segment: Int,
        isNode: Bool
    ) -> LadderChartPoint {
        LadderChartPoint(id: id, charge: charge, value: value, segment: segment, isNode: isNode)
    }
}
