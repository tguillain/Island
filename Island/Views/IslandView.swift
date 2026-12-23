import FileShelf
import IslandUI
import NotchPanel
import SelfUpdate
import SwiftUI

struct IslandView: View {
    let model: IslandModel
    let updater: SelfUpdater?
    let onOpenSettings: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        island
            .overlay(alignment: .top) {
                if model.presentation == .compact {
                    DetachedActivities(model: model)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .animation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.78), value: model.islandSize)
            .animation(.easeInOut(duration: 0.22), value: model.presentation)
            .environment(\.colorScheme, .dark)
    }

    private var island: some View {
        ZStack(alignment: .top) {
            content
        }
        .frame(width: model.islandSize.width, height: model.islandSize.height, alignment: .top)
        .modifier(IslandClip(shape: shape))
        .background {
            shape
                .fill(.black)
                .shadow(color: .black.opacity(model.contentKey == nil ? 0 : 0.26), radius: 16, y: 12)
        }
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

    @ViewBuilder
    private var content: some View {
        switch model.presentation {
        case .expanded:
            ExpandedIslandView(model: model)
                .transition(.opacity)
        case .alert(let alert):
            AlertIslandView(model: model, alert: alert)
                .transition(.opacity)
        case .fileDrop:
            FileDropIslandView(model: model)
                .transition(.opacity)
        case .permission(let prompt):
            PermissionIslandView(model: model, prompt: prompt)
                .id(prompt.id)
                .transition(requestTransition)
        case .level(let level):
            LevelHUDView(hud: level, sideWidth: model.sideWidth, notchSize: model.geometry.notchSize)
                .transition(.opacity)
        case .battery(let event):
            BatteryNoticeView(event: event, sideWidth: model.sideWidth, notchSize: model.geometry.notchSize)
                .transition(.opacity)
        case .accessory(let notice):
            AccessoryNoticeView(model: model, notice: notice)
                .transition(.opacity)
        case .compact:
            CompactIslandView(model: model)
                .transition(.opacity)
        }
    }

    /// The next request slides in, so that it is seen to be another one.
    private var requestTransition: AnyTransition {
        reduceMotion ? .opacity : .asymmetric(
            insertion: .opacity.combined(with: .offset(x: 48)),
            removal: .opacity.combined(with: .offset(x: -48))
        )
    }

    private var shape: IslandShape {
        let height = model.islandSize.height
        guard model.contentKey != nil else {
            return IslandShape(bottomRadius: model.compactActivities.isEmpty && model.presentation == .compact ? 10 : 12, flare: 6)
        }
        let radius: CGFloat = switch height {
        case 120...: 32
        case 84..<120: 28
        default: 24
        }
        return IslandShape(bottomRadius: radius, flare: 8)
    }
}

/// Keeps the content inside the island.
private struct IslandClip: ViewModifier {
    let shape: IslandShape

    #if DEBUG
    @Environment(\.isSampleRendering) private var isSampleRendering
    #endif

    func body(content: Content) -> some View {
        #if DEBUG
        // Drawing off screen loses symbol colours through a custom clip shape. The content
        // stays clear of the rounded corners, so a rectangle gives the same picture.
        if isSampleRendering {
            content.clipped()
        } else {
            content.clipShape(shape)
        }
        #else
        content.clipShape(shape)
        #endif
    }
}
