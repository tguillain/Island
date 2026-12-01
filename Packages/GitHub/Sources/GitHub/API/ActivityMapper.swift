import Foundation

enum ActivityMapperError: Error, Equatable {
    case graphQL(String)
    case missingData
}

enum ActivityMapper {
    static func pullRequests(from data: Data) throws -> [PullRequestSummary] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let response = try decoder.decode(ActivityResponse.self, from: data)
        if let message = response.errors?.first?.message {
            throw ActivityMapperError.graphQL(message)
        }
        guard let payload = response.data else {
            throw ActivityMapperError.missingData
        }
        let authored = payload.viewer.pullRequests.nodes.map(summary(authored:))
        let requested = payload.search.nodes.compactMap(summary(requested:))
        return authored + requested
    }

    private static func summary(authored node: AuthoredNode) -> PullRequestSummary {
        PullRequestSummary(
            number: node.number,
            title: node.title,
            repository: node.repository.name,
            url: node.url,
            updatedAt: node.updatedAt,
            role: .authored,
            ciState: CIState(rollupState: node.commits.nodes.last?.commit.statusCheckRollup?.state),
            isApproved: node.reviewDecision == "APPROVED"
        )
    }

    private static func summary(requested node: SearchNode) -> PullRequestSummary? {
        guard
            let number = node.number,
            let title = node.title,
            let url = node.url,
            let updatedAt = node.updatedAt,
            let repository = node.repository
        else {
            return nil
        }
        return PullRequestSummary(
            number: number,
            title: title,
            repository: repository.name,
            url: url,
            updatedAt: updatedAt,
            role: .reviewRequested(author: node.author?.login),
            ciState: .none,
            isApproved: false
        )
    }
}
