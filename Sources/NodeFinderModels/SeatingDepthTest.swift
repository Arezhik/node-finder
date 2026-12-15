#if canImport(SwiftData)
import Foundation
import SwiftData

/// Seating-depth test at a charge locked from the node, stepped by distance off the lands.
@Model
public final class SeatingDepthTest {
    public var date: Date?
    public var lockedCharge: Double?
    public var touchOAL: Double?
    public var measuredDate: Date?
    public var gage: String = ""

    @Relationship(deleteRule: .cascade, inverse: \Load.seatingDepthTest)
    public var loads: [Load] = []

    public var cartridge: Cartridge?

    public init(
        date: Date? = nil,
        lockedCharge: Double? = nil,
        touchOAL: Double? = nil,
        measuredDate: Date? = nil,
        gage: String = ""
    ) {
        self.date = date
        self.lockedCharge = lockedCharge
        self.touchOAL = touchOAL
        self.measuredDate = measuredDate
        self.gage = gage
    }
}
#endif
