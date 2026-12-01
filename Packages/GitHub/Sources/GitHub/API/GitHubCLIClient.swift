import Foundation

protocol ActivitySource: Sendable {
    func fetchActivity() async throws -> Data
}

enum GitHubCLIError: Error, Equatable {
    case cliNotFound
    case commandFailed(String)
}

struct GitHubCLIClient: ActivitySource {
    static let candidatePaths = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", "/usr/bin/gh"]

    func fetchActivity() async throws -> Data {
        guard let executable = Self.candidatePaths.first(where: FileManager.default.isExecutableFile(atPath:)) else {
            throw GitHubCLIError.cliNotFound
        }
        let arguments = ["api", "graphql", "-f", "query=\(ActivityQuery.graphQL)"]
        return try await Task.detached(priority: .utility) {
            try Self.run(executable: executable, arguments: arguments)
        }.value
    }

    private static func run(executable: String, arguments: [String]) throws -> Data {
        let process = Process()
        let output = Pipe()
        let errors = Pipe()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = output
        process.standardError = errors
        try process.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        let errorData = errors.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            let message = String(decoding: errorData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            throw GitHubCLIError.commandFailed(message)
        }
        return data
    }
}
