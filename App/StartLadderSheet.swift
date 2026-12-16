import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

struct StartLadderSheet: View {
    let cartridge: Cartridge

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var date = Date()
    @State private var distance = ""
    @State private var shotsPerStep = "5"
    @State private var purpose = ""
    @State private var bullet = ""
    @State private var powder = ""
    @State private var primer = ""
    @State private var brass = ""
    @State private var brassVolume = ""
    @State private var die = ""
    @State private var bushing = ""
    @State private var mandrel = ""
    @State private var method = ""
    @State private var crimp = ""
    @State private var offLands = ""
    @State private var oal = ""
    @State private var flagThreshold = "80"
    @State private var note = ""
    @State private var attempted = false
    @State private var didPrefill = false
    @State private var saveFailed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(LadderCopy.startAChargeLadder)
                    .font(.headline)
                Text(LadderCopy.startLadderLead(cartridge: cartridge.name))
                    .font(.callout)
                    .foregroundStyle(ShellColor.muted)
                    .fixedSize(horizontal: false, vertical: true)
                topFields
                section(LadderCopy.components)
                componentFields
                section(LadderCopy.casePrep)
                prepFields
                section(LadderCopy.seatingHeld)
                seatingFields
                section(LadderCopy.ampPress)
                flagField
                section(LadderCopy.sessionNote)
                noteField
                buttons
            }
            .padding(20)
            .frame(width: 600)
        }
        .frame(width: 600)
        .accessibilityIdentifier(LadderID.startLadderSheet)
        .onAppear(perform: prefill)
        .ladderSaveFailureAlert(isPresented: $saveFailed, onTryAgain: submit)
    }

    private var input: StartLadderInput {
        StartLadderInput(
            distance: distance,
            shotsPerStep: shotsPerStep,
            offLands: offLands,
            oal: oal,
            brassVolume: brassVolume,
            flagThreshold: flagThreshold,
            purpose: purpose,
            bullet: bullet,
            powder: powder,
            primer: primer,
            brass: brass,
            die: die,
            bushing: bushing,
            mandrel: mandrel,
            method: method,
            crimp: crimp,
            note: note
        )
    }

    private var validation: StartLadderValidation {
        StartLadderValidator.validate(input)
    }

    private var topFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            LadderLabeledField(label: LadderCopy.date) {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .accessibilityIdentifier(LadderID.startLadderDate)
            }
            textField(LadderCopy.distance, unit: LadderCopy.unitYards, text: $distance, id: LadderID.startLadderDistance)
            error(for: .distance)
            textField(LadderCopy.shotsPerStep, text: $shotsPerStep, id: LadderID.startLadderShotsPerStep)
            error(for: .shotsPerStep)
            textField(LadderCopy.purpose, prompt: LadderCopy.placeholderOptional, text: $purpose, id: LadderID.startLadderPurpose)
        }
    }

    private var componentFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            textField(LadderCopy.bullet, prompt: LadderCopy.placeholderNameAndLot, text: $bullet, id: LadderID.startLadderBullet)
            textField(LadderCopy.powder, prompt: LadderCopy.placeholderNameAndLot, text: $powder, id: LadderID.startLadderPowder)
            textField(LadderCopy.primer, prompt: LadderCopy.placeholderNameAndLot, text: $primer, id: LadderID.startLadderPrimer)
            textField(LadderCopy.brass, prompt: LadderCopy.placeholderNameAndLot, text: $brass, id: LadderID.startLadderBrass)
            textField(LadderCopy.brassVolume, unit: LadderCopy.unitVolume, text: $brassVolume, id: LadderID.startLadderBrassVolume)
            error(for: .brassVolume)
        }
    }

    private var prepFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            textField(LadderCopy.die, prompt: LadderCopy.placeholderOptional, text: $die, id: LadderID.startLadderDie)
            textField(LadderCopy.bushing, prompt: LadderCopy.placeholderOptional, text: $bushing, id: LadderID.startLadderBushing)
            textField(LadderCopy.mandrel, prompt: LadderCopy.placeholderOptional, text: $mandrel, id: LadderID.startLadderMandrel)
            textField(LadderCopy.method, prompt: LadderCopy.placeholderOptional, text: $method, id: LadderID.startLadderMethod)
            textField(LadderCopy.crimp, prompt: LadderCopy.placeholderOptional, text: $crimp, id: LadderID.startLadderCrimp)
        }
    }

    private var seatingFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            textField(LadderCopy.offLands, unit: LadderCopy.unitInches, text: $offLands, id: LadderID.startLadderOffLands)
            error(for: .offLands)
            textField(LadderCopy.oal, unit: LadderCopy.unitInches, text: $oal, id: LadderID.startLadderOAL)
            error(for: .oal)
        }
    }

    private var flagField: some View {
        VStack(alignment: .leading, spacing: 8) {
            textField(LadderCopy.flagThreshold, unit: LadderCopy.unitLbf, text: $flagThreshold, id: LadderID.startLadderFlagThreshold)
            error(for: .flagThreshold)
        }
    }

    private var noteField: some View {
        LadderLabeledField(label: LadderCopy.note) {
            TextField(LadderCopy.placeholderOptional, text: $note, axis: .vertical)
                .lineLimit(2...4)
                .accessibilityIdentifier(LadderID.startLadderNote)
        }
    }

    private var buttons: some View {
        HStack {
            Spacer()
            Button(LadderCopy.cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier(LadderID.startLadderCancel)
            Button(LadderCopy.start, action: submit)
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier(LadderID.startLadderStart)
        }
    }

    private func section(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, design: .monospaced))
            .textCase(.uppercase)
            .foregroundStyle(.secondary)
            .padding(.top, 4)
    }

    private func textField(
        _ label: String,
        prompt: String = "",
        unit: String? = nil,
        text: Binding<String>,
        id: String
    ) -> some View {
        LadderLabeledField(label: label, unit: unit) {
            TextField(prompt, text: text)
                .accessibilityIdentifier(id)
        }
    }

    @ViewBuilder
    private func error(for field: StartLadderField) -> some View {
        if attempted {
            LadderFieldMessage(message: validation.errors[field])
        }
    }

    private func prefill() {
        guard !didPrefill else { return }
        didPrefill = true
        guard let previous = LadderActions.currentLadder(for: cartridge) else { return }
        bullet = previous.bulletText
        powder = previous.powderText
        primer = previous.primerText
        brass = previous.brassText
        if let volume = previous.brassVolumeGrH2O {
            brassVolume = LadderNumber.trimmed(volume)
        }
        die = previous.die
        bushing = previous.bushing
        mandrel = previous.mandrel
        method = previous.method
        crimp = previous.crimp
        let seating = SeatingHeld(text: previous.seating)
        if let off = seating.offLands {
            offLands = LadderNumber.offLands(off)
        }
        if let collar = seating.oal {
            oal = LadderNumber.oal(collar)
        }
    }

    private func submit() {
        attempted = true
        let values = validation
        guard values.isValid else { return }
        do {
            try LadderActions.startLadder(for: cartridge, values: values, date: date, in: modelContext)
            dismiss()
        } catch {
            modelContext.rollback()
            saveFailed = true
        }
    }
}
