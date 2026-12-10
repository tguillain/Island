import SwiftUI

struct IslandPager<Content: View>: View {
    let pages: [IslandPage]
    let page: IslandPage
    @ViewBuilder let content: (IslandPage) -> Content

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(pages) { page in
                    content(page)
                        .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
                        .clipped()
                }
            }
            .offset(x: -CGFloat(pages.firstIndex(of: page) ?? 0) * proxy.size.width)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: page)
        }
        .clipped()
    }
}
