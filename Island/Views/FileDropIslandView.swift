import FileShelf
import IslandUI
import SwiftUI

struct FileDropIslandView: View {
    let model: IslandModel

    var body: some View {
        VStack(spacing: 0) {
            IslandTopBand(model: model) {
                Image(systemName: IslandPage.shelf.symbolName)
                    .accessibilityHidden(true)
                Text(IslandPage.shelf.title)
            } trailing: {
                Text(model.shelf.fileCount == 1 ? "1 file" : "\(model.shelf.fileCount) files")
            }
            ShelfDropZonesView(targetedAction: model.targetedDropAction) { action, isTargeted in
                model.dropTargetChanged(action, isTargeted: isTargeted)
            } onDrop: { urls, action in
                model.dropFiles(urls, action: action)
            }
            .padding(.horizontal, IslandTheme.contentInset)
            .padding(.top, IslandTheme.contentGap)
            .padding(.bottom, IslandTheme.contentInset)
            .reportsHeight(to: model, for: .fileDrop)
        }
    }
}
