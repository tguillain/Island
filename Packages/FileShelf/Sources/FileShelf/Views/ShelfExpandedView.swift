import AppKit
import SwiftUI

public struct ShelfExpandedView: View {
    private let store: ShelfStore
    @State private var openStackID: UUID?

    public init(store: ShelfStore) {
        self.store = store
    }

    public var body: some View {
        if store.stacks.isEmpty {
            empty
        } else if let stack = store.stacks.first(where: { $0.id == openStackID }) {
            StackDetailView(stack: stack, store: store) {
                openStackID = nil
            }
        } else {
            overview
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(summary)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.55))
                Spacer()
                ShelfActionButton(symbol: "dot.radiowaves.left.and.right", label: "AirDrop everything") {
                    ShelfDropHandler.sendViaAirDrop(store.stacks.flatMap(\.urls))
                }
                ShelfActionButton(symbol: "trash", label: "Clear shelf", action: store.clear)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.stacks) { stack in
                        StackCardView(stack: stack) {
                            openStackID = stack.id
                        } onRemove: {
                            store.remove(stack)
                        }
                        .frame(width: 176)
                    }
                }
            }
        }
    }

    private var summary: String {
        let stacks = store.stacks.count
        let files = store.fileCount
        return "\(stacks == 1 ? "1 stack" : "\(stacks) stacks") · \(files == 1 ? "1 file" : "\(files) files")"
    }

    private var empty: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 22))
            Text("Drag files anywhere to keep them here")
                .font(.system(size: 13))
        }
        .foregroundStyle(.white.opacity(0.45))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct StackDetailView: View {
    let stack: ShelfStack
    let store: ShelfStore
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Button(action: onBack) {
                    Label(stack.title, systemImage: "chevron.left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.8))
                }
                .buttonStyle(.plain)
                Spacer()
                ShelfActionButton(symbol: "dot.radiowaves.left.and.right", label: "AirDrop this stack") {
                    ShelfDropHandler.sendViaAirDrop(stack.urls)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(stack.files) { file in
                        ShelfItemView(file: file) {
                            store.remove(file, from: stack)
                        }
                    }
                }
            }
        }
    }
}

struct ShelfActionButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 26, height: 26)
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
            Text("\(store.fileCount)")
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
        }
        .foregroundStyle(.white.opacity(0.85))
    }
}
