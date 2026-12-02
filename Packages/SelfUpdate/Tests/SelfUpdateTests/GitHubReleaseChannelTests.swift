import Foundation
import Testing
@testable import SelfUpdate

private final class ScriptedRunner: CommandRunner, @unchecked Sendable {
    private let lock = NSLock()
    private let responses: [String: Result<String, CommandFailure>]
    private let onRun: (String, [String]) -> Void
    private var commands: [String] = []

    init(_ responses: [String: Result<String, CommandFailure>], onRun: @escaping (String, [String]) -> Void = { _, _ in }) {
        self.responses = responses
        self.onRun = onRun
    }

    func run(_ executable: String, _ arguments: [String], in directory: URL) async throws -> String {
        let command = ([URL(fileURLWithPath: executable).lastPathComponent] + arguments).joined(separator: " ")
        lock.withLock { commands.append(command) }
        onRun(executable, arguments)
        return try (responses[command] ?? .success("")).get()
    }

    var recorded: [String] {
        lock.withLock { commands }
    }
}

struct ReleaseVersionTests {
    @Test func comparesNumericComponents() throws {
        let order = try ["0.1", "0.1.1", "v0.2.0", "0.10.0", "1.0"].map { try #require(ReleaseVersion($0)) }

        #expect(order == order.sorted())
        #expect(ReleaseVersion("0.1") == ReleaseVersion("0.1.0"))
        #expect(ReleaseVersion("beta") == nil)
    }
}

struct GitHubReleaseChannelTests {
    private static let appURL = URL(fileURLWithPath: "/Applications/Island.app")

    private func channel(version: String = "0.1.0", workDirectory: URL, runner: ScriptedRunner) -> GitHubReleaseChannel {
        GitHubReleaseChannel(
            repository: "acme/island",
            currentVersion: version,
            appURL: Self.appURL,
            processIdentifier: 4242,
            cliPath: "/opt/homebrew/bin/gh",
            workDirectory: workDirectory,
            runner: runner
        )
    }

    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "IslandUpdateTests-\(UUID().uuidString)", directoryHint: .isDirectory)
    }

    @Test func offersANewerRelease() async throws {
        let runner = ScriptedRunner(["gh api repos/acme/island/releases/latest": .success(#"{"tag_name":"v0.2.0","name":"Island 0.2.0"}"#)])

        let update = try await channel(workDirectory: temporaryDirectory(), runner: runner).latestUpdate()

        #expect(update == AvailableUpdate(identifier: "v0.2.0", commitCount: nil, latestSubject: "Island 0.2.0"))
        #expect(update?.summary == "Island 0.2.0")
    }

    @Test func staysQuietWhenTheReleaseIsNotNewer() async throws {
        let runner = ScriptedRunner(["gh api repos/acme/island/releases/latest": .success(#"{"tag_name":"v0.1.0","name":"Island 0.1.0"}"#)])

        #expect(try await channel(workDirectory: temporaryDirectory(), runner: runner).latestUpdate() == nil)
    }

    @Test func asksForTheGitHubCLI() async {
        let channel = GitHubReleaseChannel(repository: "acme/island", currentVersion: "0.1.0", appURL: Self.appURL, cliPath: nil, runner: ScriptedRunner([:]))

        await #expect(throws: UpdateFailure("Install the GitHub CLI (gh) and sign in to get updates")) {
            try await channel.latestUpdate()
        }
    }

    @Test func replacesTheAppAfterVerifyingTheSignature() async throws {
        let workDirectory = temporaryDirectory()
        let requirement = #"designated => identifier "com.acme.Island" and certificate leaf = H"abc""#
        let newApp = workDirectory.appending(path: "extracted/Island.app").path
        let runner = ScriptedRunner([
            "codesign -d -r- \(newApp)": .success("Executable=\(newApp)/Contents/MacOS/Island\n\(requirement)"),
            "codesign -d -r- /Applications/Island.app": .success("Executable=/Applications/Island.app/Contents/MacOS/Island\n\(requirement)"),
        ]) { executable, arguments in
            if arguments.starts(with: ["release", "download"]) {
                FileManager.default.createFile(atPath: workDirectory.appending(path: "Island-0.2.0.zip").path, contents: Data())
            }
        }
        let update = AvailableUpdate(identifier: "v0.2.0", commitCount: nil, latestSubject: "Island 0.2.0")

        let outcome = try await channel(workDirectory: workDirectory, runner: runner).install(update, logFile: URL(fileURLWithPath: "/tmp/update.log"))

        #expect(outcome == .needsQuit)
        #expect(runner.recorded.first == "gh release download v0.2.0 -R acme/island -p Island-*.zip -D \(workDirectory.path)")
        let script = try #require(runner.recorded.last)
        #expect(script.contains("while kill -0 4242"))
        #expect(script.contains("ditto"))
        #expect(script.contains(newApp))
        #expect(script.contains("open"))
        #expect(script.hasSuffix("2>&1 &"))
    }

    @Test func refusesAnAppSignedDifferently() async {
        let workDirectory = temporaryDirectory()
        let newApp = workDirectory.appending(path: "extracted/Island.app").path
        let runner = ScriptedRunner([
            "codesign -d -r- \(newApp)": .success(#"designated => cdhash H"123""#),
            "codesign -d -r- /Applications/Island.app": .success(#"designated => identifier "com.acme.Island" and certificate leaf = H"abc""#),
        ]) { _, arguments in
            if arguments.starts(with: ["release", "download"]) {
                FileManager.default.createFile(atPath: workDirectory.appending(path: "Island-0.2.0.zip").path, contents: Data())
            }
        }
        let update = AvailableUpdate(identifier: "v0.2.0", commitCount: nil, latestSubject: "Island 0.2.0")

        await #expect(throws: UpdateFailure("The downloaded app isn't signed like this one")) {
            try await channel(workDirectory: workDirectory, runner: runner).install(update, logFile: URL(fileURLWithPath: "/tmp/update.log"))
        }
        #expect(!runner.recorded.contains { $0.hasPrefix("zsh") })
    }
}
