import SwiftUI

struct AlertsSettingsTab: View {
    @Bindable var settings: IslandSettings

    var body: some View {
        SettingsPane {
            SettingsRow("Alerts:") {
                Toggle("Show alerts", isOn: $settings.showsAlerts)
                    .settingsLine()
                Text("Alerts drop down from the notch when Claude Code needs you or a pull request changes.")
                    .settingsNote()
            }
            SettingsRow("Keep on screen:") {
                HStack(spacing: 10) {
                    Slider(value: $settings.alertSeconds, in: 2...10)
                        .labelsHidden()
                        .frame(width: 164)
                        .accessibilityLabel("Alert duration")
                        .onChange(of: settings.alertSeconds) { _, value in
                            settings.alertSeconds = value.rounded()
                        }
                    Text("\(Int(settings.alertSeconds)) s")
                        .monospacedDigit()
                }
                .settingsLine()
                .disabled(!settings.showsAlerts)
            }
            Divider()
            ModuleToggle(settings: settings, page: .alerts, isOn: \.showsAlertHistory)
        }
    }
}
