import SwiftUI

struct AppleMusicSettingsTab: View {
    @Bindable var settings: IslandSettings

    var body: some View {
        Form {
            Section {
                ModuleToggle(settings: settings, page: .music, isOn: \.showsAppleMusic)
            }
            Section {
                Toggle("Find missing artwork online", isOn: $settings.findsMissingArtwork)
            } footer: {
                Text("Streamed tracks have no local artwork. Island then sends the artist and album name to the iTunes Search API to fetch the cover.")
                    .foregroundStyle(.secondary)
            }
            .disabled(!settings.showsAppleMusic)
        }
        .formStyle(.grouped)
    }
}
