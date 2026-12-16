import AppKit
import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

@main
struct NodeFinderApp: App {
    private let container: ModelContainer?

    init() {
        do {
            let opened = try NodeFinderStore.makeContainer()
            opened.mainContext.undoManager = UndoManager()
            container = opened
        } catch {
            container = nil
        }
    }

    var body: some Scene {
        Window("Node Finder", id: "main") {
            if let container {
                RootSplitView()
                    .frame(minWidth: 900, minHeight: 520)
                    .modelContainer(container)
            } else {
                StoreOpenFailureView()
                    .frame(minWidth: 900, minHeight: 520)
            }
        }
        .defaultSize(width: 1100, height: 700)
        .commands {
            CommandGroup(replacing: .appSettings) { }
            CommandGroup(replacing: .newItem) { }
            SidebarCommands()
            InspectorCommands()
            ShellViewCommands()
            LadderCommands()
        }
    }
}

/// Shown instead of crashing when the SwiftData store cannot be opened.
struct StoreOpenFailureView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(LadderCopy.storeFailureTitle)
                .font(.system(size: 20, weight: .regular, design: .serif))
                .foregroundStyle(ShellColor.ink)
            Text(LadderCopy.storeFailureLine)
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.muted)
                .fixedSize(horizontal: false, vertical: true)
            Text(NodeFinderStore.storeURL.path)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
            Button(LadderCopy.quit) {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut(.defaultAction)
        }
        .padding(24)
        .frame(maxWidth: 560, alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ShellColor.paper)
    }
}
