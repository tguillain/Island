import SwiftUI

struct IslandPager<Content: View>: View {
    let page: IslandPage
    @ViewBuilder let content: (IslandPage) -> Content

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(IslandPage.allCases) { page in
                    content(page)
                        .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
                }
            }
            .offset(x: -CGFloat(page.rawValue) * proxy.size.width)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: page)
        }
        .clipped()
    }
}
