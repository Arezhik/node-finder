import XCTest
@testable import NodeFinderCore

final class LadderInspectorLogicTests: XCTestCase {
    func testExcludedLineNoneSomeColdAndAll() {
        let keptCold = InspectorShot(index: 0, fps: 2785, isColdBore: true, isExcluded: false)
        let kept = InspectorShot(index: 1, fps: 2790.1, isColdBore: false, isExcluded: false)
        XCTAssertNil(ExcludedLine.make(shots: []))
        XCTAssertNil(ExcludedLine.make(shots: [keptCold, kept]))

        let excludedPlain = InspectorShot(index: 0, fps: 2785, isColdBore: false, isExcluded: true)
        let excludedSecond = InspectorShot(index: 1, fps: 2790.1, isColdBore: false, isExcluded: true)
        let stillKept = InspectorShot(index: 2, fps: 2800, isColdBore: false, isExcluded: false)
        XCTAssertEqual(
            ExcludedLine.make(shots: [excludedSecond, excludedPlain, stillKept]),
            "Excluded 2785.0, 2790.1"
        )

        let excludedCold = InspectorShot(index: 0, fps: 2785, isColdBore: true, isExcluded: true)
        XCTAssertEqual(
            ExcludedLine.make(shots: [kept, excludedCold]),
            "Excluded 2785.0 \u{00B7} cold bore"
        )
        XCTAssertEqual(
            ExcludedLine.make(shots: [excludedCold, excludedSecond]),
            LadderCopy.noShotsKept
        )
    }

    func testAmpFlagsAtAboveBelowAndCustomThreshold() {
        let peaks = [79.4, 80.0, 96.2]
        XCTAssertEqual(AmpFlags.flaggedCases(peaks: peaks, threshold: 80), [2, 3])
        XCTAssertEqual(AmpFlags.flaggedCases(peaks: [10, 79.9], threshold: 80), [])
        XCTAssertEqual(AmpFlags.flaggedCases(peaks: peaks, threshold: 90), [3])
        XCTAssertEqual(
            AmpFlags.warningLines(peaks: [70, 96], threshold: 80),
            ["Case 2 peaked at 96 lbf. Outside the prep band."]
        )
        XCTAssertEqual(AmpFlags.warningLines(peaks: [79], threshold: 80), [])
    }

    func testNodeLines() {
        XCTAssertEqual(NodeLines.make(markedCharge: nil, suggestedCharge: nil), ["No node marked."])
        XCTAssertEqual(
            NodeLines.make(markedCharge: 41.7, suggestedCharge: nil),
            ["Node marked at 41.7 gr."]
        )
        XCTAssertEqual(
            NodeLines.make(markedCharge: nil, suggestedCharge: 41.5),
            ["No node marked.", "Rule suggests 41.5 gr."]
        )
        XCTAssertEqual(
            NodeLines.make(markedCharge: 41.7, suggestedCharge: 41.7),
            ["Node marked at 41.7 gr."]
        )
        XCTAssertEqual(
            NodeLines.make(markedCharge: 41.7, suggestedCharge: 41.7 + 0.0001),
            ["Node marked at 41.7 gr."]
        )
        XCTAssertEqual(
            NodeLines.make(markedCharge: 41.7, suggestedCharge: 41.5),
            ["Node marked at 41.7 gr.", "Rule suggests 41.5 gr."]
        )
    }

    func testCardGridWidths() {
        XCTAssertEqual(CardGrid.columns(forWidth: 380), 2)
        XCTAssertEqual(CardGrid.columns(forWidth: 400), 2)
        XCTAssertEqual(CardGrid.columns(forWidth: 420), 2)
        XCTAssertEqual(CardGrid.columns(forWidth: 555), 2)
        XCTAssertEqual(CardGrid.columns(forWidth: 556), 3)
        XCTAssertEqual(CardGrid.columns(forWidth: 800), 3)
    }

    func testPRCCopyMatchesContract() {
        XCTAssertEqual(LadderCopy.rows, "Rows")
        XCTAssertEqual(LadderCopy.cards, "Cards")
        XCTAssertEqual(LadderCopy.nodeMarkedAt(charge: "41.7"), "Node marked at 41.7 gr.")
        XCTAssertEqual(LadderCopy.ruleSuggests(charge: "41.5"), "Rule suggests 41.5 gr.")
        XCTAssertEqual(LadderCopy.noNodeMarked, "No node marked.")
        XCTAssertEqual(LadderCopy.nodeBadge, "Node")
        XCTAssertEqual(LadderCopy.flag, "Flag")
        XCTAssertEqual(LadderCopy.flagWord, "flag")
        XCTAssertEqual(LadderCopy.loadEyebrow, "LOAD")
        XCTAssertEqual(LadderCopy.loadWord, "Load")
        XCTAssertEqual(LadderCopy.inspectorCharge("41.7"), "Charge 41.7 gr")
        XCTAssertEqual(LadderCopy.callNode, "Call node")
        XCTAssertEqual(LadderCopy.nodeCalled, "Node called")
        XCTAssertEqual(LadderCopy.columnFPS, "FPS")
        XCTAssertEqual(LadderCopy.columnSD, "SD")
        XCTAssertEqual(LadderCopy.columnES, "ES")
        XCTAssertEqual(LadderCopy.columnGroup, "Group")
        XCTAssertEqual(LadderCopy.shots, "Shots")
        XCTAssertEqual(LadderCopy.columnAMP, "AMP")
        XCTAssertEqual(LadderCopy.chronograph, "Chronograph")
        XCTAssertEqual(LadderCopy.clickShotToExclude, "Click a shot to exclude it")
        XCTAssertEqual(LadderCopy.cold, "Cold")
        XCTAssertEqual(
            LadderCopy.excludedVelocities("2785.0, 2790.1", coldBore: true),
            "Excluded 2785.0, 2790.1 \u{00B7} cold bore"
        )
        XCTAssertEqual(LadderCopy.noShotsKept, "No shots kept")
        XCTAssertEqual(LadderCopy.noShotsInLoad, "No shots in this load.")
        XCTAssertEqual(LadderCopy.ampPress, "AMP press")
        XCTAssertEqual(
            LadderCopy.ampFlagLine(threshold: "80"),
            "Peak force by case. Flag line at 80 lbf."
        )
        XCTAssertEqual(LadderCopy.caseLabel(3), "Case 3")
        XCTAssertEqual(
            LadderCopy.ampWarning(caseNumber: 3, lbf: "96"),
            "Case 3 peaked at 96 lbf. Outside the prep band."
        )
        XCTAssertEqual(LadderCopy.noAmpPeaks, "No AMP peaks logged.")
        XCTAssertEqual(LadderCopy.volume, "Volume")
        XCTAssertEqual(LadderCopy.brass, "Brass")
        XCTAssertEqual(LadderCopy.noteLine("check the wind"), "Note: check the wind")
        XCTAssertEqual(LadderCopy.editStep, "Edit Step")
        XCTAssertEqual(
            LadderCopy.editStepLead,
            "Change the group size, AMP peaks, cold-bore mark and note. Charge and shots stay as logged."
        )
        XCTAssertEqual(LadderCopy.cancel, "Cancel")
        XCTAssertEqual(LadderCopy.save, "Save")
        XCTAssertEqual(LadderCopy.editStepMenu, "Edit Step\u{2026}")
        XCTAssertEqual(LadderCopy.showRows, "Show Rows")
        XCTAssertEqual(LadderCopy.showCards, "Show Cards")
        XCTAssertEqual(LadderID.layoutPicker, "nodeFinder.page.chargeLadder.layoutPicker")
        XCTAssertEqual(LadderID.layoutRows, "nodeFinder.page.chargeLadder.layoutPicker.rows")
        XCTAssertEqual(LadderID.layoutCards, "nodeFinder.page.chargeLadder.layoutPicker.cards")
        XCTAssertEqual(LadderID.ladderCards, "nodeFinder.ladder.cards")
        XCTAssertEqual(LadderID.ladderStep("abc"), "nodeFinder.ladder.step.abc")
        XCTAssertEqual(LadderID.inspectorHeader, "nodeFinder.inspector.header")
        XCTAssertEqual(LadderID.inspectorCallNode, "nodeFinder.inspector.callNode")
        XCTAssertEqual(LadderID.inspectorStats, "nodeFinder.inspector.stats")
        XCTAssertEqual(LadderID.inspectorChronograph, "nodeFinder.inspector.chronograph")
        XCTAssertEqual(LadderID.inspectorShot(2), "nodeFinder.inspector.shot.2")
        XCTAssertEqual(LadderID.inspectorExcludedLine, "nodeFinder.inspector.excludedLine")
        XCTAssertEqual(LadderID.inspectorAmp, "nodeFinder.inspector.amp")
        XCTAssertEqual(LadderID.inspectorAmpWarning, "nodeFinder.inspector.ampWarning")
        XCTAssertEqual(LadderID.inspectorCasePrep, "nodeFinder.inspector.casePrep")
        XCTAssertEqual(LadderID.inspectorNote, "nodeFinder.inspector.note")
        XCTAssertEqual(LadderID.editStepSheet, "nodeFinder.editStep.sheet")
        XCTAssertEqual(LadderID.editStepGroupSize, "nodeFinder.editStep.groupSize")
        XCTAssertEqual(LadderID.editStepAmpPeaks, "nodeFinder.editStep.ampPeaks")
        XCTAssertEqual(LadderID.editStepColdBore, "nodeFinder.editStep.coldBore")
        XCTAssertEqual(LadderID.editStepNote, "nodeFinder.editStep.note")
        XCTAssertEqual(LadderID.editStepCancel, "nodeFinder.editStep.cancel")
        XCTAssertEqual(LadderID.editStepSave, "nodeFinder.editStep.save")
    }
}
