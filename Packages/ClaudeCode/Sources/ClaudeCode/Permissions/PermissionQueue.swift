import Foundation

@MainActor
final class PermissionQueue {
    typealias Reply = @MainActor (Data?) -> Void

    private struct Pending {
        let prompt: PermissionPrompt
        let reply: Reply
        let timeoutTask: Task<Void, Never>
    }

    private var pending: [Pending] = []
    var onChange: (@MainActor ([PermissionPrompt]) -> Void)?

    var prompts: [PermissionPrompt] {
        pending.map(\.prompt)
    }

    func enqueue(_ prompt: PermissionPrompt, timeout: Duration, reply: @escaping Reply) {
        let timeoutTask = Task { [weak self] in
            try? await Task.sleep(for: timeout)
            guard !Task.isCancelled else {
                return
            }
            self?.resolve(prompt.id, with: nil)
        }
        var prompt = prompt
        let wait = timeout.components
        prompt.expiresAt = Date().addingTimeInterval(TimeInterval(wait.seconds) + TimeInterval(wait.attoseconds) / 1e18)
        pending.append(Pending(prompt: prompt, reply: reply, timeoutTask: timeoutTask))
        onChange?(prompts)
    }

    func resolve(_ id: UUID, with decision: PermissionDecision?) {
        guard let index = pending.firstIndex(where: { $0.prompt.id == id }) else {
            return
        }
        let entry = pending.remove(at: index)
        entry.timeoutTask.cancel()
        entry.reply(decision?.hookResponse)
        onChange?(prompts)
    }

    func resolveAll(forSession sessionID: String) {
        for prompt in prompts where prompt.sessionID == sessionID {
            resolve(prompt.id, with: nil)
        }
    }
}
