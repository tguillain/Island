import Foundation

protocol ActivitySource: Sendable {
    func fetchActivity() async throws -> Data
}

struct CommandOutput: Sendable, Equatable {
    let status: Int32
    let output: Data
    let errorOutput: String
}

protocol CommandLineRunner: Sendable {
    func run(_ arguments: [String]) async throws -> CommandOutput
}

enum GitHubCLIError: Error, Equatable {
    case cliNotFound
    case commandFailed(String)
}

struct GitHubCLIClient: ActivitySource, CommandLineRunner {
    static let candidatePaths = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", "/usr/bin/gh"]

    func fetchActivity() async throws -> Data {
        let result = try await run(["api", "graphql", "-f", "query=\(ActivityQuery.graphQL)"])
        guard result.status == 0 else {
            throw GitHubCLIError.commandFailed(result.errorOutput)
        }
        return result.output
    }

    func run(_ arguments: [String]) async throws -> CommandOutput {
        guard let executable = Self.candidatePaths.first(where: FileManager.default.isExecutableFile(atPath:)) else {
            throw GitHubCLIError.cliNotFound
        }
        return try await Task.detached(priority: .utility) {
            try Self.run(executable: executable, arguments: arguments)
        }.value
    }

    private static func run(executable: String, arguments: [String]) throws -> CommandOutput {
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
        let message = String(decoding: errorData, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        return CommandOutput(status: process.terminationStatus, output: data, errorOutput: message)
    }
}
