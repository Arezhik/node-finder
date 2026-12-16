/// Which of the imported shots belong to one ladder step.
/// The default window is the last five shots, clamped to the session length.
public struct ShotRangeSelection: Sendable, Equatable {
    public let totalCount: Int
    public private(set) var startIndex: Int
    public private(set) var endIndexExclusive: Int

    public init(totalCount: Int, preselectLast: Int = 5) {
        let total = max(totalCount, 0)
        let window = min(max(preselectLast, 0), total)
        self.totalCount = total
        self.endIndexExclusive = total
        self.startIndex = total - window
    }

    public var count: Int { endIndexExclusive - startIndex }
    public var isEmpty: Bool { count == 0 }
    public var indices: Range<Int> { startIndex..<endIndexExclusive }

    /// Moves the start, clamped to `0...totalCount`, and never past the end.
    public mutating func setStart(_ start: Int) {
        let clamped = min(max(start, 0), totalCount)
        startIndex = min(clamped, endIndexExclusive)
    }

    /// Moves the exclusive end, clamped to `0...totalCount`, and never before the start.
    public mutating func setEnd(exclusive end: Int) {
        let clamped = min(max(end, 0), totalCount)
        endIndexExclusive = max(clamped, startIndex)
    }

    /// Slides the window by `offset` shots without changing its size.
    public mutating func moveWindow(by offset: Int) {
        let size = count
        let maxStart = totalCount - size
        let proposed = startIndex + offset
        let newStart = min(max(proposed, 0), maxStart)
        startIndex = newStart
        endIndexExclusive = newStart + size
    }

    /// The shots inside the window. An array of a different length yields an empty result.
    public func select<T>(from array: [T]) -> [T] {
        guard array.count == totalCount else { return [] }
        return Array(array[indices])
    }
}
