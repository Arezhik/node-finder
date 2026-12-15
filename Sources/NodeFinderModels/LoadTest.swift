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
        return loads.first { $0.charge == suggestion.nodeCharge }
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
        seating: String = ""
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
    }
}
#endif
