import XCTest
@testable import NodeFinderCore

final class GroupStatisticsTests: XCTestCase {
    func testFiveShotMeanAndSampleSD() {
        // 2800, 2810, 2790, 2805, 2795
        // sum 14000, mean 2800
        // squared deltas 0 + 100 + 100 + 25 + 25 = 250
        // sample SD = sqrt(250 / 4)
        let stats = GroupStatistics(shots: samples([2800, 2810, 2790, 2805, 2795]))
        XCTAssertEqual(stats.count, 5)
        XCTAssertEqual(stats.mean, 2800)
        XCTAssertEqual(stats.sampleSD ?? -1, (250.0 / 4.0).squareRoot(), accuracy: 1e-9)
        XCTAssertEqual(stats.extremeSpread, 20)
        XCTAssertEqual(stats.min, 2790)
        XCTAssertEqual(stats.max, 2810)
    }

    func testOneShot() {
        let stats = GroupStatistics(shots: [ShotSample(fps: 2750)])
        XCTAssertEqual(stats.count, 1)
        XCTAssertEqual(stats.mean, 2750)
        XCTAssertNil(stats.sampleSD)
        XCTAssertEqual(stats.extremeSpread, 0)
        XCTAssertEqual(stats.min, 2750)
        XCTAssertEqual(stats.max, 2750)
    }

    func testZeroShots() {
        let stats = GroupStatistics(shots: [])
        XCTAssertEqual(stats.count, 0)
        XCTAssertNil(stats.mean)
        XCTAssertNil(stats.sampleSD)
        XCTAssertNil(stats.extremeSpread)
        XCTAssertNil(stats.min)
        XCTAssertNil(stats.max)
    }

    func testExcludedShotIsIgnored() {
        // Included 2800, 2810, 2790. Excluded 3000 must not move mean, SD, or ES.
        // mean 2800; squared deltas 0 + 100 + 100 = 200; sample SD = sqrt(200 / 2)
        let shots = [
            ShotSample(fps: 2800),
            ShotSample(fps: 3000, isExcluded: true),
            ShotSample(fps: 2810),
            ShotSample(fps: 2790),
        ]
        let stats = GroupStatistics(shots: shots)
        XCTAssertEqual(stats.count, 3)
        XCTAssertEqual(stats.mean, 2800)
        XCTAssertEqual(stats.sampleSD ?? -1, (200.0 / 2.0).squareRoot(), accuracy: 1e-9)
        XCTAssertEqual(stats.extremeSpread, 20)
        XCTAssertEqual(stats.min, 2790)
        XCTAssertEqual(stats.max, 2810)
    }

    func testAllShotsExcluded() {
        let stats = GroupStatistics(shots: [
            ShotSample(fps: 2800, isExcluded: true),
            ShotSample(fps: 2900, isExcluded: true),
        ])
        XCTAssertEqual(stats.count, 0)
        XCTAssertNil(stats.mean)
        XCTAssertNil(stats.sampleSD)
        XCTAssertNil(stats.extremeSpread)
        XCTAssertNil(stats.min)
        XCTAssertNil(stats.max)
    }

    func testIdenticalShotsHaveZeroSD() {
        let stats = GroupStatistics(shots: samples([2800, 2800, 2800, 2800]))
        XCTAssertEqual(stats.count, 4)
        XCTAssertEqual(stats.mean, 2800)
        XCTAssertEqual(stats.sampleSD, 0)
        XCTAssertEqual(stats.extremeSpread, 0)
    }

    func testOrderIndependence() {
        let forward = GroupStatistics(shots: samples([2790, 2800, 2810, 2805, 2795]))
        let reversed = GroupStatistics(shots: samples([2795, 2805, 2810, 2800, 2790]))
        XCTAssertEqual(forward, reversed)
    }

    private func samples(_ fps: [Double]) -> [ShotSample] {
        fps.map { ShotSample(fps: $0) }
    }
}
