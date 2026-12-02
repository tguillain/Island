import Foundation

enum FailedCheckRuns {
    private struct Check: Decodable {
        let bucket: String?
        let link: String?
    }

    static func runIDs(fromChecksJSON data: Data) -> [String] {
        guard let checks = try? JSONDecoder().decode([Check].self, from: data) else {
            return []
        }
        var seen = Set<String>()
        return checks
            .filter { $0.bucket == "fail" }
            .compactMap { $0.link.flatMap(runID(from:)) }
            .filter { seen.insert($0).inserted }
    }

    private static func runID(from link: String) -> String? {
        guard let range = link.range(of: #"/actions/runs/(\d+)"#, options: .regularExpression) else {
            return nil
        }
        return link[range].split(separator: "/").last.map(String.init)
    }
}
