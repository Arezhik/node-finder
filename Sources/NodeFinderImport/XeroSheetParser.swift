import Foundation

/// Parses column-aligned Garmin Xero rows. Index 0 is column A. Empty cells are nil.
/// Shot statistics are not read from the summary block.
public enum XeroSheetParser {
    public static func parse(rows: [[String?]], timeZone: TimeZone = .current) throws -> XeroSession {
        guard let header = locateHeader(in: rows) else {
            throw XeroImportError.headerNotFound
        }

        let dated = sessionDate(in: rows, timeZone: timeZone)
        var warnings: [String] = []
        if dated.failed {
            warnings.append("DATE could not be parsed")
        }

        var shots: [XeroShot] = []
        let firstShot = header.rowIndex + 1
        if firstShot < rows.count {
            for rowIndex in firstShot..<rows.count {
                let row = rows[rowIndex]
                let numberText = trimmedCell(row, header.numberColumn)
                guard let numberText, let number = Int(numberText) else { break }

                let speedText = trimmedCell(row, header.speedColumn) ?? ""
                guard let fps = parsePOSIXDouble(speedText) else {
                    warnings.append("Row \(rowIndex + 1) skipped: speed is not a number")
                    continue
                }

                let shotTime = dated.value.flatMap { day in
                    trimmedCell(row, header.timeColumn).flatMap { text in
                        combine(day: day, timeText: text, timeZone: timeZone)
                    }
                }
                shots.append(
                    XeroShot(
                        number: number,
                        fps: fps,
                        time: shotTime,
                        isCleanBore: flag(trimmedCell(row, header.cleanColumn)),
                        isColdBore: flag(trimmedCell(row, header.coldColumn)),
                        note: trimmedCell(row, header.notesColumn) ?? ""
                    )
                )
            }
        }

        guard !shots.isEmpty else { throw XeroImportError.noShots }
        return XeroSession(sessionStart: dated.value, shots: shots, warnings: warnings)
    }

    private struct HeaderMap {
        var rowIndex: Int
        var numberColumn: Int
        var speedColumn: Int?
        var timeColumn: Int?
        var cleanColumn: Int?
        var coldColumn: Int?
        var notesColumn: Int?
    }

    private struct DatedSession {
        var value: Date?
        var failed: Bool
    }

    private static func locateHeader(in rows: [[String?]]) -> HeaderMap? {
        for (rowIndex, row) in rows.enumerated() {
            var nonNil: [(column: Int, text: String)] = []
            for (column, cell) in row.enumerated() {
                guard let cell else { continue }
                nonNil.append((column, cell.trimmingCharacters(in: .whitespacesAndNewlines)))
            }
            guard nonNil.count >= 2, nonNil[0].text == "#", nonNil[1].text == "Speed (FPS)" else {
                continue
            }
            return HeaderMap(
                rowIndex: rowIndex,
                numberColumn: nonNil[0].column,
                speedColumn: column(named: "Speed (FPS)", in: row),
                timeColumn: column(named: "Time", in: row),
                cleanColumn: column(named: "Clean Bore", in: row),
                coldColumn: column(named: "Cold Bore", in: row),
                notesColumn: column(named: "Shot Notes", in: row)
            )
        }
        return nil
    }

    private static func column(named name: String, in row: [String?]) -> Int? {
        for (index, cell) in row.enumerated() {
            if cell?.trimmingCharacters(in: .whitespacesAndNewlines) == name {
                return index
            }
        }
        return nil
    }

    private static func trimmedCell(_ row: [String?], _ column: Int?) -> String? {
        guard let column, row.indices.contains(column), let raw = row[column] else { return nil }
        let trimmed = normalizeSpaces(raw).trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func sessionDate(in rows: [[String?]], timeZone: TimeZone) -> DatedSession {
        for row in rows {
            var texts: [String] = []
            for cell in row {
                guard let cell else { continue }
                let trimmed = normalizeSpaces(cell).trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    texts.append(trimmed)
                }
            }
            guard texts.first == "DATE" else { continue }
            guard texts.count >= 2, let date = parseSessionStart(texts[1], timeZone: timeZone) else {
                return DatedSession(value: nil, failed: true)
            }
            return DatedSession(value: date, failed: false)
        }
        return DatedSession(value: nil, failed: false)
    }

    /// A non-empty flag cell is true unless it is `0`, `false`, or `no`.
    private static func flag(_ text: String?) -> Bool {
        guard let text else { return false }
        switch text.lowercased() {
        case "0", "false", "no":
            return false
        default:
            return true
        }
    }

    /// POSIX decimal: a dot is the only separator, and grouping commas are not accepted.
    private static func parsePOSIXDouble(_ text: String) -> Double? {
        guard !text.isEmpty else { return nil }
        var sawDigit = false
        var sawDot = false
        for character in text {
            if character == "." {
                if sawDot { return nil }
                sawDot = true
            } else if character >= "0", character <= "9" {
                sawDigit = true
            } else {
                return nil
            }
        }
        guard sawDigit, let value = Double(text), value.isFinite else { return nil }
        return value
    }

    private static func normalizeSpaces(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\u{202F}", with: " ")
            .replacingOccurrences(of: "\u{00A0}", with: " ")
    }

    /// `MMMM d, yyyy 'at' h:mm a` in English, independent of the process locale.
    private static func parseSessionStart(_ text: String, timeZone: TimeZone) -> Date? {
        let parts = text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard parts.count == 6, parts[3].lowercased() == "at" else { return nil }
        guard let month = englishMonths[parts[0].lowercased()] else { return nil }
        let dayToken = parts[1].hasSuffix(",") ? String(parts[1].dropLast()) : parts[1]
        guard let day = Int(dayToken), let year = Int(parts[2]) else { return nil }
        guard let clock = parseClock(parts[4], ampm: parts[5], expectsSeconds: false) else { return nil }
        return makeDate(
            year: year,
            month: month,
            day: day,
            hour: clock.hour,
            minute: clock.minute,
            second: 0,
            timeZone: timeZone
        )
    }

    /// Shot clock `h:mm:ss a`, placed on the session start's calendar day.
    private static func combine(day: Date, timeText: String, timeZone: TimeZone) -> Date? {
        let parts = timeText.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard parts.count == 2, let clock = parseClock(parts[0], ampm: parts[1], expectsSeconds: true) else {
            return nil
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let dayParts = calendar.dateComponents([.year, .month, .day], from: day)
        guard let year = dayParts.year, let month = dayParts.month, let day = dayParts.day else {
            return nil
        }
        return makeDate(
            year: year,
            month: month,
            day: day,
            hour: clock.hour,
            minute: clock.minute,
            second: clock.second,
            timeZone: timeZone
        )
    }

    private static func parseClock(
        _ clock: String,
        ampm: String,
        expectsSeconds: Bool
    ) -> (hour: Int, minute: Int, second: Int)? {
        let numbers = clock.split(separator: ":").map(String.init)
        guard numbers.count == (expectsSeconds ? 3 : 2) else { return nil }
        guard
            let hour12 = Int(numbers[0]),
            let minute = Int(numbers[1]),
            (1...12).contains(hour12),
            (0..<60).contains(minute)
        else { return nil }
        let second: Int
        if expectsSeconds {
            guard let parsed = Int(numbers[2]), (0..<60).contains(parsed) else { return nil }
            second = parsed
        } else {
            second = 0
        }
        let marker = ampm.lowercased()
        guard marker == "am" || marker == "pm" else { return nil }
        var hour = hour12 % 12
        if marker == "pm" {
            hour += 12
        }
        return (hour, minute, second)
    }

    private static func makeDate(
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int,
        timeZone: TimeZone
    ) -> Date? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = timeZone
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        return calendar.date(from: components)
    }

    private static let englishMonths = [
        "january": 1,
        "february": 2,
        "march": 3,
        "april": 4,
        "may": 5,
        "june": 6,
        "july": 7,
        "august": 8,
        "september": 9,
        "october": 10,
        "november": 11,
        "december": 12,
    ]
}
