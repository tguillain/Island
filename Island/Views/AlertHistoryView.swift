import SwiftUI

struct AlertHistoryView: View {
    let alerts: [IslandAlert]
    let onOpen: (IslandAlert) -> Void
    let onClear: () -> Void

    var body: some View {
        if alerts.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "bell.slash")
                    .font(.system(size: 22))
                Text("No alerts yet")
                    .font(.system(size: 13))
            }
            .foregroundStyle(.white.opacity(0.4))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            TimelineView(.periodic(from: .now, by: 30)) { _ in
                list
            }
        }
    }

    private var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(alerts) { alert in
                    if alert.id != alerts.first?.id {
                        Color.white.opacity(0.08).frame(height: 0.5)
                    }
                    AlertHistoryRow(alert: alert) {
                        onOpen(alert)
                    }
                }
                Button("Clear", action: onClear)
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
                    .padding(.top, 6)
            }
        }
        .scrollIndicators(.never)
    }
}

private struct AlertHistoryRow: View {
    let alert: IslandAlert
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 10) {
                Image(systemName: alert.symbolName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 22, height: 22)
                    .background(alert.tint, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                VStack(alignment: .leading, spacing: 1) {
                    Text(alert.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white)
                    Text(alert.message)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .lineLimit(1)
                Spacer(minLength: 8)
                Text(alert.date, format: .relative(presentation: .numeric, unitsStyle: .abbreviated))
                    .font(.system(size: 10))
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.4))
            }
            .padding(.vertical, 5)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
