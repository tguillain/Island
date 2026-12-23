import SwiftUI

/// A line of a list page: a monochrome icon, two lines of text, and what stands at the end.
public struct IslandRow<Icon: View, Detail: View, Accessory: View>: View {
    private let title: String
    private let subtitle: String
    private let isHighlighted: Bool
    private let onSelect: (() -> Void)?
    private let icon: Icon
    private let detail: (Bool) -> Detail
    private let accessory: Accessory

    @State private var isHovered = false

    /// `detail` is part of the clickable row and knows whether the pointer is over it;
    /// `accessory` holds its own controls.
    public init(
        title: String,
        subtitle: String,
        isHighlighted: Bool = false,
        onSelect: (() -> Void)?,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder detail: @escaping (Bool) -> Detail,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.title = title
        self.subtitle = subtitle
        self.isHighlighted = isHighlighted
        self.onSelect = onSelect
        self.icon = icon()
        self.detail = detail
        self.accessory = accessory()
    }

    public var body: some View {
        HStack(spacing: 8) {
            Button {
                onSelect?()
            } label: {
                HStack(spacing: 8) {
                    icon
                        .font(.system(size: 14, weight: .medium))
                        .frame(width: 24, height: 24)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(IslandTheme.primary)
                            .frame(height: 17)
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(isHighlighted ? IslandTheme.highlightedSecondary : IslandTheme.secondary)
                            .frame(height: 16)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    detail(isHovered && onSelect != nil)
                        .font(.system(size: 12).monospacedDigit())
                        .foregroundStyle(isHighlighted ? IslandTheme.highlightedSecondary : IslandTheme.secondary)
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .allowsHitTesting(onSelect != nil)
            accessory
        }
        .padding(.horizontal, 8)
        .frame(height: IslandTheme.rowHeight)
        .background(
            isHighlighted || (isHovered && onSelect != nil) ? IslandTheme.rowHighlight : .clear,
            in: RoundedRectangle(cornerRadius: IslandTheme.rowRadius, style: .continuous)
        )
        .padding(.horizontal, IslandTheme.rowInset)
        .onHover { isHovered = $0 }
    }
}

/// Rows stacked under the camera band; past three they scroll.
public struct IslandRowList<Content: View>: View {
    private let count: Int
    private let content: Content

    public init(count: Int, @ViewBuilder content: () -> Content) {
        self.count = count
        self.content = content()
    }

    public var body: some View {
        Group {
            if count > IslandTheme.visibleRows {
                ScrollView {
                    VStack(spacing: 0) { content }
                }
                .frame(height: CGFloat(IslandTheme.visibleRows) * IslandTheme.rowHeight)
            } else {
                VStack(spacing: 0) { content }
            }
        }
        .padding(.top, IslandTheme.contentGap)
        .padding(.bottom, IslandTheme.rowInset)
    }
}
