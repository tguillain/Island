import IslandUI
import SwiftUI

struct AccessoryNoticeView: View {
    private static let lowLevel = 20

    let model: IslandModel
    let notice: AccessoryNotice

    static func tint(for level: Int) -> Color {
        level <= lowLevel ? IslandTheme.failure : IslandTheme.success
    }

    var body: some View {
        VStack(spacing: 0) {
            IslandTopBand(model: model) {
                Image(systemName: notice.symbolName)
                    .accessibilityHidden(true)
                Text(notice.name)
            } trailing: {
                if let level = notice.battery?.headphones {
                    Text("\(level)%")
                        .foregroundStyle(Self.tint(for: level))
                }
            }
            HStack {
                Text("Connected")
                Spacer()
                if let level = notice.battery?.chargingCase {
                    Text("Case \(level)%")
                        .monospacedDigit()
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(IslandTheme.secondary)
            .frame(height: 18)
            .padding(.horizontal, IslandTheme.contentInset)
            .padding(.top, 6)
            .padding(.bottom, 16)
            .reportsHeight(to: model, for: .accessory)
        }
        .accessibilityElement(children: .combine)
    }
}
