import Foundation
import NodeFinderCore
import NodeFinderImport
import NodeFinderModels
import SwiftData

enum LadderModelToken {
    static func string(for id: PersistentIdentifier) -> String {
        let raw = String(describing: id)
        let filtered = raw.filter { $0.isLetter || $0.isNumber }
        return filtered.isEmpty ? "item" : filtered
    }
}

/// SwiftData writes for cartridges, ladders, and logged groups. Each call saves.
@MainActor
enum LadderActions {
    /// Newest date wins. Equal dates break the tie by the load-test token, larger wins,
    /// so the choice does not flip between launches.
    static func currentLadder(for cartridge: Cartridge) -> LoadTest? {
        cartridge.loadTests.max { lhs, rhs in
            let leftDate = lhs.date ?? .distantPast
            let rightDate = rhs.date ?? .distantPast
            if leftDate != rightDate {
                return leftDate < rightDate
            }
            return LadderModelToken.string(for: lhs.persistentModelID)
                < LadderModelToken.string(for: rhs.persistentModelID)
        }
    }

    @discardableResult
    static func createCartridge(
        name: String,
        barrel: String,
        twist: String,
        lands: Double?,
        gage: String,
        in context: ModelContext
    ) throws -> Cartridge {
        let cartridge = Cartridge(
            name: name,
            barrel: barrel,
            twist: twist,
            lands: lands,
            gage: gage
        )
        context.insert(cartridge)
        try context.save()
        return cartridge
    }

    static func renameCartridge(_ cartridge: Cartridge, to name: String, in context: ModelContext) throws {
        cartridge.name = name
        try context.save()
    }

    static func deleteCartridge(_ cartridge: Cartridge, in context: ModelContext) throws {
        context.delete(cartridge)
        try context.save()
    }

    @discardableResult
    static func startLadder(
        for cartridge: Cartridge,
        values: StartLadderValidation,
        date: Date,
        in context: ModelContext
    ) throws -> LoadTest {
        let seating = SeatingHeld(offLands: values.offLands, oal: values.oal).text
        let ladder = LoadTest(
            date: date,
            distance: values.distance,
            shotCount: values.shotsPerStep ?? 5,
            purpose: values.purpose,
            sessionNote: values.note,
            brassVolumeGrH2O: values.brassVolume,
            die: values.die,
            bushing: values.bushing,
            mandrel: values.mandrel,
            method: values.method,
            crimp: values.crimp,
            seating: seating,
            bulletText: values.bullet,
            powderText: values.powder,
            primerText: values.primer,
            brassText: values.brass,
            ampFlagLbf: values.flagThreshold ?? 80
        )
        context.insert(ladder)
        ladder.cartridge = cartridge
        try context.save()
        return ladder
    }

    static func addGroup(
        to ladder: LoadTest,
        charge: Double,
        selectedShots: [XeroShot],
        sourceName: String,
        groupSize: Double?,
        ampPeaks: [Double],
        firstShotIsColdBore: Bool,
        note: String,
        in context: ModelContext
    ) throws {
        let seating = SeatingHeld(text: ladder.seating)
        let load = Load(
            charge: charge,
            offLandsDistance: seating.offLands,
            oal: seating.oal,
            groupSize: groupSize,
            note: note,
            importSourceName: sourceName
        )
        context.insert(load)
        load.loadTest = ladder
        for (offset, shot) in selectedShots.enumerated() {
            let row = Shot(
                index: offset,
                fps: shot.fps,
                isColdBore: firstShotIsColdBore && offset == 0,
                isExcluded: false,
                time: shot.time
            )
            context.insert(row)
            row.load = load
        }
        for (offset, peak) in ampPeaks.enumerated() {
            let row = AmpPeak(
                caseIndex: offset + 1,
                peakLbf: peak,
                isFlagged: peak >= ladder.ampFlagLbf
            )
            context.insert(row)
            row.load = load
        }
        try context.save()
    }

    static func deleteStep(_ load: Load, in context: ModelContext) throws {
        context.delete(load)
        try context.save()
    }

    static func deleteLadder(_ ladder: LoadTest, in context: ModelContext) throws {
        context.delete(ladder)
        try context.save()
    }

    /// Flips exclusion. SwiftData records the change on the context undo manager.
    static func toggleExclusion(_ shot: Shot, in context: ModelContext) throws {
        shot.isExcluded.toggle()
        let name = shot.isExcluded ? LadderCopy.excludeShot : LadderCopy.includeShot
        context.undoManager?.setActionName(name)
        try context.save()
    }

    /// Sets this load as the called node, or clears it when it is already the marked step.
    static func toggleCalledNode(_ load: Load, in context: ModelContext) throws {
        guard let ladder = load.loadTest else { return }
        if ladder.calledNode?.persistentModelID == load.persistentModelID {
            ladder.calledNode = nil
        } else {
            ladder.calledNode = load
        }
        context.undoManager?.setActionName(LadderCopy.callNode)
        try context.save()
    }

    /// Replaces group size, AMP peaks, the first shot's cold-bore mark, and the note.
    /// Charge, the shot list, and exclusion flags stay as logged.
    static func editStep(
        _ load: Load,
        groupSize: Double?,
        ampPeaks: [Double],
        firstShotIsColdBore: Bool,
        note: String,
        in context: ModelContext
    ) throws {
        load.groupSize = groupSize
        load.note = note
        if let first = load.shots.min(by: { $0.index < $1.index }) {
            first.isColdBore = firstShotIsColdBore
        }
        let threshold = load.loadTest?.ampFlagLbf ?? 80
        for peak in Array(load.ampPeaks) {
            context.delete(peak)
        }
        for (offset, peak) in ampPeaks.enumerated() {
            let row = AmpPeak(
                caseIndex: offset + 1,
                peakLbf: peak,
                isFlagged: peak >= threshold
            )
            context.insert(row)
            row.load = load
        }
        context.undoManager?.setActionName(LadderCopy.editStep)
        try context.save()
    }
}
