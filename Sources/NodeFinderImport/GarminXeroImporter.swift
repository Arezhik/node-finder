import CoreXLSX
import Foundation

/// Reads a Garmin Xero `.xlsx` export and returns every shot in the session.
public enum GarminXeroImporter {
    public static func parse(data: Data, timeZone: TimeZone = .current) throws -> XeroSession {
        let rows = try alignedRows(from: data)
        return try XeroSheetParser.parse(rows: rows, timeZone: timeZone)
    }

    /// Reads the file bytes, then parses them. The app passes a security-scoped URL later.
    public static func parse(contentsOf url: URL, timeZone: TimeZone = .current) throws -> XeroSession {
        let data = try Data(contentsOf: url)
        return try parse(data: data, timeZone: timeZone)
    }

    /// `XLSXFile` is a class and is not Sendable. It stays inside this function.
    private static func alignedRows(from data: Data) throws -> [[String?]] {
        let file: XLSXFile
        do {
            file = try XLSXFile(data: data)
        } catch CoreXLSXError.dataIsNotAnArchive {
            throw XeroImportError.notAnXLSX
        }

        let workbooks: [Workbook]
        let sheets: [(name: String?, path: String)]
        let worksheet: Worksheet
        let sharedStrings: SharedStrings?
        do {
            workbooks = try file.parseWorkbooks()
            guard let workbook = workbooks.first else { throw XeroImportError.noWorksheet }
            sheets = try file.parseWorksheetPathsAndNames(workbook: workbook)
            guard let chosen = sheets.first(where: { $0.name == "Sheet1" }) ?? sheets.first else {
                throw XeroImportError.noWorksheet
            }
            worksheet = try file.parseWorksheet(at: chosen.path)
            sharedStrings = try file.parseSharedStrings()
        } catch let error as XeroImportError {
            throw error
        } catch {
            throw XeroImportError.notAnXLSX
        }

        return (worksheet.data?.rows ?? []).map { row in
            var columns: [String?] = []
            for cell in row.cells {
                let index = zeroBasedColumn(cell.reference.column)
                guard index >= 0 else { continue }
                if columns.count <= index {
                    columns.append(contentsOf: Array(repeating: nil, count: index - columns.count + 1))
                }
                columns[index] = cellText(cell, sharedStrings: sharedStrings)
            }
            return columns
        }
    }

    private static func cellText(_ cell: Cell, sharedStrings: SharedStrings?) -> String? {
        if let sharedStrings, let text = cell.stringValue(sharedStrings) {
            return text
        }
        return cell.inlineString?.text ?? cell.value
    }

    /// Column letters are 1-based inside CoreXLSX. `A` becomes index 0.
    private static func zeroBasedColumn(_ column: ColumnReference) -> Int {
        var index = 0
        for scalar in column.value.unicodeScalars {
            let code = Int(scalar.value)
            guard (65...90).contains(code) else { return -1 }
            index = index * 26 + (code - 64)
        }
        return index - 1
    }
}
