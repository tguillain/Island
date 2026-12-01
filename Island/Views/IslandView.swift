import SwiftUI

struct IslandView: View {
    private static let compactCornerRadius: CGFloat = 12
    private static let alertCornerRadius: CGFloat = 22
    private static let expandedCornerRadius: CGFloat = 28

    let model: IslandModel
    let launchAtLogin: LaunchAtLogin

    var body: some View {
        island
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .animation(.spring(response: 0.42, dampingFraction: 0.78), value: model.islandSize)
            .animation(.easeInOut(duration: 0.18), value: model.presentation)
            .environment(\.colorScheme, .dark)
    }

    private var island: some View {
        ZStack(alignment: .top) {
            switch model.presentation {
            case .expanded:
                ExpandedIslandView(model: model)
                    .transition(.opacity)
            case .alert(let alert):
                AlertIslandView(alert: alert, notchHeight: model.geometry.notchSize.height)
                    .transition(.opacity)
            case .compact:
                CompactIslandView(model: model)
                    .transition(.opacity)
            }
        }
        .frame(width: model.islandSize.width, height: model.islandSize.height, alignment: .top)
        .background(.black)
        .clipShape(shape)
        .contentShape(shape)
        .contextMenu {
            Toggle("Launch at login", isOn: Binding(
                get: { launchAtLogin.isEnabled },
                set: { launchAtLogin.setEnabled($0) }
            ))
            Divider()
            Button("Quit Island") {
                NSApplication.shared.terminate(nil)
            }
        }
    }

    private var shape: UnevenRoundedRectangle {
        let radius = switch model.presentation {
        case .expanded:
            Self.expandedCornerRadius
        case .alert:
            Self.alertCornerRadius
        case .compact:
            Self.compactCornerRadius
        }
        return UnevenRoundedRectangle(bottomLeadingRadius: radius, bottomTrailingRadius: radius, style: .continuous)
    }
}
