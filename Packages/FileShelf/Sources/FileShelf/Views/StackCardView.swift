import AppKit
import SwiftUI

struct StackCardView: View {
    private static let fanAngles: [Double] = [6, -3, -9]

    let stack: ShelfStack
    let onOpen: () -> Void
    let onRemove: () -> Void

    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 10) {
            fan
                .frame(width: 58, height: 54)
                .overlay {
                    StackDragSource(urls: stack.urls, onClick: onOpen)
                }
                .help(stack.files.count > 1 ? "Drag to move all \(stack.files.count) files, click to see them" : stack.files[0].url.path)
            VStack(alignment: .leading, spacing: 2) {
                Text(stack.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .background(.white.opacity(isHovered ? 0.1 : 0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if isHovered {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white, .black.opacity(0.6))
                }
                .buttonStyle(.plain)
                .padding(4)
                .accessibilityLabel("Remove \(stack.title)")
            }
        }
        .onHover { isHovered = $0 }
    }

    private var fan: some View {
        ZStack {
            ForEach(Array(stack.files.prefix(Self.fanAngles.count).enumerated().reversed()), id: \.element.id) { index, file in
                Image(nsImage: NSWorkspace.shared.icon(forFile: file.url.path))
                    .resizable()
                    .frame(width: 42, height: 42)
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
        let age = RelativeDateTimeFormatter().localizedString(for: stack.addedAt, relativeTo: Date())
        return "\(sizeText) · \(age)"
    }
}
