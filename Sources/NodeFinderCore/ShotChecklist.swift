/// Which imported shots the user is keeping for one group.
/// The default checks the last `preselectLast` shots, clamped to the session, via `ShotRangeSelection`.
public struct ShotChecklist: Sendable, Equatable {
    public let totalCount: Int
    private var checked: [Bool]

    public init(totalCount: Int, preselectLast: Int = 5) {
        let selection = ShotRangeSelection(totalCount: totalCount, preselectLast: preselectLast)
        self.totalCount = selection.totalCount
        var flags = Array(repeating: false, count: selection.totalCount)
        for index in selection.indices {
            flags[index] = true
        }
        checked = flags
    }

    public mutating func toggle(_ index: Int) {
        guard checked.indices.contains(index) else { return }
        checked[index].toggle()
    }

    public func isChecked(_ index: Int) -> Bool {
        guard checked.indices.contains(index) else { return false }
        return checked[index]
    }

    /// Checked positions in file order.
    public var checkedIndices: [Int] {
        checked.indices.filter { checked[$0] }
    }

    public var count: Int { checkedIndices.count }

    /// Checked items in file order. A different length yields an empty array.
    public func select<T>(from array: [T]) -> [T] {
        guard array.count == totalCount else { return [] }
        return checkedIndices.map { array[$0] }
    }
}
