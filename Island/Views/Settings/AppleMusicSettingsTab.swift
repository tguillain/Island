import SwiftUI

struct AppleMusicSettingsTab: View {
    @Bindable var settings: IslandSettings

    var body: some View {
        SettingsPane {
            ModuleToggle(settings: settings, page: .music, isOn: \.showsAppleMusic)
            SettingsRow("Artwork:") {
                Toggle("Find missing artwork online", isOn: $settings.findsMissingArtwork)
                    .settingsLine()
                Text("Streamed tracks have no local artwork. Island then sends the artist and album name to the iTunes Search API to fetch the cover.")
                    .settingsNote()
            }
            .disabled(!settings.showsAppleMusic)
        }
    }
}
