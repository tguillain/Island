import AppKit
import IslandUI
import SwiftUI

public struct ShelfExpandedView: View {
    private let store: ShelfStore
    @State private var openStackID: UUID?

    public init(store: ShelfStore) {
        self.store = store
    }

    public var body: some View {
        if store.stacks.isEmpty {
            IslandEmptyState(title: "Nothing on the shelf", message: "Drag files anywhere to keep them here.")
        } else if let stack = store.stacks.first(where: { $0.id == openStackID }) {
            StackDetailView(stack: stack, store: store) {
                openStackID = nil
            }
        } else {
            overview
        }
    }

    private var overview: some View {
        HStack(alignment: .top, spacing: IslandTheme.contentInset) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: IslandTheme.contentInset) {
                    ForEach(store.stacks) { stack in
                        StackCardView(stack: stack) {
                            openStackID = stack.id
                        } onRemove: {
                            store.remove(stack)
                        }
                    }
                }
            }
            VStack(spacing: 12) {
                IslandCircleButton(symbol: "dot.radiowaves.left.and.right", label: "AirDrop everything") {
                    ShelfDropHandler.sendViaAirDrop(store.stacks.flatMap(\.urls))
                }
                IslandCircleButton(symbol: "trash", label: "Clear shelf", action: store.clear)
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, IslandTheme.contentInset)
        .padding(.top, 12)
        .padding(.bottom, 19)
    }
}

struct StackDetailView: View {
    let stack: ShelfStack
    let store: ShelfStore
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button(action: onBack) {
                    Label(stack.title, systemImage: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(IslandTheme.primary)
                        .lineLimit(1)
                        .frame(height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back to the shelf")
                Spacer()
                IslandCircleButton(symbol: "dot.radiowaves.left.and.right", label: "AirDrop this stack") {
                    ShelfDropHandler.sendViaAirDrop(stack.urls)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(stack.files) { file in
                        ShelfItemView(file: file) {
                            store.remove(file, from: stack)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, IslandTheme.contentInset)
        .padding(.top, IslandTheme.contentGap)
        .padding(.bottom, 12)
    }
}
