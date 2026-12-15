import NodeFinderModels
import SwiftData
import SwiftUI

@main
struct NodeFinderApp: App {
    private let container: ModelContainer

    init() {
        do {
            container = try NodeFinderStore.makeContainer()
        } catch {
            fatalError("Could not open the Node Finder store.")
        }
    }

    var body: some Scene {
        Window("Node Finder", id: "main") {
            RootSplitView()
                .frame(minWidth: 900, minHeight: 520)
        }
        .defaultSize(width: 1100, height: 700)
        .modelContainer(container)
        .commands {
            CommandGroup(replacing: .appSettings) { }
            CommandGroup(replacing: .newItem) { }
            SidebarCommands()
            InspectorCommands()
            ShellViewCommands()
        }
    }
}
