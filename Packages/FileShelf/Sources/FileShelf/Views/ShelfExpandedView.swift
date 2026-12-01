import AppKit
import SwiftUI

public struct ShelfExpandedView: View {
    private let store: ShelfStore
    private let isDropTargeted: Bool

    public init(store: ShelfStore, isDropTargeted: Bool) {
        self.store = store
        self.isDropTargeted = isDropTargeted
    }

    public var body: some View {
        if store.items.isEmpty {
            dropZone
        } else {
            HStack(alignment: .top, spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(store.items) { item in
                            ShelfItemView(item: item) {
                                store.remove(item)
                            }
                        }
                    }
                }
                .overlay {
                    if isDropTargeted {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(.white.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                }
                actions
            }
        }
    }

    private var dropZone: some View {
        VStack(spacing: 8) {
            Image(systemName: isDropTargeted ? "tray.and.arrow.down.fill" : "tray")
                .font(.system(size: 22))
            Text(isDropTargeted ? "Release to keep it here" : "Drop files on the notch to keep them here")
                .font(.system(size: 13))
        }
        .foregroundStyle(.white.opacity(isDropTargeted ? 0.9 : 0.45))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.white.opacity(isDropTargeted ? 0.6 : 0.2), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            actionButton(symbol: "dot.radiowaves.left.and.right", label: "AirDrop all") {
                NSSharingService(named: .sendViaAirDrop)?.perform(withItems: store.items.map(\.url))
            }
            actionButton(symbol: "trash", label: "Clear shelf", action: store.clear)
        }
        .padding(.top, 8)
    }

    private func actionButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 28, height: 28)
                .background(.white.opacity(0.1), in: Circle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

public struct ShelfCompactIndicator: View {
    private let store: ShelfStore

    public init(store: ShelfStore) {
        self.store = store
    }

    public var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "tray.full.fill")
                .font(.system(size: 10, weight: .semibold))
            Text("\(store.items.count)")
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
        }
        .foregroundStyle(.white.opacity(0.85))
    }
}
