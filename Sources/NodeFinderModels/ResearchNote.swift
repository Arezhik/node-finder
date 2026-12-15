#if canImport(SwiftData)
import SwiftData

/// A research note for a cartridge, with an optional link back to a load.
/// `tags` is one string, not a separate tag model.
@Model
public final class ResearchNote {
    public var title: String = ""
    public var tags: String = ""
    public var body: String = ""
    public var load: Load?
    public var cartridge: Cartridge?

    public init(
        title: String = "",
        tags: String = "",
        body: String = ""
    ) {
        self.title = title
        self.tags = tags
        self.body = body
    }
}
#endif
