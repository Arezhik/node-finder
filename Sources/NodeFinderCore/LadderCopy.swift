import Foundation

/// User-facing copy for the charge-ladder UI. Characters match the phase 3 contract,
/// including curly quotes, the ellipsis, and the typographic apostrophe.
public enum LadderCopy {
    public static let cartridgesHeader = "Cartridges"
    public static let thisCartridgeHeader = "This cartridge"
    public static let benchHeader = "Bench"
    public static let noCartridgesYet = "No cartridges yet"
    public static let newCartridgeFoot = "+ New Cartridge"

    public static let renameMenu = "Rename\u{2026}"
    public static let deleteCartridgeMenu = "Delete Cartridge\u{2026}"
    public static let editStepMenu = "Edit Step\u{2026}"
    public static let deleteStepMenu = "Delete Step\u{2026}"

    public static let noCartridgesTitle = "No Cartridges"
    public static let noCartridgesLine = "Create a cartridge to start logging charge ladders."
    public static let chooseCartridgeTitle = "Choose a Cartridge"
    public static let chooseCartridgeLine = "Select a cartridge in the sidebar, or create one."
    public static let noLadderTitle = "No Ladder Yet"
    public static let noLadderLine = "Start a charge ladder to enter the lots and case prep once. Then log each charge."
    public static let noStepsTitle = "No Steps Yet"
    public static let noStepsLine = "Log the first charge with Log Group."
    public static let newCartridge = "New Cartridge"
    public static let startAChargeLadder = "Start a Charge Ladder"
    public static let logGroup = "Log Group"

    public static let newCartridgeLead = "Only the name is required. You can add the other details later."
    public static let name = "Name"
    public static let barrel = "Barrel"
    public static let twist = "Twist"
    public static let lands = "Lands"
    public static let gage = "Gage"
    public static let placeholderCartridgeName = "Cartridge name, for example 6.5 Creedmoor"
    public static let placeholderOptional = "Optional"
    public static let placeholderTwist = "Optional, for example 1:8"
    public static let placeholderNameAndLot = "Name and lot"
    public static let cancel = "Cancel"
    public static let create = "Create"
    public static let rename = "Rename"
    public static let renameCartridge = "Rename Cartridge"
    public static let renameCartridgeMenu = "Rename Cartridge\u{2026}"
    public static let enterCartridgeName = "Enter a name for the cartridge."

    public static func duplicateCartridge(name: String) -> String {
        "A cartridge named \u{201C}\(name)\u{201D} already exists."
    }

    public static let startChargeLadder = "Start Charge Ladder"
    public static let date = "Date"
    public static let distance = "Distance"
    public static let shotsPerStep = "Shots per step"
    public static let purpose = "Purpose"
    public static let components = "Components"
    public static let bullet = "Bullet"
    public static let powder = "Powder"
    public static let primer = "Primer"
    public static let brass = "Brass"
    public static let brassVolume = "Brass volume"
    public static let casePrep = "Case prep"
    public static let die = "Die"
    public static let bushing = "Bushing"
    public static let mandrel = "Mandrel"
    public static let method = "Method"
    public static let crimp = "Crimp"
    public static let seatingHeld = "Seating held"
    public static let offLands = "Off lands"
    public static let oal = "OAL"
    public static let ampPress = "AMP press"
    public static let flagThreshold = "Flag threshold"
    public static let sessionNote = "Session note"
    public static let note = "Note"
    public static let start = "Start"
    public static let enterNumber = "Enter a number."
    public static let enterWholeShots = "Enter a whole number of shots."
    public static let enterFlagThreshold = "Enter a flag threshold above 0."

    public static func startLadderLead(cartridge: String) -> String {
        "\(cartridge). Enter the lots and case prep once. You log each charge afterwards with Log Group."
    }

    public static let chargeLadderTitle = "Charge ladder"
    public static let noNodeMarked = "No node marked."

    public static func purposeLine(_ purpose: String) -> String {
        "Purpose: \(purpose)"
    }

    public static func sessionNotesLine(_ note: String) -> String {
        "Session notes: \(note)"
    }

    public static let unitGrains = "gr"
    public static let unitYards = "yd"
    public static let unitInches = "in"
    public static let unitLbf = "lbf"
    public static let unitVolume = "gr H2O"
    public static let unitFps = "fps"

    public static let cartridgeLots = "Cartridge lots"
    public static let charge = "Charge"
    public static let chronograph = "Chronograph"
    public static let importGarminFile = "Import Garmin File\u{2026}"
    public static let importDialogTitle = "Import Garmin File"
    public static let importPrompt = "Import"
    public static let noFileImported = "No file imported"
    public static let groupSize = "Group size"
    public static let ampPeaks = "AMP peaks"
    public static let firstShotColdBore = "First shot is a cold bore"
    public static let addToLadder = "Add to Ladder"
    public static let shotNumber = "#"
    public static let speedFPS = "Speed (FPS)"
    public static let time = "Time"
    public static let shotNotes = "Shot notes"
    public static let shotPickerHint = "The last 5 shots are selected. Change the selection if this group is elsewhere in the session."

    public static func logGroupLead(cartridge: String, date: String?) -> String {
        guard let date, !date.isEmpty else {
            return "\(cartridge) \u{00B7} Charge ladder"
        }
        return "\(cartridge) \u{00B7} Charge ladder \u{00B7} \(date)"
    }

    public static func selectionSummary(count: Int, mean: String, sd: String, es: String) -> String {
        "\(count) shots selected \u{00B7} Mean \(mean) fps \u{00B7} SD \(sd) \u{00B7} ES \(es)"
    }

    public static let enterCharge = "Enter the charge."
    public static let enterChargeNumber = "Enter the charge as a number."
    public static let selectShot = "Select at least one shot."
    public static let enterGroupSize = "Enter the group size as a number."
    public static let alreadyImported = "This file was already imported into this ladder."

    public static func chargeAlreadyLogged(charge: String) -> String {
        "\(charge) gr is already logged in this ladder. You can still add it."
    }

    public static func ampNotANumber(token: String) -> String {
        "\u{201C}\(token)\u{201D} is not a number. Enter one peak per case, separated by spaces."
    }

    public static func ampCountMismatch(peaks: Int, shots: Int) -> String {
        "\(peaks) AMP peaks for \(shots) shots. You can still add the group."
    }

    public static func rowsSkipped(_ count: Int) -> String {
        "\(count) rows couldn\u{2019}t be read and were skipped."
    }

    public static let importUnreadableTitle = "This file can\u{2019}t be read."
    public static let importNoPermissionTitle = "Node Finder can\u{2019}t open this file."
    public static let importNoWorksheetTitle = "This file has no worksheet."
    public static let importNotXeroTitle = "This file isn\u{2019}t a Garmin Xero export."
    public static let importNoShotsTitle = "No shots found in this file."
    public static let importChooseXlsx = "Choose the .xlsx file exported from the Garmin Xero app."
    public static let importNoShotsMessage = "The file has no shot rows. Choose another export."
    public static let ok = "OK"

    public static func importNoPermissionMessage(file: String) -> String {
        "macOS didn\u{2019}t allow access to \u{201C}\(file)\u{201D}. Choose the file again."
    }

    public static func importHeaderMessage(file: String) -> String {
        "Node Finder couldn\u{2019}t find the shot table in \u{201C}\(file)\u{201D}. Choose the .xlsx file exported from the Garmin Xero app."
    }

    public static let columnCharge = "Charge"
    public static let columnOffLands = "Off lands"
    public static let columnOAL = "OAL"
    public static let columnFPS = "FPS"
    public static let columnSD = "SD"
    public static let columnES = "ES"
    public static let columnGroup = "Group"
    public static let columnAMP = "AMP"
    public static let columnNode = "Node"
    public static let flag = "Flag"

    public static func deleteStepTitle(charge: String) -> String {
        "Delete the \(charge) gr step?"
    }

    public static let deleteStepMessage = "This deletes its shots, group size and AMP peaks. This can\u{2019}t be undone."
    public static let deleteStep = "Delete Step"
    public static let deleteLadderTitle = "Delete this charge ladder?"
    public static let deleteLadder = "Delete Ladder"
    public static let deleteCartridge = "Delete Cartridge"
    public static let deleteChargeLadder = "Delete Charge Ladder\u{2026}"

    public static func deleteLadderMessage(steps: Int, cartridge: String) -> String {
        "This deletes all \(steps) logged steps for \(cartridge). The cartridge stays. This can\u{2019}t be undone."
    }

    public static func deleteCartridgeTitle(name: String) -> String {
        "Delete the cartridge \u{201C}\(name)\u{201D}?"
    }

    public static func deleteCartridgeMessage(steps: Int) -> String {
        "This deletes its charge ladder and all \(steps) logged steps. This can\u{2019}t be undone."
    }

    public static let saveFailureTitle = "Couldn\u{2019}t save this group."
    public static let saveFailureMessage = "Your entries are still here. Try again. If it keeps failing, quit and reopen Node Finder."
    public static let tryAgain = "Try Again"
    public static let storeFailureTitle = "Node Finder can\u{2019}t open its data."
    public static let storeFailureLine = "The data file could not be opened. Nothing was deleted. Quit, then check that the disk has free space and that the file is still there:"
    public static let quit = "Quit"
    public static let cartridgeMenu = "Cartridge"

    public static let rows = "Rows"
    public static let cards = "Cards"
    public static let nodeBadge = "Node"
    public static let flagWord = "flag"
    public static let loadEyebrow = "LOAD"
    public static let loadWord = "Load"
    public static let callNode = "Call node"
    public static let nodeCalled = "Node called"
    public static let shots = "Shots"
    public static let clickShotToExclude = "Click a shot to exclude it"
    public static let cold = "Cold"
    public static let noShotsKept = "No shots kept"
    public static let noShotsInLoad = "No shots in this load."
    public static let noAmpPeaks = "No AMP peaks logged."
    public static let volume = "Volume"
    public static let editStep = "Edit Step"
    public static let editStepLead = "Change the group size, AMP peaks, cold-bore mark and note. Charge and shots stay as logged."
    public static let save = "Save"
    public static let showRows = "Show Rows"
    public static let showCards = "Show Cards"
    public static let includeShot = "Include"
    public static let excludeShot = "Exclude"

    public static func nodeMarkedAt(charge: String) -> String {
        "Node marked at \(charge) gr."
    }

    public static func ruleSuggests(charge: String) -> String {
        "Rule suggests \(charge) gr."
    }

    public static func inspectorCharge(_ charge: String) -> String {
        "Charge \(charge) gr"
    }

    public static func ampFlagLine(threshold: String) -> String {
        "Peak force by case. Flag line at \(threshold) lbf."
    }

    public static func caseLabel(_ number: Int) -> String {
        "Case \(number)"
    }

    public static func ampWarning(caseNumber: Int, lbf: String) -> String {
        "Case \(caseNumber) peaked at \(lbf) lbf. Outside the prep band."
    }

    public static func noteLine(_ note: String) -> String {
        "Note: \(note)"
    }

    public static func excludedVelocities(_ velocities: String, coldBore: Bool) -> String {
        if coldBore {
            "Excluded \(velocities) \u{00B7} cold bore"
        } else {
            "Excluded \(velocities)"
        }
    }
}

/// Why a Garmin import did not produce a shot table. Core stays free of the importer module.
public enum LadderImportFailure: Error, Sendable, Equatable {
    case unreadable
    case noPermission(fileName: String)
    case noWorksheet
    case headerNotFound(fileName: String)
    case noShots

    public var title: String {
        switch self {
        case .unreadable:
            LadderCopy.importUnreadableTitle
        case .noPermission:
            LadderCopy.importNoPermissionTitle
        case .noWorksheet:
            LadderCopy.importNoWorksheetTitle
        case .headerNotFound:
            LadderCopy.importNotXeroTitle
        case .noShots:
            LadderCopy.importNoShotsTitle
        }
    }

    public var message: String {
        switch self {
        case .unreadable, .noWorksheet:
            LadderCopy.importChooseXlsx
        case .noPermission(let file):
            LadderCopy.importNoPermissionMessage(file: file)
        case .headerNotFound(let file):
            LadderCopy.importHeaderMessage(file: file)
        case .noShots:
            LadderCopy.importNoShotsMessage
        }
    }
}

/// Accessibility identifiers for the phase 3 ladder UI (contract section 7, PR B).
public enum LadderID {
    public static let cartridgesHeader = "nodeFinder.sidebar.cartridgesHeader"
    public static let cartridgesEmptyHint = "nodeFinder.sidebar.cartridgesEmptyHint"
    public static let groupThisCartridge = "nodeFinder.sidebar.group.thisCartridge"
    public static let groupBench = "nodeFinder.sidebar.group.bench"
    public static let newCartridge = "nodeFinder.sidebar.newCartridge"
    public static let cartridgeRename = "nodeFinder.sidebar.cartridge.rename"
    public static let cartridgeDelete = "nodeFinder.sidebar.cartridge.delete"
    public static let chargeLadderEmptyState = "nodeFinder.page.chargeLadder.emptyState"
    public static let chargeLadderEmptyStateAction = "nodeFinder.page.chargeLadder.emptyState.action"
    public static let toolbarLogGroup = "nodeFinder.toolbar.logGroup"
    public static let ladderRows = "nodeFinder.ladder.rows"
    public static let ladderCards = "nodeFinder.ladder.cards"
    public static let layoutPicker = "nodeFinder.page.chargeLadder.layoutPicker"
    public static let layoutRows = "nodeFinder.page.chargeLadder.layoutPicker.rows"
    public static let layoutCards = "nodeFinder.page.chargeLadder.layoutPicker.cards"

    public static let inspectorHeader = "nodeFinder.inspector.header"
    public static let inspectorCallNode = "nodeFinder.inspector.callNode"
    public static let inspectorStats = "nodeFinder.inspector.stats"
    public static let inspectorChronograph = "nodeFinder.inspector.chronograph"
    public static let inspectorExcludedLine = "nodeFinder.inspector.excludedLine"
    public static let inspectorAmp = "nodeFinder.inspector.amp"
    public static let inspectorAmpWarning = "nodeFinder.inspector.ampWarning"
    public static let inspectorCasePrep = "nodeFinder.inspector.casePrep"
    public static let inspectorNote = "nodeFinder.inspector.note"

    public static let editStepSheet = "nodeFinder.editStep.sheet"
    public static let editStepGroupSize = "nodeFinder.editStep.groupSize"
    public static let editStepAmpPeaks = "nodeFinder.editStep.ampPeaks"
    public static let editStepColdBore = "nodeFinder.editStep.coldBore"
    public static let editStepNote = "nodeFinder.editStep.note"
    public static let editStepCancel = "nodeFinder.editStep.cancel"
    public static let editStepSave = "nodeFinder.editStep.save"
    public static let editStepWarning = "nodeFinder.editStep.warning"

    public static let newCartridgeSheet = "nodeFinder.newCartridge.sheet"
    public static let newCartridgeName = "nodeFinder.newCartridge.name"
    public static let newCartridgeBarrel = "nodeFinder.newCartridge.barrel"
    public static let newCartridgeTwist = "nodeFinder.newCartridge.twist"
    public static let newCartridgeLands = "nodeFinder.newCartridge.lands"
    public static let newCartridgeGage = "nodeFinder.newCartridge.gage"
    public static let newCartridgeCancel = "nodeFinder.newCartridge.cancel"
    public static let newCartridgeCreate = "nodeFinder.newCartridge.create"
    public static let newCartridgeError = "nodeFinder.newCartridge.error"

    public static let startLadderSheet = "nodeFinder.startLadder.sheet"
    public static let startLadderDate = "nodeFinder.startLadder.date"
    public static let startLadderDistance = "nodeFinder.startLadder.distance"
    public static let startLadderShotsPerStep = "nodeFinder.startLadder.shotsPerStep"
    public static let startLadderPurpose = "nodeFinder.startLadder.purpose"
    public static let startLadderBullet = "nodeFinder.startLadder.bullet"
    public static let startLadderPowder = "nodeFinder.startLadder.powder"
    public static let startLadderPrimer = "nodeFinder.startLadder.primer"
    public static let startLadderBrass = "nodeFinder.startLadder.brass"
    public static let startLadderBrassVolume = "nodeFinder.startLadder.brassVolume"
    public static let startLadderDie = "nodeFinder.startLadder.die"
    public static let startLadderBushing = "nodeFinder.startLadder.bushing"
    public static let startLadderMandrel = "nodeFinder.startLadder.mandrel"
    public static let startLadderMethod = "nodeFinder.startLadder.method"
    public static let startLadderCrimp = "nodeFinder.startLadder.crimp"
    public static let startLadderOffLands = "nodeFinder.startLadder.offLands"
    public static let startLadderOAL = "nodeFinder.startLadder.oal"
    public static let startLadderFlagThreshold = "nodeFinder.startLadder.flagThreshold"
    public static let startLadderNote = "nodeFinder.startLadder.note"
    public static let startLadderCancel = "nodeFinder.startLadder.cancel"
    public static let startLadderStart = "nodeFinder.startLadder.start"

    public static let logGroupSheet = "nodeFinder.logGroup.sheet"
    public static let logGroupCharge = "nodeFinder.logGroup.charge"
    public static let logGroupImport = "nodeFinder.logGroup.import"
    public static let logGroupShotPicker = "nodeFinder.logGroup.shotPicker"
    public static let logGroupSelectionSummary = "nodeFinder.logGroup.selectionSummary"
    public static let logGroupGroupSize = "nodeFinder.logGroup.groupSize"
    public static let logGroupAmpPeaks = "nodeFinder.logGroup.ampPeaks"
    public static let logGroupColdBore = "nodeFinder.logGroup.coldBore"
    public static let logGroupNote = "nodeFinder.logGroup.note"
    public static let logGroupCancel = "nodeFinder.logGroup.cancel"
    public static let logGroupAdd = "nodeFinder.logGroup.add"
    public static let logGroupWarning = "nodeFinder.logGroup.warning"
    public static let logGroupError = "nodeFinder.logGroup.error"

    public static let renameCartridgeSheet = "nodeFinder.renameCartridge.sheet"
    public static let renameCartridgeName = "nodeFinder.renameCartridge.name"
    public static let renameCartridgeCancel = "nodeFinder.renameCartridge.cancel"
    public static let renameCartridgeRename = "nodeFinder.renameCartridge.rename"

    public static let deleteStep = "nodeFinder.delete.step"
    public static let deleteStepConfirm = "nodeFinder.delete.step.confirm"
    public static let deleteStepCancel = "nodeFinder.delete.step.cancel"
    public static let deleteLadder = "nodeFinder.delete.ladder"
    public static let deleteLadderConfirm = "nodeFinder.delete.ladder.confirm"
    public static let deleteLadderCancel = "nodeFinder.delete.ladder.cancel"
    public static let deleteCartridge = "nodeFinder.delete.cartridge"
    public static let deleteCartridgeConfirm = "nodeFinder.delete.cartridge.confirm"
    public static let deleteCartridgeCancel = "nodeFinder.delete.cartridge.cancel"
    public static let importError = "nodeFinder.import.error"

    public static func cartridgeRow(_ id: String) -> String {
        "nodeFinder.sidebar.cartridge.\(id)"
    }

    public static func ladderStep(_ id: String) -> String {
        "nodeFinder.ladder.step.\(id)"
    }

    public static func logGroupShot(_ number: Int) -> String {
        "nodeFinder.logGroup.shot.\(number)"
    }

    public static func inspectorShot(_ number: Int) -> String {
        "nodeFinder.inspector.shot.\(number)"
    }
}
