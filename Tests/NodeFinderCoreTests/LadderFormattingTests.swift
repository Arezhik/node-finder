import XCTest
@testable import NodeFinderCore

final class LadderFormattingTests: XCTestCase {
    func testSeatingHeldRoundTripAndPartials() {
        let held = SeatingHeld(offLands: 0.04, oal: 2.78)
        XCTAssertEqual(held.text, "0.040 off \u{00B7} OAL 2.780")
        XCTAssertEqual(SeatingHeld(text: held.text).text, held.text)

        XCTAssertEqual(SeatingHeld(offLands: 0.04, oal: nil).text, "0.040 off")
        XCTAssertEqual(SeatingHeld(text: "0.040 off").text, "0.040 off")
        XCTAssertNil(SeatingHeld(text: "0.040 off").oal)

        XCTAssertEqual(SeatingHeld(offLands: nil, oal: 2.78).text, "OAL 2.780")
        XCTAssertEqual(SeatingHeld(text: "OAL 2.780").text, "OAL 2.780")
        XCTAssertNil(SeatingHeld(text: "OAL 2.780").offLands)

        XCTAssertEqual(SeatingHeld(offLands: nil, oal: nil).text, "")
        XCTAssertNil(SeatingHeld(text: "").offLands)
        XCTAssertNil(SeatingHeld(text: "   ").oal)
    }

    func testHeaderLineWordsDigitsAndMissingDistance() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 12))!

        XCTAssertEqual(
            LadderHeaderLine.make(date: date, distanceYards: 100, shotsPerStep: 5),
            "Dec 12, 2026 \u{00B7} 100 yd \u{00B7} five-shot groups"
        )
        XCTAssertEqual(
            LadderHeaderLine.make(date: date, distanceYards: 100, shotsPerStep: 25),
            "Dec 12, 2026 \u{00B7} 100 yd \u{00B7} 25-shot groups"
        )
        XCTAssertEqual(
            LadderHeaderLine.make(date: date, distanceYards: nil, shotsPerStep: 5),
            "Dec 12, 2026 \u{00B7} five-shot groups"
        )
        XCTAssertEqual(
            LadderHeaderLine.make(date: nil, distanceYards: nil, shotsPerStep: 20),
            "twenty-shot groups"
        )
        XCTAssertEqual(
            LadderHeaderLine.make(date: nil, distanceYards: nil, shotsPerStep: 1),
            "one-shot groups"
        )
    }

    func testNumberFormatsAndSDDash() {
        XCTAssertEqual(LadderNumber.charge(41.7), "41.7")
        XCTAssertEqual(LadderNumber.fps(2785), "2785.0")
        XCTAssertEqual(LadderNumber.sd(nil), "\u{2013}")
        XCTAssertEqual(LadderNumber.es(nil), "\u{2013}")
        XCTAssertEqual(LadderNumber.sd(12.3), "12.3")
        XCTAssertEqual(LadderNumber.es(18), "18.0")
        XCTAssertEqual(LadderNumber.group(0.42), "0.420")
        XCTAssertEqual(LadderNumber.offLands(0.04), "0.040")
        XCTAssertEqual(LadderNumber.oal(2.8), "2.800")
        XCTAssertEqual(LadderNumber.ampPeak(96.2), "96")
        XCTAssertEqual(LadderNumber.yards(100), "100 yd")
        XCTAssertEqual(
            LadderCopy.selectionSummary(count: 5, mean: "2785.0", sd: "\u{2013}", es: "12.0"),
            "5 shots selected \u{00B7} Mean 2785.0 fps \u{00B7} SD \u{2013} \u{00B7} ES 12.0"
        )
    }

    func testShotChecklistDefaultToggleAndShortSession() {
        var checklist = ShotChecklist(totalCount: 50)
        XCTAssertEqual(checklist.checkedIndices, [45, 46, 47, 48, 49])
        XCTAssertEqual(checklist.count, 5)
        XCTAssertTrue(checklist.isChecked(49))
        XCTAssertFalse(checklist.isChecked(0))

        checklist.toggle(45)
        XCTAssertFalse(checklist.isChecked(45))
        checklist.toggle(0)
        XCTAssertTrue(checklist.isChecked(0))
        checklist.toggle(-1)
        checklist.toggle(50)
        XCTAssertEqual(checklist.checkedIndices, [0, 46, 47, 48, 49])

        let picked = checklist.select(from: Array(0..<50))
        XCTAssertEqual(picked, [0, 46, 47, 48, 49])
        XCTAssertTrue(checklist.select(from: Array(0..<3)).isEmpty)

        let three = ShotChecklist(totalCount: 3, preselectLast: 5)
        XCTAssertEqual(three.checkedIndices, [0, 1, 2])
        XCTAssertEqual(three.select(from: ["a", "b", "c"]), ["a", "b", "c"])
    }

    func testContractCopy() {
        XCTAssertEqual(LadderCopy.noCartridgesLine, "Create a cartridge to start logging charge ladders.")
        XCTAssertEqual(LadderCopy.chooseCartridgeLine, "Select a cartridge in the sidebar, or create one.")
        XCTAssertEqual(
            LadderCopy.noLadderLine,
            "Start a charge ladder to enter the lots and case prep once. Then log each charge."
        )
        XCTAssertEqual(LadderCopy.noStepsLine, "Log the first charge with Log Group.")

        XCTAssertEqual(LadderCopy.deleteStepTitle(charge: "41.7"), "Delete the 41.7 gr step?")
        XCTAssertEqual(
            LadderCopy.deleteStepMessage,
            "This deletes its shots, group size and AMP peaks. This can\u{2019}t be undone."
        )
        XCTAssertEqual(LadderCopy.deleteLadderTitle, "Delete this charge ladder?")
        XCTAssertEqual(
            LadderCopy.deleteLadderMessage(steps: 3, cartridge: "6.5 Creedmoor"),
            "This deletes all 3 logged steps for 6.5 Creedmoor. The cartridge stays. This can\u{2019}t be undone."
        )
        XCTAssertEqual(
            LadderCopy.deleteCartridgeTitle(name: ".308 Winchester"),
            "Delete the cartridge \u{201C}.308 Winchester\u{201D}?"
        )
        XCTAssertEqual(
            LadderCopy.deleteCartridgeMessage(steps: 2),
            "This deletes its charge ladder and all 2 logged steps. This can\u{2019}t be undone."
        )

        XCTAssertEqual(LadderImportFailure.unreadable.title, "This file can\u{2019}t be read.")
        XCTAssertEqual(
            LadderImportFailure.unreadable.message,
            "Choose the .xlsx file exported from the Garmin Xero app."
        )
        XCTAssertEqual(
            LadderImportFailure.noPermission(fileName: "session.xlsx").title,
            "Node Finder can\u{2019}t open this file."
        )
        XCTAssertEqual(
            LadderImportFailure.noPermission(fileName: "session.xlsx").message,
            "macOS didn\u{2019}t allow access to \u{201C}session.xlsx\u{201D}. Choose the file again."
        )
        XCTAssertEqual(LadderImportFailure.noWorksheet.title, "This file has no worksheet.")
        XCTAssertEqual(
            LadderImportFailure.headerNotFound(fileName: "session.xlsx").title,
            "This file isn\u{2019}t a Garmin Xero export."
        )
        XCTAssertEqual(LadderImportFailure.noShots.title, "No shots found in this file.")
        XCTAssertEqual(
            LadderImportFailure.noShots.message,
            "The file has no shot rows. Choose another export."
        )
        XCTAssertEqual(LadderCopy.rowsSkipped(2), "2 rows couldn\u{2019}t be read and were skipped.")

        XCTAssertEqual(LadderCopy.saveFailureTitle, "Couldn\u{2019}t save this group.")
        XCTAssertEqual(
            LadderCopy.saveFailureMessage,
            "Your entries are still here. Try again. If it keeps failing, quit and reopen Node Finder."
        )
        XCTAssertEqual(LadderCopy.storeFailureTitle, "Node Finder can\u{2019}t open its data.")
        XCTAssertEqual(
            LadderCopy.storeFailureLine,
            "The data file could not be opened. Nothing was deleted. Quit, then check that the disk has free space and that the file is still there:"
        )
    }
}
