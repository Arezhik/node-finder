import NodeFinderCore
import XCTest
@testable import NodeFinderImport

final class GarminXeroImporterTests: XCTestCase {
    func testRealSampleImportsAllShotsAndIgnoresTheSummary() throws {
        let zone = try XCTUnwrap(TimeZone(identifier: "America/Denver"))
        let session = try GarminXeroImporter.parse(data: GarminSampleFixture.data, timeZone: zone)

        XCTAssertEqual(session.shots.count, 50)
        XCTAssertEqual(session.warnings, [])
        XCTAssertEqual(session.shots.map(\.number), Array(1...50))
        XCTAssertTrue(session.shots.allSatisfy { !$0.isColdBore && !$0.isCleanBore })

        let first = try XCTUnwrap(session.shots.first)
        XCTAssertEqual(first.number, 1)
        XCTAssertEqual(first.fps, 3169.4, accuracy: 0.000_001)
        assertDenver(
            first.time,
            zone: zone,
            year: 2026,
            month: 11,
            day: 27,
            hour: 11,
            minute: 51,
            second: 14
        )

        let last = try XCTUnwrap(session.shots.last)
        XCTAssertEqual(last.number, 50)
        XCTAssertEqual(last.fps, 3102.8, accuracy: 0.000_001)

        assertDenver(
            session.sessionStart,
            zone: zone,
            year: 2026,
            month: 11,
            day: 27,
            hour: 11,
            minute: 48,
            second: 0
        )

        let afternoon = try XCTUnwrap(session.shots.first { $0.number == 9 })
        assertDenver(
            afternoon.time,
            zone: zone,
            year: 2026,
            month: 11,
            day: 27,
            hour: 12,
            minute: 0,
            second: 45
        )

        let statistics = GroupStatistics(shots: session.shots.map { ShotSample(fps: $0.fps) })
        XCTAssertEqual(statistics.count, 50)
        XCTAssertEqual(statistics.mean ?? -1, 3100.6, accuracy: 0.05)
        XCTAssertEqual(statistics.extremeSpread ?? -1, 116.5, accuracy: 0.05)

        let selected = ShotRangeSelection(totalCount: 50).select(from: session.shots)
        XCTAssertEqual(selected.map(\.number), [46, 47, 48, 49, 50])
    }

    func testGarbageDataThrowsNotAnXLSX() {
        XCTAssertThrowsError(try GarminXeroImporter.parse(data: Data("not a spreadsheet".utf8))) { error in
            XCTAssertEqual(error as? XeroImportError, .notAnXLSX)
        }
    }

    private func assertDenver(
        _ date: Date?,
        zone: TimeZone,
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertNotNil(date, file: file, line: line)
        guard let date else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        XCTAssertEqual(parts.year, year, file: file, line: line)
        XCTAssertEqual(parts.month, month, file: file, line: line)
        XCTAssertEqual(parts.day, day, file: file, line: line)
        XCTAssertEqual(parts.hour, hour, file: file, line: line)
        XCTAssertEqual(parts.minute, minute, file: file, line: line)
        XCTAssertEqual(parts.second, second, file: file, line: line)
    }
}
