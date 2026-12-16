import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

/// Edits group size, AMP peaks, the cold-bore mark, and the note. Charge and shots stay logged.
struct EditStepSheet: View {
    let load: Load

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @FocusState private var groupFocused: Bool

    @State private var groupSize = ""
    @State private var ampPeaks = ""
    @State private var coldBore = false
    @State private var note = ""
    @State private var attempted = false
    @State private var didPrefill = false
    @State private var saveFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(LadderCopy.editStep)
                .font(.headline)
            Text(LadderCopy.editStepLead)
                .font(.callout)
                .foregroundStyle(ShellColor.muted)
                .fixedSize(horizontal: false, vertical: true)
            fields
            if attempted {
                LadderFieldMessage(message: validation.groupSizeError)
                LadderFieldMessage(message: validation.ampError)
                LadderFieldMessage(
                    message: validation.ampWarning,
                    identifier: LadderID.editStepWarning,
                    warning: true
                )
            }
            buttons
        }
        .padding(20)
        .frame(width: 480)
        .accessibilityIdentifier(LadderID.editStepSheet)
        .onAppear(perform: prefill)
        .ladderSaveFailureAlert(isPresented: $saveFailed, onTryAgain: submit)
    }

    private var shotCount: Int {
        load.shots.count
    }

    private var validation: LogGroupValidation {
        LogGroupValidator.validate(
            LogGroupInput(
                charge: load.charge.map(LadderNumber.charge) ?? "",
                existingCharges: [],
                selectedShotCount: shotCount,
                ampPeaks: ampPeaks,
                groupSize: groupSize
            )
        )
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 8) {
            LadderLabeledField(label: LadderCopy.charge, unit: LadderCopy.unitGrains) {
                Text(load.charge.map(LadderNumber.charge) ?? LadderNumber.missing)
                    .monospacedDigit()
            }
            LadderLabeledField(label: LadderCopy.shots) {
                Text(shotSummary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            LadderLabeledField(label: LadderCopy.groupSize, unit: LadderCopy.unitInches) {
                TextField(LadderCopy.placeholderOptional, text: $groupSize)
                    .focused($groupFocused)
                    .accessibilityIdentifier(LadderID.editStepGroupSize)
            }
            LadderLabeledField(label: LadderCopy.ampPeaks, unit: LadderCopy.unitLbf) {
                TextField(LadderCopy.placeholderOptional, text: $ampPeaks)
                    .accessibilityIdentifier(LadderID.editStepAmpPeaks)
            }
            Toggle(LadderCopy.firstShotColdBore, isOn: $coldBore)
                .accessibilityIdentifier(LadderID.editStepColdBore)
            LadderLabeledField(label: LadderCopy.note) {
                TextField(LadderCopy.placeholderOptional, text: $note, axis: .vertical)
                    .lineLimit(2...4)
                    .accessibilityIdentifier(LadderID.editStepNote)
            }
        }
    }

    private var shotSummary: String {
        let shots = load.shots.sorted { $0.index < $1.index }
        if shots.isEmpty {
            return LadderCopy.noShotsInLoad
        }
        return shots.map { LadderNumber.fps($0.fps) }.joined(separator: ", ")
    }

    private var buttons: some View {
        HStack {
            Spacer()
            Button(LadderCopy.cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier(LadderID.editStepCancel)
            Button(LadderCopy.save, action: submit)
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier(LadderID.editStepSave)
        }
    }

    private func prefill() {
        guard !didPrefill else { return }
        didPrefill = true
        if let size = load.groupSize {
            groupSize = LadderNumber.trimmed(size)
        }
        let peaks = load.ampPeaks.sorted { $0.caseIndex < $1.caseIndex }
        ampPeaks = peaks.map { LadderNumber.trimmed($0.peakLbf) }.joined(separator: " ")
        coldBore = load.shots.min { $0.index < $1.index }?.isColdBore ?? false
        note = load.note
        groupFocused = true
    }

    private func submit() {
        attempted = true
        let values = validation
        guard values.groupSizeError == nil, values.ampError == nil, values.chargeError == nil else {
            groupFocused = true
            return
        }
        // Shot count is read-only. A logged step with no shots can still save the note and peaks.
        if values.shotError != nil, shotCount > 0 {
            return
        }
        do {
            try LadderActions.editStep(
                load,
                groupSize: values.groupSize,
                ampPeaks: values.peaks,
                firstShotIsColdBore: coldBore,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                in: modelContext
            )
            dismiss()
        } catch {
            modelContext.rollback()
            saveFailed = true
        }
    }
}
