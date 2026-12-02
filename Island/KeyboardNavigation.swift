import HotKeys
import Observation

@MainActor
final class KeyboardNavigation {
    private let hotKeys = HotKeyCenter()
    private var toggleID: UInt32?
    private var appliedToggle: HotKey?
    private var navigationIDs: [UInt32] = []

    var model: IslandModel? {
        didSet {
            stopNavigating()
        }
    }

    func setToggle(_ hotKey: HotKey?) {
        guard hotKey != appliedToggle || (hotKey != nil && toggleID == nil) else {
            return
        }
        appliedToggle = hotKey
        if let toggleID {
            hotKeys.unregister(toggleID)
        }
        toggleID = hotKey.flatMap { hotKeys.register($0) { [weak self] in self?.toggle() } }
    }

    private func toggle() {
        guard let model else {
            return
        }
        if model.isExpanded {
            model.collapse()
        } else {
            model.openFromKeyboard()
            startNavigating()
        }
    }

    private func startNavigating() {
        guard navigationIDs.isEmpty else {
            return
        }
        let actions: [(HotKey, () -> Void)] = [
            (.leftArrow, { [weak self] in self?.model?.swipe(.previous) }),
            (.rightArrow, { [weak self] in self?.model?.swipe(.next) }),
            (.returnKey, { [weak self] in self?.model?.openLatestAlert() }),
            (.escape, { [weak self] in self?.model?.collapse() }),
        ]
        navigationIDs = actions.compactMap { hotKeys.register($0.0, action: $0.1) }
        watchForCollapse()
    }

    private func watchForCollapse() {
        guard let model else {
            stopNavigating()
            return
        }
        withObservationTracking {
            _ = model.isExpanded
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else {
                    return
                }
                if self.model?.isExpanded == true {
                    self.watchForCollapse()
                } else {
                    self.stopNavigating()
                }
            }
        }
    }

    private func stopNavigating() {
        navigationIDs.forEach(hotKeys.unregister)
        navigationIDs.removeAll()
    }
}
