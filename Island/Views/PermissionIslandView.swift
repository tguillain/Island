import ClaudeCode
import SwiftUI

struct PermissionIslandView: View {
    private static let attention = Color(red: 0.94, green: 0.62, blue: 0.15)

    let prompt: PermissionPrompt
    let monitor: ClaudeCodeMonitor
    let notchHeight: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: notchHeight)
            VStack(alignment: .leading, spacing: 12) {
                header
                actions
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 14)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 34, height: 34)
                .background(Self.attention, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text("Claude Code · \(prompt.projectName)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                Text(requestText)
                    .font(.system(size: 12, design: prompt.detail == nil ? .default : .monospaced))
                    .foregroundStyle(.white.opacity(0.7))
                    .truncationMode(.middle)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
        }
    }

    private var actions: some View {
        HStack(spacing: 8) {
            Button("Answer in app") {
                monitor.answerInApp(prompt)
            }
            .buttonStyle(.plain)
            .font(.system(size: 12))
            .foregroundStyle(.white.opacity(0.55))
            Spacer(minLength: 0)
            pillButton("Deny", foreground: .white, background: .white.opacity(0.16)) {
                monitor.answer(prompt, with: .deny)
            }
            pillButton("Allow", foreground: .black, background: .white) {
                monitor.answer(prompt, with: .allow)
            }
        }
    }

    private var requestText: String {
        guard let detail = prompt.detail else {
            return "Wants to use \(prompt.toolName)"
        }
        return "\(prompt.toolName) · \(detail)"
    }

    private func pillButton(_ title: String, foreground: Color, background: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(foreground)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(background, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
