import AppKit
import IslandUI
import SwiftUI

struct ShelfItemView: View {
    let file: ShelfFile
    let onRemove: () -> Void

    @State private var isHovered = false

    var body: some View {
        VStack(spacing: 4) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: file.url.path))
                .resizable()
                .frame(width: 40, height: 40)
            Text(file.name)
                .font(.system(size: 10))
                .foregroundStyle(IslandTheme.primary)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(width: 64)
        }
        .padding(4)
        .background(isHovered ? IslandTheme.rowHighlight : .clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if isHovered {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(.white, .black.opacity(0.6))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(file.name)")
            }
        }
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .onTapGesture(count: 2) {
            NSWorkspace.shared.open(file.url)
        }
        .onDrag {
            NSItemProvider(contentsOf: file.url) ?? NSItemProvider()
        }
        .contextMenu {
            Button("Open") {
                NSWorkspace.shared.open(file.url)
            }
            Button("Show in Finder") {
                NSWorkspace.shared.activateFileViewerSelecting([file.url])
            }
            Divider()
            Button("Remove from Shelf", action: onRemove)
        }
        .help(file.url.path)
    }
}
