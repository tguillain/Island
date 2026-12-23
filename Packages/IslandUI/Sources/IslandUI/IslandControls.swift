import SwiftUI

/// The island's capsule button: grey, or white when it asks for a second click.
public struct IslandPillButton: View {
    private let title: String
    private let width: CGFloat?
    private let height: CGFloat
    private let fontSize: CGFloat
    private let isProminent: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        width: CGFloat? = IslandTheme.buttonWidth,
        height: CGFloat = IslandTheme.buttonHeight,
        fontSize: CGFloat = 12,
        isProminent: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.width = width
        self.height = height
        self.fontSize = fontSize
        self.isProminent = isProminent
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: fontSize, weight: .semibold))
                .foregroundStyle(isProminent ? .black : IslandTheme.primary)
                .lineLimit(1)
                .frame(width: width)
                .frame(maxWidth: width == nil ? .infinity : nil)
                .frame(height: height)
                .background(isProminent ? Color.white : IslandTheme.fill, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// A round button that only holds a symbol.
public struct IslandCircleButton: View {
    private let symbol: String
    private let label: String
    private let action: () -> Void

    public init(symbol: String, label: String, action: @escaping () -> Void) {
        self.symbol = symbol
        self.label = label
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(IslandTheme.primary)
                .frame(width: 28, height: 28)
                .background(IslandTheme.fill, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

/// A page with nothing to list: what it is missing, and the one thing to do about it.
public struct IslandEmptyState: View {
    private let title: String
    private let message: String
    private let buttonTitle: String?
    private let action: () -> Void

    public init(title: String, message: String, buttonTitle: String? = nil, action: @escaping () -> Void = {}) {
        self.title = title
        self.message = message
        self.buttonTitle = buttonTitle
        self.action = action
    }

    public var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(IslandTheme.primary)
                    .lineLimit(1)
                    .frame(height: 20)
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(IslandTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 18)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let buttonTitle {
                IslandPillButton(buttonTitle, action: action)
            }
        }
        .padding(.horizontal, IslandTheme.contentInset)
        .padding(.top, IslandTheme.contentGap)
        .padding(.bottom, 18)
    }
}

/// The eight-spoke spinner of iOS, in white. It stands still with Reduce Motion.
public struct IslandSpinner: View {
    private static let spokes = 8
    private static let period = 0.9

    private let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(size: CGFloat = 18) {
        self.size = size
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: Self.period / Double(Self.spokes), paused: reduceMotion)) { context in
            let step = reduceMotion
                ? 0
                : Int(context.date.timeIntervalSinceReferenceDate / (Self.period / Double(Self.spokes))) % Self.spokes
            ZStack {
                ForEach(0..<Self.spokes, id: \.self) { index in
                    Capsule()
                        .fill(IslandTheme.primary.opacity(1 - Double(index) * 0.11))
                        .frame(width: size * 0.1, height: size * 0.29)
                        .offset(y: -size * 0.28)
                        .rotationEffect(.degrees(Double(step - index) * 45))
                }
            }
            .frame(width: size, height: size)
        }
        .accessibilityElement()
        .accessibilityLabel("Working")
    }
}
