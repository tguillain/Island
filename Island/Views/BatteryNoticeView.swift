import IslandUI
import PowerSource
import SwiftUI

struct BatteryNoticeView: View {
    private static let inset: CGFloat = 14

    let event: BatteryEvent
    let sideWidth: CGFloat
    let notchSize: CGSize

    var body: some View {
        HStack(spacing: 0) {
            Text(event.title)
                .foregroundStyle(IslandTheme.primary)
                .padding(.leading, Self.inset)
                .frame(width: sideWidth, alignment: .leading)
            Color.clear
                .frame(width: notchSize.width)
            HStack(spacing: 6) {
                Text("\(event.status.percentage)%")
                    .foregroundStyle(event.tint)
                BatteryGauge(level: Double(event.status.percentage) / 100, tint: event.tint)
            }
            .padding(.trailing, Self.inset)
            .frame(width: sideWidth, alignment: .trailing)
        }
        .font(.system(size: 13, weight: .semibold).monospacedDigit())
        .lineLimit(1)
        .frame(height: notchSize.height)
        .accessibilityElement()
        .accessibilityLabel(event.title)
        .accessibilityValue("\(event.status.percentage) %")
    }
}

extension BatteryEvent {
    var title: String {
        switch self {
        case .pluggedIn(let status):
            status.isCharging ? "Charging" : "Plugged In"
        case .low:
            "Low Battery"
        }
    }

    var tint: Color {
        isLow ? IslandTheme.failure : IslandTheme.success
    }
}

/// A battery filled to the exact level, which the SF Symbols only do by quarters.
struct BatteryGauge: View {
    private static let fillWidth: CGFloat = 20

    let level: Double
    let tint: Color

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 4)
                .strokeBorder(tint.opacity(0.6))
                .frame(width: 24, height: 13)
            RoundedRectangle(cornerRadius: 2)
                .fill(tint)
                .frame(width: Self.fillWidth * min(1, max(0, level)), height: 9)
                .padding(.leading, 2)
            UnevenRoundedRectangle(bottomTrailingRadius: 2, topTrailingRadius: 2)
                .fill(tint.opacity(0.6))
                .frame(width: 1.5, height: 4)
                .padding(.leading, 25)
        }
        .frame(width: 27, height: 13, alignment: .leading)
        .accessibilityHidden(true)
    }
}
