import AppKit
import ApplicationServices
import Observation

@MainActor
@Observable
public final class AccessibilityAccess {
    private static let settingsURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
    private static let pollInterval: Duration = .seconds(2)

    public private(set) var isGranted: Bool
    @ObservationIgnored private var watchTask: Task<Void, Never>?

    public init() {
        isGranted = AXIsProcessTrusted()
    }

    public func request() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        isGranted = AXIsProcessTrustedWithOptions(options)
        if !isGranted {
            NSWorkspace.shared.open(Self.settingsURL)
        }
        startWatching()
    }

    public func startWatching() {
        guard watchTask == nil, !isGranted else {
            return
        }
        watchTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.pollInterval)
                guard let self else {
                    return
                }
                if AXIsProcessTrusted() {
                    self.isGranted = true
                    self.watchTask = nil
                    return
                }
            }
        }
    }

    public func stopWatching() {
        watchTask?.cancel()
        watchTask = nil
    }
}
