import SwiftUI

struct GeneralSettingsTab: View {
    @Bindable var settings: IslandSettings
    let launchAtLogin: LaunchAtLogin

    var body: some View {
        Form {
            Section {
                Toggle("Launch at login", isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                ))
            }
            Section {
                DisplayPicker(settings: settings)
            } header: {
                Text("Display")
            } footer: {
                Text("Automatic uses the display with a notch, or the main display when none has one.")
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
