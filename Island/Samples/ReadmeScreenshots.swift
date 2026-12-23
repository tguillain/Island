#if DEBUG
import AccessoryBattery
import AudioOutput
import PowerSource
import SwiftUI

@MainActor
enum ReadmeScreenshots {
    private static let sceneWidth: CGFloat = 640
    private static let sceneMargin: CGFloat = 44

    static func render(to directory: URL) async {
        for scene in scenes {
            await SampleRenderer.write(
                view(scene.model()),
                size: CGSize(width: sceneWidth, height: scene.height + sceneMargin),
                scale: 2,
                to: directory.appending(path: "\(scene.name).png")
            )
        }
    }

    private static func view(_ model: IslandModel) -> some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [Color(red: 0.30, green: 0.44, blue: 1.0), Color(red: 0.62, green: 0.31, blue: 0.92)],
                startPoint: .top,
                endPoint: .bottom
            )
            IslandView(model: model, updater: nil) {}
        }
    }

    /// Built one at a time: a level or an alert leaves the island after a few seconds.
    private static var scenes: [(name: String, model: () -> IslandModel, height: CGFloat)] {
        let data = SampleData.self
        func model(_ configure: @escaping (IslandModel) -> Void) -> () -> IslandModel {
            {
                let model = data.model()
                configure(model)
                return model
            }
        }
        let alert = model { $0.present(data.finishedAlert()) }
        let volume = model { $0.show(LevelHUD(volume: VolumeState(level: 0.62, isMuted: false))) }
        let airPods = model {
            $0.show(AccessoryNotice(
                device: AudioOutputDevice(id: 0, name: "AirPods Pro", transport: .bluetooth),
                battery: AccessoryBattery(name: "AirPods Pro", left: 82, right: 78, chargingCase: 64, main: nil)
            ))
        }
        let charging = model {
            $0.show(BatteryEvent.pluggedIn(BatteryStatus(level: 0.47, isPluggedIn: true, isCharging: true, isCharged: false)))
        }
        return [
            ("music", { data.open(data.model(player: data.player()), on: .music) }, 176),
            ("claude-code", { data.open(data.model(claudeCode: data.claudeSessions()), on: .claudeCode) }, 180),
            ("github", { data.open(data.model(gitHub: .preview(pullRequests: data.pullRequests())), on: .github) }, 180),
            ("shelf", { data.open(data.model(shelf: data.shelf()), on: .shelf) }, 160),
            ("alerts", { data.open(data.model(alerts: data.alerts()), on: .alerts) }, 180),
            ("alert", alert, 92),
            ("permission", { data.model(claudeCode: data.claudePermission(command: "npm run test -- --coverage", timeout: .seconds(60))) }, 170),
            ("compact", { data.model(player: data.player(), claudeCode: data.claudeWaiting(), gitHub: .preview(pullRequests: data.pullRequests())) }, 32),
            ("volume", volume, 32),
            ("airpods", airPods, 72),
            ("charging", charging, 32),
        ]
    }
}
#endif
