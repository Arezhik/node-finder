#if canImport(SwiftData)
import SwiftData

/// A component lot. `kind` is a raw string: bullet, powder, primer, or brass.
@Model
public final class ComponentLot {
    public var kind: String = ""
    public var name: String = ""
    public var lot: String = ""
    public var onHand: Int = 0
    public var price: Double?
    public var note: String = ""

    @Relationship(deleteRule: .nullify, inverse: \LoadTest.bulletLot)
    public var bulletTests: [LoadTest] = []

    @Relationship(deleteRule: .nullify, inverse: \LoadTest.powderLot)
    public var powderTests: [LoadTest] = []

    @Relationship(deleteRule: .nullify, inverse: \LoadTest.primerLot)
    public var primerTests: [LoadTest] = []

    @Relationship(deleteRule: .nullify, inverse: \LoadTest.brassLot)
    public var brassTests: [LoadTest] = []

    public init(
        kind: String = "",
        name: String = "",
        lot: String = "",
        onHand: Int = 0,
        price: Double? = nil,
        note: String = ""
    ) {
        self.kind = kind
        self.name = name
        self.lot = lot
        self.onHand = onHand
        self.price = price
        self.note = note
    }
}
#endif
