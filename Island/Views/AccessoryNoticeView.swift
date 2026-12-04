import SwiftUI

struct AccessoryNoticeView: View {
    private static let lowLevel = 20

    let notice: AccessoryNotice
    let notchHeight: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: notchHeight)
            HStack(spacing: 12) {
                Image(systemName: notice.symbolName)
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(notice.name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white)
                    Text("Connected")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .lineLimit(1)
                Spacer(minLength: 8)
                if let level = notice.battery?.headphones {
                    BatteryRing(level: level, symbolName: notice.symbolName, isLow: level <= Self.lowLevel)
                }
                if let level = notice.battery?.chargingCase {
                    BatteryRing(level: level, symbolName: notice.caseSymbolName, isLow: level <= Self.lowLevel)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct BatteryRing: View {
    let level: Int
    let symbolName: String
    let isLow: Bool

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.18), lineWidth: 3)
                Circle()
                    .trim(from: 0, to: CGFloat(level) / 100)
                    .stroke(isLow ? Color.red : Color.green, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: symbolName)
                    .font(.system(size: 11))
                    .foregroundStyle(.white)
            }
            .frame(width: 30, height: 30)
            Text("\(level) %")
                .font(.system(size: 10, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.8))
        }
        .accessibilityLabel("\(level) %")
    }
}
