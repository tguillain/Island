import IslandUI
import SwiftUI

public struct ShelfDropZonesView: View {
    private let targetedAction: ShelfDropAction?
    private let onTargetChange: (ShelfDropAction, Bool) -> Void
    private let onDrop: ([URL], ShelfDropAction) -> Bool

    public init(
        targetedAction: ShelfDropAction?,
        onTargetChange: @escaping (ShelfDropAction, Bool) -> Void,
        onDrop: @escaping ([URL], ShelfDropAction) -> Bool
    ) {
        self.targetedAction = targetedAction
        self.onTargetChange = onTargetChange
        self.onDrop = onDrop
    }

    public var body: some View {
        HStack(spacing: 8) {
            ForEach(ShelfDropAction.allCases) { action in
                zone(for: action)
            }
        }
    }

    private func zone(for action: ShelfDropAction) -> some View {
        let isTargeted = targetedAction == action
        return VStack(spacing: 4) {
            Image(systemName: action.symbolName)
                .font(.system(size: 19, weight: .medium))
                .frame(height: 24)
            Text(action.title)
                .font(.system(size: 12, weight: .semibold))
                .frame(height: 16)
        }
        .foregroundStyle(isTargeted ? .black : IslandTheme.primary)
        .frame(maxWidth: .infinity)
        .frame(height: 80)
        .background(isTargeted ? Color.white : IslandTheme.surface, in: RoundedRectangle(cornerRadius: IslandTheme.panelRadius, style: .continuous))
        .contentShape(Rectangle())
        .dropDestination(for: URL.self) { urls, _ in
            onDrop(urls, action)
        } isTargeted: { targeted in
            onTargetChange(action, targeted)
        }
    }
}
