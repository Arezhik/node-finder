import XCTest
@testable import NodeFinderCore

final class ShotRangeSelectionTests: XCTestCase {
    func testDefaultWindowIsTheLastFive() {
        let selection = ShotRangeSelection(totalCount: 50)
        XCTAssertEqual(selection.totalCount, 50)
        XCTAssertEqual(selection.startIndex, 45)
        XCTAssertEqual(selection.endIndexExclusive, 50)
        XCTAssertEqual(selection.indices, 45..<50)
        XCTAssertEqual(selection.count, 5)
        XCTAssertFalse(selection.isEmpty)
    }

    func testShortSessionSelectsEveryShot() {
        let selection = ShotRangeSelection(totalCount: 3)
        XCTAssertEqual(selection.indices, 0..<3)
        XCTAssertEqual(selection.count, 3)
        XCTAssertFalse(selection.isEmpty)
    }

    func testEmptySessionIsEmpty() {
        let selection = ShotRangeSelection(totalCount: 0)
        XCTAssertEqual(selection.totalCount, 0)
        XCTAssertEqual(selection.indices, 0..<0)
        XCTAssertEqual(selection.count, 0)
        XCTAssertTrue(selection.isEmpty)
        XCTAssertEqual(selection.select(from: [Int]()), [])
    }

    func testSetStartAndSetEndClampWithoutCrossing() {
        var selection = ShotRangeSelection(totalCount: 10, preselectLast: 4)
        XCTAssertEqual(selection.indices, 6..<10)

        selection.setStart(8)
        XCTAssertEqual(selection.indices, 8..<10)

        selection.setEnd(exclusive: 9)
        XCTAssertEqual(selection.indices, 8..<9)

        selection.setEnd(exclusive: 3)
        XCTAssertEqual(selection.startIndex, 8)
        XCTAssertEqual(selection.endIndexExclusive, 8)
        XCTAssertTrue(selection.isEmpty)

        selection.setStart(2)
        XCTAssertEqual(selection.indices, 2..<8)

        selection.setStart(-4)
        XCTAssertEqual(selection.startIndex, 0)
        XCTAssertEqual(selection.endIndexExclusive, 8)

        selection.setEnd(exclusive: 100)
        XCTAssertEqual(selection.endIndexExclusive, 10)
        XCTAssertEqual(selection.indices, 0..<10)

        selection.setStart(40)
        XCTAssertEqual(selection.startIndex, 10)
        XCTAssertEqual(selection.endIndexExclusive, 10)
        XCTAssertEqual(selection.count, 0)
    }

    func testMoveWindowClampsAtBothEdges() {
        var selection = ShotRangeSelection(totalCount: 50)
        selection.moveWindow(by: 1)
        XCTAssertEqual(selection.indices, 45..<50)
        selection.moveWindow(by: 20)
        XCTAssertEqual(selection.indices, 45..<50)

        selection.moveWindow(by: -45)
        XCTAssertEqual(selection.indices, 0..<5)
        selection.moveWindow(by: -1)
        XCTAssertEqual(selection.indices, 0..<5)

        selection.moveWindow(by: 10)
        XCTAssertEqual(selection.indices, 10..<15)
    }

    func testSelectReturnsTheWindowOrEmptyWhenCountDiffers() {
        let values = Array(0..<50)
        let selection = ShotRangeSelection(totalCount: 50)
        XCTAssertEqual(selection.select(from: values), Array(45..<50))
        XCTAssertEqual(selection.select(from: Array(0..<49)), [])
        XCTAssertEqual(selection.select(from: Array(0..<51)), [])
    }
}
