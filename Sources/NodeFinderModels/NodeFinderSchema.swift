#if canImport(SwiftData)
import SwiftData

/// Frozen phase-1 schema: the empty placeholder only.
public enum NodeFinderSchemaV1: VersionedSchema {
    public static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    public static var models: [any PersistentModel.Type] {
        [ShellPlaceholder.self]
    }

    @Model
    public final class ShellPlaceholder {
        public init() {}
    }
}

/// Phase-2 schema: the placeholder plus the cartridge, ladder, and library models.
public enum NodeFinderSchemaV2: VersionedSchema {
    public static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }

    public static var models: [any PersistentModel.Type] {
        [
            NodeFinderModels.ShellPlaceholder.self,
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
}

public enum NodeFinderMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] {
        [NodeFinderSchemaV1.self, NodeFinderSchemaV2.self]
    }

    public static var stages: [MigrationStage] {
        [migrateV1toV2]
    }

    public static let migrateV1toV2 = MigrationStage.lightweight(
        fromVersion: NodeFinderSchemaV1.self,
        toVersion: NodeFinderSchemaV2.self
    )
}

public enum NodeFinderStore {
    /// CloudKit stays off. Pass `inMemory` for tests.
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: NodeFinderSchemaV2.self)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )
        return try ModelContainer(
            for: schema,
            migrationPlan: NodeFinderMigrationPlan.self,
            configurations: [configuration]
        )
    }
}
#endif
