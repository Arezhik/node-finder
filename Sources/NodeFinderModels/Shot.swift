#if canImport(SwiftData)
import Foundation
import SwiftData

/// One chronograph reading. Cold-bore and excluded are independent flags.
/// Relationships are unordered, so `index` is the shot's order in the group.
@Model
public final class Shot {
    public var index: Int = 0
    public var fps: Double = 0
    public var isColdBore: Bool = false
    public var isExcluded: Bool = false
    public var time: Date?
    public var load: Load?

    public init(
        index: Int = 0,
        fps: Double = 0,
        isColdBore: Bool = false,
        isExcluded: Bool = false,
        time: Date? = nil
    ) {
        self.index = index
        self.fps = fps
        self.isColdBore = isColdBore
        self.isExcluded = isExcluded
        self.time = time
    }
}
#endif
