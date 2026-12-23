import AppKit
import ClaudeCode
import IslandUI
import SwiftUI

struct PermissionIslandView: View {
    let model: IslandModel
    let prompt: PermissionPrompt

    /// Closed until this request has been on screen for a moment. The view is new for each one.
    @State private var gate: PermissionAnswerGate?
    /// Set once the request has been laid out and drawn, which takes a while for a huge one.
    @State private var isDisplayed = false

    private var isOpenToAnswers: Bool {
        gate?.isOpen == true
    }

    private var monitor: ClaudeCodeMonitor {
        model.claudeCode
    }

    var body: some View {
        VStack(spacing: 0) {
            IslandTopBand(model: model) {
                Image(systemName: IslandPage.claudeCode.symbolName)
                    .accessibilityHidden(true)
                Text(prompt.projectName)
            } trailing: {
                countdown
            }
            VStack(alignment: .leading, spacing: 0) {
                header
                if !prompt.details.isEmpty {
                    CommandBox(details: prompt.details, isLarge: prompt.isLarge)
                        .padding(.top, 8)
                }
                HStack(spacing: 8) {
                    IslandPillButton("Deny", width: nil, height: 32, fontSize: 13) {
                        monitor.answer(prompt, with: .deny)
                    }
                    IslandPillButton("Allow", width: nil, height: 32, fontSize: 13, isProminent: true) {
                        monitor.answer(prompt, with: .allow)
                    }
                }
                .padding(.top, 12)
                .disabled(!isOpenToAnswers)
                .opacity(isOpenToAnswers ? 1 : 0.85)
                .animation(.easeOut(duration: 0.15), value: isOpenToAnswers)
            }
            .padding(.horizontal, IslandTheme.contentInset)
            .padding(.top, IslandTheme.contentGap)
            .padding(.bottom, IslandTheme.contentInset)
            .reportsHeight(to: model, for: .permission)
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.height > 0
        } action: { isLaidOut in
            if isLaidOut {
                // Queued behind the drawing of this layout.
                DispatchQueue.main.async { isDisplayed = true }
            }
        }
        .task(id: isDisplayed) {
            if isDisplayed {
                await openToAnswers()
            }
        }
    }

    private func openToAnswers() async {
        var gate = PermissionAnswerGate(shownAt: Date())
        self.gate = gate
        while !gate.isOpen, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(50))
            gate.update(now: Date(), isPressing: NSEvent.pressedMouseButtons != 0)
        }
        self.gate = gate
    }

    private var countdown: some View {
        // Ticks on the whole seconds before the deadline, and counts from the tick's own date.
        TimelineView(.periodic(from: prompt.expiresAt.addingTimeInterval(-3600), by: 1)) { context in
            let remaining = PermissionPrompt.countdown(until: prompt.expiresAt, now: context.date)
            Text(remaining)
                .foregroundStyle(IslandTheme.attention)
                .accessibilityLabel("\(remaining) left to answer")
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("Claude wants to use \(prompt.toolName)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(IslandTheme.primary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 20, alignment: .leading)
            Button {
                monitor.answerInApp(prompt)
            } label: {
                HStack(spacing: 4) {
                    Text("Answer in \(monitor.hostName(prompt.hostBundleIdentifier) ?? "Claude Code")")
                    Image(systemName: "arrow.up.forward")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(IslandTheme.quiet)
                .lineLimit(1)
                .frame(height: 20)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .layoutPriority(1)
        }
    }
}

/// The whole request, never shortened: past a few lines it scrolls, and says so until the end
/// has been reached.
private struct CommandBox: View {
    nonisolated private static let maximumHeight: CGFloat = 164
    nonisolated private static let space = "command"

    let details: [PermissionDetail]
    let isLarge: Bool

    @State private var textHeight: CGFloat = 38
    @State private var isAtEnd = false

    private var overflows: Bool {
        isLarge || textHeight > Self.maximumHeight
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            scroller
                .frame(height: isLarge ? Self.maximumHeight : min(textHeight, Self.maximumHeight))
                .background(IslandTheme.surface, in: RoundedRectangle(cornerRadius: IslandTheme.panelRadius, style: .continuous))
            if overflows {
                Label(
                    isAtEnd ? "End of the request" : "More below: scroll to read all of it",
                    systemImage: isAtEnd ? "checkmark" : "arrow.down"
                )
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(IslandTheme.secondary)
            }
        }
    }

    @ViewBuilder
    private var scroller: some View {
        if isLarge {
            LargeRequestText(details: details) { isAtEnd = $0 }
        } else {
            ScrollView {
                Text(Self.text(details))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .lineSpacing(3)
                    .foregroundStyle(IslandTheme.primary)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .named(Self.space))
                    } action: { frame in
                        textHeight = frame.height
                        isAtEnd = frame.maxY <= min(frame.height, Self.maximumHeight) + 2
                    }
            }
            .coordinateSpace(.named(Self.space))
            .scrollDisabled(!overflows)
            .scrollIndicators(overflows ? .visible : .hidden)
        }
    }

    /// Labels in the interface font, values in the monospaced one.
    private static func text(_ details: [PermissionDetail]) -> AttributedString {
        var text = AttributedString()
        for (index, detail) in details.enumerated() {
            if index > 0 {
                text += AttributedString("\n")
            }
            if let label = detail.label {
                let separator = detail.isHeading ? "" : detail.startsOwnLine ? ":\n" : ": "
                var heading = AttributedString(label + separator)
                heading.font = .system(size: 12, weight: .semibold)
                heading.foregroundColor = IslandTheme.secondary
                text += heading
            }
            text += AttributedString(detail.value)
        }
        return text
    }
}
