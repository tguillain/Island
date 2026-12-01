import FileShelf
import SwiftUI

struct ShelfSettingsTab: View {
    @Bindable var settings: IslandSettings
    let shelf: ShelfStore

    var body: some View {
        Form {
            Section {
                ModuleToggle(settings: settings, page: .shelf, isOn: \.showsShelf)
            }
            Section {
                Picker("Clear stacks", selection: $settings.shelfRetention) {
                    ForEach(ShelfRetention.allCases) { retention in
                        Text(retention.label).tag(retention)
                    }
                }
                LabeledContent("On the shelf") {
                    Text("\(shelf.stacks.count) of \(ShelfStore.maximumStacks) stacks · \(shelf.fileCount) files")
                        .foregroundStyle(.secondary)
                }
                Button("Clear shelf", action: shelf.clear)
                    .disabled(shelf.stacks.isEmpty)
            } header: {
                Text("Files")
            } footer: {
                Text("Start dragging files anywhere and the island opens with Keep, AirDrop and Zip. Files dropped together stay together as a stack. The shelf keeps links to your files, not copies; zip archives it creates are deleted when their stack is cleared.")
                    .foregroundStyle(.secondary)
            }
            .disabled(!settings.showsShelf)
        }
    }
}
