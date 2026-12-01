import Foundation

struct ActivityResponse: Decodable {
    let data: ActivityPayload?
    let errors: [GraphQLError]?
}

struct GraphQLError: Decodable {
    let message: String
}

struct ActivityPayload: Decodable {
    let viewer: ViewerPayload
    let search: NodeList<SearchNode>
}

struct ViewerPayload: Decodable {
    let pullRequests: NodeList<AuthoredNode>
}

struct NodeList<Node: Decodable>: Decodable {
    let nodes: [Node]
}

struct RepositoryNode: Decodable {
    let name: String
}

struct AuthorNode: Decodable {
    let login: String
}

struct AuthoredNode: Decodable {
    let number: Int
    let title: String
    let url: URL
    let updatedAt: Date
    let reviewDecision: String?
    let repository: RepositoryNode
    let commits: NodeList<CommitNode>
}

struct CommitNode: Decodable {
    let commit: CommitPayload
}

struct CommitPayload: Decodable {
    let statusCheckRollup: StatusRollupNode?
}

struct StatusRollupNode: Decodable {
    let state: String
}

struct SearchNode: Decodable {
    let number: Int?
    let title: String?
    let url: URL?
    let updatedAt: Date?
    let repository: RepositoryNode?
    let author: AuthorNode?
}
