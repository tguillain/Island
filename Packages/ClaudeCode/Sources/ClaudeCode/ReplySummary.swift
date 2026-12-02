import Foundation

enum ReplySummary {
    static let maximumLength = 160

    static func make(from reply: String?) -> String? {
        guard let reply else {
            return nil
        }
        let paragraph = firstParagraph(of: reply)
            .map(stripLineMarker)
            .joined(separator: " ")
        let summary = stripInlineMarkdown(paragraph)
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
        guard !summary.isEmpty else {
            return nil
        }
        guard summary.count > maximumLength else {
            return summary
        }
        let cut = summary.prefix(maximumLength)
        let wordBoundary = cut.lastIndex(of: " ") ?? cut.endIndex
        return String(cut[..<wordBoundary]) + "…"
    }

    private static func firstParagraph(of text: String) -> [String] {
        var paragraph: [String] = []
        var isInCodeBlock = false
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("```") {
                isInCodeBlock.toggle()
                if !paragraph.isEmpty {
                    break
                }
                continue
            }
            guard !isInCodeBlock else {
                continue
            }
            if line.isEmpty {
                if paragraph.isEmpty {
                    continue
                }
                break
            }
            paragraph.append(line)
        }
        return paragraph
    }

    private static func stripLineMarker(_ line: String) -> String {
        line.replacingOccurrences(of: #"^(#{1,6}\s+|>\s*|[-*+]\s+|\d+[.)]\s+)"#, with: "", options: .regularExpression)
    }

    private static func stripInlineMarkdown(_ text: String) -> String {
        text
            .replacingOccurrences(of: #"\[([^\]]+)\]\([^)]*\)"#, with: "$1", options: .regularExpression)
            .replacingOccurrences(of: #"(\*\*|__|`)"#, with: "", options: .regularExpression)
    }
}
