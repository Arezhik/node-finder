import XCTest
@testable import NodeFinderCore

final class AppInfoTests: XCTestCase {
    func testAppIdentity() {
        XCTAssertEqual(AppInfo.name, "Node Finder")
        XCTAssertEqual(AppInfo.bundleIdentifier, "com.arezhik.NodeFinder")
        XCTAssertEqual(AppInfo.marketingVersion, "0.4.0")
        XCTAssertEqual(AppInfo.buildNumber, 7)
        XCTAssertEqual(AppInfo.versionLabel, "0.4.0 (7)")
    }

    func testSevenTitlesInOrder() {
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
                "Research"
            ]
        )
    }

    func testLaunchPageIsChargeLadder() {
        XCTAssertEqual(ShellPage.launch, .chargeLadder)
        XCTAssertEqual(ShellPage.launch.title, "Charge ladder")
        XCTAssertEqual(ShellPage.allCases.firstIndex(of: ShellPage.launch), 1)
    }

    func testPageEmptyCopy() {
        XCTAssertEqual(
            ShellPage.pageCopyStrings,
            [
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
                "Notes and references you save will appear here."
            ]
        )
        XCTAssertEqual(ShellPage.pageCopyStrings.count, 14)
    }

    func testEmptySymbols() {
        XCTAssertEqual(ShellPage.library.emptySymbolName, "rectangle.stack")
        XCTAssertEqual(ShellPage.chargeLadder.emptySymbolName, "list.number")
        XCTAssertEqual(ShellPage.seatingDepth.emptySymbolName, "ruler")
        XCTAssertEqual(ShellPage.analysis.emptySymbolName, "chart.xyaxis.line")
        XCTAssertEqual(ShellPage.components.emptySymbolName, "shippingbox")
        XCTAssertEqual(ShellPage.recipes.emptySymbolName, "list.clipboard")
        XCTAssertEqual(ShellPage.research.emptySymbolName, "books.vertical")
    }

    func testInspectorCopy() {
        XCTAssertEqual(ShellPage.inspectorSymbolName, "info.circle")
        XCTAssertEqual(ShellPage.library.inspectorTitle, "Nothing Selected")
        XCTAssertEqual(
            ShellPage.library.inspectorLine,
            "Select an item in the library to see its details."
        )
        XCTAssertEqual(ShellPage.chargeLadder.inspectorTitle, "No Load Selected")
        XCTAssertEqual(ShellPage.seatingDepth.inspectorTitle, "No Load Selected")
        XCTAssertEqual(
            ShellPage.chargeLadder.inspectorLine,
            "Select a load in the ladder to see its details."
        )
        XCTAssertEqual(
            ShellPage.seatingDepth.inspectorLine,
            "Select a load in the ladder to see its details."
        )
        XCTAssertEqual(ShellPage.analysis.inspectorTitle, "No Load Selected")
        XCTAssertEqual(
            ShellPage.analysis.inspectorLine,
            "Click a point in a chart to see that load."
        )
        XCTAssertEqual(ShellPage.components.inspectorTitle, "Nothing Selected")
        XCTAssertEqual(
            ShellPage.components.inspectorLine,
            "Select a component to see its details."
        )
        XCTAssertEqual(ShellPage.recipes.inspectorTitle, "Nothing Selected")
        XCTAssertEqual(
            ShellPage.recipes.inspectorLine,
            "Select a recipe to see its details."
        )
        XCTAssertEqual(ShellPage.research.inspectorTitle, "Nothing Selected")
        XCTAssertEqual(
            ShellPage.research.inspectorLine,
            "Select a note to see its details."
        )
    }

    func testAccessibilityIdentifiers() {
        XCTAssertEqual(ShellPage.windowAccessibilityIdentifier, "nodeFinder.window.main")
        XCTAssertEqual(ShellPage.sidebarAccessibilityIdentifier, "nodeFinder.sidebar")
        XCTAssertEqual(ShellPage.pageAccessibilityIdentifier, "nodeFinder.page")
        XCTAssertEqual(ShellPage.inspectorAccessibilityIdentifier, "nodeFinder.inspector")
        XCTAssertEqual(
            ShellPage.inspectorEmptyStateAccessibilityIdentifier,
            "nodeFinder.inspector.emptyState"
        )
        XCTAssertEqual(
            ShellPage.inspectorToggleAccessibilityIdentifier,
            "nodeFinder.toolbar.toggleInspector"
        )
        XCTAssertEqual(
            ShellPage.library.sidebarAccessibilityIdentifier,
            "nodeFinder.sidebar.page.library"
        )
        XCTAssertEqual(
            ShellPage.chargeLadder.sidebarAccessibilityIdentifier,
            "nodeFinder.sidebar.page.chargeLadder"
        )
        XCTAssertEqual(
            ShellPage.seatingDepth.emptyStateAccessibilityIdentifier,
            "nodeFinder.page.seatingDepth.emptyState"
        )
        XCTAssertEqual(
            ShellPage.analysis.menuAccessibilityIdentifier,
            "nodeFinder.menu.view.page.analysis"
        )
        XCTAssertEqual(
            ShellPage.components.menuAccessibilityIdentifier,
            "nodeFinder.menu.view.page.components"
        )
        XCTAssertEqual(
            ShellPage.recipes.sidebarAccessibilityIdentifier,
            "nodeFinder.sidebar.page.recipes"
        )
        XCTAssertEqual(
            ShellPage.research.emptyStateAccessibilityIdentifier,
            "nodeFinder.page.research.emptyState"
        )
        XCTAssertEqual(
            ShellPage.allCases.map(\.shortcutNumber),
            [1, 2, 3, 4, 5, 6, 7]
        )
    }

    func testProjectFileMatchesAppInfo() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let yml = try String(contentsOf: root.appendingPathComponent("App/project.yml"), encoding: .utf8)
        XCTAssertTrue(yml.contains("MARKETING_VERSION: \"\(AppInfo.marketingVersion)\""))
        XCTAssertTrue(yml.contains("CURRENT_PROJECT_VERSION: \"\(AppInfo.buildNumber)\""))
        XCTAssertTrue(yml.contains("PRODUCT_BUNDLE_IDENTIFIER: \(AppInfo.bundleIdentifier)"))
        XCTAssertTrue(yml.contains("INFOPLIST_KEY_CFBundleDisplayName: \(AppInfo.name)"))
        XCTAssertTrue(yml.contains("deploymentTarget:\n    macOS: \"15.0\""))
    }

    func testVoiceOverLabelsJoinTitleAndLine() {
        XCTAssertEqual(
            ShellPage.chargeLadder.emptyAccessibilityLabel,
            "No Charge Ladder. Charge ladder steps you log will appear here."
        )
        XCTAssertEqual(
            ShellPage.research.inspectorAccessibilityLabel,
            "Nothing Selected. Select a note to see its details."
        )
    }
}
