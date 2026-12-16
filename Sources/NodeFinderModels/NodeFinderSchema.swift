#if canImport(SwiftData)
import Foundation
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

/// Phase-3 schema: the live models, including lot text, the AMP flag, shot time, and import source.
public enum NodeFinderSchemaV3: VersionedSchema {
    public static var versionIdentifier: Schema.Version { Schema.Version(3, 0, 0) }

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
        [NodeFinderSchemaV1.self, NodeFinderSchemaV2.self, NodeFinderSchemaV3.self]
    }

    public static var stages: [MigrationStage] {
        [migrateV1toV2, migrateV2toV3]
    }

    public static let migrateV1toV2 = MigrationStage.lightweight(
        fromVersion: NodeFinderSchemaV1.self,
        toVersion: NodeFinderSchemaV2.self
    )

    public static let migrateV2toV3 = MigrationStage.lightweight(
        fromVersion: NodeFinderSchemaV2.self,
        toVersion: NodeFinderSchemaV3.self
    )
}

public enum NodeFinderStore {
    /// On-disk store file. Never the generic `default.store`.
    public static let storeFileName = "NodeFinder.store"

    /// Application Support inside the sandbox container when the app is sandboxed.
    /// Computed so it is not shared mutable state.
    public static var storeURL: URL {
        let base = try! FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        return base.appendingPathComponent(storeFileName, isDirectory: false)
    }

    /// CloudKit stays off. Pass `inMemory` for tests (no URL).
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: NodeFinderSchemaV3.self)
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(
                "NodeFinder",
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        } else {
            let url = storeURL
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            configuration = ModelConfiguration(
                "NodeFinder",
                schema: schema,
                url: url,
                cloudKitDatabase: .none
            )
        }
        return try ModelContainer(
            for: schema,
            migrationPlan: NodeFinderMigrationPlan.self,
            configurations: [configuration]
        )
    }

    /// On-disk store at `url`, using the same configuration and migration plan.
    public static func makeContainer(at url: URL) throws -> ModelContainer {
        let schema = Schema(versionedSchema: NodeFinderSchemaV3.self)
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let configuration = ModelConfiguration(
            "NodeFinder",
            schema: schema,
            url: url,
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
