/// Chart values for one charge ladder. The caller passes that ladder's steps.
/// Seating-depth charts stay empty in this phase: there is no seating data
/// source, so no seating series is built.
///
/// Excluded shots are omitted from every value through `GroupStatistics`.
/// A missing value stays in the series with a nil `value`, and the segment
/// index increments after that point so the line breaks before the next one.

public struct AnalysisStepInput: Sendable, Equatable {
    /// Stable token of the load.
    public var id: String
    public var charge: Double?
    public var shots: [ShotSample]
    public var groupSize: Double?
    /// Case AMP peaks for this load, in pounds-force.
    public var ampPeaks: [Double]

    public init(
        id: String,
        charge: Double?,
        shots: [ShotSample],
        groupSize: Double?,
        ampPeaks: [Double]
    ) {
        self.id = id
        self.charge = charge
        self.shots = shots
        self.groupSize = groupSize
        self.ampPeaks = ampPeaks
    }
}

/// Switcher metrics for the charge-ladder chart.
public enum AnalysisMetric: String, Sendable, CaseIterable {
    case fps
    case sd
    case es
    case group
}

/// One charge step on a metric chart. `value` is nil when that metric cannot
/// be plotted. `segment` is the line segment; it increments after each missing
/// value so neighbors on either side of a gap are not connected.
public struct LadderChartPoint: Sendable, Equatable, Identifiable {
    public var id: String
    public var charge: Double
    public var value: Double?
    public var segment: Int
    public var isNode: Bool

    public init(id: String, charge: Double, value: Double?, segment: Int, isNode: Bool) {
        self.id = id
        self.charge = charge
        self.value = value
        self.segment = segment
        self.isNode = isNode
    }
}

/// Flat pair plus the rising charge, taken from the node-rule match.
public struct NodeBand: Sendable, Equatable {
    public var firstCharge: Double
    public var nodeCharge: Double
    public var riseCharge: Double

    public init(firstCharge: Double, nodeCharge: Double, riseCharge: Double) {
        self.firstCharge = firstCharge
        self.nodeCharge = nodeCharge
        self.riseCharge = riseCharge
    }
}

/// One load on the AMP-versus-SD scatter. Only steps with a sample SD and at
/// least one AMP peak are included.
public struct AmpSDPoint: Sendable, Equatable, Identifiable {
    public var id: String
    public var charge: Double
    public var sd: Double
    public var maxAmp: Double
    public var flagged: Bool

    public init(id: String, charge: Double, sd: Double, maxAmp: Double, flagged: Bool) {
        self.id = id
        self.charge = charge
        self.sd = sd
        self.maxAmp = maxAmp
        self.flagged = flagged
    }
}

public enum AnalysisSeries {
    /// Charge steps only, sorted by charge then id. The marked node is the
    /// called load when `calledNodeID` is set, otherwise the suggested load.
    public static func ladderPoints(
        steps: [AnalysisStepInput],
        metric: AnalysisMetric,
        calledNodeID: String?,
        suggestedNodeID: String?
    ) -> [LadderChartPoint] {
        let markedID = calledNodeID ?? suggestedNodeID
        var segment = 0
        var points: [LadderChartPoint] = []
        for step in charged(steps) {
            let value = metricValue(step.input, metric: metric)
            points.append(
                LadderChartPoint(
                    id: step.input.id,
                    charge: step.charge,
                    value: value,
                    segment: segment,
                    isNode: step.input.id == markedID
                )
            )
            if value == nil {
                segment += 1
            }
        }
        return points
    }

    /// Shades the flat pair whose node charge is within 0.001 gr of the marked
    /// charge (called, otherwise suggested). No band when that charge is not a
    /// node-rule match.
    public static func nodeBand(
        steps: [AnalysisStepInput],
        calledNodeCharge: Double?,
        suggestedNodeCharge: Double?
    ) -> NodeBand? {
        guard let marked = calledNodeCharge ?? suggestedNodeCharge else { return nil }
        let chargeSteps = charged(steps).map { step in
            ChargeStep(charge: step.charge, shots: step.input.shots)
        }
        let result = evaluateNodeRule(steps: chargeSteps)
        guard let match = result.matches.first(where: { abs($0.nodeCharge - marked) <= 0.001 }) else {
            return nil
        }
        return NodeBand(
            firstCharge: match.firstCharge,
            nodeCharge: match.nodeCharge,
            riseCharge: match.riseCharge
        )
    }

    /// Highest case peak versus sample SD. Flagged when that peak is at or
    /// above `ampFlagLbf`.
    public static func ampSDPoints(
        steps: [AnalysisStepInput],
        ampFlagLbf: Double
    ) -> [AmpSDPoint] {
        charged(steps).compactMap { step in
            let statistics = GroupStatistics(shots: step.input.shots)
            guard let sd = statistics.sampleSD, let maxAmp = step.input.ampPeaks.max() else {
                return nil
            }
            return AmpSDPoint(
                id: step.input.id,
                charge: step.charge,
                sd: sd,
                maxAmp: maxAmp,
                flagged: maxAmp >= ampFlagLbf
            )
        }
    }

    /// Steps that have a charge and at least one kept shot.
    public static func plottedStepCount(steps: [AnalysisStepInput]) -> Int {
        steps.reduce(into: 0) { count, step in
            guard step.charge != nil else { return }
            if GroupStatistics(shots: step.shots).mean != nil {
                count += 1
            }
        }
    }

    /// Page-level "Not enough to plot" when fewer than two steps have a mean.
    public static func hasEnoughToPlot(steps: [AnalysisStepInput]) -> Bool {
        plottedStepCount(steps: steps) >= 2
    }

    /// Per-chart empty line when every point on that metric is missing.
    public static func metricHasData(points: [LadderChartPoint]) -> Bool {
        points.contains { $0.value != nil }
    }

    private struct ChargedStep {
        var input: AnalysisStepInput
        var charge: Double
    }

    private static func charged(_ steps: [AnalysisStepInput]) -> [ChargedStep] {
        steps.compactMap { step in
            guard let charge = step.charge else { return nil }
            return ChargedStep(input: step, charge: charge)
        }
        .sorted { lhs, rhs in
            if lhs.charge == rhs.charge {
                return lhs.input.id < rhs.input.id
            }
            return lhs.charge < rhs.charge
        }
    }

    private static func metricValue(_ step: AnalysisStepInput, metric: AnalysisMetric) -> Double? {
        let statistics = GroupStatistics(shots: step.shots)
        switch metric {
        case .fps:
            return statistics.mean
        case .sd:
            return statistics.sampleSD
        case .es:
            return statistics.extremeSpread
        case .group:
            return step.groupSize
        }
    }
}

public enum AnalysisCaption {
    /// Nil when there is no band. The click-to-open sentence is UI copy.
    public static func make(band: NodeBand?) -> String? {
        guard let band else { return nil }
        let first = LadderNumber.charge(band.firstCharge)
        let node = LadderNumber.charge(band.nodeCharge)
        let rise = LadderNumber.charge(band.riseCharge)
        return AnalysisCopy.captionRise(first: first, node: node, rise: rise)
    }

    /// Page caption for the selected metric.
    /// FPS with a band uses the rise sentence. When the rise charge is not past
    /// the node (the flat pair is the last two charges), the no-rise sentence is used.
    /// FPS with no band is the empty-node sentence. Other metrics share one line.
    /// `hasMarkedNode` is true when the marked charge was called by the shooter.
    public static func make(band: NodeBand?, metric: AnalysisMetric, hasMarkedNode: Bool) -> String {
        guard metric == .fps else {
            return AnalysisCopy.captionOtherMetrics
        }
        guard let band else {
            return AnalysisCopy.captionNoNode
        }
        let first = LadderNumber.charge(band.firstCharge)
        let node = LadderNumber.charge(band.nodeCharge)
        if band.riseCharge > band.nodeCharge + 0.001 {
            let rise = LadderNumber.charge(band.riseCharge)
            return AnalysisCopy.captionRise(first: first, node: node, rise: rise)
        }
        if hasMarkedNode {
            return AnalysisCopy.captionNoRise(first: first, node: node)
        }
        return AnalysisCopy.captionNoRise(first: first, node: node)
    }
}
