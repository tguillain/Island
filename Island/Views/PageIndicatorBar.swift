import IslandUI
import SwiftUI

struct PageIndicatorBar: View {
    private static let size: CGFloat = 24

    let pages: [IslandPage]
    let selection: IslandPage
    let unseenPages: Set<IslandPage>
    let onSelect: (IslandPage) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(pages) { page in
                let isSelected = page == selection
                let isUnseen = unseenPages.contains(page)
                Button {
                    onSelect(page)
                } label: {
                    Image(systemName: page.symbolName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(isSelected ? IslandTheme.primary : IslandTheme.secondary)
                        .frame(width: Self.size, height: Self.size)
                        .background(isSelected ? IslandTheme.fill : .clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(alignment: .bottom) {
                            if isUnseen {
                                Circle()
                                    .fill(IslandTheme.primary)
                                    .frame(width: 3, height: 3)
                                    .offset(y: 2)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(page.title)
                .accessibilityLabel(isUnseen ? "\(page.title), new" : page.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(.easeOut(duration: 0.2), value: selection)
    }
}
