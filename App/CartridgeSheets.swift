import AppKit
import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

struct LadderLabeledField<Content: View>: View {
    let label: String
    var unit: String?
    @ViewBuilder var content: () -> Content

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label)
                .multilineTextAlignment(.trailing)
                .frame(width: 150, alignment: .trailing)
            content()
            if let unit {
                Text(unit)
                    .foregroundStyle(ShellColor.muted)
            }
            Spacer(minLength: 0)
        }
    }
}

struct LadderFieldMessage: View {
    let message: String?
    var identifier: String?
    var warning = false

    var body: some View {
        if message != nil {
            messageText
        }
    }

    @ViewBuilder
    private var messageText: some View {
        if let message {
            let text = Text(message)
                .font(.caption)
                .foregroundStyle(warning ? Color.orange : Color.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 162)
            if let identifier {
                text.accessibilityIdentifier(identifier)
            } else {
                text
            }
        }
    }
}

struct NewCartridgeSheet: View {
    let existingNames: [String]
    var onCreated: (Cartridge) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @FocusState private var nameFocused: Bool

    @State private var name = ""
    @State private var barrel = ""
    @State private var twist = ""
    @State private var lands = ""
    @State private var gage = ""
    @State private var attempted = false
    @State private var saveFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(LadderCopy.newCartridge)
                .font(.headline)
            Text(LadderCopy.newCartridgeLead)
                .font(.callout)
                .foregroundStyle(ShellColor.muted)
                .fixedSize(horizontal: false, vertical: true)
            fields
            buttons
        }
        .padding(20)
        .frame(width: 440)
        .accessibilityIdentifier(LadderID.newCartridgeSheet)
        .onAppear { nameFocused = true }
        .ladderSaveFailureAlert(isPresented: $saveFailed, onTryAgain: submit)
    }

    private var nameValidation: CartridgeNameValidation {
        CartridgeNameValidator.validate(name: name, existingNames: existingNames)
    }

    private var landsField: FieldDecimal {
        LadderDecimal.parseField(lands)
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 8) {
            LadderLabeledField(label: LadderCopy.name) {
                TextField(LadderCopy.placeholderCartridgeName, text: $name)
                    .focused($nameFocused)
                    .accessibilityIdentifier(LadderID.newCartridgeName)
            }
            if attempted {
                LadderFieldMessage(message: nameValidation.message, identifier: LadderID.newCartridgeError)
            }
            LadderLabeledField(label: LadderCopy.barrel) {
                TextField(LadderCopy.placeholderOptional, text: $barrel)
                    .accessibilityIdentifier(LadderID.newCartridgeBarrel)
            }
            LadderLabeledField(label: LadderCopy.twist) {
                TextField(LadderCopy.placeholderTwist, text: $twist)
                    .accessibilityIdentifier(LadderID.newCartridgeTwist)
            }
            LadderLabeledField(label: LadderCopy.lands, unit: LadderCopy.unitInches) {
                TextField(LadderCopy.placeholderOptional, text: $lands)
                    .accessibilityIdentifier(LadderID.newCartridgeLands)
            }
            if attempted, case .invalid = landsField {
                LadderFieldMessage(message: LadderCopy.enterNumber)
            }
            LadderLabeledField(label: LadderCopy.gage) {
                TextField(LadderCopy.placeholderOptional, text: $gage)
                    .accessibilityIdentifier(LadderID.newCartridgeGage)
            }
        }
    }

    private var buttons: some View {
        HStack {
            Spacer()
            Button(LadderCopy.cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier(LadderID.newCartridgeCancel)
            Button(LadderCopy.create, action: submit)
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier(LadderID.newCartridgeCreate)
        }
    }

    private func submit() {
        attempted = true
        guard nameValidation.isValid else {
            nameFocused = true
            return
        }
        let landsValue: Double?
        switch landsField {
        case .empty:
            landsValue = nil
        case .value(let value):
            landsValue = value
        case .invalid:
            return
        }
        do {
            let created = try LadderActions.createCartridge(
                name: nameValidation.trimmedName,
                barrel: barrel.trimmingCharacters(in: .whitespacesAndNewlines),
                twist: twist.trimmingCharacters(in: .whitespacesAndNewlines),
                lands: landsValue,
                gage: gage.trimmingCharacters(in: .whitespacesAndNewlines),
                in: modelContext
            )
            onCreated(created)
            dismiss()
        } catch {
            modelContext.rollback()
            saveFailed = true
        }
    }
}

struct RenameCartridgeSheet: View {
    let cartridge: Cartridge
    let existingNames: [String]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @FocusState private var nameFocused: Bool

    @State private var name = ""
    @State private var attempted = false
    @State private var saveFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(LadderCopy.renameCartridge)
                .font(.headline)
            LadderLabeledField(label: LadderCopy.name) {
                TextField(LadderCopy.placeholderCartridgeName, text: $name)
                    .focused($nameFocused)
                    .accessibilityIdentifier(LadderID.renameCartridgeName)
            }
            if attempted {
                LadderFieldMessage(message: nameValidation.message, identifier: LadderID.newCartridgeError)
            }
            HStack {
                Spacer()
                Button(LadderCopy.cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .accessibilityIdentifier(LadderID.renameCartridgeCancel)
                Button(LadderCopy.rename, action: submit)
                    .keyboardShortcut(.defaultAction)
                    .accessibilityIdentifier(LadderID.renameCartridgeRename)
            }
        }
        .padding(20)
        .frame(width: 440)
        .accessibilityIdentifier(LadderID.renameCartridgeSheet)
        .onAppear {
            name = cartridge.name
            nameFocused = true
            selectName()
        }
        .ladderSaveFailureAlert(isPresented: $saveFailed, onTryAgain: submit)
    }

    private var nameValidation: CartridgeNameValidation {
        CartridgeNameValidator.validate(name: name, existingNames: existingNames)
    }

    private func selectName() {
        Task { @MainActor in
            _ = NSApp.sendAction(#selector(NSText.selectAll(_:)), to: nil, from: nil)
        }
    }

    private func submit() {
        attempted = true
        guard nameValidation.isValid else {
            nameFocused = true
            selectName()
            return
        }
        do {
            try LadderActions.renameCartridge(cartridge, to: nameValidation.trimmedName, in: modelContext)
            dismiss()
        } catch {
            modelContext.rollback()
            saveFailed = true
        }
    }
}
