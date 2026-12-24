/// The seven shell pages, in sidebar and View-menu order.
/// Copy and identifiers live here so Linux tests can lock them.
public enum ShellPage: String, CaseIterable, Sendable, Equatable, Hashable, Identifiable {
    case library
    case chargeLadder
    case seatingDepth
    case analysis
    case components
    case recipes
    case research

    /// The app always opens here. Selection is not restored.
    public static let launch: ShellPage = .chargeLadder

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .library: "Library"
        case .chargeLadder: "Charge ladder"
        case .seatingDepth: "Seating depth"
        case .analysis: "Analysis"
        case .components: "Components"
        case .recipes: "Recipes"
        case .research: "Research"
        }
    }

    /// Command-1 through Command-7, in page order.
    public var shortcutNumber: Int {
        switch self {
        case .library: 1
        case .chargeLadder: 2
        case .seatingDepth: 3
        case .analysis: 4
        case .components: 5
        case .recipes: 6
        case .research: 7
        }
    }

    /// SF Symbol for the page empty state. The sidebar rows are text only.
    public var emptySymbolName: String {
        switch self {
        case .library: "rectangle.stack"
        case .chargeLadder: "list.number"
        case .seatingDepth: "ruler"
        case .analysis: "chart.xyaxis.line"
        case .components: "shippingbox"
        case .recipes: "list.clipboard"
        case .research: "books.vertical"
        }
    }

    public var emptyTitle: String {
        switch self {
        case .library: "No Library Items"
        case .chargeLadder: "No Charge Ladder"
        case .seatingDepth: "No Seating Depth Test"
        case .analysis: "Not enough to plot"
        case .components: "No Components"
        case .recipes: "No Recipes"
        case .research: "No Research Notes"
        }
    }

    public var emptyLine: String {
        switch self {
        case .library:
            "Tests and saved work for your cartridges will appear here."
        case .chargeLadder:
            "Charge ladder steps you log will appear here."
        case .seatingDepth:
            "Seating depth steps you log will appear here."
        case .analysis:
            "Log a charge ladder to compare FPS, SD and AMP force for this cartridge."
        case .components:
            "Bullets, powders, primers and brass you add will appear here."
        case .recipes:
            "Loads you save will appear here."
        case .research:
            "Notes and references you save will appear here."
        }
    }

    /// Every inspector empty state uses this symbol.
    public static let inspectorSymbolName = "info.circle"

    public var inspectorTitle: String {
        switch self {
        case .library, .components, .recipes, .research:
            "Nothing Selected"
        case .chargeLadder, .seatingDepth, .analysis:
            "No Load Selected"
        }
    }

    public var inspectorLine: String {
        switch self {
        case .library:
            "Select an item in the library to see its details."
        case .chargeLadder, .seatingDepth:
            "Select a load in the ladder to see its details."
        case .analysis:
            "Click a point in a chart to see that load."
        case .components:
            "Select a component to see its details."
        case .recipes:
            "Select a recipe to see its details."
        case .research:
            "Select a note to see its details."
        }
    }

    /// Title then line, the single VoiceOver label for the page empty state.
    public var emptyAccessibilityLabel: String {
        "\(emptyTitle). \(emptyLine)"
    }

    public var inspectorAccessibilityLabel: String {
        "\(inspectorTitle). \(inspectorLine)"
    }

    public var sidebarAccessibilityIdentifier: String {
        "nodeFinder.sidebar.page.\(rawValue)"
    }

    public var emptyStateAccessibilityIdentifier: String {
        "nodeFinder.page.\(rawValue).emptyState"
    }

    public var menuAccessibilityIdentifier: String {
        "nodeFinder.menu.view.page.\(rawValue)"
    }

    public static let sidebarAccessibilityIdentifier = "nodeFinder.sidebar"
    public static let pageAccessibilityIdentifier = "nodeFinder.page"
    public static let inspectorAccessibilityIdentifier = "nodeFinder.inspector"
    public static let inspectorEmptyStateAccessibilityIdentifier = "nodeFinder.inspector.emptyState"
    public static let inspectorToggleAccessibilityIdentifier = "nodeFinder.toolbar.toggleInspector"
    public static let windowAccessibilityIdentifier = "nodeFinder.window.main"

    /// The seven page empty-state titles and lines, in sidebar order.
    public static var pageCopyStrings: [String] {
        allCases.flatMap { [$0.emptyTitle, $0.emptyLine] }
    }
}
