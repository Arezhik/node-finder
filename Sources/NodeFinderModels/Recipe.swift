#if canImport(SwiftData)
import SwiftData

/// A saved load. Favorite and node are flags; history is `versions`.
@Model
public final class Recipe {
    public var name: String = ""
    public var isFavorite: Bool = false
    public var isNodeLoad: Bool = false
    public var summary: String = ""

    @Relationship(deleteRule: .nullify, inverse: \Load.recipes)
    public var load: Load?

    @Relationship(deleteRule: .cascade, inverse: \RecipeVersion.recipe)
    public var versions: [RecipeVersion] = []

    public init(
        name: String = "",
        isFavorite: Bool = false,
        isNodeLoad: Bool = false,
        summary: String = ""
    ) {
        self.name = name
        self.isFavorite = isFavorite
        self.isNodeLoad = isNodeLoad
        self.summary = summary
    }
}
#endif
