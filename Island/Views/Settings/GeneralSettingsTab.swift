import MediaKeys
import SelfUpdate
import SwiftUI

struct GeneralSettingsTab: View {
    @Bindable var settings: IslandSettings
    let launchAtLogin: LaunchAtLogin
    let accessibility: AccessibilityAccess
    let updater: SelfUpdater?

    var body: some View {
        Form {
            Section {
                Toggle("Launch at login", isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                ))
            }
            Section {
                Picker("Open on", selection: $settings.defaultPage) {
                    Text("Last page viewed").tag(IslandPage?.none)
                    Divider()
                    ForEach(settings.pageOrder) { page in
                        Text(page.title).tag(IslandPage?.some(page))
                    }
                }
                ForEach(settings.pageOrder) { page in
                    PageOrderRow(settings: settings, page: page)
                }
            } header: {
                Text("Pages")
            } footer: {
                Text("The order of the icons at the top of the island and of two-finger swipes. Hidden pages stay in place for when you turn them back on.")
                    .foregroundStyle(.secondary)
            }
            Section {
                DisplayPicker(settings: settings)
            } header: {
                Text("Display")
            } footer: {
                Text("Automatic uses the display with a notch, or the main display when none has one.")
                    .foregroundStyle(.secondary)
            }
            if let updater {
                Section {
                    Toggle("Check for updates automatically", isOn: $settings.checksForUpdates)
                    UpdateStatusRow(updater: updater)
                } header: {
                    Text("Updates")
                } footer: {
                    Text(UpdateSource.explanation)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                Toggle("Show volume and brightness in the island", isOn: $settings.showsLevels)
                if settings.showsLevels {
                    LevelKeysAccessRow(accessibility: accessibility)
                }
            } header: {
                Text("Volume and brightness")
            } footer: {
                Text("Hold Option and Shift with a volume or brightness key for finer steps.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle("Show charging and low battery", isOn: $settings.showsBattery)
                Toggle("Show headphones when they connect", isOn: $settings.showsAccessories)
            } header: {
                Text("Battery and headphones")
            } footer: {
                Text("The island shows the charge level when you plug in, warns you at 20 % and 10 %, and shows the battery of AirPods and other Bluetooth headphones when they connect.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle("Haptic feedback", isOn: $settings.hapticFeedback)
            } header: {
                Text("Feedback")
            } footer: {
                Text("A light tap on the trackpad when the island opens, when you change page and when you drop a file. Needs a Force Touch trackpad and a finger on it.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Picker("Open the island", selection: $settings.keyboardShortcut) {
                    ForEach(KeyboardShortcut.allCases) { shortcut in
                        Text(shortcut.label).tag(shortcut)
                    }
                }
            } header: {
                Text("Keyboard")
            } footer: {
                Text("Once the island is open from the keyboard, ← and → change page, Return opens the latest alert and Esc closes it.")
                    .foregroundStyle(.secondary)
            }
            Section("Hover") {
                LabeledContent("Open delay") {
                    HStack {
                        Slider(value: $settings.openDelayMilliseconds, in: 0...600, step: 50)
                        Text(settings.openDelayMilliseconds == 0 ? "Instant" : "\(Int(settings.openDelayMilliseconds)) ms")
                            .monospacedDigit()
                            .frame(width: 56, alignment: .trailing)
                    }
                }
            }
            Section {
                Toggle("Show alerts", isOn: $settings.showsAlerts)
                ModuleToggle(settings: settings, page: .alerts, isOn: \.showsAlertHistory)
                LabeledContent("Alert duration") {
                    HStack {
                        Slider(value: $settings.alertSeconds, in: 2...10, step: 1)
                        Text("\(Int(settings.alertSeconds)) s")
                            .monospacedDigit()
                            .frame(width: 56, alignment: .trailing)
                    }
                }
                .disabled(!settings.showsAlerts)
            } header: {
                Text("Alerts")
            } footer: {
                Text("Alerts drop down from the notch when Claude Code needs you or a pull request changes.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct LevelKeysAccessRow: View {
    let accessibility: AccessibilityAccess

    var body: some View {
        if accessibility.isGranted {
            Label("Island handles the volume and brightness keys", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.secondary)
        } else {
            LabeledContent {
                Button("Grant Access…", action: accessibility.request)
            } label: {
                Text("Accessibility access needed")
                Text("Lets Island take over the keys and replace the macOS overlay. Without it, volume changes still show in the island.")
            }
        }
    }
}

private struct UpdateStatusRow: View {
    let updater: SelfUpdater

    var body: some View {
        LabeledContent {
            HStack {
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
        } label: {
            Text(title)
            if let detail {
                Text(detail)
            }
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

private struct PageOrderRow: View {
    let settings: IslandSettings
    let page: IslandPage

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: page.symbolName)
                .frame(width: 18)
                .foregroundStyle(.secondary)
            Text(page.title)
                .foregroundStyle(settings.isEnabled(page) ? .primary : .secondary)
            if !settings.isEnabled(page) {
                Text("Hidden")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                settings.move(page, by: -1)
            } label: {
                Image(systemName: "chevron.up")
            }
            .disabled(settings.pageOrder.first == page)
            .help("Move \(page.title) up")
            Button {
                settings.move(page, by: 1)
            } label: {
                Image(systemName: "chevron.down")
            }
            .disabled(settings.pageOrder.last == page)
            .help("Move \(page.title) down")
        }
        .buttonStyle(.borderless)
    }
}
