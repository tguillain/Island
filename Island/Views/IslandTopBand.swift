import IslandUI
import SwiftUI

/// The band level with the camera: something on each side of it, nothing under it.
struct IslandTopBand<Leading: View, Trailing: View>: View {
    let model: IslandModel
    @ViewBuilder let leading: Leading
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) { leading }
                .padding(.leading, IslandTheme.contentInset)
                .frame(width: model.layout.side(of: model.layout.expandedWidth), alignment: .leading)
            Spacer(minLength: model.geometry.notchSize.width)
            HStack(spacing: 6) { trailing }
                .padding(.trailing, IslandTheme.contentInset)
                .frame(width: model.layout.side(of: model.layout.expandedWidth), alignment: .trailing)
        }
        .font(.system(size: 13, weight: .semibold).monospacedDigit())
        .foregroundStyle(IslandTheme.primary)
        .lineLimit(1)
        .frame(width: model.layout.expandedWidth, height: model.geometry.notchSize.height)
    }
}

extension View {
    /// Tells the model how tall this content is, so the island is never bigger than it.
    func reportsHeight(to model: IslandModel, for key: IslandContentKey) -> some View {
        fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                model.contentHeightChanged(height, for: key)
            }
    }
}
