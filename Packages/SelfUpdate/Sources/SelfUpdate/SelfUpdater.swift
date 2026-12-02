import Foundation
import Observation

@MainActor
@Observable
public final class SelfUpdater {
    private static let git = "/usr/bin/git"
    private static let shell = "/bin/zsh"
    private static let branch = "main"
    private static let remoteBranch = "origin/main"

    public private(set) var status: UpdateStatus = .unknown
    @ObservationIgnored public var onUpdateFound: ((AvailableUpdate) -> Void)?
    @ObservationIgnored private let repository: URL
    @ObservationIgnored private let installedCommit: () -> String?
    @ObservationIgnored private let runner: CommandRunner
    @ObservationIgnored private var announcedCommit: String?
    @ObservationIgnored private var scheduleTask: Task<Void, Never>?

    public init(repository: URL, installedCommit: @escaping () -> String?, runner: CommandRunner = ProcessCommandRunner()) {
        self.repository = repository
        self.installedCommit = installedCommit
        self.runner = runner
    }

    public var availableUpdate: AvailableUpdate? {
        if case .available(let update) = status {
            return update
        }
        return nil
    }

    public func startChecking(every interval: Duration, after delay: Duration) {
        guard scheduleTask == nil else {
            return
        }
        scheduleTask = Task { [weak self] in
            try? await Task.sleep(for: delay)
            while !Task.isCancelled {
                await self?.check()
                try? await Task.sleep(for: interval)
            }
        }
    }

    public func stopChecking() {
        scheduleTask?.cancel()
        scheduleTask = nil
    }

    public func check() async {
        guard status != .checking, status != .installing else {
            return
        }
        status = .checking
        do {
            _ = try await git("fetch", "--quiet", "origin", Self.branch)
            let remote = try await git("rev-parse", Self.remoteBranch)
            guard let installed = installedCommit() else {
                status = .failed("Install Island with scripts/install.sh to track updates")
                return
            }
            guard installed != remote else {
                status = .upToDate
                return
            }
            let count = try? await Int(git("rev-list", "--count", "\(installed)..\(Self.remoteBranch)"))
            guard count != 0 else {
                status = .upToDate
                return
            }
            let subject = try await git("log", "-1", "--format=%s", Self.remoteBranch)
            let update = AvailableUpdate(remoteCommit: remote, commitCount: count, latestSubject: subject)
            status = .available(update)
            if announcedCommit != remote {
                announcedCommit = remote
                onUpdateFound?(update)
            }
        } catch let failure as CommandFailure {
            status = .failed(failure.output.isEmpty ? "git failed" : failure.output)
        } catch {
            status = .failed(error.localizedDescription)
        }
    }

    public func install(logFile: URL) async {
        guard availableUpdate != nil else {
            return
        }
        status = .installing
        do {
            guard try await git("rev-parse", "--abbrev-ref", "HEAD") == Self.branch else {
                status = .failed("The repository isn't on \(Self.branch)")
                return
            }
            guard try await git("status", "--porcelain").isEmpty else {
                status = .failed("The repository has local changes")
                return
            }
            _ = try await git("merge", "--ff-only", Self.remoteBranch)
            let command = "nohup scripts/install.sh >> \(Self.quoted(logFile.path)) 2>&1 &"
            _ = try await runner.run(Self.shell, ["-c", command], in: repository)
        } catch let failure as CommandFailure {
            status = .failed(failure.output.isEmpty ? "The update failed" : failure.output)
        } catch {
            status = .failed(error.localizedDescription)
        }
    }

    private func git(_ arguments: String...) async throws -> String {
        try await runner.run(Self.git, arguments, in: repository)
    }

    private static func quoted(_ path: String) -> String {
        "'" + path.replacingOccurrences(of: "'", with: #"'\''"#) + "'"
    }
}
