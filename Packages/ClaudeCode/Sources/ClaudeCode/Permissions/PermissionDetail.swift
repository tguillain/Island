import Foundation

/// One part of what a request asks for. The label says what the value is, and is drawn apart
/// from it so that no value can pass for another argument.
public struct PermissionDetail: Sendable, Equatable {
    public let label: String?
    public let value: String
    /// A label that stands alone, such as the one that opens each edit of a MultiEdit.
    public private(set) var isHeading = false

    init(_ label: String?, _ value: String, isFileContent: Bool = false) {
        var label = label.map { VisibleText.escaping($0, as: .name) }
        var value = value
        // Said once rather than on every line, and only when every line ends that way.
        if isFileContent, Self.endsEveryLineWithCRLF(value) {
            value = value.replacingOccurrences(of: "\r\n", with: "\n")
            label = label.map { "\($0) (CRLF line endings)" }
        }
        self.label = label
        self.value = VisibleText.escaping(value, as: isFileContent ? .fileContent : .command)
    }

    static func heading(_ title: String) -> PermissionDetail {
        var detail = PermissionDetail(title, "")
        detail.isHeading = true
        return detail
    }

    private static func endsEveryLineWithCRLF(_ text: String) -> Bool {
        var previous: Unicode.Scalar?
        var hasLineEnd = false
        for scalar in text.unicodeScalars {
            if scalar == "\n" {
                guard previous == "\r" else {
                    return false
                }
                hasLineEnd = true
            }
            previous = scalar
        }
        return hasLineEnd
    }

    public var startsOwnLine: Bool {
        value.contains("\n")
    }

    var text: String {
        guard let label else {
            return value
        }
        if isHeading {
            return label
        }
        return label + (startsOwnLine ? ":\n" : ": ") + value
    }

    /// Every argument of the tool: nothing is left out, unknown ones included.
    static func list(toolName: String, input: [String: Any]) -> [PermissionDetail] {
        var input = input
        var details: [PermissionDetail] = []

        func take(_ key: String, as label: String?, isFileContent: Bool = false) {
            guard let value = input.removeValue(forKey: key) else {
                return
            }
            details.append(PermissionDetail(label, describe(value), isFileContent: isFileContent))
        }

        /// A switch that widens what the call does, said in plain words.
        func takeFlag(_ key: String, meaning: String) {
            guard let value = input[key], isBoolean(value) else {
                return
            }
            input.removeValue(forKey: key)
            if value as? Bool == true {
                details.append(PermissionDetail(key, "true, \(meaning)"))
            }
        }

        switch toolName {
        case "Bash":
            if let command = input["command"] as? String {
                input.removeValue(forKey: "command")
                // Only plain blanks: a wider set would drop zero-width spaces without a word.
                let trimmed = command.trimmingCharacters(in: CharacterSet(charactersIn: " \t\n"))
                details.append(PermissionDetail(nil, describe(trimmed)))
            }
            takeFlag("dangerouslyDisableSandbox", meaning: "runs outside the sandbox")
            takeFlag("run_in_background", meaning: "keeps running in the background")
        case "Edit":
            take("file_path", as: "File")
            take("old_string", as: "Old text", isFileContent: true)
            take("new_string", as: "New text", isFileContent: true)
            takeFlag("replace_all", meaning: "replaces every occurrence")
        case "MultiEdit":
            take("file_path", as: "File")
            if let edits = input["edits"] as? [[String: Any]] {
                input.removeValue(forKey: "edits")
                for (index, edit) in edits.enumerated() {
                    details.append(.heading("— Edit \(index + 1) of \(edits.count) —"))
                    details += list(toolName: "Edit", input: edit)
                }
            }
        case "Write":
            take("file_path", as: "File")
            take("content", as: "Content", isFileContent: true)
        case "NotebookEdit":
            take("notebook_path", as: "Notebook")
            take("new_source", as: "New source", isFileContent: true)
        default:
            break
        }
        for key in input.keys.sorted() {
            take(key, as: key)
        }
        return details
    }

    private static func isBoolean(_ value: Any) -> Bool {
        (value as? NSNumber).map { CFGetTypeID($0) == CFBooleanGetTypeID() } ?? false
    }

    private static func describe(_ value: Any) -> String {
        if let string = value as? String {
            return string.isEmpty ? "(empty)" : string
        }
        if isBoolean(value) {
            return value as? Bool == true ? "true" : "false"
        }
        let options: JSONSerialization.WritingOptions = [.fragmentsAllowed, .sortedKeys, .withoutEscapingSlashes]
        guard let data = try? JSONSerialization.data(withJSONObject: value, options: options) else {
            return String(describing: value)
        }
        return String(decoding: data, as: UTF8.self)
    }
}
