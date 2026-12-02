public struct AvailableUpdate: Sendable, Equatable {
    public let remoteCommit: String
    public let commitCount: Int?
    public let latestSubject: String

    public var summary: String {
        guard let commitCount else {
            return latestSubject
        }
        let commits = commitCount == 1 ? "1 new commit" : "\(commitCount) new commits"
        return "\(commits) · \(latestSubject)"
    }
}

public enum UpdateStatus: Sendable, Equatable {
    case unknown
    case checking
    case upToDate
    case available(AvailableUpdate)
    case installing
    case failed(String)
}
