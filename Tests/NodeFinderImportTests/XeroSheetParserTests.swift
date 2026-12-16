import XCTest
@testable import NodeFinderImport

final class XeroSheetParserTests: XCTestCase {
    func testHeaderNotOnRowTwoAndFlagValues() throws {
        let rows: [[String?]] = [
            ["Rifle session started at 11:48"],
            ["notes before the header"],
            ["#", "Speed (FPS)", "Time", "Clean Bore", "Cold Bore", "Shot Notes"],
            ["1", "2800.5", "11:51:14 AM", "x", "0", "first"],
            ["2", "2801", "11:52:00 AM", "1", "false", nil],
            ["3", "2802", "11:53:00 AM", "", "no", "third"],
            ["DATE", "November 27, 2026 at 11:48 AM"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertEqual(session.shots.count, 3)
        XCTAssertEqual(session.warnings, [])
        XCTAssertTrue(session.shots[0].isCleanBore)
        XCTAssertFalse(session.shots[0].isColdBore)
        XCTAssertEqual(session.shots[0].note, "first")
        XCTAssertEqual(session.shots[0].fps, 2800.5, accuracy: 0.000_001)
        XCTAssertTrue(session.shots[1].isCleanBore)
        XCTAssertFalse(session.shots[1].isColdBore)
        XCTAssertEqual(session.shots[1].note, "")
        XCTAssertFalse(session.shots[2].isCleanBore)
        XCTAssertFalse(session.shots[2].isColdBore)
        XCTAssertEqual(session.shots[2].note, "third")
        assertComponents(session.sessionStart, year: 2026, month: 11, day: 27, hour: 11, minute: 48, second: 0)
        assertComponents(session.shots[0].time, year: 2026, month: 11, day: 27, hour: 11, minute: 51, second: 14)
    }

    func testNonNumericSpeedIsSkippedWithAWarning() throws {
        let rows: [[String?]] = [
            ["#", "Speed (FPS)"],
            ["1", "3000"],
            ["2", "abc"],
            ["3", "3002"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertEqual(session.shots.map(\.number), [1, 3])
        XCTAssertEqual(session.shots.map(\.fps), [3000, 3002])
        XCTAssertEqual(session.warnings, ["Row 3 skipped: speed is not a number"])
        XCTAssertNil(session.sessionStart)
        XCTAssertTrue(session.shots.allSatisfy { $0.time == nil })
    }

    func testNarrowAndNoBreakSpacesInTimes() throws {
        let rows: [[String?]] = [
            ["#", "Speed (FPS)", "Time"],
            ["1", "3000", "11:51:14\u{202F}AM"],
            ["2", "3001", "12:01:02\u{00A0}PM"],
            ["DATE", "November 27, 2026 at 11:48\u{202F}AM"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertEqual(session.warnings, [])
        assertComponents(session.sessionStart, year: 2026, month: 11, day: 27, hour: 11, minute: 48, second: 0)
        assertComponents(session.shots[0].time, year: 2026, month: 11, day: 27, hour: 11, minute: 51, second: 14)
        assertComponents(session.shots[1].time, year: 2026, month: 11, day: 27, hour: 12, minute: 1, second: 2)
    }

    func testMissingDateLeavesTimesNilWithoutAWarning() throws {
        let rows: [[String?]] = [
            ["#", "Speed (FPS)", "Time"],
            ["1", "3000", "11:51:14 AM"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertNil(session.sessionStart)
        XCTAssertNil(session.shots[0].time)
        XCTAssertEqual(session.warnings, [])
    }

    func testUnparseableDateWarnsOnceAndClearsTimes() throws {
        let rows: [[String?]] = [
            ["#", "Speed (FPS)", "Time"],
            ["1", "3000", "11:51:14 AM"],
            ["DATE", "not a date"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertNil(session.sessionStart)
        XCTAssertNil(session.shots[0].time)
        XCTAssertEqual(session.warnings.count, 1)
    }

    func testMissingHeaderThrows() {
        XCTAssertThrowsError(try XeroSheetParser.parse(rows: [["1", "3000"]], timeZone: zone)) { error in
            XCTAssertEqual(error as? XeroImportError, .headerNotFound)
        }
    }

    func testHeaderWithoutShotsThrows() {
        let rows: [[String?]] = [
            ["#", "Speed (FPS)"],
            ["AVERAGE SPEED", "3000"],
        ]
        XCTAssertThrowsError(try XeroSheetParser.parse(rows: rows, timeZone: zone)) { error in
            XCTAssertEqual(error as? XeroImportError, .noShots)
        }
    }

    func testSummaryRowsAfterABlankRowAreIgnored() throws {
        let rows: [[String?]] = [
            ["#", "Speed (FPS)"],
            ["1", "3000"],
            ["2", "3010"],
            [nil],
            ["AVERAGE SPEED", "3005"],
            ["STD DEV", "5"],
            ["SPREAD", "10"],
            ["3", "9999"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertEqual(session.shots.map(\.number), [1, 2])
        XCTAssertFalse(session.shots.contains { $0.fps == 9999 })
        XCTAssertEqual(session.warnings, [])
    }

    func testSparseRowsStayAlignedByColumn() throws {
        let rows: [[String?]] = [
            [nil, "#", "Speed (FPS)", nil, "Time", "Clean Bore", "Cold Bore", "Shot Notes"],
            [nil, "1", "3100.5", nil, "10:15:30\u{202F}AM", nil, "x", "wind"],
            ["DATE", "November 27, 2026 at 10:00 AM"],
        ]
        let session = try XeroSheetParser.parse(rows: rows, timeZone: zone)
        XCTAssertEqual(session.shots.count, 1)
        XCTAssertEqual(session.shots[0].number, 1)
        XCTAssertEqual(session.shots[0].fps, 3100.5, accuracy: 0.000_001)
        XCTAssertFalse(session.shots[0].isCleanBore)
        XCTAssertTrue(session.shots[0].isColdBore)
        XCTAssertEqual(session.shots[0].note, "wind")
        assertComponents(session.shots[0].time, year: 2026, month: 11, day: 27, hour: 10, minute: 15, second: 30)
        assertComponents(session.sessionStart, year: 2026, month: 11, day: 27, hour: 10, minute: 0, second: 0)
    }

    private var zone: TimeZone {
        TimeZone(secondsFromGMT: -7 * 60 * 60)!
    }

    private func assertComponents(
        _ date: Date?,
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let value = date
        XCTAssertNotNil(value, file: file, line: line)
        guard let value else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: value)
        XCTAssertEqual(parts.year, year, file: file, line: line)
        XCTAssertEqual(parts.month, month, file: file, line: line)
        XCTAssertEqual(parts.day, day, file: file, line: line)
        XCTAssertEqual(parts.hour, hour, file: file, line: line)
        XCTAssertEqual(parts.minute, minute, file: file, line: line)
        XCTAssertEqual(parts.second, second, file: file, line: line)
    }
}
