import Foundation

enum SourceRepository {
    private static let installedCommitKey = "installedCommit"

    static var root: URL? {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let installScript = root.appending(path: "scripts/install.sh")
        return FileManager.default.isExecutableFile(atPath: installScript.path) ? root : nil
    }

    static var installedCommit: String? {
        UserDefaults.standard.string(forKey: installedCommitKey)
    }

    static var updateLog: URL {
        let logs = FileManager.default.homeDirectoryForCurrentUser.appending(path: "Library/Logs/Island")
        try? FileManager.default.createDirectory(at: logs, withIntermediateDirectories: true)
        return logs.appending(path: "update.log")
    }
}
