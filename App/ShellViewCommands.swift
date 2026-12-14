import NodeFinderCore
import SwiftUI

struct ShellPageFocusKey: FocusedValueKey {
    typealias Value = Binding<ShellPage>
}

extension FocusedValues {
    var shellPageSelection: Binding<ShellPage>? {
        get { self[ShellPageFocusKey.self] }
        set { self[ShellPageFocusKey.self] = newValue }
    }
}

/// View menu: the seven pages with a checkmark on the current one, then the system pane commands.
struct ShellViewCommands: Commands {
    @FocusedValue(\.shellPageSelection) private var selection

    var body: some Commands {
        CommandGroup(before: .sidebar) {
            ForEach(ShellPage.allCases) { page in
                Toggle(page.title, isOn: isCurrent(page))
                    .keyboardShortcut(KeyEquivalent(Character("\(page.shortcutNumber)")), modifiers: .command)
                    .accessibilityIdentifier(page.menuAccessibilityIdentifier)
            }
            Divider()
        }
    }

    private func isCurrent(_ page: ShellPage) -> Binding<Bool> {
        Binding(
            get: { selection?.wrappedValue == page },
            set: { isOn in
                if isOn {
                    selection?.wrappedValue = page
                }
            }
        )
    }
}
