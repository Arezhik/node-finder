import NodeFinderCore
import SwiftUI

extension View {
    /// Try Again is the default. Cancel dismisses the alert and leaves the sheet open.
    func ladderSaveFailureAlert(
        isPresented: Binding<Bool>,
        onTryAgain: @escaping () -> Void
    ) -> some View {
        alert(LadderCopy.saveFailureTitle, isPresented: isPresented) {
            Button(LadderCopy.tryAgain, action: onTryAgain)
                .keyboardShortcut(.defaultAction)
            Button(LadderCopy.cancel, role: .cancel) {}
        } message: {
            Text(LadderCopy.saveFailureMessage)
        }
    }

    /// Destructive confirm and Cancel. Neither button is the default action.
    func ladderDeleteStepAlert(
        isPresented: Binding<Bool>,
        charge: String,
        onConfirm: @escaping () -> Void
    ) -> some View {
        alert(LadderCopy.deleteStepTitle(charge: charge), isPresented: isPresented) {
            Button(LadderCopy.deleteStep, role: .destructive, action: onConfirm)
                .accessibilityIdentifier(LadderID.deleteStepConfirm)
            Button(LadderCopy.cancel, role: .cancel) {}
                .accessibilityIdentifier(LadderID.deleteStepCancel)
        } message: {
            Text(LadderCopy.deleteStepMessage)
                .accessibilityIdentifier(LadderID.deleteStep)
        }
    }

    func ladderDeleteLadderAlert(
        isPresented: Binding<Bool>,
        steps: Int,
        cartridge: String,
        onConfirm: @escaping () -> Void
    ) -> some View {
        alert(LadderCopy.deleteLadderTitle, isPresented: isPresented) {
            Button(LadderCopy.deleteLadder, role: .destructive, action: onConfirm)
                .accessibilityIdentifier(LadderID.deleteLadderConfirm)
            Button(LadderCopy.cancel, role: .cancel) {}
                .accessibilityIdentifier(LadderID.deleteLadderCancel)
        } message: {
            Text(LadderCopy.deleteLadderMessage(steps: steps, cartridge: cartridge))
                .accessibilityIdentifier(LadderID.deleteLadder)
        }
    }

    func ladderDeleteCartridgeAlert(
        isPresented: Binding<Bool>,
        name: String,
        steps: Int,
        onConfirm: @escaping () -> Void
    ) -> some View {
        alert(LadderCopy.deleteCartridgeTitle(name: name), isPresented: isPresented) {
            Button(LadderCopy.deleteCartridge, role: .destructive, action: onConfirm)
                .accessibilityIdentifier(LadderID.deleteCartridgeConfirm)
            Button(LadderCopy.cancel, role: .cancel) {}
                .accessibilityIdentifier(LadderID.deleteCartridgeCancel)
        } message: {
            Text(LadderCopy.deleteCartridgeMessage(steps: steps))
                .accessibilityIdentifier(LadderID.deleteCartridge)
        }
    }
}
