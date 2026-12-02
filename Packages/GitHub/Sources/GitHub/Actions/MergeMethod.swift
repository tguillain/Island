import Foundation

enum MergeMethod: String, Equatable {
    case squash
    case merge
    case rebase

    private struct AllowedMethods: Decodable {
        let squashMergeAllowed: Bool?
        let mergeCommitAllowed: Bool?
        let rebaseMergeAllowed: Bool?
    }

    var flag: String {
        "--\(rawValue)"
    }

    static func preferred(fromRepositoryJSON data: Data) -> MergeMethod? {
        guard let allowed = try? JSONDecoder().decode(AllowedMethods.self, from: data) else {
            return nil
        }
        if allowed.squashMergeAllowed == true {
            return .squash
        }
        if allowed.mergeCommitAllowed == true {
            return .merge
        }
        if allowed.rebaseMergeAllowed == true {
            return .rebase
        }
        return nil
    }
}
