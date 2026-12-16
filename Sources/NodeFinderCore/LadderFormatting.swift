import Foundation

/// "0.040 off · OAL 2.780", with only the parts that were entered.
public struct SeatingHeld: Sendable, Equatable {
    public var offLands: Double?
    public var oal: Double?

    public init(offLands: Double? = nil, oal: Double? = nil) {
        self.offLands = offLands
        self.oal = oal
    }

    public var text: String {
        switch (offLands, oal) {
        case let (off?, collar?):
            "\(LadderNumber.offLands(off)) off \u{00B7} OAL \(LadderNumber.oal(collar))"
        case let (off?, nil):
            "\(LadderNumber.offLands(off)) off"
        case let (nil, collar?):
            "OAL \(LadderNumber.oal(collar))"
        case (nil, nil):
            ""
        }
    }

    /// Parses the text this type produces. Anything else leaves the unmatched part nil.
    public init(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            self.init()
            return
        }
        var off: Double?
        var collar: Double?
        for part in trimmed.components(separatedBy: " \u{00B7} ") {
            if part.hasPrefix("OAL ") {
                collar = LadderDecimal.parse(String(part.dropFirst(4)))
            } else if part.hasSuffix(" off") {
                off = LadderDecimal.parse(String(part.dropLast(4)))
            }
        }
        self.init(offLands: off, oal: collar)
    }
}

public enum LadderHeaderLine {
    /// "Dec 12, 2026 · 100 yd · five-shot groups". Nil parts are left out.
    /// Shot counts from 1 to 20 use words; anything else uses digits.
    public static func make(date: Date?, distanceYards: Double?, shotsPerStep: Int?) -> String {
        var parts: [String] = []
        if let date {
            parts.append(Self.date(date))
        }
        if let distanceYards {
            parts.append(LadderNumber.yards(distanceYards))
        }
        if let shotsPerStep {
            parts.append(shotGroups(shotsPerStep))
        }
        return parts.joined(separator: " \u{00B7} ")
    }

    public static func date(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }

    private static func shotGroups(_ count: Int) -> String {
        "\(numberWord(count))-shot groups"
    }

    private static func numberWord(_ count: Int) -> String {
        let words = [
            1: "one",
            2: "two",
            3: "three",
            4: "four",
            5: "five",
            6: "six",
            7: "seven",
            8: "eight",
            9: "nine",
            10: "ten",
            11: "eleven",
            12: "twelve",
            13: "thirteen",
            14: "fourteen",
            15: "fifteen",
            16: "sixteen",
            17: "seventeen",
            18: "eighteen",
            19: "nineteen",
            20: "twenty",
        ]
        return words[count] ?? String(count)
    }
}

public enum LadderNumber {
    /// En dash, used when SD or ES is missing.
    public static let missing = "\u{2013}"

    public static func charge(_ value: Double) -> String { decimal(value, fraction: 1) }
    public static func fps(_ value: Double) -> String { decimal(value, fraction: 1) }
    public static func sd(_ value: Double?) -> String { value.map { decimal($0, fraction: 1) } ?? missing }
    public static func es(_ value: Double?) -> String { value.map { decimal($0, fraction: 1) } ?? missing }
    public static func group(_ value: Double) -> String { decimal(value, fraction: 3) }
    public static func offLands(_ value: Double) -> String { decimal(value, fraction: 3) }
    public static func oal(_ value: Double) -> String { decimal(value, fraction: 3) }
    public static func ampPeak(_ value: Double) -> String { decimal(value, fraction: 0) }

    public static func yards(_ value: Double) -> String {
        let whole = value.rounded()
        if abs(value - whole) < 0.000_001 {
            return decimal(whole, fraction: 0) + " yd"
        }
        return decimal(value, fraction: 1) + " yd"
    }

    /// Up to `maxFraction` digits, trailing zeros removed. Used to prefill a field.
    public static func trimmed(_ value: Double, maxFraction: Int = 3) -> String {
        let text = decimal(value, fraction: maxFraction)
        guard text.contains(".") else { return text }
        var trimmed = text
        while trimmed.last == "0" {
            trimmed.removeLast()
        }
        if trimmed.last == "." {
            trimmed.removeLast()
        }
        return trimmed
    }

    private static func decimal(_ value: Double, fraction: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = fraction
        formatter.maximumFractionDigits = fraction
        formatter.roundingMode = .halfUp
        if let text = formatter.string(from: NSNumber(value: value)), isPlainNumber(text) {
            return text
        }
        return String(format: "%.\(fraction)f", locale: Locale(identifier: "en_US_POSIX"), value)
    }

    private static func isPlainNumber(_ text: String) -> Bool {
        !text.isEmpty && text.allSatisfy { $0.isNumber || $0 == "." || $0 == "-" }
    }
}
