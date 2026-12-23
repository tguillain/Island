import IslandUI
import SwiftUI

struct AlertIslandView: View {
    let model: IslandModel
    let alert: IslandAlert

    var body: some View {
        VStack(spacing: 0) {
            IslandTopBand(model: model) {
                Image(systemName: sourceSymbolName)
                    .accessibilityHidden(true)
                Text(alert.subject ?? alert.title)
            } trailing: {
                if let status = alert.status {
                    Image(systemName: status.symbolName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(status.tint)
                        .accessibilityHidden(true)
                    Text(status.title)
                        .foregroundStyle(status.tint)
                }
            }
            Text(alert.message)
                .font(.system(size: 13))
                .lineSpacing(2)
                .foregroundStyle(IslandTheme.body)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, IslandTheme.contentInset)
                .padding(.top, 7)
                .padding(.bottom, 19)
                .reportsHeight(to: model, for: .alert)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: model.openAlert)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: "Open", model.openAlert)
    }

    private var sourceSymbolName: String {
        if alert.page == .claudeCode, case .link = alert.target {
            return "flowchart"
        }
        return alert.page?.symbolName ?? "arrow.down.circle"
    }
}

private extension IslandAlert.Status {
    var title: String {
        switch self {
        case .waiting: "Waiting"
        case .done: "Done"
        case .failed: "Failed"
        case .passed: "Passed"
        case .review: "Review"
        case .update: "Update"
        }
    }

    var symbolName: String {
        switch self {
        case .waiting: "hand.raised"
        case .done, .passed: "checkmark"
        case .failed: "xmark.circle"
        case .review: "eye"
        case .update: "arrow.down.circle"
        }
    }

    var tint: Color {
        switch self {
        case .waiting: IslandTheme.attention
        case .failed: IslandTheme.failure
        case .done, .passed, .review, .update: IslandTheme.primary
        }
    }
}
