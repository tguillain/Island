import SwiftUI

@main
enum IslandEntry {
    @MainActor
    static func main() {
        #if DEBUG
        // Sample renderings run without the app delegate: no real data is read, nothing listens.
        if let request = SampleRendering(arguments: CommandLine.arguments) {
            request.run()
            return
        }
        #endif
        IslandApp.main()
    }
}

struct IslandApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
