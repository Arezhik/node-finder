#if canImport(SwiftData)
import SwiftData

/// One AMP press peak for a case. The full curve is not stored.
@Model
public final class AmpPeak {
    public var caseIndex: Int = 0
    public var peakLbf: Double = 0
    public var isFlagged: Bool = false
    public var load: Load?

    public init(caseIndex: Int = 0, peakLbf: Double = 0, isFlagged: Bool = false) {
        self.caseIndex = caseIndex
        self.peakLbf = peakLbf
        self.isFlagged = isFlagged
    }
}
#endif
