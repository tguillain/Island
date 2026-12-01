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
        return VStack(spacing: 6) {
            Image(systemName: action.symbolName)
                .font(.system(size: 20, weight: .medium))
                .symbolEffect(.bounce, value: isTargeted)
            Text(action.title)
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundStyle(.white.opacity(isTargeted ? 1 : 0.6))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.white.opacity(isTargeted ? 0.12 : 0))
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(isTargeted ? 0.9 : 0.3), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        }
        .scaleEffect(isTargeted ? 1.03 : 1)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isTargeted)
        .contentShape(Rectangle())
        .dropDestination(for: URL.self) { urls, _ in
            onDrop(urls, action)
        } isTargeted: { targeted in
            onTargetChange(action, targeted)
        }
    }
}
