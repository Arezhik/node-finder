import Foundation
import NodeFinderCore
import NodeFinderImport
import NodeFinderModels
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct LogGroupSheet: View {
    let ladder: LoadTest
    let cartridgeName: String
    @Binding var openImporter: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var charge = ""
    @State private var groupSize = ""
    @State private var ampPeaks = ""
    @State private var coldBore = false
    @State private var note = ""
    @State private var importing = false
    @State private var isParsing = false
    @State private var importInFlight = false
    @State private var fileName: String?
    @State private var session: XeroSession?
    @State private var checklist = ShotChecklist(totalCount: 0)
    @State private var skippedRows = 0
    @State private var alreadyImported = false
    @State private var importFailure: LadderImportFailure?
    @State private var attempted = false
    @State private var saveFailed = false

    private static let xlsxType: UTType = UTType("org.openxmlformats.spreadsheetml.sheet")
        ?? UTType(filenameExtension: "xlsx")
        ?? .data

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(LadderCopy.logGroup)
                    .font(.headline)
                Text(lead)
                    .font(.callout)
                    .foregroundStyle(ShellColor.muted)
                lots
                seating
                chargeField
                chronograph
                groupField
                ampField
                Toggle(LadderCopy.firstShotColdBore, isOn: $coldBore)
                    .accessibilityIdentifier(LadderID.logGroupColdBore)
                LadderLabeledField(label: LadderCopy.note) {
                    TextField(LadderCopy.placeholderOptional, text: $note, axis: .vertical)
                        .lineLimit(2...4)
                        .accessibilityIdentifier(LadderID.logGroupNote)
                }
                buttons
            }
            .padding(20)
            .frame(width: 620)
        }
        .frame(width: 620)
        .accessibilityIdentifier(LadderID.logGroupSheet)
        .onAppear(perform: openImporterIfRequested)
        .onChange(of: openImporter) { _, requested in
            if requested {
                openImporterIfRequested()
            }
        }
        .fileImporter(
            isPresented: $importing,
            allowedContentTypes: [Self.xlsxType],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .alert(
            importFailure?.title ?? "",
            isPresented: Binding(
                get: { importFailure != nil },
                set: { if !$0 { importFailure = nil } }
            )
        ) {
            Button(LadderCopy.ok) { importFailure = nil }
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier(LadderID.importError)
        } message: {
            Text(importFailure?.message ?? "")
        }
        .ladderSaveFailureAlert(isPresented: $saveFailed, onTryAgain: add)
    }

    private var lead: String {
        let date = ladder.date.map { LadderHeaderLine.date($0) }
        return LadderCopy.logGroupLead(cartridge: cartridgeName, date: date)
    }

    private var live: LogGroupValidation {
        LogGroupValidator.validate(
            LogGroupInput(
                charge: charge,
                existingCharges: ladder.loads.compactMap(\.charge),
                selectedShotCount: checklist.count,
                ampPeaks: ampPeaks,
                groupSize: groupSize
            )
        )
    }

    private var lots: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(LadderCopy.cartridgeLots)
                .font(.subheadline.weight(.semibold))
            lot(LadderCopy.bullet, ladder.bulletText)
            lot(LadderCopy.powder, ladder.powderText)
            lot(LadderCopy.primer, ladder.primerText)
            lot(LadderCopy.brass, ladder.brassText)
        }
    }

    private func lot(_ label: String, _ value: String) -> some View {
        Text("\(label)  \(value.isEmpty ? LadderNumber.missing : value)")
            .font(.body)
    }

    private var seating: some View {
        let text = SeatingHeld(text: ladder.seating).text
        return LadderLabeledField(label: LadderCopy.seatingHeld) {
            Text(text.isEmpty ? LadderNumber.missing : text)
        }
    }

    private var chargeField: some View {
        VStack(alignment: .leading, spacing: 4) {
            LadderLabeledField(label: LadderCopy.charge, unit: LadderCopy.unitGrains) {
                TextField("", text: $charge)
                    .accessibilityIdentifier(LadderID.logGroupCharge)
            }
            if attempted {
                LadderFieldMessage(message: live.chargeError, identifier: LadderID.logGroupError)
            }
            LadderFieldMessage(message: live.chargeWarning, identifier: LadderID.logGroupWarning, warning: true)
        }
    }

    private var chronograph: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LadderCopy.chronograph)
                .font(.subheadline.weight(.semibold))
            HStack(spacing: 8) {
                Button(LadderCopy.importGarminFile) { importing = true }
                    .accessibilityIdentifier(LadderID.logGroupImport)
                if isParsing {
                    ProgressView()
                        .controlSize(.small)
                }
            }
            Text(fileName ?? LadderCopy.noFileImported)
            if let session {
                if let start = session.sessionStart {
                    Text(sessionStart(start))
                }
                Text("\(session.shots.count) shots")
                shotTable(session)
                Text(summary(session))
                    .accessibilityIdentifier(LadderID.logGroupSelectionSummary)
                Text(LadderCopy.shotPickerHint)
                    .font(.callout)
                    .foregroundStyle(ShellColor.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if skippedRows > 0 {
                LadderFieldMessage(
                    message: LadderCopy.rowsSkipped(skippedRows),
                    identifier: LadderID.logGroupWarning,
                    warning: true
                )
            }
            if alreadyImported {
                LadderFieldMessage(
                    message: LadderCopy.alreadyImported,
                    identifier: LadderID.logGroupWarning,
                    warning: true
                )
            }
            if attempted {
                LadderFieldMessage(message: live.shotError, identifier: LadderID.logGroupError)
            }
        }
    }

    private struct ShotPickerRow: Identifiable {
        let index: Int
        var id: Int { index }
    }

    private func shotTable(_ session: XeroSession) -> some View {
        Table(session.shots.indices.map { ShotPickerRow(index: $0) }) {
            TableColumn("") { (row: ShotPickerRow) in
                Toggle(
                    "",
                    isOn: Binding(
                        get: { checklist.isChecked(row.index) },
                        set: { _ in checklist.toggle(row.index) }
                    )
                )
                .toggleStyle(.checkbox)
                .labelsHidden()
                .accessibilityIdentifier(LadderID.logGroupShot(session.shots[row.index].number))
            }
            TableColumn(LadderCopy.shotNumber) { (row: ShotPickerRow) in
                Text("\(session.shots[row.index].number)")
                    .monospacedDigit()
            }
            TableColumn(LadderCopy.speedFPS) { (row: ShotPickerRow) in
                Text(LadderNumber.fps(session.shots[row.index].fps))
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            TableColumn(LadderCopy.time) { (row: ShotPickerRow) in
                Text(timeText(session.shots[row.index].time))
            }
            TableColumn(LadderCopy.shotNotes) { (row: ShotPickerRow) in
                Text(session.shots[row.index].note)
            }
        }
        .frame(minHeight: 180)
        .accessibilityIdentifier(LadderID.logGroupShotPicker)
    }

    private var groupField: some View {
        VStack(alignment: .leading, spacing: 4) {
            LadderLabeledField(label: LadderCopy.groupSize, unit: LadderCopy.unitInches) {
                TextField(LadderCopy.placeholderOptional, text: $groupSize)
                    .accessibilityIdentifier(LadderID.logGroupGroupSize)
            }
            if attempted {
                LadderFieldMessage(message: live.groupSizeError, identifier: LadderID.logGroupError)
            }
        }
    }

    private var ampField: some View {
        VStack(alignment: .leading, spacing: 4) {
            LadderLabeledField(label: LadderCopy.ampPeaks, unit: LadderCopy.unitLbf) {
                TextField(LadderCopy.placeholderOptional, text: $ampPeaks)
                    .accessibilityIdentifier(LadderID.logGroupAmpPeaks)
            }
            if attempted {
                LadderFieldMessage(message: live.ampError, identifier: LadderID.logGroupError)
            }
            LadderFieldMessage(message: live.ampWarning, identifier: LadderID.logGroupWarning, warning: true)
        }
    }

    private var buttons: some View {
        HStack {
            Spacer()
            Button(LadderCopy.cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier(LadderID.logGroupCancel)
            Button(LadderCopy.addToLadder, action: add)
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier(LadderID.logGroupAdd)
        }
    }

    private func summary(_ session: XeroSession) -> String {
        let selected = checklist.select(from: session.shots)
        let stats = GroupStatistics(shots: selected.map { ShotSample(fps: $0.fps) })
        return LadderCopy.selectionSummary(
            count: selected.count,
            mean: stats.mean.map(LadderNumber.fps) ?? LadderNumber.missing,
            sd: LadderNumber.sd(stats.sampleSD),
            es: LadderNumber.es(stats.extremeSpread)
        )
    }

    private func sessionStart(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func timeText(_ date: Date?) -> String {
        guard let date else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func openImporterIfRequested() {
        guard openImporter else { return }
        openImporter = false
        importing = true
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            let nsError = error as NSError
            if nsError.domain == NSCocoaErrorDomain && nsError.code == NSUserCancelledError {
                return
            }
            importFailure = .unreadable
        case .success(let urls):
            guard let url = urls.first else { return }
            beginImport(url)
        }
    }

    private func beginImport(_ url: URL) {
        let name = url.lastPathComponent
        guard url.startAccessingSecurityScopedResource() else {
            importFailure = .noPermission(fileName: name)
            return
        }
        guard !importInFlight else {
            url.stopAccessingSecurityScopedResource()
            return
        }
        importInFlight = true
        isParsing = false
        let spinner = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            isParsing = true
        }
        Task { @MainActor in
            let outcome = await Task.detached(priority: .userInitiated) {
                GarminFileImport.load(url)
            }.value
            spinner.cancel()
            isParsing = false
            importInFlight = false
            url.stopAccessingSecurityScopedResource()
            switch outcome {
            case .success(let parsed):
                session = parsed
                fileName = name
                checklist = ShotChecklist(
                    totalCount: parsed.shots.count,
                    preselectLast: max(ladder.shotCount, 0)
                )
                skippedRows = parsed.warnings.filter { $0.contains("skipped") }.count
                alreadyImported = ladder.loads.contains { $0.importSourceName == name }
            case .failure(let failure):
                importFailure = failure
            }
        }
    }

    private func add() {
        attempted = true
        let validation = live
        guard validation.isValid, let chargeValue = validation.charge, let session else { return }
        let shots = checklist.select(from: session.shots)
        do {
            try LadderActions.addGroup(
                to: ladder,
                charge: chargeValue,
                selectedShots: shots,
                sourceName: fileName ?? "",
                groupSize: validation.groupSize,
                ampPeaks: validation.peaks,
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

private enum GarminFileImport {
    static func load(_ url: URL) -> Result<XeroSession, LadderImportFailure> {
        do {
            return .success(try GarminXeroImporter.parse(contentsOf: url))
        } catch let error as XeroImportError {
            return .failure(map(error, fileName: url.lastPathComponent))
        } catch {
            return .failure(LadderImportFailure.unreadable)
        }
    }

    private static func map(_ error: XeroImportError, fileName: String) -> LadderImportFailure {
        switch error {
        case .notAnXLSX:
            return .unreadable
        case .noWorksheet:
            return .noWorksheet
        case .headerNotFound:
            return .headerNotFound(fileName: fileName)
        case .noShots:
            return .noShots
        }
    }
}
