import NodeFinderCore
import SwiftUI

/// Sidebar of seven pages, the selected page, and the load inspector.
struct RootSplitView: View {
    /// Always starts on Charge ladder. Not stored.
    @State private var selection: ShellPage = .launch
    /// Shown on first launch. The system restores this afterwards.
    @State private var inspectorPresented = true

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            pageColumn
                .inspector(isPresented: $inspectorPresented) {
                    inspector
                }
        }
        .accessibilityIdentifier(ShellPage.windowAccessibilityIdentifier)
        .focusedSceneValue(\.shellPageSelection, $selection)
    }

    private var sidebar: some View {
        List(selection: selectionBinding) {
            ForEach(ShellPage.allCases) { page in
                Text(page.title)
                    .tag(page)
                    .accessibilityIdentifier(page.sidebarAccessibilityIdentifier)
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: 200, ideal: 224, max: 300)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sidebar")
        .accessibilityIdentifier(ShellPage.sidebarAccessibilityIdentifier)
    }

    /// Keeps one page selected. A click on the current row does not clear it.
    private var selectionBinding: Binding<ShellPage?> {
        Binding(
            get: { selection },
            set: { newValue in
                if let newValue {
                    selection = newValue
                }
            }
        )
    }

    private var pageColumn: some View {
        ShellEmptyState(
            symbolName: selection.emptySymbolName,
            title: selection.emptyTitle,
            line: selection.emptyLine,
            accessibilityIdentifier: selection.emptyStateAccessibilityIdentifier,
            accessibilityLabel: selection.emptyAccessibilityLabel
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ShellColor.paper)
        .navigationTitle(selection.title)
        .navigationSplitViewColumnWidth(min: 380, ideal: 556, max: 10000)
        .toolbarBackground(ShellColor.paper, for: .windowToolbar)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(selection.title)
        .accessibilityIdentifier(ShellPage.pageAccessibilityIdentifier)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                inspectorToggle
            }
        }
    }

    private var inspector: some View {
        ShellEmptyState(
            symbolName: ShellPage.inspectorSymbolName,
            title: selection.inspectorTitle,
            line: selection.inspectorLine,
            accessibilityIdentifier: ShellPage.inspectorEmptyStateAccessibilityIdentifier,
            accessibilityLabel: selection.inspectorAccessibilityLabel
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ShellColor.sheet)
        .inspectorColumnWidth(min: 280, ideal: 320, max: 420)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Inspector")
        .accessibilityIdentifier(ShellPage.inspectorAccessibilityIdentifier)
    }

    private var inspectorToggle: some View {
        Button {
            inspectorPresented.toggle()
        } label: {
            Label("Inspector", systemImage: "sidebar.trailing")
        }
        .labelStyle(.iconOnly)
        .help(inspectorPresented ? "Hide Inspector" : "Show Inspector")
        .accessibilityLabel("Inspector")
        .accessibilityValue(inspectorPresented ? "Hide Inspector" : "Show Inspector")
        .accessibilityIdentifier(ShellPage.inspectorToggleAccessibilityIdentifier)
        .tint(inspectorPresented ? Color.accentColor : nil)
    }
}
