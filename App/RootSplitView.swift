import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

/// Sidebar of cartridges and pages, the selected page, and the load inspector.
struct RootSplitView: View {
    /// Always starts on Charge ladder. Not stored.
    @State private var selection: ShellPage = .launch
    /// Shown on first launch. The system restores this afterwards.
    @State private var inspectorPresented = true
    /// No cartridge is selected at launch.
    @State private var selectedCartridgeID: PersistentIdentifier?
    @State private var selectedStepID: PersistentIdentifier?
    /// Cards is the default. Not stored across launches.
    @State private var ladderLayout: LadderLayout = .cards
    /// Analysis metric is per window, not per cartridge. A new window starts on FPS.
    @State private var analysisMetric: AnalysisMetric = .fps
    @State private var showingNewCartridge = false
    @State private var showingRename = false
    @State private var showingStartLadder = false
    @State private var showingLogGroup = false
    @State private var showingEditStep = false
    @State private var logGroupOpensImporter = false
    @State private var showingDeleteStep = false
    @State private var showingDeleteLadder = false
    @State private var showingDeleteCartridge = false
    @State private var deleteCartridgeID: PersistentIdentifier?
    @State private var showingSaveFailure = false
    @State private var saveRetry: SaveRetry?

    @Query(sort: \Cartridge.name) private var cartridges: [Cartridge]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.undoManager) private var undoManager

    private enum SaveRetry {
        case deleteStep(PersistentIdentifier)
        case deleteLadder
        case deleteCartridge(PersistentIdentifier)
    }

    private let thisCartridgePages: [ShellPage] = [.library, .chargeLadder, .seatingDepth, .analysis]
    private let benchPages: [ShellPage] = [.components, .recipes, .research]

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
        .focusedSceneValue(\.ladderMenuBridge, menuBridge)
        .onAppear(perform: adoptUndoManager)
        .sheet(isPresented: $showingNewCartridge) {
            NewCartridgeSheet(existingNames: cartridges.map(\.name)) { created in
                selectedCartridgeID = created.persistentModelID
            }
        }
        .sheet(isPresented: $showingRename) {
            if let selectedCartridge {
                RenameCartridgeSheet(
                    cartridge: selectedCartridge,
                    existingNames: cartridges
                        .filter { $0.persistentModelID != selectedCartridge.persistentModelID }
                        .map(\.name)
                )
            }
        }
        .sheet(isPresented: $showingStartLadder) {
            if let selectedCartridge {
                StartLadderSheet(cartridge: selectedCartridge)
            }
        }
        .sheet(isPresented: $showingLogGroup) {
            if let currentLadder, let selectedCartridge {
                LogGroupSheet(
                    ladder: currentLadder,
                    cartridgeName: selectedCartridge.name,
                    openImporter: $logGroupOpensImporter
                )
            }
        }
        .sheet(isPresented: $showingEditStep) {
            if let selectedLoad {
                EditStepSheet(load: selectedLoad)
            }
        }
        .ladderDeleteStepAlert(
            isPresented: $showingDeleteStep,
            charge: selectedStepCharge,
            onConfirm: {
                if let selectedStepID {
                    performDeleteStep(selectedStepID)
                }
            }
        )
        .ladderDeleteLadderAlert(
            isPresented: $showingDeleteLadder,
            steps: currentLadder?.loads.count ?? 0,
            cartridge: selectedCartridge?.name ?? "",
            onConfirm: performDeleteLadder
        )
        .ladderDeleteCartridgeAlert(
            isPresented: $showingDeleteCartridge,
            name: cartridgePendingDelete?.name ?? "",
            steps: pendingCartridgeStepCount,
            onConfirm: {
                if let deleteCartridgeID {
                    performDeleteCartridge(deleteCartridgeID)
                }
            }
        )
        .ladderSaveFailureAlert(isPresented: $showingSaveFailure, onTryAgain: retrySave)
    }

    private var selectedCartridge: Cartridge? {
        guard let selectedCartridgeID else { return nil }
        return cartridges.first { $0.persistentModelID == selectedCartridgeID }
    }

    private var currentLadder: LoadTest? {
        guard let selectedCartridge else { return nil }
        return LadderActions.currentLadder(for: selectedCartridge)
    }

    private var cartridgePendingDelete: Cartridge? {
        guard let deleteCartridgeID else { return nil }
        return cartridges.first { $0.persistentModelID == deleteCartridgeID }
    }

    private var pendingCartridgeStepCount: Int {
        cartridgePendingDelete?.loadTests.reduce(0) { $0 + $1.loads.count } ?? 0
    }

    private var selectedStepCharge: String {
        guard let selectedStepID, let load = load(id: selectedStepID), let charge = load.charge else {
            return LadderNumber.missing
        }
        return LadderNumber.charge(charge)
    }

    private var menuBridge: LadderMenuBridge {
        LadderMenuBridge(
            onNewCartridge: { showingNewCartridge = true },
            onImport: currentLadder == nil ? nil : { openLogGroup(importing: true) },
            onDeleteStep: selectedStepID == nil ? nil : { showingDeleteStep = true },
            onStartLadder: selectedCartridge == nil ? nil : { showingStartLadder = true },
            onLogGroup: currentLadder == nil ? nil : { openLogGroup(importing: false) },
            onRename: selectedCartridge == nil ? nil : { showingRename = true },
            onDeleteLadder: currentLadder == nil ? nil : { showingDeleteLadder = true },
            onDeleteCartridge: selectedCartridge == nil ? nil : {
                deleteCartridgeID = selectedCartridgeID
                showingDeleteCartridge = true
            },
            onEditStep: selectedStepID == nil ? nil : { showingEditStep = true },
            onShowRows: { ladderLayout = .rows },
            onShowCards: { ladderLayout = .cards }
        )
    }

    private func adoptUndoManager() {
        if let undoManager {
            modelContext.undoManager = undoManager
        } else if modelContext.undoManager == nil {
            modelContext.undoManager = UndoManager()
        }
    }

    private var selectedLoad: Load? {
        guard let selectedStepID else { return nil }
        return load(id: selectedStepID)
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            List(selection: selectionBinding) {
                Section {
                    if cartridges.isEmpty {
                        Text(LadderCopy.noCartridgesYet)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier(LadderID.cartridgesEmptyHint)
                    } else {
                        ForEach(cartridges) { cartridge in
                            cartridgeRow(cartridge)
                        }
                    }
                } header: {
                    groupHeader(LadderCopy.cartridgesHeader, identifier: LadderID.cartridgesHeader)
                }

                Section {
                    ForEach(thisCartridgePages) { page in
                        pageRow(page)
                    }
                } header: {
                    groupHeader(LadderCopy.thisCartridgeHeader, identifier: LadderID.groupThisCartridge)
                }

                Section {
                    ForEach(benchPages) { page in
                        pageRow(page)
                    }
                } header: {
                    groupHeader(LadderCopy.benchHeader, identifier: LadderID.groupBench)
                }
            }
            .listStyle(.sidebar)

            Button {
                showingNewCartridge = true
            } label: {
                Text(LadderCopy.newCartridgeFoot)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.borderless)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .accessibilityIdentifier(LadderID.newCartridge)
        }
        .navigationSplitViewColumnWidth(min: 200, ideal: 224, max: 300)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sidebar")
        .accessibilityIdentifier(ShellPage.sidebarAccessibilityIdentifier)
    }

    private func groupHeader(_ title: String, identifier: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .regular, design: .monospaced))
            .textCase(.uppercase)
            .foregroundStyle(.secondary)
            .accessibilityIdentifier(identifier)
    }

    private func pageRow(_ page: ShellPage) -> some View {
        Text(page.title)
            .tag(page)
            .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
            .accessibilityIdentifier(page.sidebarAccessibilityIdentifier)
    }

    private func cartridgeRow(_ cartridge: Cartridge) -> some View {
        let selected = cartridge.persistentModelID == selectedCartridgeID
        return Text(cartridge.name)
            .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
            .padding(.horizontal, 6)
            .background(selected ? Color.accentColor : Color.clear, in: RoundedRectangle(cornerRadius: 6))
            .foregroundStyle(selected ? Color.white : Color.primary)
            .contentShape(Rectangle())
            .onTapGesture {
                selectedCartridgeID = cartridge.persistentModelID
            }
            .accessibilityIdentifier(
                LadderID.cartridgeRow(LadderModelToken.string(for: cartridge.persistentModelID))
            )
            .accessibilityAddTraits(selected ? AccessibilityTraits.isSelected : [])
            .contextMenu {
                Button(LadderCopy.renameMenu) {
                    selectedCartridgeID = cartridge.persistentModelID
                    showingRename = true
                }
                .accessibilityIdentifier(LadderID.cartridgeRename)
                Divider()
                Button(LadderCopy.deleteCartridgeMenu) {
                    deleteCartridgeID = cartridge.persistentModelID
                    showingDeleteCartridge = true
                }
                .accessibilityIdentifier(LadderID.cartridgeDelete)
            }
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
        Group {
            if selection == .chargeLadder {
                ChargeLadderPage(
                    hasCartridges: !cartridges.isEmpty,
                    cartridge: selectedCartridge,
                    selectedStepID: $selectedStepID,
                    layout: $ladderLayout,
                    onNewCartridge: { showingNewCartridge = true },
                    onStartLadder: { showingStartLadder = true },
                    onLogGroup: { openLogGroup(importing: false) },
                    onEditStep: { showingEditStep = true },
                    onDeleteStep: { id in
                        selectedStepID = id
                        showingDeleteStep = true
                    }
                )
            } else if selection == .analysis {
                AnalysisPage(
                    cartridge: selectedCartridge,
                    ladder: currentLadder,
                    metric: $analysisMetric,
                    selectedStepID: $selectedStepID,
                    onSelectLoad: { id in
                        selectedStepID = id
                        inspectorPresented = true
                    }
                )
            } else {
                ShellEmptyState(
                    symbolName: selection.emptySymbolName,
                    title: selection.emptyTitle,
                    line: selection.emptyLine,
                    accessibilityIdentifier: selection.emptyStateAccessibilityIdentifier,
                    accessibilityLabel: selection.emptyAccessibilityLabel
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ShellColor.paper)
        .navigationTitle(selection.title)
        .navigationSubtitle(selectedCartridge?.name ?? "")
        .navigationSplitViewColumnWidth(min: 380, ideal: 556, max: 10000)
        .toolbarBackground(ShellColor.paper, for: .windowToolbar)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(selection.title)
        .accessibilityIdentifier(ShellPage.pageAccessibilityIdentifier)
        .toolbar {
            if selection == .chargeLadder, currentLadder != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button(LadderCopy.logGroup) {
                        openLogGroup(importing: false)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier(LadderID.toolbarLogGroup)
                }
            }
            ToolbarItem(placement: .primaryAction) {
                inspectorToggle
            }
        }
    }

    private var inspector: some View {
        Group {
            if (selection == .chargeLadder || selection == .analysis),
               let load = selectedLoad,
               let ladder = currentLadder {
                LoadInspectorView(load: load, ladder: ladder)
            } else {
                ShellEmptyState(
                    symbolName: ShellPage.inspectorSymbolName,
                    title: selection.inspectorTitle,
                    line: selection.inspectorLine,
                    accessibilityIdentifier: ShellPage.inspectorEmptyStateAccessibilityIdentifier,
                    accessibilityLabel: selection.inspectorAccessibilityLabel
                )
            }
        }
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

    private func openLogGroup(importing: Bool) {
        logGroupOpensImporter = importing
        showingLogGroup = true
    }

    private func load(id: PersistentIdentifier) -> Load? {
        currentLadder?.loads.first { $0.persistentModelID == id }
    }

    private func nextCartridge(after id: PersistentIdentifier) -> PersistentIdentifier? {
        guard let index = cartridges.firstIndex(where: { $0.persistentModelID == id }) else {
            return nil
        }
        let next = index + 1
        guard next < cartridges.count else { return nil }
        return cartridges[next].persistentModelID
    }

    private func performDeleteStep(_ id: PersistentIdentifier) {
        guard let load = load(id: id) else { return }
        do {
            try LadderActions.deleteStep(load, in: modelContext)
            if selectedStepID == id {
                selectedStepID = nil
            }
            saveRetry = nil
        } catch {
            modelContext.rollback()
            saveRetry = .deleteStep(id)
            Task { @MainActor in
                showingSaveFailure = true
            }
        }
    }

    private func performDeleteLadder() {
        guard let ladder = currentLadder else { return }
        do {
            try LadderActions.deleteLadder(ladder, in: modelContext)
            selectedStepID = nil
            saveRetry = nil
        } catch {
            modelContext.rollback()
            saveRetry = .deleteLadder
            Task { @MainActor in
                showingSaveFailure = true
            }
        }
    }

    private func performDeleteCartridge(_ id: PersistentIdentifier) {
        guard let cartridge = cartridges.first(where: { $0.persistentModelID == id }) else { return }
        let deletedSelection = selectedCartridgeID == id
        let next = deletedSelection ? nextCartridge(after: id) : selectedCartridgeID
        do {
            try LadderActions.deleteCartridge(cartridge, in: modelContext)
            selectedCartridgeID = next
            if deletedSelection {
                selectedStepID = nil
            }
            saveRetry = nil
        } catch {
            modelContext.rollback()
            saveRetry = .deleteCartridge(id)
            Task { @MainActor in
                showingSaveFailure = true
            }
        }
    }

    private func retrySave() {
        switch saveRetry {
        case .deleteStep(let id):
            performDeleteStep(id)
        case .deleteLadder:
            performDeleteLadder()
        case .deleteCartridge(let id):
            performDeleteCartridge(id)
        case nil:
            break
        }
    }
}
