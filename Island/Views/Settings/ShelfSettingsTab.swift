import FileShelf
import SwiftUI

struct ShelfSettingsTab: View {
    @Bindable var settings: IslandSettings
    let shelf: ShelfStore

    var body: some View {
        SettingsPane {
            ModuleToggle(settings: settings, page: .shelf, isOn: \.showsShelf)
            Group {
                SettingsRow("Clear stacks:") {
                    Picker("Clear stacks", selection: $settings.shelfRetention) {
                        ForEach(ShelfRetention.allCases) { retention in
                            Text(retention.label).tag(retention)
                        }
                    }
                    .settingsPicker()
                }
                Divider()
                SettingsRow("On the shelf:") {
                    HStack(spacing: 10) {
                        Text("\(shelf.stacks.count) of \(ShelfStore.maximumStacks) stacks · \(shelf.fileCount) files")
                            .monospacedDigit()
                        Button("Clear Shelf", action: shelf.clear)
                            .disabled(shelf.stacks.isEmpty)
                    }
                    .settingsLine()
                    Text("Start dragging files anywhere and the island opens with Keep, AirDrop and Zip. Files dropped together stay together as a stack. The shelf keeps links to your files, not copies; zip archives it creates are deleted when their stack is cleared.")
                        .settingsNote()
                }
            }
            .disabled(!settings.showsShelf)
        }
    }
}
