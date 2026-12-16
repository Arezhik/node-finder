import NodeFinderCore
import SwiftUI

struct LadderMenuBridge {
    var onNewCartridge: () -> Void
    var onImport: (() -> Void)?
    var onDeleteStep: (() -> Void)?
    var onStartLadder: (() -> Void)?
    var onLogGroup: (() -> Void)?
    var onRename: (() -> Void)?
    var onDeleteLadder: (() -> Void)?
    var onDeleteCartridge: (() -> Void)?
    var onEditStep: (() -> Void)?
    var onShowRows: (() -> Void)?
    var onShowCards: (() -> Void)?
}

struct LadderMenuBridgeKey: FocusedValueKey {
    typealias Value = LadderMenuBridge
}

extension FocusedValues {
    var ladderMenuBridge: LadderMenuBridge? {
        get { self[LadderMenuBridgeKey.self] }
        set { self[LadderMenuBridgeKey.self] = newValue }
    }
}

/// File, Edit, and Cartridge commands for logging a ladder. Items that cannot act are disabled.
struct LadderCommands: Commands {
    @FocusedValue(\.ladderMenuBridge) private var bridge

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button(LadderCopy.newCartridge) {
                bridge?.onNewCartridge()
            }
            .keyboardShortcut("n", modifiers: [.shift, .command])
            .disabled(bridge == nil)

            Button(LadderCopy.importGarminFile) {
                bridge?.onImport?()
            }
            .keyboardShortcut("i", modifiers: [.shift, .command])
            .disabled(bridge?.onImport == nil)
        }

        CommandGroup(after: .pasteboard) {
            Button(LadderCopy.editStepMenu) {
                bridge?.onEditStep?()
            }
            .disabled(bridge?.onEditStep == nil)

            Button(LadderCopy.deleteStep) {
                bridge?.onDeleteStep?()
            }
            .keyboardShortcut(.delete, modifiers: .command)
            .disabled(bridge?.onDeleteStep == nil)
        }

        CommandGroup(after: .sidebar) {
            Divider()
            Button(LadderCopy.showRows) {
                bridge?.onShowRows?()
            }
            .keyboardShortcut("1", modifiers: [.option, .command])
            .disabled(bridge?.onShowRows == nil)

            Button(LadderCopy.showCards) {
                bridge?.onShowCards?()
            }
            .keyboardShortcut("2", modifiers: [.option, .command])
            .disabled(bridge?.onShowCards == nil)
        }

        CommandMenu(LadderCopy.cartridgeMenu) {
            Button(LadderCopy.startChargeLadder) {
                bridge?.onStartLadder?()
            }
            .keyboardShortcut("n", modifiers: [.option, .command])
            .disabled(bridge?.onStartLadder == nil)

            Button(LadderCopy.logGroup) {
                bridge?.onLogGroup?()
            }
            .keyboardShortcut("l", modifiers: .command)
            .disabled(bridge?.onLogGroup == nil)

            Divider()

            Button(LadderCopy.renameCartridgeMenu) {
                bridge?.onRename?()
            }
            .disabled(bridge?.onRename == nil)

            Divider()

            Button(LadderCopy.deleteChargeLadder) {
                bridge?.onDeleteLadder?()
            }
            .disabled(bridge?.onDeleteLadder == nil)

            Button(LadderCopy.deleteCartridgeMenu) {
                bridge?.onDeleteCartridge?()
            }
            .disabled(bridge?.onDeleteCartridge == nil)
        }
    }
}
