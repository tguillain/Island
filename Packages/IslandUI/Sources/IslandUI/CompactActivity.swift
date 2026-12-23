/// What the closed island can show, the most pressing first: what waits for the user, then
/// what is being done, then music.
public enum CompactActivity: Int, CaseIterable, Comparable, Sendable {
    case claudeWaiting
    case checksFailed
    case reviewRequested
    case claudeWorking
    case checksRunning
    case music

    public static func < (lhs: CompactActivity, rhs: CompactActivity) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// One activity stays attached to the camera, two more at most sit detached beside it.
public struct CompactArrangement: Equatable, Sendable {
    public let attached: CompactActivity?
    /// On the right of the island.
    public let trailing: CompactActivity?
    /// On the left of the island.
    public let leading: CompactActivity?

    public init(_ activities: [CompactActivity]) {
        let ranked = activities.sorted()
        attached = ranked.first
        trailing = ranked.count > 1 ? ranked[1] : nil
        leading = ranked.count > 2 ? ranked[2] : nil
    }

    public var hasDetached: Bool {
        trailing != nil
    }
}
