import Foundation

struct PullRequestActionPerformer: Sendable {
    let runner: any CommandLineRunner

    func perform(_ action: PullRequestAction, on pullRequest: PullRequestSummary) async throws {
        let url = pullRequest.url.absoluteString
        switch action {
        case .approve:
            try await checked(["pr", "review", url, "--approve"])
        case .rerunFailedChecks:
            let repository = try repositoryPath(of: pullRequest)
            let checks = try await runner.run(["pr", "checks", url, "--json", "bucket,link"])
            let runIDs = FailedCheckRuns.runIDs(fromChecksJSON: checks.output)
            guard !runIDs.isEmpty else {
                throw GitHubCLIError.commandFailed("No failed workflow run to re-run")
            }
            for runID in runIDs {
                try await checked(["run", "rerun", runID, "--failed", "--repo", repository])
            }
        case .merge:
            let repository = try repositoryPath(of: pullRequest)
            let settings = try await checked(["repo", "view", repository, "--json", "squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed"])
            guard let method = MergeMethod.preferred(fromRepositoryJSON: settings) else {
                throw GitHubCLIError.commandFailed("The repository allows no merge method")
            }
            try await checked(["pr", "merge", url, method.flag])
        }
    }

    @discardableResult
    private func checked(_ arguments: [String]) async throws -> Data {
        let result = try await runner.run(arguments)
        guard result.status == 0 else {
            throw GitHubCLIError.commandFailed(result.errorOutput)
        }
        return result.output
    }

    private func repositoryPath(of pullRequest: PullRequestSummary) throws -> String {
        guard let path = pullRequest.repositoryPath else {
            throw GitHubCLIError.commandFailed("Unknown repository")
        }
        return path
    }
}
