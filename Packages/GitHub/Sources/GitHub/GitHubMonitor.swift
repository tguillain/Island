import Foundation
import Observation

public enum GitHubAvailability: Sendable, Equatable {
    case loading
    case ready
    case unavailable(String)
}

public enum GitHubHeadline: Sendable, Equatable {
    case failing
    case running
    case reviewRequested
}

@MainActor
@Observable
public final class GitHubMonitor {
    static let defaultRefreshInterval: Duration = .seconds(60)
    static let activeInterval: Duration = .seconds(20)
    static let actionResultDuration: Duration = .seconds(4)

    public private(set) var pullRequests: [PullRequestSummary] = []
    public private(set) var availability: GitHubAvailability = .loading
    public private(set) var actionStates: [String: PullRequestActionState] = [:]
    @ObservationIgnored public var refreshInterval: Duration = GitHubMonitor.defaultRefreshInterval
    @ObservationIgnored public var onAlert: (@MainActor (GitHubAlert) -> Void)?
    @ObservationIgnored private let source: any ActivitySource
    @ObservationIgnored private let performer: PullRequestActionPerformer
    @ObservationIgnored private var pollTask: Task<Void, Never>?
    @ObservationIgnored private var hasBaseline = false

    public convenience init() {
        let client = GitHubCLIClient()
        self.init(source: client, runner: client)
    }

    init(source: any ActivitySource, runner: any CommandLineRunner = GitHubCLIClient()) {
        self.source = source
        self.performer = PullRequestActionPerformer(runner: runner)
    }

    public static func preview(pullRequests: [PullRequestSummary]) -> GitHubMonitor {
        let monitor = GitHubMonitor()
        monitor.apply(pullRequests)
        return monitor
    }

    public func perform(_ action: PullRequestAction, on pullRequest: PullRequestSummary) {
        guard actionStates[pullRequest.id] != .running else {
            return
        }
        actionStates[pullRequest.id] = .running
        Task { [weak self, performer] in
            let state: PullRequestActionState
            do {
                try await performer.perform(action, on: pullRequest)
                state = .succeeded
            } catch {
                state = .failed(Self.actionMessage(for: error))
            }
            self?.actionStates[pullRequest.id] = state
            await self?.refresh()
            try? await Task.sleep(for: Self.actionResultDuration)
            if self?.actionStates[pullRequest.id] == state {
                self?.actionStates[pullRequest.id] = nil
            }
        }
    }

    public var headline: GitHubHeadline? {
        if pullRequests.contains(where: { $0.role == .authored && $0.ciState == .failing }) {
            return .failing
        }
        if pullRequests.contains(where: { $0.role == .authored && $0.ciState == .running }) {
            return .running
        }
        if pullRequests.contains(where: { $0.role != .authored }) {
            return .reviewRequested
        }
        return nil
    }

    public func start() {
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let interval = await self?.refresh() else {
                    return
                }
                try? await Task.sleep(for: interval)
            }
        }
    }

    public func refreshNow() {
        Task { [weak self] in
            await self?.refresh()
        }
    }

    public func stop() {
        pollTask?.cancel()
        pollTask = nil
    }

    @discardableResult
    func refresh() async -> Duration {
        do {
            let data = try await source.fetchActivity()
            apply(try ActivityMapper.pullRequests(from: data))
        } catch {
            availability = .unavailable(Self.message(for: error))
        }
        let hasRunningChecks = pullRequests.contains { $0.ciState == .running }
        return hasRunningChecks ? min(Self.activeInterval, refreshInterval) : refreshInterval
    }

    private func apply(_ current: [PullRequestSummary]) {
        let alerts = ActivityChanges.alerts(previous: hasBaseline ? pullRequests : nil, current: current)
        pullRequests = PullRequestSummary.ranked(current)
        hasBaseline = true
        availability = .ready
        for alert in alerts {
            onAlert?(alert)
        }
    }

    private static func actionMessage(for error: Error) -> String {
        if case GitHubCLIError.commandFailed(let output) = error, !output.isEmpty {
            return output
        }
        return message(for: error)
    }

    private static func message(for error: Error) -> String {
        switch error {
        case GitHubCLIError.cliNotFound:
            "Install the GitHub CLI (gh) to see pull requests"
        case GitHubCLIError.commandFailed(let output) where output.contains("auth login"):
            "Run gh auth login to connect GitHub"
        default:
            "Couldn't reach GitHub. Retrying shortly."
        }
    }
}
