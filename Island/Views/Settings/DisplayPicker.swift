import AppKit
import NotchPanel
import SwiftUI

struct DisplayPicker: View {
    @Bindable var settings: IslandSettings
    @State private var screens = NSScreen.screenDescriptors

    var body: some View {
        Picker("Show the island on", selection: $settings.screenSelection) {
            Text("Automatic").tag(ScreenSelection.automatic)
            Text("Main display").tag(ScreenSelection.primary)
            Divider()
            ForEach(screens) { screen in
                Text(label(for: screen)).tag(ScreenSelection.display(id: screen.id))
            }
            if case .display(let id) = settings.screenSelection, !screens.contains(where: { $0.id == id }) {
                Text("Disconnected display").tag(settings.screenSelection)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
            screens = NSScreen.screenDescriptors
        }
    }

    private func label(for screen: ScreenDescriptor) -> String {
        screen.hasNotch ? "\(screen.name) (notch)" : screen.name
    }
}
