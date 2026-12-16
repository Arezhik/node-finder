#if canImport(SwiftData)
import NodeFinderCore
import NodeFinderModels
import SwiftData
import XCTest

@MainActor
final class ModelTests: XCTestCase {
    func testInMemoryGraphStatisticsAndCascade() throws {
        let container = try NodeFinderStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let measured = Date(timeIntervalSince1970: 1_700_000_000)

        let cartridge = Cartridge()
        cartridge.name = "6.5 Creedmoor"
        cartridge.barrel = "26 in"
        cartridge.twist = "1:8"
        cartridge.lands = 2.245
        cartridge.gage = "Hornady"
        cartridge.measuredDate = measured

        let bullet = ComponentLot()
        bullet.kind = "bullet"
        bullet.name = "Berger 140"
        bullet.lot = "B140"
        bullet.onHand = 200
        bullet.price = 62.5
        bullet.note = "hybrid"

        let powder = ComponentLot()
        powder.kind = "powder"
        powder.name = "H4350"
        powder.lot = "P1"
        powder.onHand = 3
        powder.price = 48
        powder.note = "8 lb"

        let loadTest = LoadTest()
        loadTest.date = measured
        loadTest.distance = 100
        loadTest.shotCount = 5
        loadTest.purpose = "Find the node"
        loadTest.sessionNote = "Calm morning"
        loadTest.brassVolumeGrH2O = 28.2
        loadTest.die = "Redding"
        loadTest.bushing = "0.288"
        loadTest.mandrel = "0.264"
        loadTest.method = "Anneal, size, mandrel"
        loadTest.crimp = "none"
        loadTest.seating = "0.020 off"
        loadTest.bulletLot = bullet
        loadTest.powderLot = powder
        loadTest.cartridge = cartridge

        // Included fps 2840, 2800, 2800, 2800. Mean 2810.
        // Squared deltas 900 + 100 + 100 + 100 = 1200. Sample SD = sqrt(1200 / 3) = 20.
        // The excluded 2700 is ignored. The cold-bore 2840 stays in.
        let flatA = makeLoad(
            charge: 41,
            fps: [2840, 2700, 2800, 2800, 2800],
            coldBoreIndex: 0,
            excludedIndex: 1,
            oal: 2.810,
            groupSize: 0.42,
            note: "flat",
            crimp: "none"
        )
        let flatB = makeLoad(
            charge: 42,
            fps: [2810, 2810, 2810, 2810, 2810],
            oal: 2.805,
            groupSize: 0.38,
            note: "node",
            crimp: "none"
        )
        let rise = makeLoad(
            charge: 43,
            fps: [2830, 2830, 2830, 2830, 2830],
            oal: 2.800,
            groupSize: 0.55,
            note: "rise",
            crimp: "light"
        )
        // Insert out of charge order. The rule sorts before it matches.
        loadTest.loads = [rise, flatA, flatB]
        loadTest.calledNode = rise

        let peak = AmpPeak(caseIndex: 1, peakLbf: 42.5, isFlagged: false)
        flatA.ampPeaks = [peak]

        let seating = SeatingDepthTest()
        seating.date = measured
        seating.lockedCharge = 42
        seating.touchOAL = 2.800
        seating.measuredDate = measured
        seating.gage = "Hornady"
        seating.cartridge = cartridge
        let seatingStep = Load()
        seatingStep.offLandsDistance = 0.020
        seatingStep.oal = 2.780
        seating.loads = [seatingStep]

        let recipe = Recipe()
        recipe.name = "Node load"
        recipe.isFavorite = true
        recipe.isNodeLoad = true
        recipe.summary = "42 gr"
        recipe.load = flatB
        recipe.versions = [RecipeVersion(date: measured, label: "v1", note: "first")]

        let research = ResearchNote()
        research.title = "Ladder"
        research.tags = "node"
        research.body = "Flat then rise."
        research.load = flatB
        research.cartridge = cartridge

        context.insert(cartridge)
        context.insert(bullet)
        context.insert(powder)
        context.insert(loadTest)
        context.insert(seating)
        context.insert(recipe)
        context.insert(research)
        try context.save()

        let stored = try XCTUnwrap(try context.fetch(FetchDescriptor<LoadTest>()).first)
        XCTAssertEqual(stored.cartridge?.name, "6.5 Creedmoor")
        XCTAssertEqual(stored.cartridge?.barrel, "26 in")
        XCTAssertEqual(stored.cartridge?.twist, "1:8")
        XCTAssertEqual(stored.distance, 100)
        XCTAssertEqual(stored.shotCount, 5)
        XCTAssertEqual(stored.purpose, "Find the node")
        XCTAssertEqual(stored.sessionNote, "Calm morning")
        XCTAssertEqual(stored.brassVolumeGrH2O, 28.2)
        XCTAssertEqual(stored.die, "Redding")
        XCTAssertEqual(stored.bushing, "0.288")
        XCTAssertEqual(stored.mandrel, "0.264")
        XCTAssertEqual(stored.method, "Anneal, size, mandrel")
        XCTAssertEqual(stored.crimp, "none")
        XCTAssertEqual(stored.seating, "0.020 off")
        XCTAssertEqual(stored.bulletLot?.kind, "bullet")
        XCTAssertEqual(stored.bulletLot?.name, "Berger 140")
        XCTAssertEqual(stored.bulletLot?.lot, "B140")
        XCTAssertEqual(stored.bulletLot?.onHand, 200)
        XCTAssertEqual(stored.bulletLot?.price, 62.5)
        XCTAssertEqual(stored.powderLot?.name, "H4350")
        XCTAssertEqual(stored.loads.count, 3)

        let storedA = try load(charge: 41, in: stored)
        let ordered = storedA.shots.sorted { $0.index < $1.index }
        XCTAssertEqual(ordered.map(\.index), [0, 1, 2, 3, 4])
        XCTAssertTrue(ordered[0].isColdBore)
        XCTAssertFalse(ordered[0].isExcluded)
        XCTAssertTrue(ordered[1].isExcluded)
        XCTAssertFalse(ordered[1].isColdBore)
        XCTAssertEqual(storedA.oal, 2.810)
        XCTAssertEqual(storedA.groupSize, 0.42)
        XCTAssertEqual(storedA.note, "flat")
        XCTAssertEqual(storedA.crimp, "none")
        XCTAssertEqual(storedA.ampPeaks.count, 1)
        XCTAssertEqual(storedA.ampPeaks.first?.peakLbf, 42.5)

        let samples = ordered.map { ShotSample(fps: $0.fps, isExcluded: $0.isExcluded) }
        let expected = GroupStatistics(shots: samples)
        XCTAssertEqual(storedA.statistics, expected)
        XCTAssertEqual(storedA.statistics.count, 4)
        XCTAssertEqual(storedA.statistics.mean ?? -1, 2810, accuracy: 1e-9)
        XCTAssertEqual(storedA.statistics.sampleSD ?? -1, 20, accuracy: 1e-9)
        XCTAssertEqual(storedA.statistics.extremeSpread ?? -1, 40, accuracy: 1e-9)

        let steps = stored.loads.compactMap { $0.chargeStep() }
        let rule = evaluateNodeRule(steps: steps)
        XCTAssertEqual(rule.suggestion?.nodeCharge, 42)
        XCTAssertEqual(stored.suggestedNode?.charge, 42)
        XCTAssertEqual(stored.calledNode?.charge, 43)
        XCTAssertNotEqual(stored.suggestedNode?.charge, stored.calledNode?.charge)

        let storedSeating = try XCTUnwrap(stored.cartridge?.seatingDepthTests.first)
        XCTAssertEqual(storedSeating.lockedCharge, 42)
        XCTAssertEqual(storedSeating.touchOAL, 2.800)
        XCTAssertEqual(storedSeating.gage, "Hornady")
        XCTAssertEqual(storedSeating.measuredDate, measured)
        XCTAssertEqual(storedSeating.loads.first?.offLandsDistance, 0.020)

        let storedRecipe = try XCTUnwrap(try context.fetch(FetchDescriptor<Recipe>()).first)
        XCTAssertTrue(storedRecipe.isFavorite)
        XCTAssertTrue(storedRecipe.isNodeLoad)
        XCTAssertEqual(storedRecipe.summary, "42 gr")
        XCTAssertEqual(storedRecipe.load?.charge, 42)
        XCTAssertEqual(storedRecipe.versions.first?.label, "v1")
        XCTAssertEqual(storedRecipe.versions.first?.note, "first")

        let storedNote = try XCTUnwrap(try context.fetch(FetchDescriptor<ResearchNote>()).first)
        XCTAssertEqual(storedNote.title, "Ladder")
        XCTAssertEqual(storedNote.tags, "node")
        XCTAssertEqual(storedNote.body, "Flat then rise.")
        XCTAssertEqual(storedNote.load?.charge, 42)
        XCTAssertEqual(storedNote.cartridge?.name, "6.5 Creedmoor")

        context.delete(bullet)
        try context.save()
        let afterLotDelete = try XCTUnwrap(try context.fetch(FetchDescriptor<LoadTest>()).first)
        XCTAssertNil(afterLotDelete.bulletLot)
        XCTAssertEqual(afterLotDelete.powderLot?.lot, "P1")
        XCTAssertEqual(afterLotDelete.loads.count, 3)

        let storedCartridge = try XCTUnwrap(afterLotDelete.cartridge)
        context.delete(storedCartridge)
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<LoadTest>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Load>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shot>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<AmpPeak>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SeatingDepthTest>()), 0)
    }

    func testPhaseThreeFieldsDefaultAndRoundTrip() throws {
        let fresh = LoadTest()
        XCTAssertEqual(fresh.ampFlagLbf, 80)
        XCTAssertEqual(fresh.bulletText, "")
        XCTAssertEqual(fresh.powderText, "")
        XCTAssertEqual(fresh.primerText, "")
        XCTAssertEqual(fresh.brassText, "")
        XCTAssertNil(Shot().time)
        XCTAssertEqual(Load().importSourceName, "")

        let container = try NodeFinderStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let when = Date(timeIntervalSince1970: 1_700_000_000)
        let ladder = LoadTest(
            bulletText: "Berger 140 Hybrid lot 123",
            powderText: "H4350 lot 9",
            primerText: "CCI 450",
            brassText: "Lapua lot 4",
            ampFlagLbf: 96
        )
        let load = Load(charge: 41.7, importSourceName: "session.xlsx")
        load.shots = [Shot(index: 0, fps: 2800, time: when)]
        ladder.loads = [load]
        context.insert(ladder)
        try context.save()

        let stored = try XCTUnwrap(try context.fetch(FetchDescriptor<LoadTest>()).first)
        XCTAssertEqual(stored.bulletText, "Berger 140 Hybrid lot 123")
        XCTAssertEqual(stored.powderText, "H4350 lot 9")
        XCTAssertEqual(stored.primerText, "CCI 450")
        XCTAssertEqual(stored.brassText, "Lapua lot 4")
        XCTAssertEqual(stored.ampFlagLbf, 96)
        XCTAssertEqual(stored.loads.first?.importSourceName, "session.xlsx")
        XCTAssertEqual(stored.loads.first?.shots.first?.time, when)
    }

    func testSuggestedNodeMatchesOutOfOrderArithmeticCharges() throws {
        let container = try NodeFinderStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let ladder = LoadTest()
        let firstCharge = 40.0 + 1.7
        let nodeCharge = firstCharge + 0.3
        let riseCharge = nodeCharge + 0.3

        func step(_ charge: Double, fps: Double, note: String) -> Load {
            let load = Load()
            load.charge = charge
            load.note = note
            load.shots = (0..<5).map { index in
                let shot = Shot()
                shot.index = index
                shot.fps = fps
                return shot
            }
            return load
        }

        ladder.loads = [
            step(riseCharge, fps: 2825, note: "rise"),
            step(nodeCharge, fps: 2800, note: "node"),
            step(firstCharge, fps: 2804, note: "first"),
        ]
        context.insert(ladder)
        try context.save()

        let stored = try XCTUnwrap(try context.fetch(FetchDescriptor<LoadTest>()).first)
        let suggested = try XCTUnwrap(stored.suggestedNode)
        XCTAssertEqual(suggested.note, "node")
        XCTAssertEqual(suggested.charge ?? -1, nodeCharge, accuracy: 0.0001)
    }

    func testLightweightMigrationFromFrozenV2() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("NodeFinderMigration-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let storeURL = directory.appendingPathComponent("NodeFinder.store")

        try writeFrozenV2(at: storeURL)

        let migrated = try NodeFinderStore.makeContainer(at: storeURL)
        let context = ModelContext(migrated)
        let cartridges = try context.fetch(FetchDescriptor<Cartridge>())
        XCTAssertEqual(cartridges.count, 1)
        XCTAssertEqual(cartridges.first?.name, ".308 Winchester")
        let ladders = try context.fetch(FetchDescriptor<LoadTest>())
        XCTAssertEqual(ladders.count, 1)
        let ladder = try XCTUnwrap(ladders.first)
        XCTAssertEqual(ladder.purpose, "charge ladder")
        XCTAssertEqual(ladder.ampFlagLbf, 80)
        XCTAssertEqual(ladder.bulletText, "")
        XCTAssertEqual(ladder.powderText, "")
        XCTAssertEqual(ladder.primerText, "")
        XCTAssertEqual(ladder.brassText, "")
        XCTAssertEqual(ladder.cartridge?.name, ".308 Winchester")
    }

    private func writeFrozenV2(at storeURL: URL) throws {
        let schema = Schema(versionedSchema: NodeFinderSchemaV2.self)
        let configuration = ModelConfiguration(
            "NodeFinder",
            schema: schema,
            url: storeURL,
            cloudKitDatabase: .none
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        let cartridge = NodeFinderSchemaV2.Cartridge()
        cartridge.name = ".308 Winchester"
        let ladder = NodeFinderSchemaV2.LoadTest()
        ladder.purpose = "charge ladder"
        ladder.cartridge = cartridge
        context.insert(cartridge)
        context.insert(ladder)
        try context.save()
    }

    func testStoreURLIsNamedNodeFinderStore() {
        let url = NodeFinderStore.storeURL
        XCTAssertEqual(url.lastPathComponent, "NodeFinder.store")
        XCTAssertFalse(url.path(percentEncoded: false).contains("default.store"))
    }

    private func makeLoad(
        charge: Double,
        fps: [Double],
        coldBoreIndex: Int? = nil,
        excludedIndex: Int? = nil,
        oal: Double,
        groupSize: Double,
        note: String,
        crimp: String
    ) -> Load {
        let load = Load()
        load.charge = charge
        load.oal = oal
        load.groupSize = groupSize
        load.note = note
        load.crimp = crimp
        load.shots = fps.enumerated().map { index, value in
            let shot = Shot()
            shot.index = index
            shot.fps = value
            shot.isColdBore = index == coldBoreIndex
            shot.isExcluded = index == excludedIndex
            return shot
        }
        return load
    }

    private func load(charge: Double, in test: LoadTest) throws -> Load {
        try XCTUnwrap(test.loads.first { $0.charge == charge })
    }
}
#endif
