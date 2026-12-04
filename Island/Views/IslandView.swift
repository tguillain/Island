import FileShelf
import SelfUpdate
import SwiftUI

struct IslandView: View {
    private static let compactCornerRadius: CGFloat = 12
    private static let alertCornerRadius: CGFloat = 22
    private static let expandedCornerRadius: CGFloat = 28

    let model: IslandModel
    let updater: SelfUpdater?
    let onOpenSettings: () -> Void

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
                AlertIslandView(alert: alert, notchHeight: model.geometry.notchSize.height, onOpen: model.openAlert)
                    .transition(.opacity)
            case .fileDrop:
                VStack(spacing: 0) {
                    Color.clear.frame(height: model.geometry.notchSize.height)
                    ShelfDropZonesView(targetedAction: model.targetedDropAction) { action, isTargeted in
                        model.dropTargetChanged(action, isTargeted: isTargeted)
                    } onDrop: { urls, action in
                        model.dropFiles(urls, action: action)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 14)
                }
                .transition(.opacity)
            case .permission(let prompt):
                PermissionIslandView(prompt: prompt, monitor: model.claudeCode, notchHeight: model.geometry.notchSize.height)
                    .transition(.opacity)
            case .level(let level):
                LevelHUDView(hud: level, earWidth: model.earWidth, notchWidth: model.geometry.notchSize.width)
                    .frame(height: model.geometry.notchSize.height)
                    .transition(.opacity)
            case .battery(let event):
                BatteryNoticeView(event: event, earWidth: model.earWidth, notchWidth: model.geometry.notchSize.width)
                    .frame(height: model.geometry.notchSize.height)
                    .transition(.opacity)
            case .accessory(let notice):
                AccessoryNoticeView(notice: notice, notchHeight: model.geometry.notchSize.height)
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
            if let updater, let update = updater.availableUpdate {
                Button("Install Update · \(update.summary)") {
                    Task { await updater.install(logFile: SourceRepository.updateLog) }
                }
            }
            Button("Settings…", action: onOpenSettings)
            Divider()
            Button("Quit Island") {
                NSApplication.shared.terminate(nil)
            }
        }
    }

    private var shape: UnevenRoundedRectangle {
        let radius = switch model.presentation {
        case .expanded, .permission, .fileDrop, .accessory:
            Self.expandedCornerRadius
        case .alert:
            Self.alertCornerRadius
        case .compact, .level, .battery:
            Self.compactCornerRadius
        }
        return UnevenRoundedRectangle(bottomLeadingRadius: radius, bottomTrailingRadius: radius, style: .continuous)
    }
}
