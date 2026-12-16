import Foundation

/// Rows or cards for the charge ladder. Cards is the default in this phase.
public enum LadderLayout: String, Sendable, CaseIterable, Hashable, Identifiable {
    case rows
    case cards

    public var id: String { rawValue }
}

/// One chronograph reading for exclusion copy. Cold bore is never auto-excluded.
public struct InspectorShot: Sendable, Equatable {
    public var index: Int
    public var fps: Double
    public var isColdBore: Bool
    public var isExcluded: Bool

    public init(index: Int, fps: Double, isColdBore: Bool, isExcluded: Bool) {
        self.index = index
        self.fps = fps
        self.isColdBore = isColdBore
        self.isExcluded = isExcluded
    }
}

public enum ExcludedLine {
    /// Nil when nothing is excluded. "No shots kept" when every shot is excluded.
    /// Otherwise the excluded velocities in index order. The cold-bore suffix is
    /// added only when an excluded shot is the cold bore.
    public static func make(shots: [InspectorShot]) -> String? {
        let excluded = shots.sorted { $0.index < $1.index }.filter(\.isExcluded)
        if excluded.isEmpty {
            return nil
        }
        if !shots.isEmpty, excluded.count == shots.count {
            return LadderCopy.noShotsKept
        }
        let velocities = excluded.map { LadderNumber.fps($0.fps) }.joined(separator: ", ")
        let coldBore = excluded.contains(where: \.isColdBore)
        return LadderCopy.excludedVelocities(velocities, coldBore: coldBore)
    }
}

public enum AmpFlags {
    /// Case numbers are 1-based positions. A peak at the threshold is flagged.
    public static func flaggedCases(peaks: [Double], threshold: Double) -> [Int] {
        peaks.enumerated().compactMap { index, peak in
            peak >= threshold ? index + 1 : nil
        }
    }

    public static func warningLines(peaks: [Double], threshold: Double) -> [String] {
        flaggedCases(peaks: peaks, threshold: threshold).map { number in
            LadderCopy.ampWarning(
                caseNumber: number,
                lbf: LadderNumber.ampPeak(peaks[number - 1])
            )
        }
    }
}

public enum NodeLines {
    /// "No node marked." or "Node marked at <charge> gr.", plus "Rule suggests <charge> gr."
    /// when the suggestion exists and differs from the marked charge by 0.001 gr or more.
    /// Charges are logged to 0.1 gr, so a smaller gap is the same step.
    public static func make(markedCharge: Double?, suggestedCharge: Double?) -> [String] {
        var lines: [String] = []
        if let markedCharge {
            lines.append(LadderCopy.nodeMarkedAt(charge: LadderNumber.charge(markedCharge)))
        } else {
            lines.append(LadderCopy.noNodeMarked)
        }
        if let suggestedCharge {
            let differs: Bool
            if let markedCharge {
                differs = abs(markedCharge - suggestedCharge) >= 0.001
            } else {
                differs = true
            }
            if differs {
                lines.append(LadderCopy.ruleSuggests(charge: LadderNumber.charge(suggestedCharge)))
            }
        }
        return lines
    }
}

public enum CardGrid {
    /// Two columns from the 380 pt page minimum through 420 pt.
    /// Three columns at the 556 pt ideal page width and wider.
    public static func columns(forWidth width: Double) -> Int {
        width >= 556 ? 3 : 2
    }
}
