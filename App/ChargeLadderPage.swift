import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

struct ChargeLadderPage: View {
    let hasCartridges: Bool
    let cartridge: Cartridge?
    @Binding var selectedStepID: PersistentIdentifier?
    @Binding var layout: LadderLayout
    var onNewCartridge: () -> Void
    var onStartLadder: () -> Void
    var onLogGroup: () -> Void
    var onEditStep: () -> Void
    var onDeleteStep: (PersistentIdentifier) -> Void

    var body: some View {
        if let cartridge {
            if let ladder = LadderActions.currentLadder(for: cartridge) {
                GeometryReader { proxy in
                    VStack(alignment: .leading, spacing: 16) {
                        header(cartridge, ladder)
                        if orderedSteps(ladder).isEmpty {
                            empty(
                                LadderCopy.noStepsTitle,
                                LadderCopy.noStepsLine,
                                button: LadderCopy.logGroup,
                                action: onLogGroup
                            )
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if layout == .cards {
                            ScrollView {
                                LadderCardsView(
                                    ladder: ladder,
                                    steps: orderedSteps(ladder),
                                    columnCount: CardGrid.columns(forWidth: proxy.size.width),
                                    selectedStepID: $selectedStepID,
                                    onEditStep: { _ in onEditStep() },
                                    onDeleteStep: onDeleteStep
                                )
                            }
                        } else {
                            rows(ladder)
                        }
                    }
                    .padding(20)
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                }
            } else {
                empty(
                    LadderCopy.noLadderTitle,
                    LadderCopy.noLadderLine,
                    button: LadderCopy.startChargeLadder,
                    action: onStartLadder
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else if !hasCartridges {
            empty(
                LadderCopy.noCartridgesTitle,
                LadderCopy.noCartridgesLine,
                button: LadderCopy.newCartridge,
                action: onNewCartridge
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            empty(
                LadderCopy.chooseCartridgeTitle,
                LadderCopy.chooseCartridgeLine,
                button: LadderCopy.newCartridge,
                action: onNewCartridge
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func orderedSteps(_ ladder: LoadTest) -> [Load] {
        ladder.loads.sorted { lhs, rhs in
            switch (lhs.charge, rhs.charge) {
            case let (left?, right?):
                left < right
            case (.some, nil):
                true
            case (nil, .some):
                false
            case (nil, nil):
                false
            }
        }
    }

    private func header(_ cartridge: Cartridge, _ ladder: LoadTest) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 12) {
                Text(cartridge.name)
                    .font(.system(size: 11, design: .monospaced))
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                layoutPicker
            }
            Text(LadderCopy.chargeLadderTitle)
                .font(.system(size: 24, weight: .regular, design: .serif))
                .foregroundStyle(ShellColor.ink)
            let line = LadderHeaderLine.make(
                date: ladder.date,
                distanceYards: ladder.distance,
                shotsPerStep: ladder.shotCount > 0 ? ladder.shotCount : nil
            )
            if !line.isEmpty {
                Text(line)
                    .foregroundStyle(ShellColor.muted)
            }
            if !ladder.purpose.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(LadderCopy.purposeLine(ladder.purpose))
            }
            HStack(spacing: 8) {
                chip(LadderCopy.bullet, ladder.bulletText)
                chip(LadderCopy.powder, ladder.powderText)
                chip(LadderCopy.primer, ladder.primerText)
                chip(LadderCopy.brass, ladder.brassText)
            }
            if !ladder.sessionNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(LadderCopy.sessionNotesLine(ladder.sessionNote))
            }
            ForEach(Array(nodeLines(ladder).enumerated()), id: \.offset) { _, line in
                Text(line)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func nodeLines(_ ladder: LoadTest) -> [String] {
        NodeLines.make(
            markedCharge: ladder.calledNode?.charge,
            suggestedCharge: ladder.suggestedNode?.charge
        )
    }

    private var layoutPicker: some View {
        Picker(LadderCopy.rows, selection: $layout) {
            Text(LadderCopy.rows)
                .tag(LadderLayout.rows)
                .accessibilityIdentifier(LadderID.layoutRows)
            Text(LadderCopy.cards)
                .tag(LadderLayout.cards)
                .accessibilityIdentifier(LadderID.layoutCards)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
        .accessibilityIdentifier(LadderID.layoutPicker)
    }

    private func chip(_ title: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Text(title)
                .fontWeight(.semibold)
            if !value.isEmpty {
                Text(value)
            }
        }
        .font(.system(size: 12))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(ShellColor.sheet, in: Capsule())
    }

    private func rows(_ ladder: LoadTest) -> some View {
        let steps = orderedSteps(ladder)
        return Table(steps, selection: $selectedStepID) {
            TableColumn(LadderCopy.columnCharge) { load in
                number(load.charge.map(LadderNumber.charge) ?? "")
                    .accessibilityIdentifier(LadderID.ladderStep(LadderModelToken.string(for: load.persistentModelID)))
            }
            TableColumn(LadderCopy.columnOffLands) { load in
                number(load.offLandsDistance.map(LadderNumber.offLands) ?? "")
            }
            TableColumn(LadderCopy.columnOAL) { load in
                number(load.oal.map(LadderNumber.oal) ?? "")
            }
            TableColumn(LadderCopy.columnFPS) { load in
                number(load.statistics.mean.map(LadderNumber.fps) ?? LadderNumber.missing)
            }
            TableColumn(LadderCopy.columnSD) { load in
                number(LadderNumber.sd(load.statistics.sampleSD))
            }
            TableColumn(LadderCopy.columnES) { load in
                number(LadderNumber.es(load.statistics.extremeSpread))
            }
            TableColumn(LadderCopy.columnGroup) { load in
                number(load.groupSize.map(LadderNumber.group) ?? "")
            }
            TableColumn(LadderCopy.columnAMP) { load in
                ampCell(load, threshold: ladder.ampFlagLbf)
            }
            TableColumn(LadderCopy.columnNode) { (load: Load) in
                if isMarked(load, on: ladder) {
                    Text(LadderCopy.nodeBadge)
                        .font(.system(size: 11, weight: .semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(ShellColor.brass, in: Capsule())
                        .foregroundStyle(ShellColor.ink)
                } else {
                    Text("")
                }
            }
        }
        .accessibilityIdentifier(LadderID.ladderRows)
        .contextMenu(forSelectionType: PersistentIdentifier.self) { (ids: Set<PersistentIdentifier>) in
            Button(LadderCopy.editStepMenu) {
                if let id = ids.first {
                    selectedStepID = id
                    onEditStep()
                }
            }
            .disabled(ids.isEmpty)
            Button(LadderCopy.deleteStepMenu) {
                if let id = ids.first {
                    onDeleteStep(id)
                }
            }
            .disabled(ids.isEmpty)
        }
    }

    private func isMarked(_ load: Load, on ladder: LoadTest) -> Bool {
        ladder.calledNode?.persistentModelID == load.persistentModelID
    }

    private func number(_ text: String) -> some View {
        Text(text)
            .monospacedDigit()
            .frame(maxWidth: .infinity, alignment: .trailing)
    }

    @ViewBuilder
    private func ampCell(_ load: Load, threshold: Double) -> some View {
        if let high = load.ampPeaks.map(\.peakLbf).max() {
            HStack(spacing: 4) {
                Spacer(minLength: 0)
                Text(LadderNumber.ampPeak(high))
                    .monospacedDigit()
                if high >= threshold {
                    Text(LadderCopy.flag)
                        .foregroundStyle(.orange)
                }
            }
        } else {
            Text("")
        }
    }

    private func empty(
        _ title: String,
        _ line: String,
        button: String,
        action: @escaping () -> Void
    ) -> some View {
        ContentUnavailableView {
            Label {
                Text(title)
                    .font(.system(size: 20, weight: .regular, design: .serif))
                    .foregroundStyle(ShellColor.ink)
            } icon: {
                Image(systemName: ShellPage.chargeLadder.emptySymbolName)
                    .font(.system(size: 40, weight: .ultraLight))
                    .foregroundStyle(ShellColor.muted)
                    .accessibilityHidden(true)
            }
        } description: {
            Text(line)
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.muted)
        } actions: {
            Button(button, action: action)
                .accessibilityIdentifier(LadderID.chargeLadderEmptyStateAction)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(title). \(line)")
        .accessibilityIdentifier(LadderID.chargeLadderEmptyState)
    }
}
