import SwiftData
import SwiftUI

@main
struct NodeFinderApp: App {
    var body: some Scene {
        Window("Node Finder", id: "main") {
            RootSplitView()
                .frame(minWidth: 900, minHeight: 520)
        }
        .defaultSize(width: 1100, height: 700)
        .modelContainer(for: ShellPlaceholder.self)
        .commands {
            CommandGroup(replacing: .appSettings) { }
            CommandGroup(replacing: .newItem) { }
            SidebarCommands()
            InspectorCommands()
            ShellViewCommands()
        }
    }
}
