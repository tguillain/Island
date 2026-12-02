import SwiftUI

struct PageIndicatorBar: View {
    private static let badgeColor = Color(red: 0.94, green: 0.62, blue: 0.15)
    private static let roomyPageCount = 4

    let pages: [IslandPage]
    let selection: IslandPage
    let unseenPages: Set<IslandPage>
    let onSelect: (IslandPage) -> Void

    var body: some View {
        HStack(spacing: pages.count > Self.roomyPageCount ? 3 : 10) {
            ForEach(pages) { page in
                let isSelected = page == selection
                Button {
                    onSelect(page)
                } label: {
                    Image(systemName: page.symbolName)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(isSelected ? 1 : 0.35))
                        .scaleEffect(isSelected ? 1.15 : 1)
                        .frame(width: 18, height: 18)
                        .overlay(alignment: .topTrailing) {
                            if unseenPages.contains(page) {
                                Circle()
                                    .fill(Self.badgeColor)
                                    .frame(width: 5, height: 5)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(page.title)
                .accessibilityLabel(page.title)
            }
        }
        .animation(.easeOut(duration: 0.2), value: selection)
    }
}
