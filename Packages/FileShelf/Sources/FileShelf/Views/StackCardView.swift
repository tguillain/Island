import AppKit
import IslandUI
import SwiftUI

struct StackCardView: View {
    private static let width: CGFloat = 116
    private static let fanAngles: [Double] = [6, -3, -9]

    let stack: ShelfStack
    let onOpen: () -> Void
    let onRemove: () -> Void

    @State private var isHovered = false

    var body: some View {
        VStack(spacing: 0) {
            fan
                .frame(width: Self.width, height: 58)
                .overlay {
                    StackDragSource(urls: stack.urls, onClick: onOpen)
                }
                .help(stack.files.count > 1 ? "Drag to move all \(stack.files.count) files, click to see them" : stack.files[0].url.path)
            Text(stack.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(IslandTheme.primary)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(height: 16)
                .padding(.top, 8)
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundStyle(IslandTheme.secondary)
                .lineLimit(1)
                .frame(height: 15)
        }
        .frame(width: Self.width)
        .overlay(alignment: .topTrailing) {
            if isHovered {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white, IslandTheme.surface)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 20)
                .accessibilityLabel("Remove \(stack.title)")
            }
        }
        .onHover { isHovered = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(stack.title), \(subtitle)")
        .accessibilityAction(named: "Show files", onOpen)
        .accessibilityAction(named: "Remove from Shelf", onRemove)
    }

    private var fan: some View {
        ZStack {
            ForEach(Array(stack.files.prefix(Self.fanAngles.count).enumerated().reversed()), id: \.element.id) { index, file in
                Image(nsImage: NSWorkspace.shared.icon(forFile: file.url.path))
                    .resizable()
                    .frame(width: 58, height: 58)
                    .rotationEffect(.degrees(stack.files.count > 1 ? Self.fanAngles[index] : 0))
                    .offset(x: CGFloat(index) * -5)
            }
        }
    }

    private var subtitle: String {
        let size = stack.urls.compactMap { url in
            (try? url.resourceValues(forKeys: [.totalFileSizeKey]))?.totalFileSize
        }.reduce(0, +)
        let sizeText = ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
        return "\(sizeText) · \(ElapsedTimeLabel.text(since: stack.addedAt, now: Date()))"
    }
}
