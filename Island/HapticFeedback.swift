import AppKit

@MainActor
struct HapticFeedback {
    let settings: IslandSettings

    func islandOpened() {
        perform(.levelChange)
    }

    func pageChanged() {
        perform(.alignment)
    }

    func fileDropped() {
        perform(.generic)
    }

    private func perform(_ pattern: NSHapticFeedbackManager.FeedbackPattern) {
        guard settings.hapticFeedback else {
            return
        }
        NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .now)
    }
}
