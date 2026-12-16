#if canImport(SwiftData)
import Foundation
import NodeFinderCore
import SwiftData

/// A charge ladder. Constants (lots, brass volume, case prep) live here.
/// The hand-called node and the rule's suggestion are separate.
@Model
public final class LoadTest {
    public var date: Date?
    public var distance: Double?
    public var shotCount: Int = 0
    public var purpose: String = ""
    public var sessionNote: String = ""
    public var brassVolumeGrH2O: Double?
    public var die: String = ""
    public var bushing: String = ""
    public var mandrel: String = ""
    public var method: String = ""
    public var crimp: String = ""
    public var seating: String = ""
    public var bulletText: String = ""
    public var powderText: String = ""
    public var primerText: String = ""
    public var brassText: String = ""
    public var ampFlagLbf: Double = 80

    public var bulletLot: ComponentLot?
    public var powderLot: ComponentLot?
    public var primerLot: ComponentLot?
    public var brassLot: ComponentLot?

    @Relationship(deleteRule: .cascade, inverse: \Load.loadTest)
    public var loads: [Load] = []

    /// Hand-called node. No inverse: `loads` already relates LoadTest to Load.
    @Relationship(deleteRule: .nullify)
    public var calledNode: Load?

    public var cartridge: Cartridge?

    /// The node the rule finds from this ladder's charges, using default settings.
    public var suggestedNode: Load? {
        let steps = loads.compactMap { $0.chargeStep() }
        guard let suggestion = evaluateNodeRule(steps: steps).suggestion else { return nil }
        return loads
            .sorted { lhs, rhs in
                switch (lhs.charge, rhs.charge) {
                case let (left?, right?):
                    return left < right
                case (.some, nil):
                    return true
                case (nil, _):
                    return false
                }
            }
            .first { load in
                guard let charge = load.charge else { return false }
                return abs(charge - suggestion.nodeCharge) <= 0.0001
            }
    }

    public init(
        date: Date? = nil,
        distance: Double? = nil,
        shotCount: Int = 0,
        purpose: String = "",
        sessionNote: String = "",
        brassVolumeGrH2O: Double? = nil,
        die: String = "",
        bushing: String = "",
        mandrel: String = "",
        method: String = "",
        crimp: String = "",
        seating: String = "",
        bulletText: String = "",
        powderText: String = "",
        primerText: String = "",
        brassText: String = "",
        ampFlagLbf: Double = 80
    ) {
        self.date = date
        self.distance = distance
        self.shotCount = shotCount
        self.purpose = purpose
        self.sessionNote = sessionNote
        self.brassVolumeGrH2O = brassVolumeGrH2O
        self.die = die
        self.bushing = bushing
        self.mandrel = mandrel
        self.method = method
        self.crimp = crimp
        self.seating = seating
        self.bulletText = bulletText
        self.powderText = powderText
        self.primerText = primerText
        self.brassText = brassText
        self.ampFlagLbf = ampFlagLbf
    }
}
#endif
