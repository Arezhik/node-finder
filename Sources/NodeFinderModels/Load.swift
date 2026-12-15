#if canImport(SwiftData)
import NodeFinderCore
import SwiftData

/// One ladder step: a charge or a distance off the lands, plus its shots.
@Model
public final class Load {
    public var charge: Double?
    public var offLandsDistance: Double?
    public var oal: Double?
    public var groupSize: Double?
    public var note: String = ""
    public var crimp: String = ""
    public var importSourceName: String = ""

    @Relationship(deleteRule: .cascade, inverse: \Shot.load)
    public var shots: [Shot] = []

    @Relationship(deleteRule: .cascade, inverse: \AmpPeak.load)
    public var ampPeaks: [AmpPeak] = []

    public var loadTest: LoadTest?
    public var seatingDepthTest: SeatingDepthTest?
    public var recipes: [Recipe] = []
    public var researchNotes: [ResearchNote] = []

    /// Mean, sample SD, and extreme spread from shots. Never stored.
    /// Cold-bore stays in the group unless `isExcluded` is set.
    public var statistics: GroupStatistics {
        GroupStatistics(shots: shots.map { ShotSample(fps: $0.fps, isExcluded: $0.isExcluded) })
    }

    public init(
        charge: Double? = nil,
        offLandsDistance: Double? = nil,
        oal: Double? = nil,
        groupSize: Double? = nil,
        note: String = "",
        crimp: String = "",
        importSourceName: String = ""
    ) {
        self.charge = charge
        self.offLandsDistance = offLandsDistance
        self.oal = oal
        self.groupSize = groupSize
        self.note = note
        self.crimp = crimp
        self.importSourceName = importSourceName
    }

    /// Charge step for the node rule. Seating-depth steps without a charge are omitted.
    public func chargeStep() -> ChargeStep? {
        guard let charge else { return nil }
        return ChargeStep(
            charge: charge,
            shots: shots.map { ShotSample(fps: $0.fps, isExcluded: $0.isExcluded) }
        )
    }
}
#endif
