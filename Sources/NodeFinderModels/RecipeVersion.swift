#if canImport(SwiftData)
import Foundation
import SwiftData

/// One entry in a recipe's version history.
@Model
public final class RecipeVersion {
    public var date: Date?
    public var label: String = ""
    public var note: String = ""
    public var recipe: Recipe?

    public init(date: Date? = nil, label: String = "", note: String = "") {
        self.date = date
        self.label = label
        self.note = note
    }
}
#endif
