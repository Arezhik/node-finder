import XCTest
@testable import NodeFinderCore

final class AnalysisCopyTests: XCTestCase {
    func testCopyTable() {
        XCTAssertEqual(AnalysisCopy.sidebarRow, "Analysis")
        XCTAssertEqual(AnalysisCopy.headerTitle, "Analysis")
        XCTAssertEqual(AnalysisCopy.segmentFPS, "FPS")
        XCTAssertEqual(AnalysisCopy.segmentSD, "SD")
        XCTAssertEqual(AnalysisCopy.segmentES, "ES")
        XCTAssertEqual(AnalysisCopy.segmentGroup, "Group")
        XCTAssertEqual(AnalysisCopy.cardTitle(metric: .fps), "FPS by charge")
        XCTAssertEqual(AnalysisCopy.cardTitle(metric: .sd), "SD by charge")
        XCTAssertEqual(AnalysisCopy.cardTitle(metric: .es), "ES by charge")
        XCTAssertEqual(AnalysisCopy.cardTitle(metric: .group), "Group by charge")
        XCTAssertEqual(AnalysisCopy.ladderCardLabel, "Latest ladder")
        XCTAssertEqual(AnalysisCopy.axisCharge, "Charge (gr)")
        XCTAssertEqual(AnalysisCopy.axisFPS, "FPS")
        XCTAssertEqual(AnalysisCopy.axisSD, "SD (fps)")
        XCTAssertEqual(AnalysisCopy.axisES, "ES (fps)")
        XCTAssertEqual(AnalysisCopy.axisGroup, "Group (in)")
        XCTAssertEqual(AnalysisCopy.axisOffLands, "Off lands (in)")
        XCTAssertEqual(AnalysisCopy.axisAMP, "AMP peak (lbf)")
        XCTAssertEqual(AnalysisCopy.yAxisTitle(metric: .fps), "FPS")
        XCTAssertEqual(AnalysisCopy.yAxisTitle(metric: .sd), "SD (fps)")
        XCTAssertEqual(AnalysisCopy.yAxisTitle(metric: .es), "ES (fps)")
        XCTAssertEqual(AnalysisCopy.yAxisTitle(metric: .group), "Group (in)")
        XCTAssertEqual(AnalysisCopy.flatBandLabel, "FLAT")
        XCTAssertEqual(AnalysisCopy.nodeAnnotation, "Node")
        XCTAssertEqual(AnalysisCopy.suggestedNodeAnnotation, "Suggested node")
        XCTAssertEqual(AnalysisCopy.nodeAnnotation(isCalled: true), "Node")
        XCTAssertEqual(AnalysisCopy.nodeAnnotation(isCalled: false), "Suggested node")
        XCTAssertEqual(
            AnalysisCopy.captionRise(first: "41.5", node: "41.7", rise: "41.9"),
            "41.5 and 41.7 stay close, then 41.9 rises. That flat is the node."
        )
        XCTAssertEqual(
            AnalysisCopy.captionNoRise(first: "41.5", node: "41.7"),
            "41.5 and 41.7 stay close. That flat is the node."
        )
        XCTAssertEqual(AnalysisCopy.captionNoNode, "No flat spot found in this ladder yet.")
        XCTAssertEqual(
            AnalysisCopy.captionOtherMetrics,
            "Same ladder, other yardstick. The FPS rule is what calls the node."
        )
        XCTAssertEqual(AnalysisCopy.captionHint, "Click a point to open the load.")
        XCTAssertEqual(AnalysisCopy.seatingTitle, "Seating depth")
        XCTAssertEqual(AnalysisCopy.seatingLabel, "Group by off lands")
        XCTAssertEqual(AnalysisCopy.ampTitle, "AMP force and SD")
        XCTAssertEqual(AnalysisCopy.ampLabel, "Highest case peak per load")
        XCTAssertEqual(AnalysisCopy.flagLine(lbf: 80), "Flag 80 lbf")
        XCTAssertEqual(AnalysisCopy.legendLoad, "Load")
        XCTAssertEqual(AnalysisCopy.legendFlagged(lbf: 80), "Flagged: peak at or above 80 lbf")
        XCTAssertEqual(AnalysisCopy.emptyTitle, "Not enough to plot")
        XCTAssertEqual(AnalysisCopy.emptySeating, "No seating depth test is logged for this cartridge.")
        XCTAssertEqual(AnalysisCopy.emptyGroup, "No group sizes are logged in this ladder.")
        XCTAssertEqual(AnalysisCopy.emptySD, "Each charge needs at least two shots for SD.")
        XCTAssertEqual(AnalysisCopy.emptyShots, "No shots are kept in this ladder.")
        XCTAssertEqual(AnalysisCopy.emptyAMP, "No AMP peaks are logged in this ladder.")
        XCTAssertEqual(AnalysisCopy.pageNoCartridgeTitle, "Choose a Cartridge")
        XCTAssertEqual(
            AnalysisCopy.pageNoCartridgeLine,
            "Select a cartridge in the sidebar to see its charts."
        )
        XCTAssertEqual(AnalysisCopy.pageNoLadderTitle, "Not enough to plot")
        XCTAssertEqual(
            AnalysisCopy.pageNoLadderLine,
            "Log a charge ladder to compare FPS, SD and AMP force for this cartridge."
        )
        XCTAssertEqual(
            AnalysisCopy.tooFewStepsLine(plottableCount: 0),
            "Log shots for at least two charges to draw the charts. This ladder has 0."
        )
        XCTAssertEqual(
            AnalysisCopy.tooFewStepsLine(plottableCount: 1),
            "Log shots for at least two charges to draw the charts. This ladder has 1."
        )
        XCTAssertEqual(AnalysisCopy.inspectorEmptyTitle, "No Load Selected")
        XCTAssertEqual(AnalysisCopy.inspectorEmptyLine, "Click a point in a chart to see that load.")
        XCTAssertEqual(AnalysisCopy.nounGroupSize, "group size")
        XCTAssertEqual(AnalysisCopy.nounSD, "SD")
        XCTAssertEqual(AnalysisCopy.nounKeptShots, "kept shots")
        XCTAssertEqual(AnalysisCopy.nounAMPPeak, "AMP peak")
        XCTAssertEqual(AnalysisCopy.skippedNoun(metric: .group), "group size")
        XCTAssertEqual(AnalysisCopy.skippedNoun(metric: .sd), "SD")
        XCTAssertEqual(AnalysisCopy.skippedNoun(metric: .fps), "kept shots")
        XCTAssertEqual(AnalysisCopy.skippedNoun(metric: .es), "kept shots")
    }

    func testHeaderMetaAndSkippedNotes() {
        XCTAssertEqual(
            AnalysisCopy.headerMeta(date: "Dec 12, 2026", distance: "100 yd", charges: 6),
            "Latest ladder \u{00B7} Dec 12, 2026 \u{00B7} 100 yd \u{00B7} 6 charges"
        )
        XCTAssertEqual(
            AnalysisCopy.headerMeta(date: "Dec 12, 2026", distance: "100 yd", charges: 1),
            "Latest ladder \u{00B7} Dec 12, 2026 \u{00B7} 100 yd \u{00B7} 1 charge"
        )
        XCTAssertEqual(
            AnalysisCopy.skippedOne(charge: "41.3", noun: AnalysisCopy.nounGroupSize),
            "41.3 gr has no group size and is not plotted."
        )
        XCTAssertEqual(
            AnalysisCopy.skippedMany(count: 2, noun: AnalysisCopy.nounGroupSize),
            "2 charges have no group size and are not plotted."
        )
        XCTAssertEqual(
            AnalysisCopy.skippedOne(charge: "41.3", noun: AnalysisCopy.nounSD),
            "41.3 gr has no SD and is not plotted."
        )
        XCTAssertEqual(
            AnalysisCopy.skippedMany(count: 3, noun: AnalysisCopy.nounKeptShots),
            "3 charges have no kept shots and are not plotted."
        )
        XCTAssertEqual(
            AnalysisCopy.skippedOne(charge: "41.9", noun: AnalysisCopy.nounAMPPeak),
            "41.9 gr has no AMP peak and is not plotted."
        )
    }

    func testVoiceOver() {
        XCTAssertEqual(
            AnalysisCopy.ladderPointVoiceOver(
                charge: 41.7,
                metric: .fps,
                value: 2789,
                isNode: true,
                isSuggestedNode: false,
                inFlatPair: true,
                isSelected: true
            ),
            "41.7 grains, 2789 feet per second, node, flat pair, selected"
        )
        XCTAssertEqual(
            AnalysisCopy.ladderPointVoiceOver(
                charge: 41.7,
                metric: .fps,
                value: 2789,
                isNode: true,
                isSuggestedNode: true,
                inFlatPair: false,
                isSelected: false
            ),
            "41.7 grains, 2789 feet per second, suggested node"
        )
        XCTAssertEqual(
            AnalysisCopy.ladderPointVoiceOver(
                charge: 41.5,
                metric: .group,
                value: 0.39,
                isNode: false,
                isSuggestedNode: false,
                inFlatPair: false,
                isSelected: false
            ),
            "41.5 grains, group 0.39 inches"
        )
        XCTAssertEqual(
            AnalysisCopy.ladderPointVoiceOver(
                charge: 41.5,
                metric: .sd,
                value: 2.7,
                isNode: false,
                isSuggestedNode: false,
                inFlatPair: false,
                isSelected: false
            ),
            "41.5 grains, 2.7 feet per second"
        )
        XCTAssertEqual(
            AnalysisCopy.ampPointVoiceOver(
                charge: 41.7,
                sd: 2.7,
                maxAmp: 56,
                flagged: true,
                isSelected: false
            ),
            "41.7 grains, SD 2.7 feet per second, AMP peak 56 pounds-force, flagged"
        )
        XCTAssertEqual(
            AnalysisCopy.ampPointVoiceOver(
                charge: 41.5,
                sd: 4,
                maxAmp: 40,
                flagged: false,
                isSelected: true
            ),
            "41.5 grains, SD 4.0 feet per second, AMP peak 40 pounds-force, selected"
        )
    }

    func testCaptions() {
        let band = NodeBand(firstCharge: 41.5, nodeCharge: 41.7, riseCharge: 41.9)
        XCTAssertEqual(
            AnalysisCaption.make(band: band, metric: .fps, hasMarkedNode: true),
            "41.5 and 41.7 stay close, then 41.9 rises. That flat is the node."
        )
        XCTAssertEqual(
            AnalysisCaption.make(band: band),
            "41.5 and 41.7 stay close, then 41.9 rises. That flat is the node."
        )
        let noRise = NodeBand(firstCharge: 41.5, nodeCharge: 41.7, riseCharge: 41.7)
        XCTAssertEqual(
            AnalysisCaption.make(band: noRise, metric: .fps, hasMarkedNode: true),
            "41.5 and 41.7 stay close. That flat is the node."
        )
        XCTAssertEqual(
            AnalysisCaption.make(band: nil, metric: .fps, hasMarkedNode: false),
            "No flat spot found in this ladder yet."
        )
        XCTAssertNil(AnalysisCaption.make(band: nil))
        for metric in [AnalysisMetric.sd, .es, .group] {
            XCTAssertEqual(
                AnalysisCaption.make(band: band, metric: metric, hasMarkedNode: false),
                "Same ladder, other yardstick. The FPS rule is what calls the node."
            )
        }
    }

    func testIdentifiers() {
        XCTAssertEqual(AnalysisID.page, "nodeFinder.analysis.page")
        XCTAssertEqual(AnalysisID.headerTitle, "nodeFinder.analysis.header.title")
        XCTAssertEqual(AnalysisID.headerMeta, "nodeFinder.analysis.header.meta")
        XCTAssertEqual(AnalysisID.metricPicker, "nodeFinder.analysis.metricPicker")
        XCTAssertEqual(AnalysisID.metricSegment(.fps), "nodeFinder.analysis.metricPicker.fps")
        XCTAssertEqual(AnalysisID.metricSegment(.sd), "nodeFinder.analysis.metricPicker.sd")
        XCTAssertEqual(AnalysisID.metricSegment(.es), "nodeFinder.analysis.metricPicker.es")
        XCTAssertEqual(AnalysisID.metricSegment(.group), "nodeFinder.analysis.metricPicker.group")
        XCTAssertEqual(AnalysisID.caption, "nodeFinder.analysis.caption")
        XCTAssertEqual(AnalysisID.ladderChart, "nodeFinder.analysis.ladderChart")
        XCTAssertEqual(AnalysisID.ladderPoint("load1"), "nodeFinder.analysis.ladderChart.point.load1")
        XCTAssertEqual(AnalysisID.nodeLabel, "nodeFinder.analysis.ladderChart.nodeLabel")
        XCTAssertEqual(AnalysisID.flatBand, "nodeFinder.analysis.ladderChart.flatBand")
        XCTAssertEqual(AnalysisID.ladderSkippedNote, "nodeFinder.analysis.ladderChart.skippedNote")
        XCTAssertEqual(AnalysisID.ladderEmpty, "nodeFinder.analysis.ladderChart.emptyState")
        XCTAssertEqual(AnalysisID.seatingChart, "nodeFinder.analysis.seatingChart")
        XCTAssertEqual(AnalysisID.seatingEmpty, "nodeFinder.analysis.seatingChart.emptyState")
        XCTAssertEqual(AnalysisID.ampChart, "nodeFinder.analysis.ampChart")
        XCTAssertEqual(AnalysisID.ampPoint("load1"), "nodeFinder.analysis.ampChart.point.load1")
        XCTAssertEqual(AnalysisID.ampFlagLine, "nodeFinder.analysis.ampChart.flagLine")
        XCTAssertEqual(AnalysisID.ampLegend, "nodeFinder.analysis.ampChart.legend")
        XCTAssertEqual(AnalysisID.ampSkippedNote, "nodeFinder.analysis.ampChart.skippedNote")
        XCTAssertEqual(AnalysisID.ampEmpty, "nodeFinder.analysis.ampChart.emptyState")
        XCTAssertEqual(AnalysisID.pageEmpty, "nodeFinder.page.analysis.emptyState")
    }
}
