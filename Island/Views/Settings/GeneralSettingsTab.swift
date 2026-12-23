import MediaKeys
import SelfUpdate
import SwiftUI

struct GeneralSettingsTab: View {
    @Bindable var settings: IslandSettings
    let launchAtLogin: LaunchAtLogin
    let accessibility: AccessibilityAccess
    let updater: SelfUpdater?

    var body: some View {
        SettingsPane {
            SettingsRow("Startup:") {
                Toggle("Launch at login", isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                ))
                .settingsLine()
            }
            SettingsRow("Show the island on:") {
                DisplayPicker(settings: settings)
                    .settingsPicker()
                Text("The display with a notch, or the main display when none has one.")
                    .settingsNote()
            }
            SettingsRow("Open on hover after:") {
                HStack(spacing: 10) {
                    Slider(value: $settings.openDelayMilliseconds, in: 0...600)
                        .labelsHidden()
                        .frame(width: 164)
                        .accessibilityLabel("Open delay")
                        .onChange(of: settings.openDelayMilliseconds) { _, value in
                            settings.openDelayMilliseconds = (value / 50).rounded() * 50
                        }
                    Text(settings.openDelayMilliseconds == 0 ? "Instant" : "\(Int(settings.openDelayMilliseconds)) ms")
                        .monospacedDigit()
                }
                .settingsLine()
            }
            SettingsRow("Open from the keyboard:") {
                Picker("Open from the keyboard", selection: $settings.keyboardShortcut) {
                    ForEach(KeyboardShortcut.allCases) { shortcut in
                        Text(shortcut.label).tag(shortcut)
                    }
                }
                .settingsPicker()
                Text("Then ← and → change page, Return opens the latest alert and Esc closes the island.")
                    .settingsNote()
            }
            SettingsRow("Trackpad:") {
                Toggle("Haptic feedback", isOn: $settings.hapticFeedback)
                    .help("A light tap when the island opens, when you change page and when you drop a file. Needs a Force Touch trackpad.")
                    .settingsLine()
            }
            Divider()
            SettingsRow("Volume and brightness:") {
                Toggle("Show levels in the island", isOn: $settings.showsLevels)
                    .help("Hold Option and Shift with a volume or brightness key for finer steps.")
                    .settingsLine()
                if settings.showsLevels {
                    LevelKeysAccessRow(accessibility: accessibility)
                }
            }
            SettingsRow("Battery:") {
                Toggle("Show charging and low battery", isOn: $settings.showsBattery)
                    .help("The island shows the charge when you plug in, and warns you at 20 % and 10 %.")
                    .settingsLine()
                Toggle("Show headphones when they connect", isOn: $settings.showsAccessories)
                    .help("The battery of AirPods and other Bluetooth headphones.")
                    .settingsLine()
            }
            if let updater {
                Divider()
                SettingsRow("Updates:") {
                    Toggle("Check automatically", isOn: $settings.checksForUpdates)
                        .help(UpdateSource.explanation)
                        .settingsLine()
                    UpdateStatusRow(updater: updater)
                }
            }
        }
    }
}

private struct LevelKeysAccessRow: View {
    let accessibility: AccessibilityAccess

    var body: some View {
        if accessibility.isGranted {
            Text("Island handles the volume and brightness keys.")
                .settingsNote()
        } else {
            Text("Accessibility access lets the island replace the macOS overlay.")
                .settingsNote()
            Button("Grant Access…", action: accessibility.request)
                .padding(.top, 4)
        }
    }
}

private struct UpdateStatusRow: View {
    let updater: SelfUpdater

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
            Button("Check Now") {
                Task { await updater.check() }
            }
            .disabled(isBusy)
            if updater.availableUpdate != nil {
                Button("Update Now") {
                    Task { await updater.install(logFile: SourceRepository.updateLog) }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .settingsLine()
        if let detail {
            Text(detail)
                .settingsNote()
        }
    }

    private var isBusy: Bool {
        updater.status == .checking || updater.status == .installing
    }

    private var title: String {
        switch updater.status {
        case .unknown:
            "Not checked yet"
        case .checking:
            "Checking…"
        case .upToDate:
            "Island is up to date"
        case .available:
            "Update available"
        case .installing:
            "Installing… Island restarts when done"
        case .failed:
            "Couldn't check for updates"
        }
    }

    private var detail: String? {
        switch updater.status {
        case .available(let update):
            update.summary
        case .failed(let message):
            message
        case .unknown, .checking, .upToDate, .installing:
            nil
        }
    }
}
