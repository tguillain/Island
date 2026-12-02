import PowerSource
import SwiftUI

struct BatteryNoticeView: View {
    let event: BatteryEvent
    let earWidth: CGFloat
    let notchWidth: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 5) {
                Image(systemName: symbolName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
            }
            .frame(width: earWidth)
            Color.clear
                .frame(width: notchWidth)
            HStack(spacing: 5) {
                Text("\(status.percentage) %")
                    .font(.system(size: 12, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(tint)
                Image(systemName: batterySymbolName)
                    .font(.system(size: 15))
                    .foregroundStyle(tint, .white.opacity(0.5))
            }
            .frame(width: earWidth)
        }
        .frame(maxHeight: .infinity)
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityValue("\(status.percentage) %")
    }

    private var status: BatteryStatus {
        event.status
    }

    private var title: String {
        switch event {
        case .pluggedIn(let status):
            status.isCharging ? "Charging" : "Plugged in"
        case .low:
            "Low battery"
        }
    }

    private var symbolName: String {
        switch event {
        case .pluggedIn:
            "bolt.fill"
        case .low:
            "exclamationmark.triangle.fill"
        }
    }

    private var tint: Color {
        switch event {
        case .pluggedIn:
            .green
        case .low:
            .red
        }
    }

    private var batterySymbolName: String {
        let level = switch status.percentage {
        case 88...:
            "100"
        case 63..<88:
            "75"
        case 38..<63:
            "50"
        case 13..<38:
            "25"
        default:
            "0"
        }
        return "battery.\(level)percent"
    }
}
