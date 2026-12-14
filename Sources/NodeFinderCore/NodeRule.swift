/// One charge step on a ladder. Shots are plain samples; cold-bore is never
/// auto-excluded. Only `ShotSample.isExcluded` removes a reading.
public struct ChargeStep: Sendable, Equatable {
    public var charge: Double
    public var shots: [ShotSample]

    public init(charge: Double, shots: [ShotSample]) {
        self.charge = charge
        self.shots = shots
    }
}

/// Locked node-rule thresholds. Flat and rise are absolute fps, not percents.
public struct NodeRuleSettings: Sendable, Equatable {
    public var flatWithinFPS: Double
    public var riseOverFPS: Double
    public var minShots: Int

    public init(flatWithinFPS: Double = 10, riseOverFPS: Double = 10, minShots: Int = 3) {
        self.flatWithinFPS = flatWithinFPS
        self.riseOverFPS = riseOverFPS
        self.minShots = minShots
    }
}

/// Means of the two charge steps that formed a flat pair, in charge order.
public struct FlatPairMeans: Sendable, Equatable {
    public var first: Double
    public var second: Double

    public init(first: Double, second: Double) {
        self.first = first
        self.second = second
    }
}

/// One place the rule finds a node. `nodeCharge` is the second charge of the flat pair.
public struct NodeMatch: Sendable, Equatable {
    public var nodeCharge: Double
    public var firstCharge: Double
    public var riseCharge: Double
    public var flatPairMeans: FlatPairMeans
    public var riseMean: Double

    public init(
        nodeCharge: Double,
        firstCharge: Double,
        riseCharge: Double,
        flatPairMeans: FlatPairMeans,
        riseMean: Double
    ) {
        self.nodeCharge = nodeCharge
        self.firstCharge = firstCharge
        self.riseCharge = riseCharge
        self.flatPairMeans = flatPairMeans
        self.riseMean = riseMean
    }
}

/// Every match in ascending charge order, plus the lowest-charge suggestion.
public struct NodeRuleResult: Sendable, Equatable {
    public var matches: [NodeMatch]
    public var suggestion: NodeMatch?

    public init(matches: [NodeMatch], suggestion: NodeMatch?) {
        self.matches = matches
        self.suggestion = suggestion
    }
}

/// Two adjacent qualifying charge steps whose means are flat, then a rise on the next charge.
///
/// Steps are sorted by charge. A step qualifies only with at least `minShots` included shots.
/// Windows are three consecutive sorted steps; a step that does not qualify breaks adjacency.
/// Flat is `abs(mean(b) - mean(a)) <= flatWithinFPS`. Rise is
/// `mean(c) - max(mean(a), mean(b)) > riseOverFPS`. The node is `b`.
public func evaluateNodeRule(
    steps: [ChargeStep],
    settings: NodeRuleSettings = NodeRuleSettings()
) -> NodeRuleResult {
    let sorted = steps.sorted { $0.charge < $1.charge }
    guard sorted.count >= 3 else {
        return NodeRuleResult(matches: [], suggestion: nil)
    }

    var matches: [NodeMatch] = []
    for index in 0...(sorted.count - 3) {
        let first = sorted[index]
        let second = sorted[index + 1]
        let third = sorted[index + 2]
        guard
            let meanA = qualifyingMean(first, settings: settings),
            let meanB = qualifyingMean(second, settings: settings),
            let meanC = qualifyingMean(third, settings: settings)
        else {
            continue
        }
        let flat = abs(meanB - meanA) <= settings.flatWithinFPS
        let rise = meanC - max(meanA, meanB) > settings.riseOverFPS
        guard flat && rise else { continue }
        matches.append(
            NodeMatch(
                nodeCharge: second.charge,
                firstCharge: first.charge,
                riseCharge: third.charge,
                flatPairMeans: FlatPairMeans(first: meanA, second: meanB),
                riseMean: meanC
            )
        )
    }

    return NodeRuleResult(matches: matches, suggestion: matches.first)
}

private func qualifyingMean(_ step: ChargeStep, settings: NodeRuleSettings) -> Double? {
    let statistics = GroupStatistics(shots: step.shots)
    guard statistics.count >= settings.minShots else { return nil }
    return statistics.mean
}
