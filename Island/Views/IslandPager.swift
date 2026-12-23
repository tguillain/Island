import SwiftUI

/// The pages side by side, so a swipe slides from one to the next. Each has its own height.
struct IslandPager<Content: View>: View {
    let model: IslandModel
    @ViewBuilder let content: (IslandPage) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let width = model.layout.expandedWidth
        HStack(alignment: .top, spacing: 0) {
            ForEach(model.pages) { page in
                content(page)
                    .frame(width: width)
                    .reportsHeight(to: model, for: .page(page))
                    .accessibilityHidden(page != model.page)
            }
        }
        .offset(x: -CGFloat(model.pages.firstIndex(of: model.page) ?? 0) * width)
        .frame(width: width, alignment: .leading)
        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.85), value: model.page)
    }
}
