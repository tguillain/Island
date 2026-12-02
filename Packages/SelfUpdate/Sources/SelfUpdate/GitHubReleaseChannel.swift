import Foundation

public struct GitHubReleaseChannel: UpdateChannel {
    public static let candidateCLIPaths = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", "/usr/bin/gh"]

    private static let ditto = "/usr/bin/ditto"
    private static let codesign = "/usr/bin/codesign"
    private static let shell = "/bin/zsh"
    private static let archivePattern = "Island-*.zip"
    private static let appName = "Island.app"

    private struct Release: Decodable {
        let tagName: String
        let name: String?

        private enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
            case name
        }
    }

    private let repository: String
    private let currentVersion: String
    private let appURL: URL
    private let processIdentifier: Int32
    private let cliPath: String?
    private let workDirectory: URL
    private let runner: any CommandRunner

    public init(
        repository: String,
        currentVersion: String,
        appURL: URL,
        processIdentifier: Int32 = ProcessInfo.processInfo.processIdentifier,
        cliPath: String? = GitHubReleaseChannel.candidateCLIPaths.first(where: FileManager.default.isExecutableFile(atPath:)),
        workDirectory: URL = FileManager.default.temporaryDirectory.appending(path: "IslandUpdate", directoryHint: .isDirectory),
        runner: any CommandRunner = ProcessCommandRunner()
    ) {
        self.repository = repository
        self.currentVersion = currentVersion
        self.appURL = appURL
        self.processIdentifier = processIdentifier
        self.cliPath = cliPath
        self.workDirectory = workDirectory
        self.runner = runner
    }

    public func latestUpdate() async throws -> AvailableUpdate? {
        let output = try await gh("api", "repos/\(repository)/releases/latest")
        guard let release = try? JSONDecoder().decode(Release.self, from: Data(output.utf8)) else {
            throw UpdateFailure("GitHub returned no release")
        }
        guard
            let latest = ReleaseVersion(release.tagName),
            let current = ReleaseVersion(currentVersion),
            current < latest
        else {
            return nil
        }
        return AvailableUpdate(identifier: release.tagName, commitCount: nil, latestSubject: release.name ?? release.tagName)
    }

    public func install(_ update: AvailableUpdate, logFile: URL) async throws -> InstallOutcome {
        try? FileManager.default.removeItem(at: workDirectory)
        try FileManager.default.createDirectory(at: workDirectory, withIntermediateDirectories: true)
        _ = try await gh("release", "download", update.identifier, "-R", repository, "-p", Self.archivePattern, "-D", workDirectory.path)
        let archive = try FileManager.default.contentsOfDirectory(at: workDirectory, includingPropertiesForKeys: nil)
            .first { $0.pathExtension == "zip" }
        guard let archive else {
            throw UpdateFailure("The release has no Island archive")
        }
        let extracted = workDirectory.appending(path: "extracted", directoryHint: .isDirectory)
        _ = try await runner.run(Self.ditto, ["-x", "-k", archive.path, extracted.path], in: workDirectory)
        let newApp = extracted.appending(path: Self.appName, directoryHint: .isDirectory)
        _ = try await runner.run(Self.codesign, ["--verify", "--deep", "--strict", newApp.path], in: workDirectory)
        let newRequirement = try await designatedRequirement(of: newApp)
        let currentRequirement = try await designatedRequirement(of: appURL)
        guard newRequirement == currentRequirement else {
            throw UpdateFailure("The downloaded app isn't signed like this one")
        }
        let replace = [
            "while kill -0 \(processIdentifier) 2>/dev/null; do sleep 0.2; done",
            "rm -rf \(ShellQuoting.quoted(appURL.path))",
            "ditto \(ShellQuoting.quoted(newApp.path)) \(ShellQuoting.quoted(appURL.path))",
            "open \(ShellQuoting.quoted(appURL.path))",
        ].joined(separator: "; ")
        let command = "nohup /bin/zsh -c \(ShellQuoting.quoted(replace)) >> \(ShellQuoting.quoted(logFile.path)) 2>&1 &"
        _ = try await runner.run(Self.shell, ["-c", command], in: workDirectory)
        return .needsQuit
    }

    private func designatedRequirement(of app: URL) async throws -> String {
        let output = try await runner.run(Self.codesign, ["-d", "-r-", app.path], in: workDirectory)
        guard let line = output.split(separator: "\n").first(where: { $0.contains("designated =>") }) else {
            throw UpdateFailure("Couldn't read the app's signature")
        }
        return String(line)
    }

    private func gh(_ arguments: String...) async throws -> String {
        guard let cliPath else {
            throw UpdateFailure("Install the GitHub CLI (gh) and sign in to get updates")
        }
        return try await runner.run(cliPath, arguments, in: workDirectory.deletingLastPathComponent())
    }
}
