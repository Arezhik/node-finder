#if canImport(SwiftData)
import Foundation
import SwiftData

/// Frozen phase-2 schema. These nested models are not the live classes: two versions
/// that share one class cannot be told apart.
public enum NodeFinderSchemaV2: VersionedSchema {
    public static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }

    public static var models: [any PersistentModel.Type] {
        [
            ShellPlaceholder.self,
            Cartridge.self,
            ComponentLot.self,
            LoadTest.self,
            Load.self,
            Shot.self,
            AmpPeak.self,
            SeatingDepthTest.self,
            Recipe.self,
            RecipeVersion.self,
            ResearchNote.self,
        ]
    }

    @Model
    public final class ShellPlaceholder {
        public init() {}
    }

    @Model
    public final class Cartridge {
        public var name: String = ""
        public var barrel: String = ""
        public var twist: String = ""
        public var lands: Double? = nil
        public var gage: String = ""
        public var measuredDate: Date? = nil

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.LoadTest.cartridge)
        public var loadTests: [LoadTest] = []

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.SeatingDepthTest.cartridge)
        public var seatingDepthTests: [SeatingDepthTest] = []

        @Relationship(deleteRule: .nullify, inverse: \NodeFinderSchemaV2.ResearchNote.cartridge)
        public var researchNotes: [ResearchNote] = []

        public init() {}
    }

    @Model
    public final class ComponentLot {
        public var kind: String = ""
        public var name: String = ""
        public var lot: String = ""
        public var onHand: Int = 0
        public var price: Double? = nil
        public var note: String = ""

        @Relationship(deleteRule: .nullify, inverse: \NodeFinderSchemaV2.LoadTest.bulletLot)
        public var bulletTests: [LoadTest] = []

        @Relationship(deleteRule: .nullify, inverse: \NodeFinderSchemaV2.LoadTest.powderLot)
        public var powderTests: [LoadTest] = []

        @Relationship(deleteRule: .nullify, inverse: \NodeFinderSchemaV2.LoadTest.primerLot)
        public var primerTests: [LoadTest] = []

        @Relationship(deleteRule: .nullify, inverse: \NodeFinderSchemaV2.LoadTest.brassLot)
        public var brassTests: [LoadTest] = []

        public init() {}
    }

    @Model
    public final class LoadTest {
        public var date: Date? = nil
        public var distance: Double? = nil
        public var shotCount: Int = 0
        public var purpose: String = ""
        public var sessionNote: String = ""
        public var brassVolumeGrH2O: Double? = nil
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

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.Load.loadTest)
        public var loads: [Load] = []

        @Relationship(deleteRule: .nullify)
        public var calledNode: Load?

        public var cartridge: Cartridge?

        public init() {}
    }

    @Model
    public final class Load {
        public var charge: Double? = nil
        public var offLandsDistance: Double? = nil
        public var oal: Double? = nil
        public var groupSize: Double? = nil
        public var note: String = ""
        public var crimp: String = ""

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.Shot.load)
        public var shots: [Shot] = []

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.AmpPeak.load)
        public var ampPeaks: [AmpPeak] = []

        public var loadTest: LoadTest?
        public var seatingDepthTest: SeatingDepthTest?
        public var recipes: [Recipe] = []
        public var researchNotes: [ResearchNote] = []

        public init() {}
    }

    @Model
    public final class Shot {
        public var index: Int = 0
        public var fps: Double = 0
        public var isColdBore: Bool = false
        public var isExcluded: Bool = false
        public var load: Load?

        public init() {}
    }

    @Model
    public final class AmpPeak {
        public var caseIndex: Int = 0
        public var peakLbf: Double = 0
        public var isFlagged: Bool = false
        public var load: Load?

        public init() {}
    }

    @Model
    public final class SeatingDepthTest {
        public var date: Date? = nil
        public var lockedCharge: Double? = nil
        public var touchOAL: Double? = nil
        public var measuredDate: Date? = nil
        public var gage: String = ""

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.Load.seatingDepthTest)
        public var loads: [Load] = []

        public var cartridge: Cartridge?

        public init() {}
    }

    @Model
    public final class Recipe {
        public var name: String = ""
        public var isFavorite: Bool = false
        public var isNodeLoad: Bool = false
        public var summary: String = ""

        @Relationship(deleteRule: .nullify, inverse: \NodeFinderSchemaV2.Load.recipes)
        public var load: Load?

        @Relationship(deleteRule: .cascade, inverse: \NodeFinderSchemaV2.RecipeVersion.recipe)
        public var versions: [RecipeVersion] = []

        public init() {}
    }

    @Model
    public final class RecipeVersion {
        public var date: Date? = nil
        public var label: String = ""
        public var note: String = ""
        public var recipe: Recipe?

        public init() {}
    }

    @Model
    public final class ResearchNote {
        public var title: String = ""
        public var tags: String = ""
        public var body: String = ""
        public var load: Load?
        public var cartridge: Cartridge?

        public init() {}
    }
}
#endif
