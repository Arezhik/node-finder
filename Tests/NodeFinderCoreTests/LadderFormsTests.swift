import XCTest
@testable import NodeFinderCore

final class LadderFormsTests: XCTestCase {
    func testCartridgeNameEmptyAndTrimmed() {
        let blank = CartridgeNameValidator.validate(name: "   ", existingNames: [])
        XCTAssertFalse(blank.isValid)
        XCTAssertEqual(blank.trimmedName, "")
        XCTAssertEqual(blank.message, "Enter a name for the cartridge.")

        let trimmed = CartridgeNameValidator.validate(name: "  6.5 Creedmoor  ", existingNames: [])
        XCTAssertTrue(trimmed.isValid)
        XCTAssertEqual(trimmed.trimmedName, "6.5 Creedmoor")
        XCTAssertNil(trimmed.message)
    }

    func testCartridgeNameDuplicateIgnoresCaseAndSpaces() {
        let result = CartridgeNameValidator.validate(
            name: "  .308 winchester ",
            existingNames: ["  .308 Winchester  ", "6mm"]
        )
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.trimmedName, ".308 winchester")
        XCTAssertEqual(
            result.message,
            "A cartridge named \u{201C}.308 Winchester\u{201D} already exists."
        )
    }

    func testStartLadderAcceptsBlankOptionalsAndDefaults() {
        let result = StartLadderValidator.validate(StartLadderInput())
        XCTAssertTrue(result.isValid)
        XCTAssertNil(result.distance)
        XCTAssertNil(result.offLands)
        XCTAssertNil(result.oal)
        XCTAssertNil(result.brassVolume)
        XCTAssertEqual(result.shotsPerStep, 5)
        XCTAssertEqual(result.flagThreshold ?? 0, 80, accuracy: 0.000_001)
        XCTAssertEqual(result.bullet, "")
    }

    func testStartLadderNumberErrorsArePerField() {
        var input = StartLadderInput(
            distance: "abc",
            shotsPerStep: "5.5",
            offLands: "0.04",
            oal: "nope",
            brassVolume: "  ",
            flagThreshold: "0"
        )
        input.bullet = "  Berger 140  "
        let result = StartLadderValidator.validate(input)
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errors[.distance], "Enter a number.")
        XCTAssertEqual(result.errors[.oal], "Enter a number.")
        XCTAssertNil(result.errors[.brassVolume])
        XCTAssertNil(result.errors[.offLands])
        XCTAssertEqual(result.offLands ?? 0, 0.04, accuracy: 0.000_001)
        XCTAssertEqual(result.errors[.shotsPerStep], "Enter a whole number of shots.")
        XCTAssertEqual(result.errors[.flagThreshold], "Enter a flag threshold above 0.")
        XCTAssertEqual(result.bullet, "Berger 140")
    }

    func testStartLadderRejectsCommaDecimalsAndNonPositiveShots() {
        let comma = StartLadderValidator.validate(StartLadderInput(distance: "100,5", flagThreshold: "80"))
        XCTAssertEqual(comma.errors[.distance], "Enter a number.")

        let zero = StartLadderValidator.validate(StartLadderInput(shotsPerStep: "0"))
        XCTAssertEqual(zero.errors[.shotsPerStep], "Enter a whole number of shots.")

        let blankShots = StartLadderValidator.validate(StartLadderInput(shotsPerStep: "  "))
        XCTAssertEqual(blankShots.errors[.shotsPerStep], "Enter a whole number of shots.")

        let blankFlag = StartLadderValidator.validate(StartLadderInput(flagThreshold: ""))
        XCTAssertEqual(blankFlag.errors[.flagThreshold], "Enter a flag threshold above 0.")

        let negativeFlag = StartLadderValidator.validate(StartLadderInput(flagThreshold: "-1"))
        XCTAssertEqual(negativeFlag.errors[.flagThreshold], "Enter a flag threshold above 0.")

        let parsed = StartLadderValidator.validate(
            StartLadderInput(distance: " 100.5 ", shotsPerStep: " 5 ", brassVolume: "28.5", flagThreshold: "80.0")
        )
        XCTAssertTrue(parsed.isValid)
        XCTAssertEqual(parsed.distance ?? 0, 100.5, accuracy: 0.000_001)
        XCTAssertEqual(parsed.brassVolume ?? 0, 28.5, accuracy: 0.000_001)
        XCTAssertEqual(parsed.flagThreshold ?? 0, 80, accuracy: 0.000_001)
    }

    func testLogGroupChargeErrorsAndDuplicateWarning() {
        let empty = LogGroupValidator.validate(group(charge: "  "))
        XCTAssertEqual(empty.chargeError, "Enter the charge.")
        XCTAssertFalse(empty.isValid)
        XCTAssertNil(empty.chargeWarning)

        let words = LogGroupValidator.validate(group(charge: "fast"))
        XCTAssertEqual(words.chargeError, "Enter the charge as a number.")
        XCTAssertNil(words.charge)

        let duplicate = LogGroupValidator.validate(group(charge: "41.7", existing: [41.7]))
        XCTAssertTrue(duplicate.isValid)
        XCTAssertEqual(
            duplicate.chargeWarning,
            "41.7 gr is already logged in this ladder. You can still add it."
        )

        let near = LogGroupValidator.validate(group(charge: "10.00005", existing: [10]))
        XCTAssertNotNil(near.chargeWarning)

        let outside = LogGroupValidator.validate(group(charge: "10.001", existing: [10]))
        XCTAssertNil(outside.chargeWarning)

        let distinct = LogGroupValidator.validate(group(charge: "42", existing: [41.7]))
        XCTAssertNil(distinct.chargeWarning)
        XCTAssertEqual(distinct.charge ?? 0, 42, accuracy: 0.000_001)
    }

    func testLogGroupShotsAmpAndGroupSize() {
        let none = LogGroupValidator.validate(group(charge: "41.7", shots: 0))
        XCTAssertEqual(none.shotError, "Select at least one shot.")
        XCTAssertFalse(none.isValid)

        let bad = LogGroupValidator.validate(group(charge: "41.7", amp: "5x 80"))
        XCTAssertEqual(
            bad.ampError,
            "\u{201C}5x\u{201D} is not a number. Enter one peak per case, separated by spaces."
        )
        XCTAssertNil(bad.ampWarning)
        XCTAssertFalse(bad.isValid)

        let count = LogGroupValidator.validate(group(charge: "41.7", shots: 1, amp: "80 90"))
        XCTAssertNil(count.ampError)
        XCTAssertEqual(count.ampWarning, "2 AMP peaks for 1 shots. You can still add the group.")
        XCTAssertTrue(count.isValid)
        XCTAssertEqual(count.peaks, [80, 90])

        let groupBad = LogGroupValidator.validate(group(charge: "41.7", groupSize: "wide"))
        XCTAssertEqual(groupBad.groupSizeError, "Enter the group size as a number.")
        XCTAssertFalse(groupBad.isValid)

        let groupBlank = LogGroupValidator.validate(group(charge: "41.7", groupSize: "  "))
        XCTAssertNil(groupBlank.groupSizeError)
        XCTAssertNil(groupBlank.groupSize)
        XCTAssertTrue(groupBlank.isValid)

        let ready = LogGroupValidator.validate(group(charge: "41.7", shots: 2, amp: "70 80", groupSize: "0.420"))
        XCTAssertTrue(ready.isValid)
        XCTAssertEqual(ready.groupSize ?? 0, 0.42, accuracy: 0.000_001)
        XCTAssertNil(ready.ampWarning)
    }

    private func group(
        charge: String,
        existing: [Double] = [],
        shots: Int = 5,
        amp: String = "",
        groupSize: String = ""
    ) -> LogGroupInput {
        LogGroupInput(
            charge: charge,
            existingCharges: existing,
            selectedShotCount: shots,
            ampPeaks: amp,
            groupSize: groupSize
        )
    }
}
