import Foundation
import SelfUpdate

enum UpdateSource {
    private static let releaseRepository = "tguillain/Island"
    private static let channelOverrideKey = "updateChannel"
    private static let releasesOverride = "releases"

    @MainActor
    static func makeUpdater() -> SelfUpdater {
        if let repository = SourceRepository.root, !prefersReleases {
            return SelfUpdater(repository: repository) { SourceRepository.installedCommit }
        }
        return SelfUpdater(channel: GitHubReleaseChannel(
            repository: releaseRepository,
            currentVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0",
            appURL: Bundle.main.bundleURL
        ))
    }

    static var explanation: String {
        if SourceRepository.root != nil, !prefersReleases {
            return "Island compares the commit it was installed from with main on GitHub. Updating pulls main and runs scripts/install.sh."
        }
        return "Island checks GitHub Releases for a newer version. Updating downloads it, checks that it's signed like this copy, and restarts Island."
    }

    private static var prefersReleases: Bool {
        UserDefaults.standard.string(forKey: channelOverrideKey) == releasesOverride
    }
}
