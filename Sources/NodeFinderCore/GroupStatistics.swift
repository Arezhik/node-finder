/// One velocity sample. Only `isExcluded` drops a shot from the group.
/// Cold bore is never auto-excluded.
public struct ShotSample: Sendable, Equatable {
    public var fps: Double
    public var isExcluded: Bool

    public init(fps: Double, isExcluded: Bool = false) {
        self.fps = fps
        self.isExcluded = isExcluded
    }
}

/// Mean, sample standard deviation, and extreme spread computed from shots.
/// Nothing here is stored on a model; callers rebuild it from the current shots.
public struct GroupStatistics: Sendable, Equatable {
    public var count: Int
    public var mean: Double?
    public var sampleSD: Double?
    public var extremeSpread: Double?
    public var min: Double?
    public var max: Double?

    public init(shots: [ShotSample]) {
        let included = shots.filter { !$0.isExcluded }
        count = included.count
        guard count > 0 else {
            mean = nil
            sampleSD = nil
            extremeSpread = nil
            min = nil
            max = nil
            return
        }

        let values = included.map(\.fps)
        let total = values.reduce(0, +)
        let average = total / Double(count)
        mean = average
        let low = values.min() ?? average
        let high = values.max() ?? average
        min = low
        max = high
        extremeSpread = high - low

        if count < 2 {
            sampleSD = nil
        } else {
            let squared = values.reduce(0) { partial, value in
                let delta = value - average
                return partial + delta * delta
            }
            sampleSD = (squared / Double(count - 1)).squareRoot()
        }
    }
}
