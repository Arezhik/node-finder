import Foundation

/// Peaks accepted from a typed AMP list, and the tokens that were not peaks.
public struct AmpPeakParseResult: Sendable, Equatable {
    public var peaks: [Double]
    public var badTokens: [String]

    public init(peaks: [Double], badTokens: [String]) {
        self.peaks = peaks
        self.badTokens = badTokens
    }
}

/// Splits a typed list of AMP peaks. A trailing `lbf` suffix is allowed in any case.
public enum AmpPeakListParser {
    public static func parse(_ text: String) -> AmpPeakParseResult {
        var separators = CharacterSet.whitespacesAndNewlines
        separators.insert(charactersIn: ",;")
        let tokens = text
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var peaks: [Double] = []
        var badTokens: [String] = []
        for token in tokens {
            if token.lowercased() == "lbf" {
                continue
            }
            let body = strippingUnit(token)
            if let peak = parsePeak(body) {
                peaks.append(peak)
            } else {
                badTokens.append(token)
            }
        }
        return AmpPeakParseResult(peaks: peaks, badTokens: badTokens)
    }

    private static func strippingUnit(_ token: String) -> String {
        guard token.lowercased().hasSuffix("lbf"), token.count > 3 else { return token }
        return String(token.dropLast(3))
    }

    /// Decimal point only. The value must be finite and greater than zero.
    private static func parsePeak(_ body: String) -> Double? {
        guard !body.isEmpty else { return nil }
        var sawDigit = false
        var sawDot = false
        for character in body {
            if character == "." {
                if sawDot { return nil }
                sawDot = true
            } else if character >= "0", character <= "9" {
                sawDigit = true
            } else {
                return nil
            }
        }
        guard sawDigit, let value = Double(body), value.isFinite, value > 0 else { return nil }
        return value
    }
}
