import XCTest
import NodeFinderCore

final class ShellPageTests: XCTestCase {
    func testExactlySevenPagesInSidebarOrder() {
        XCTAssertEqual(ShellPage.allCases.count, 7)
        XCTAssertEqual(
            ShellPage.allCases.map(\.title),
            [
                "Library",
                "Charge ladder",
                "Seating depth",
                "Analysis",
                "Components",
                "Recipes",
                "Research",
            ]
        )
    }

    func testLaunchPageIsChargeLadder() {
        XCTAssertEqual(ShellPage.launch, .chargeLadder)
        XCTAssertEqual(ShellPage.launch.title, "Charge ladder")
    }

    func testPageEmptyStateTitlesAndLines() {
        let expected = [
            "No Library Items",
            "Tests and saved work for your cartridges will appear here.",
            "No Charge Ladder",
            "Charge ladder steps you log will appear here.",
            "No Seating Depth Test",
            "Seating depth steps you log will appear here.",
            "Not enough to plot",
            "Log a charge ladder to compare FPS, SD and AMP force for this cartridge.",
            "No Components",
            "Bullets, powders, primers and brass you add will appear here.",
            "No Recipes",
            "Loads you save will appear here.",
            "No Research Notes",
            "Notes and references you save will appear here.",
        ]
        XCTAssertEqual(ShellPage.pageCopyStrings, expected)
        XCTAssertEqual(
            ShellPage.allCases.flatMap { [$0.emptyTitle, $0.emptyLine] },
            expected
        )
    }

    func testInspectorEmptyStateTitlesAndLines() {
        XCTAssertEqual(
            ShellPage.allCases.map(\.inspectorTitle),
            [
                "Nothing Selected",
                "No Load Selected",
                "No Load Selected",
                "No Load Selected",
                "Nothing Selected",
                "Nothing Selected",
                "Nothing Selected",
            ]
        )
        XCTAssertEqual(
            ShellPage.allCases.map(\.inspectorLine),
            [
                "Select an item in the library to see its details.",
                "Select a load in the ladder to see its details.",
                "Select a load in the ladder to see its details.",
                "Click a point in a chart to see that load.",
                "Select a component to see its details.",
                "Select a recipe to see its details.",
                "Select a note to see its details.",
            ]
        )
    }
}
