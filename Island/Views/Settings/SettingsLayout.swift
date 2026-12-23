import SwiftUI

/// A settings pane laid out as in Apple's preference windows: labels on the right of their
/// column, controls beside them.
struct SettingsPane<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            content
        }
        .font(.system(size: 13))
        .toggleStyle(.checkbox)
        .padding(.horizontal, 40)
        .padding(.vertical, 24)
        .frame(width: SettingsTabs.width, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct SettingsRow<Content: View>: View {
    private static var labelWidth: CGFloat { 188 }
    /// Line height of the first control, so its label sits level with it.
    private static var lineHeight: CGFloat { 24 }

    let label: String
    let content: Content

    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(label)
                .frame(width: Self.labelWidth, height: Self.lineHeight, alignment: .trailing)
                .accessibilityHidden(label.isEmpty)
            VStack(alignment: .leading, spacing: 4) {
                content
            }
            .frame(minHeight: Self.lineHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension View {
    /// Sets a control on a line of the settings grid.
    func settingsLine() -> some View {
        frame(minHeight: 24)
    }

    /// The explanation under a control.
    func settingsNote() -> some View {
        font(.system(size: 11))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 362, alignment: .leading)
    }

    /// The width of a pop-up button in the grid.
    func settingsPicker() -> some View {
        labelsHidden()
            .modifier(FlexiblePickerButton())
            .frame(width: 220)
            .settingsLine()
    }
}

/// Before macOS 26 a pop-up button keeps the width of its longest title.
private struct FlexiblePickerButton: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 26, *) {
            content.buttonSizing(.flexible)
        } else {
            content
        }
    }
}
