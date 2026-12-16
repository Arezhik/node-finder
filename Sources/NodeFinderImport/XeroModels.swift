import Foundation

/// One shot row from a Garmin Xero export. Summary rows are not represented.
public struct XeroShot: Sendable, Equatable {
    public var number: Int
    public var fps: Double
    public var time: Date?
    public var isCleanBore: Bool
    public var isColdBore: Bool
    public var note: String

    public init(
        number: Int,
        fps: Double,
        time: Date?,
        isCleanBore: Bool,
        isColdBore: Bool,
        note: String
    ) {
        self.number = number
        self.fps = fps
        self.time = time
        self.isCleanBore = isCleanBore
        self.isColdBore = isColdBore
        self.note = note
    }
}

/// Every shot in the session, plus warnings for rows we could not use.
public struct XeroSession: Sendable, Equatable {
    public var sessionStart: Date?
    public var shots: [XeroShot]
    public var warnings: [String]

    public init(sessionStart: Date?, shots: [XeroShot], warnings: [String]) {
        self.sessionStart = sessionStart
        self.shots = shots
        self.warnings = warnings
    }
}

public enum XeroImportError: Error, Sendable, Equatable {
    case notAnXLSX
    case noWorksheet
    case headerNotFound
    case noShots
}
