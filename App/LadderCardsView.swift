import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

/// Charge cards ordered by charge. Column count comes from the page width.
struct LadderCardsView: View {
    let ladder: LoadTest
    let steps: [Load]
    let columnCount: Int
    @Binding var selectedStepID: PersistentIdentifier?
    var onEditStep: (Load) -> Void
    var onDeleteStep: (PersistentIdentifier) -> Void

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: 12),
            count: max(columnCount, 1)
        )
        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(steps) { (load: Load) in
                card(load)
            }
        }
        .accessibilityIdentifier(LadderID.ladderCards)
    }

    private func card(_ load: Load) -> some View {
        let selected = load.persistentModelID == selectedStepID
        let marked = isMarked(load)
        return Button {
            selectedStepID = load.persistentModelID
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(chargeText(load))
                        .font(.system(size: 22, weight: .regular, design: .serif))
                        .foregroundStyle(ShellColor.ink)
                    Spacer(minLength: 4)
                    if marked {
                        nodeBadge
                    }
                }
                statsRow(load)
                velocityBars(load)
                ampRow(load)
                if let size = load.groupSize {
                    Text("\(LadderCopy.columnGroup) \(LadderNumber.group(size))")
                        .font(.system(size: 12))
                        .foregroundStyle(ShellColor.muted)
                        .monospacedDigit()
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ShellColor.sheet, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(selected ? ShellColor.brass : ShellColor.line, lineWidth: selected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(LadderID.ladderStep(LadderModelToken.string(for: load.persistentModelID)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(cardLabel(load, marked: marked))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .contextMenu {
            Button(LadderCopy.editStepMenu) {
                selectedStepID = load.persistentModelID
                onEditStep(load)
            }
            Button(LadderCopy.deleteStepMenu) {
                onDeleteStep(load.persistentModelID)
            }
        }
    }

    private var nodeBadge: some View {
        Text(LadderCopy.nodeBadge)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(ShellColor.brass, in: Capsule())
            .foregroundStyle(ShellColor.ink)
    }

    private func statsRow(_ load: Load) -> some View {
        let stats = load.statistics
        return HStack(spacing: 8) {
            stat(LadderCopy.columnFPS, stats.mean.map(LadderNumber.fps) ?? LadderNumber.missing)
            stat(LadderCopy.columnSD, LadderNumber.sd(stats.sampleSD))
            stat(LadderCopy.columnES, LadderNumber.es(stats.extremeSpread))
        }
        .font(.system(size: 12))
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .foregroundStyle(ShellColor.muted)
            Text(value)
                .monospacedDigit()
                .foregroundStyle(ShellColor.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func velocityBars(_ load: Load) -> some View {
        let shots = load.shots.sorted { $0.index < $1.index }
        let values = shots.map(\.fps)
        let low = values.min() ?? 0
        let high = values.max() ?? 0
        let span = max(high - low, 1)
        return HStack(alignment: .bottom, spacing: 3) {
            ForEach(shots) { (shot: Shot) in
                let fraction = span == 1 && high == low ? 1 : (shot.fps - low) / span
                let height = 8 + fraction * 28
                RoundedRectangle(cornerRadius: 2)
                    .stroke(
                        ShellColor.ink,
                        style: StrokeStyle(lineWidth: 1, dash: shot.isExcluded ? [2, 2] : [])
                    )
                    .background {
                        if !shot.isExcluded {
                            RoundedRectangle(cornerRadius: 2).fill(ShellColor.ink)
                        }
                    }
                    .frame(width: 8, height: height)
            }
        }
        .frame(height: 36, alignment: .bottom)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func ampRow(_ load: Load) -> some View {
        if let high = load.ampPeaks.map(\.peakLbf).max() {
            HStack(spacing: 6) {
                Text("\(LadderCopy.columnAMP) \(LadderNumber.ampPeak(high)) \(LadderCopy.unitLbf)")
                    .font(.system(size: 12))
                    .monospacedDigit()
                    .foregroundStyle(ShellColor.ink)
                if high >= ladder.ampFlagLbf {
                    Text(LadderCopy.flagWord)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.orange)
                }
            }
        }
    }

    private func isMarked(_ load: Load) -> Bool {
        ladder.calledNode?.persistentModelID == load.persistentModelID
    }

    private func chargeText(_ load: Load) -> String {
        guard let charge = load.charge else { return LadderNumber.missing }
        return "\(LadderNumber.charge(charge)) \(LadderCopy.unitGrains)"
    }

    private func cardLabel(_ load: Load, marked: Bool) -> String {
        let stats = load.statistics
        var parts = [
            chargeText(load),
            "\(LadderCopy.columnFPS) \(stats.mean.map(LadderNumber.fps) ?? LadderNumber.missing)",
            "\(LadderCopy.columnSD) \(LadderNumber.sd(stats.sampleSD))",
            "\(LadderCopy.columnES) \(LadderNumber.es(stats.extremeSpread))",
        ]
        if let size = load.groupSize {
            parts.append("\(LadderCopy.columnGroup) \(LadderNumber.group(size))")
        }
        if let high = load.ampPeaks.map(\.peakLbf).max() {
            var amp = "\(LadderCopy.columnAMP) \(LadderNumber.ampPeak(high)) \(LadderCopy.unitLbf)"
            if high >= ladder.ampFlagLbf {
                amp += ", \(LadderCopy.flagWord)"
            }
            parts.append(amp)
        }
        if marked {
            parts.append(LadderCopy.nodeBadge)
        }
        return parts.joined(separator: ", ")
    }
}
