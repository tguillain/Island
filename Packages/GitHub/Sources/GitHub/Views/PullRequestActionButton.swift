import IslandUI
import SwiftUI

struct PullRequestActionButton: View {
    private static let confirmationWindow: Duration = .seconds(3)
    private static let width: CGFloat = 76

    let action: PullRequestAction
    let state: PullRequestActionState?
    let onPerform: () -> Void
    @State private var isConfirming = false

    var body: some View {
        switch state {
        case .running:
            IslandSpinner(size: 16)
                .frame(width: Self.width)
        case .succeeded:
            Image(systemName: "checkmark")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(IslandTheme.primary)
                .frame(width: Self.width)
                .accessibilityLabel("Done")
        case .failed(let message):
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(IslandTheme.failure)
                .frame(width: Self.width)
                .help(message)
                .accessibilityLabel(message)
        case nil:
            IslandPillButton(isConfirming ? "Confirm" : action.title, width: Self.width, isProminent: isConfirming, action: tapped)
                .help(isConfirming ? "Click again to \(action.title.lowercased())" : action.title)
        }
    }

    private func tapped() {
        guard action.needsConfirmation, !isConfirming else {
            isConfirming = false
            onPerform()
            return
        }
        isConfirming = true
        Task {
            try? await Task.sleep(for: Self.confirmationWindow)
            isConfirming = false
        }
    }
}
