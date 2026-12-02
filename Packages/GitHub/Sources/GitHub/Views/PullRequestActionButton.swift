import SwiftUI

struct PullRequestActionButton: View {
    private static let confirmationWindow: Duration = .seconds(3)

    let action: PullRequestAction
    let state: PullRequestActionState?
    let onPerform: () -> Void
    @State private var isConfirming = false

    var body: some View {
        switch state {
        case .running:
            ProgressView()
                .controlSize(.mini)
                .frame(width: 24)
        case .succeeded:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14))
                .foregroundStyle(.green)
        case .failed(let message):
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 14))
                .foregroundStyle(.red)
                .help(message)
        case nil:
            Button(action: tapped) {
                Text(isConfirming ? "Confirm" : action.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(isConfirming ? .black : .white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(isConfirming ? Color.orange : Color.white.opacity(0.14), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help(isConfirming ? "Click again to \(action.title.lowercased())" : action.title)
            .animation(.easeInOut(duration: 0.15), value: isConfirming)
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
