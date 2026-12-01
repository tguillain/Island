import FileShelf
import SwiftUI

struct ShelfSettingsTab: View {
    let settings: IslandSettings
    let shelf: ShelfStore

    var body: some View {
        Form {
            Section {
                ModuleToggle(settings: settings, page: .shelf, isOn: \.showsShelf)
            }
            Section {
                LabeledContent("Items") {
                    Text("\(shelf.items.count) of \(ShelfStore.maximumItems)")
                        .foregroundStyle(.secondary)
                }
                Button("Clear shelf", action: shelf.clear)
                    .disabled(shelf.items.isEmpty)
            } header: {
                Text("Files")
            } footer: {
                Text("Drag files onto the notch to keep them on the shelf, then drag them out wherever you need them. The shelf keeps links to your files, not copies, and drops files that were moved or deleted.")
                    .foregroundStyle(.secondary)
            }
            .disabled(!settings.showsShelf)
        }
    }
}
