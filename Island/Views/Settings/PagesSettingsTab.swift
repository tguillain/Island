import SwiftUI

struct PagesSettingsTab: View {
    @Bindable var settings: IslandSettings

    var body: some View {
        SettingsPane {
            SettingsRow("Open on:") {
                Picker("Open on", selection: $settings.defaultPage) {
                    Text("Last page viewed").tag(IslandPage?.none)
                    Divider()
                    ForEach(settings.pageOrder) { page in
                        Text(page.title).tag(IslandPage?.some(page))
                    }
                }
                .settingsPicker()
            }
            Divider()
            SettingsRow("Order:") {
                ForEach(settings.pageOrder) { page in
                    PageOrderRow(settings: settings, page: page)
                }
                Text("The order of the icons at the top of the island and of two-finger swipes. Hidden pages keep their place for when you turn them back on.")
                    .settingsNote()
                    .padding(.top, 4)
            }
        }
    }
}

private struct PageOrderRow: View {
    let settings: IslandSettings
    let page: IslandPage

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: page.symbolName)
                .frame(width: 18)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(page.title)
                .foregroundStyle(settings.isEnabled(page) ? .primary : .secondary)
            if !settings.isEnabled(page) {
                Text("Hidden")
                    .font(.system(size: 11))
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
            .accessibilityLabel("Move \(page.title) up")
            Button {
                settings.move(page, by: 1)
            } label: {
                Image(systemName: "chevron.down")
            }
            .disabled(settings.pageOrder.last == page)
            .help("Move \(page.title) down")
            .accessibilityLabel("Move \(page.title) down")
        }
        .buttonStyle(.borderless)
        .frame(width: 220)
        .settingsLine()
    }
}
