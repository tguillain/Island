import Foundation
import Testing
@testable import GitHub

private final class RecordingRunner: CommandLineRunner, @unchecked Sendable {
    private let lock = NSLock()
    private let responses: [String: CommandOutput]
    private var commands: [String] = []

    init(_ responses: [String: CommandOutput] = [:]) {
        self.responses = responses
    }

    func run(_ arguments: [String]) async throws -> CommandOutput {
        let command = arguments.joined(separator: " ")
        lock.withLock { commands.append(command) }
        return responses[command] ?? CommandOutput(status: 0, output: Data(), errorOutput: "")
    }

    var recorded: [String] {
        lock.withLock { commands }
    }
}

private func output(_ json: String, status: Int32 = 0) -> CommandOutput {
    CommandOutput(status: status, output: Data(json.utf8), errorOutput: status == 0 ? "" : "failed")
}

struct PullRequestActionTests {
    @Test func offersOneActionPerSituation() {
        #expect(Fixtures.pullRequest(1, role: .reviewRequested(author: "alex")).availableAction == .approve)
        #expect(Fixtures.pullRequest(2, ci: .failing).availableAction == .rerunFailedChecks)
        #expect(Fixtures.pullRequest(3, ci: .passing, approved: true).availableAction == .merge)
        #expect(Fixtures.pullRequest(4, ci: .passing).availableAction == nil)
        #expect(Fixtures.pullRequest(5, ci: .running, approved: true).availableAction == nil)
    }

    @Test func readsTheRepositoryFromTheURL() {
        #expect(Fixtures.pullRequest(1).repositoryPath == "acme/repo")
    }

    @Test func findsFailedWorkflowRunsOnce() {
        let checks = #"""
        [{"bucket":"fail","link":"https://github.com/acme/repo/actions/runs/111/job/1"},
         {"bucket":"fail","link":"https://github.com/acme/repo/actions/runs/111/job/2"},
         {"bucket":"pass","link":"https://github.com/acme/repo/actions/runs/222/job/3"},
         {"bucket":"fail","link":"https://ci.example.com/build/9"},
         {"bucket":"fail","link":"https://github.com/acme/repo/actions/runs/333/job/4"}]
        """#

        #expect(FailedCheckRuns.runIDs(fromChecksJSON: Data(checks.utf8)) == ["111", "333"])
    }

    @Test func prefersSquashThenMergeThenRebase() {
        func method(_ json: String) -> MergeMethod? {
            MergeMethod.preferred(fromRepositoryJSON: Data(json.utf8))
        }

        #expect(method(#"{"squashMergeAllowed":true,"mergeCommitAllowed":true,"rebaseMergeAllowed":true}"#) == .squash)
        #expect(method(#"{"squashMergeAllowed":false,"mergeCommitAllowed":true,"rebaseMergeAllowed":true}"#) == .merge)
        #expect(method(#"{"squashMergeAllowed":false,"mergeCommitAllowed":false,"rebaseMergeAllowed":true}"#) == .rebase)
        #expect(method(#"{"squashMergeAllowed":false,"mergeCommitAllowed":false,"rebaseMergeAllowed":false}"#) == nil)
    }

    @Test func approvesThroughAReview() async throws {
        let runner = RecordingRunner()
        let pullRequest = Fixtures.pullRequest(7, role: .reviewRequested(author: "alex"))

        try await PullRequestActionPerformer(runner: runner).perform(.approve, on: pullRequest)

        #expect(runner.recorded == ["pr review https://github.com/acme/repo/pull/7 --approve"])
    }

    @Test func rerunsFailedRunsEvenThoughChecksExitWithFailure() async throws {
        let runner = RecordingRunner([
            "pr checks https://github.com/acme/repo/pull/8 --json bucket,link": output(
                #"[{"bucket":"fail","link":"https://github.com/acme/repo/actions/runs/555/job/1"}]"#,
                status: 1
            ),
        ])

        try await PullRequestActionPerformer(runner: runner).perform(.rerunFailedChecks, on: Fixtures.pullRequest(8, ci: .failing))

        #expect(runner.recorded.last == "run rerun 555 --failed --repo acme/repo")
    }

    @Test func mergesWithTheRepositorysPreferredMethod() async throws {
        let runner = RecordingRunner([
            "repo view acme/repo --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed": output(
                #"{"squashMergeAllowed":false,"mergeCommitAllowed":true,"rebaseMergeAllowed":false}"#
            ),
        ])

        try await PullRequestActionPerformer(runner: runner).perform(.merge, on: Fixtures.pullRequest(9, ci: .passing, approved: true))

        #expect(runner.recorded.last == "pr merge https://github.com/acme/repo/pull/9 --merge")
    }

    @Test func reportsCommandFailures() async {
        let runner = RecordingRunner([
            "pr review https://github.com/acme/repo/pull/7 --approve": output("", status: 1),
        ])

        await #expect(throws: GitHubCLIError.commandFailed("failed")) {
            try await PullRequestActionPerformer(runner: runner).perform(.approve, on: Fixtures.pullRequest(7, role: .reviewRequested(author: nil)))
        }
    }
}
