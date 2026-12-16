import Foundation

/// A decimal field after trimming: blank, a finite number, or not a number.
public enum FieldDecimal: Sendable, Equatable {
    case empty
    case value(Double)
    case invalid
}

/// Decimal-point parsing with the POSIX locale. Commas and other separators are rejected.
public enum LadderDecimal {
    public static func parseField(_ text: String) -> FieldDecimal {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return .empty
        }
        guard let value = parse(trimmed) else {
            return .invalid
        }
        return .value(value)
    }

    public static func parse(_ text: String) -> Double? {
        guard isPlainDecimal(text) else { return nil }
        guard let fallback = Double(text), fallback.isFinite else { return nil }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.isLenient = false
        if let posix = formatter.number(from: text)?.doubleValue,
           posix.isFinite,
           abs(posix - fallback) < 0.000_000_001 {
            return posix
        }
        return fallback
    }

    /// Digits only, after trimming. `nil` when the text is blank or not a whole number.
    public static func parseWhole(_ text: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.allSatisfy({ $0 >= "0" && $0 <= "9" }) else {
            return nil
        }
        return Int(trimmed)
    }

    private static func isPlainDecimal(_ text: String) -> Bool {
        guard let first = text.first else { return false }
        var index = text.startIndex
        if first == "-" {
            index = text.index(after: index)
            if index == text.endIndex { return false }
        }
        var sawDigit = false
        var sawDot = false
        while index < text.endIndex {
            let character = text[index]
            if character == "." {
                if sawDot { return false }
                sawDot = true
            } else if character >= "0", character <= "9" {
                sawDigit = true
            } else {
                return false
            }
            index = text.index(after: index)
        }
        return sawDigit
    }
}

public struct CartridgeNameValidation: Sendable, Equatable {
    public var trimmedName: String
    public var message: String?

    public var isValid: Bool { message == nil }

    public init(trimmedName: String, message: String?) {
        self.trimmedName = trimmedName
        self.message = message
    }
}

public enum CartridgeNameValidator {
    /// Empty names and duplicates (ignoring case and surrounding spaces) fail.
    /// A duplicate message names the stored cartridge, after trimming that stored name.
    public static func validate(name: String, existingNames: [String]) -> CartridgeNameValidation {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return CartridgeNameValidation(trimmedName: trimmed, message: LadderCopy.enterCartridgeName)
        }
        let key = trimmed.lowercased()
        if let existing = existingNames.first(where: {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == key
        }) {
            let shown = existing.trimmingCharacters(in: .whitespacesAndNewlines)
            return CartridgeNameValidation(
                trimmedName: trimmed,
                message: LadderCopy.duplicateCartridge(name: shown)
            )
        }
        return CartridgeNameValidation(trimmedName: trimmed, message: nil)
    }
}

public enum StartLadderField: String, Sendable, Equatable, Hashable, CaseIterable {
    case distance
    case shotsPerStep
    case offLands
    case oal
    case brassVolume
    case flagThreshold
}

public struct StartLadderInput: Sendable, Equatable {
    public var distance: String
    public var shotsPerStep: String
    public var offLands: String
    public var oal: String
    public var brassVolume: String
    public var flagThreshold: String
    public var purpose: String
    public var bullet: String
    public var powder: String
    public var primer: String
    public var brass: String
    public var die: String
    public var bushing: String
    public var mandrel: String
    public var method: String
    public var crimp: String
    public var note: String

    public init(
        distance: String = "",
        shotsPerStep: String = "5",
        offLands: String = "",
        oal: String = "",
        brassVolume: String = "",
        flagThreshold: String = "80",
        purpose: String = "",
        bullet: String = "",
        powder: String = "",
        primer: String = "",
        brass: String = "",
        die: String = "",
        bushing: String = "",
        mandrel: String = "",
        method: String = "",
        crimp: String = "",
        note: String = ""
    ) {
        self.distance = distance
        self.shotsPerStep = shotsPerStep
        self.offLands = offLands
        self.oal = oal
        self.brassVolume = brassVolume
        self.flagThreshold = flagThreshold
        self.purpose = purpose
        self.bullet = bullet
        self.powder = powder
        self.primer = primer
        self.brass = brass
        self.die = die
        self.bushing = bushing
        self.mandrel = mandrel
        self.method = method
        self.crimp = crimp
        self.note = note
    }
}

public struct StartLadderValidation: Sendable, Equatable {
    public var errors: [StartLadderField: String]
    public var distance: Double?
    public var shotsPerStep: Int?
    public var offLands: Double?
    public var oal: Double?
    public var brassVolume: Double?
    public var flagThreshold: Double?
    public var purpose: String
    public var bullet: String
    public var powder: String
    public var primer: String
    public var brass: String
    public var die: String
    public var bushing: String
    public var mandrel: String
    public var method: String
    public var crimp: String
    public var note: String

    public var isValid: Bool { errors.isEmpty }

    public init() {
        errors = [:]
        purpose = ""
        bullet = ""
        powder = ""
        primer = ""
        brass = ""
        die = ""
        bushing = ""
        mandrel = ""
        method = ""
        crimp = ""
        note = ""
    }
}

public enum StartLadderValidator {
    public static func validate(_ input: StartLadderInput) -> StartLadderValidation {
        var result = StartLadderValidation()
        result.distance = optionalNumber(input.distance, field: .distance, into: &result)
        result.offLands = optionalNumber(input.offLands, field: .offLands, into: &result)
        result.oal = optionalNumber(input.oal, field: .oal, into: &result)
        result.brassVolume = optionalNumber(input.brassVolume, field: .brassVolume, into: &result)

        if let shots = LadderDecimal.parseWhole(input.shotsPerStep), shots > 0 {
            result.shotsPerStep = shots
        } else {
            result.errors[.shotsPerStep] = LadderCopy.enterWholeShots
        }

        switch LadderDecimal.parseField(input.flagThreshold) {
        case .value(let value) where value > 0:
            result.flagThreshold = value
        default:
            result.errors[.flagThreshold] = LadderCopy.enterFlagThreshold
        }

        result.purpose = trim(input.purpose)
        result.bullet = trim(input.bullet)
        result.powder = trim(input.powder)
        result.primer = trim(input.primer)
        result.brass = trim(input.brass)
        result.die = trim(input.die)
        result.bushing = trim(input.bushing)
        result.mandrel = trim(input.mandrel)
        result.method = trim(input.method)
        result.crimp = trim(input.crimp)
        result.note = trim(input.note)
        return result
    }

    private static func optionalNumber(
        _ text: String,
        field: StartLadderField,
        into result: inout StartLadderValidation
    ) -> Double? {
        switch LadderDecimal.parseField(text) {
        case .empty:
            return nil
        case .value(let value):
            return value
        case .invalid:
            result.errors[field] = LadderCopy.enterNumber
            return nil
        }
    }

    private static func trim(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

public struct LogGroupInput: Sendable, Equatable {
    public var charge: String
    public var existingCharges: [Double]
    public var selectedShotCount: Int
    public var ampPeaks: String
    public var groupSize: String

    public init(
        charge: String,
        existingCharges: [Double],
        selectedShotCount: Int,
        ampPeaks: String,
        groupSize: String
    ) {
        self.charge = charge
        self.existingCharges = existingCharges
        self.selectedShotCount = selectedShotCount
        self.ampPeaks = ampPeaks
        self.groupSize = groupSize
    }
}

public struct LogGroupValidation: Sendable, Equatable {
    public var chargeError: String?
    public var chargeWarning: String?
    public var shotError: String?
    public var ampError: String?
    public var ampWarning: String?
    public var groupSizeError: String?
    public var charge: Double?
    public var groupSize: Double?
    public var peaks: [Double]

    public var isValid: Bool {
        chargeError == nil && shotError == nil && ampError == nil && groupSizeError == nil
    }

    public init() {
        peaks = []
    }
}

public enum LogGroupValidator {
    /// Errors block saving. Warnings (duplicate charge, AMP count) do not.
    /// Duplicate charges match within 0.0001 grains.
    public static func validate(_ input: LogGroupInput) -> LogGroupValidation {
        var result = LogGroupValidation()
        let chargeText = input.charge.trimmingCharacters(in: .whitespacesAndNewlines)
        if chargeText.isEmpty {
            result.chargeError = LadderCopy.enterCharge
        } else if let charge = LadderDecimal.parse(chargeText) {
            result.charge = charge
            if input.existingCharges.contains(where: { abs($0 - charge) <= 0.0001 }) {
                result.chargeWarning = LadderCopy.chargeAlreadyLogged(charge: LadderNumber.charge(charge))
            }
        } else {
            result.chargeError = LadderCopy.enterChargeNumber
        }

        if input.selectedShotCount <= 0 {
            result.shotError = LadderCopy.selectShot
        }

        let ampText = input.ampPeaks.trimmingCharacters(in: .whitespacesAndNewlines)
        if !ampText.isEmpty {
            let parsed = AmpPeakListParser.parse(ampText)
            result.peaks = parsed.peaks
            if let bad = parsed.badTokens.first {
                result.ampError = LadderCopy.ampNotANumber(token: bad)
            } else if parsed.peaks.count != input.selectedShotCount {
                result.ampWarning = LadderCopy.ampCountMismatch(
                    peaks: parsed.peaks.count,
                    shots: max(input.selectedShotCount, 0)
                )
            }
        }

        let groupText = input.groupSize.trimmingCharacters(in: .whitespacesAndNewlines)
        if !groupText.isEmpty {
            if let size = LadderDecimal.parse(groupText) {
                result.groupSize = size
            } else {
                result.groupSizeError = LadderCopy.enterGroupSize
            }
        }
        return result
    }
}
