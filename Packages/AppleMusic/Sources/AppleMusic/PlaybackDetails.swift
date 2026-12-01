import Foundation

public enum RepeatMode: String, Sendable, CaseIterable {
    case off
    case all
    case one

    var next: RepeatMode {
        switch self {
        case .off:
            .all
        case .all:
            .one
        case .one:
            .off
        }
    }
}

struct PlaybackDetails: Sendable, Equatable {
    let position: TimeInterval?
    let isFavorite: Bool?
    let isShuffled: Bool?
    let repeatMode: RepeatMode?

    init(position: TimeInterval?, isFavorite: Bool?, isShuffled: Bool?, repeatMode: RepeatMode?) {
        self.position = position
        self.isFavorite = isFavorite
        self.isShuffled = isShuffled
        self.repeatMode = repeatMode
    }

    init(values: [String?]) {
        func value(_ index: Int) -> String? {
            values.indices.contains(index) ? values[index] : nil
        }
        self.init(
            position: value(0).flatMap(Self.number),
            isFavorite: value(1).flatMap(Self.boolean),
            isShuffled: value(2).flatMap(Self.boolean),
            repeatMode: value(3).flatMap { RepeatMode(rawValue: $0.lowercased()) }
        )
    }

    private static func number(_ text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: "."))
    }

    private static func boolean(_ text: String) -> Bool? {
        switch text.lowercased() {
        case "true":
            true
        case "false":
            false
        default:
            nil
        }
    }
}
