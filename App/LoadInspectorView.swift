import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

/// Inspector for the selected ladder step. Scrolls when the window is short.
struct LoadInspectorView: View {
    let load: Load
    let ladder: LoadTest

    @Environment(\.modelContext) private var modelContext
    @State private var saveFailed = false
    @State private var retryShotID: PersistentIdentifier?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                stats
                chronograph
                ampPress
                casePrep
                noteBlock
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .ladderSaveFailureAlert(isPresented: $saveFailed, onTryAgain: retryExclusion)
    }

    private var marked: Bool {
        ladder.calledNode?.persistentModelID == load.persistentModelID
    }

    private var orderedShots: [Shot] {
        load.shots.sorted { $0.index < $1.index }
    }

    private var orderedPeaks: [AmpPeak] {
        load.ampPeaks.sorted { $0.caseIndex < $1.caseIndex }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LadderCopy.loadEyebrow)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.secondary)
            Text(LadderCopy.inspectorCharge(chargeText))
                .font(.system(size: 20, weight: .regular, design: .serif))
                .foregroundStyle(ShellColor.ink)
            let seating = SeatingHeld(offLands: load.offLandsDistance, oal: load.oal).text
            if !seating.isEmpty {
                Text(seating)
                    .font(.system(size: 13))
                    .foregroundStyle(ShellColor.muted)
            }
            Button(marked ? LadderCopy.nodeCalled : LadderCopy.callNode) {
                toggleNode()
            }
            .accessibilityIdentifier(LadderID.inspectorCallNode)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(LadderCopy.loadWord)
        .accessibilityIdentifier(LadderID.inspectorHeader)
    }

    private var chargeText: String {
        load.charge.map(LadderNumber.charge) ?? LadderNumber.missing
    }

    private var stats: some View {
        let statistics = load.statistics
        let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
        return LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            stat(LadderCopy.columnFPS, statistics.mean.map(LadderNumber.fps) ?? LadderNumber.missing)
            stat(LadderCopy.columnSD, LadderNumber.sd(statistics.sampleSD))
            stat(LadderCopy.columnES, LadderNumber.es(statistics.extremeSpread))
            stat(LadderCopy.columnGroup, load.groupSize.map(LadderNumber.group) ?? LadderNumber.missing)
            stat(LadderCopy.shots, String(statistics.count))
            stat(LadderCopy.columnAMP, ampSummary)
        }
        .accessibilityIdentifier(LadderID.inspectorStats)
    }

    private var ampSummary: String {
        guard let high = orderedPeaks.map(\.peakLbf).max() else { return LadderNumber.missing }
        if high >= ladder.ampFlagLbf {
            return "\(LadderNumber.ampPeak(high)) \(LadderCopy.flag)"
        }
        return LadderNumber.ampPeak(high)
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(ShellColor.muted)
            Text(value)
                .font(.system(size: 15))
                .monospacedDigit()
                .foregroundStyle(ShellColor.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var chronograph: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LadderCopy.chronograph)
                .font(.system(size: 11, design: .monospaced))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            if orderedShots.isEmpty {
                Text(LadderCopy.noShotsInLoad)
                    .font(.system(size: 13))
                    .foregroundStyle(ShellColor.muted)
            } else {
                Text(LadderCopy.clickShotToExclude)
                    .font(.system(size: 12))
                    .foregroundStyle(ShellColor.muted)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 76), spacing: 8)], alignment: .leading, spacing: 8) {
                    ForEach(orderedShots) { (shot: Shot) in
                        shotTile(shot)
                    }
                }
                if let line = excludedLine {
                    Text(line)
                        .font(.system(size: 12))
                        .foregroundStyle(ShellColor.muted)
                        .accessibilityIdentifier(LadderID.inspectorExcludedLine)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier(LadderID.inspectorChronograph)
    }

    private var excludedLine: String? {
        ExcludedLine.make(shots: orderedShots.map { shot in
            InspectorShot(
                index: shot.index,
                fps: shot.fps,
                isColdBore: shot.isColdBore,
                isExcluded: shot.isExcluded
            )
        })
    }

    private func shotTile(_ shot: Shot) -> some View {
        let number = shot.index + 1
        return Button {
            toggle(shot)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(LadderNumber.fps(shot.fps))
                    .font(.system(size: 13))
                    .monospacedDigit()
                    .strikethrough(shot.isExcluded)
                    .foregroundStyle(ShellColor.ink)
                if shot.isColdBore {
                    Text(LadderCopy.cold)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(ShellColor.muted)
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ShellColor.paper, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(
                        ShellColor.ink,
                        style: StrokeStyle(lineWidth: 1, dash: shot.isExcluded ? [4, 3] : [])
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(LadderID.inspectorShot(number))
        .accessibilityLabel(shotLabel(shot, number: number))
        .accessibilityAction(named: shot.isExcluded ? LadderCopy.includeShot : LadderCopy.excludeShot) {
            toggle(shot)
        }
    }

    private func shotLabel(_ shot: Shot, number: Int) -> String {
        var parts = ["Shot \(number)", "\(LadderNumber.fps(shot.fps)) \(LadderCopy.unitFps)"]
        if shot.isColdBore {
            parts.append("cold bore")
        }
        if shot.isExcluded {
            parts.append("excluded")
        }
        return parts.joined(separator: ", ")
    }

    private var ampPress: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LadderCopy.ampPress)
                .font(.system(size: 11, design: .monospaced))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            Text(LadderCopy.ampFlagLine(threshold: LadderNumber.ampPeak(ladder.ampFlagLbf)))
                .font(.system(size: 12))
                .foregroundStyle(ShellColor.muted)
            if orderedPeaks.isEmpty {
                Text(LadderCopy.noAmpPeaks)
                    .font(.system(size: 13))
                    .foregroundStyle(ShellColor.muted)
            } else {
                let scale = max(orderedPeaks.map(\.peakLbf).max() ?? 0, ladder.ampFlagLbf, 1)
                ForEach(orderedPeaks) { (peak: AmpPeak) in
                    ampRow(peak, scale: scale)
                }
                let warnings = AmpFlags.warningLines(
                    peaks: orderedPeaks.map(\.peakLbf),
                    threshold: ladder.ampFlagLbf
                )
                if !warnings.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(warnings.enumerated()), id: \.offset) { _, line in
                            Text(line)
                                .font(.system(size: 12))
                                .foregroundStyle(.orange)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityIdentifier(LadderID.inspectorAmpWarning)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier(LadderID.inspectorAmp)
    }

    private func ampRow(_ peak: AmpPeak, scale: Double) -> some View {
        let flagged = peak.peakLbf >= ladder.ampFlagLbf
        let fraction = min(max(peak.peakLbf / scale, 0), 1)
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(LadderCopy.caseLabel(peak.caseIndex))
                    .font(.system(size: 12))
                Spacer(minLength: 8)
                Text("\(LadderNumber.ampPeak(peak.peakLbf)) \(LadderCopy.unitLbf)")
                    .font(.system(size: 12))
                    .monospacedDigit()
                if flagged {
                    Text(LadderCopy.flag)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.orange)
                }
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(ShellColor.line)
                    Capsule()
                        .fill(flagged ? Color.orange : ShellColor.ink)
                        .frame(width: max(proxy.size.width * fraction, flagged ? 4 : 0))
                }
            }
            .frame(height: 8)
        }
    }

    private var casePrep: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LadderCopy.casePrep)
                .font(.system(size: 11, design: .monospaced))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            prep(LadderCopy.die, ladder.die)
            prep(LadderCopy.bushing, ladder.bushing)
            prep(LadderCopy.mandrel, ladder.mandrel)
            prep(LadderCopy.volume, volumeText)
            prep(LadderCopy.brass, ladder.brassText)
            prep(LadderCopy.method, ladder.method)
            prep(LadderCopy.crimp, ladder.crimp)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier(LadderID.inspectorCasePrep)
    }

    private var volumeText: String {
        guard let volume = ladder.brassVolumeGrH2O else { return "" }
        return "\(LadderNumber.trimmed(volume)) \(LadderCopy.unitVolume)"
    }

    private func prep(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .frame(width: 72, alignment: .leading)
            Text(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? LadderNumber.missing : value)
                .font(.system(size: 12))
                .foregroundStyle(ShellColor.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private var noteBlock: some View {
        let trimmed = load.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            Text(LadderCopy.noteLine(trimmed))
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier(LadderID.inspectorNote)
        }
    }

    private func toggle(_ shot: Shot) {
        retryShotID = shot.persistentModelID
        do {
            try LadderActions.toggleExclusion(shot, in: modelContext)
        } catch {
            modelContext.rollback()
            saveFailed = true
        }
    }

    private func toggleNode() {
        do {
            try LadderActions.toggleCalledNode(load, in: modelContext)
        } catch {
            modelContext.rollback()
            saveFailed = true
        }
    }

    private func retryExclusion() {
        guard let retryShotID, let shot = orderedShots.first(where: { $0.persistentModelID == retryShotID }) else {
            return
        }
        toggle(shot)
    }
}
