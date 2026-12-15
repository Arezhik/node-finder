#if canImport(SwiftData)
import Foundation
import SwiftData

/// One cartridge in the library: barrel, twist, and the lands measurement.
@Model
public final class Cartridge {
    public var name: String = ""
    public var barrel: String = ""
    public var twist: String = ""
    public var lands: Double?
    public var gage: String = ""
    public var measuredDate: Date?

    @Relationship(deleteRule: .cascade, inverse: \LoadTest.cartridge)
    public var loadTests: [LoadTest] = []

    @Relationship(deleteRule: .cascade, inverse: \SeatingDepthTest.cartridge)
    public var seatingDepthTests: [SeatingDepthTest] = []

    @Relationship(deleteRule: .nullify, inverse: \ResearchNote.cartridge)
    public var researchNotes: [ResearchNote] = []

    public init(
        name: String = "",
        barrel: String = "",
        twist: String = "",
        lands: Double? = nil,
        gage: String = "",
        measuredDate: Date? = nil
    ) {
        self.name = name
        self.barrel = barrel
        self.twist = twist
        self.lands = lands
        self.gage = gage
        self.measuredDate = measuredDate
    }
}
#endif
