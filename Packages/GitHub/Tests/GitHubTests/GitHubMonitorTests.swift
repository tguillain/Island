import Foundation
import Testing
@testable import GitHub

private final class StubActivitySource: ActivitySource, @unchecked Sendable {
    private let lock = NSLock()
    private var responses: [Result<Data, Error>]

    init(_ responses: [Result<Data, Error>]) {
        self.responses = responses
    }

    func fetchActivity() async throws -> Data {
        try lock.withLock { responses.removeFirst() }.get()
    }
}

@MainActor
struct GitHubMonitorTests {
    @Test func alertsWhenChecksFailBetweenPolls() async {
        let source = StubActivitySource([
            .success(Fixtures.response(authoredState: "PENDING")),
            .success(Fixtures.response(authoredState: "FAILURE")),
        ])
        let monitor = GitHubMonitor(source: source)
        var alerts: [GitHubAlert] = []
        monitor.onAlert = { alerts.append($0) }

        let firstInterval = await monitor.refresh()
        #expect(monitor.headline == .running)
        #expect(firstInterval == GitHubMonitor.activeInterval)

        let secondInterval = await monitor.refresh()
        #expect(monitor.headline == .failing)
        #expect(alerts.map(\.kind) == [.ciFailed])
        #expect(secondInterval == GitHubMonitor.defaultRefreshInterval)
    }

    @Test func reportsMissingCLI() async {
        let monitor = GitHubMonitor(source: StubActivitySource([.failure(GitHubCLIError.cliNotFound)]))

        await monitor.refresh()

        #expect(monitor.availability == .unavailable("Install the GitHub CLI (gh) to see pull requests"))
    }

    @Test func keepsLastPullRequestsWhenARefreshFails() async {
        let source = StubActivitySource([
            .success(Fixtures.response(authoredState: "SUCCESS")),
            .failure(GitHubCLIError.commandFailed("timeout")),
        ])
        let monitor = GitHubMonitor(source: source)

        await monitor.refresh()
        await monitor.refresh()

        #expect(monitor.pullRequests.count == 1)
        #expect(monitor.availability == .unavailable("Couldn't reach GitHub. Retrying shortly."))
    }
}
