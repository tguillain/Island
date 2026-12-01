import Foundation

public struct LoopbackRequest: Sendable, Equatable {
    public let method: String
    public let path: String
    public let body: Data
}

enum HTTPParseResult: Equatable {
    case incomplete
    case complete(LoopbackRequest)
    case invalid
}

enum HTTPRequestParser {
    static let maximumRequestSize = 1_048_576

    private static let headerTerminator = Data("\r\n\r\n".utf8)

    static func parse(_ buffer: Data) -> HTTPParseResult {
        guard buffer.count <= maximumRequestSize else {
            return .invalid
        }
        guard let headerEnd = buffer.range(of: headerTerminator) else {
            return .incomplete
        }
        guard let head = String(data: buffer[buffer.startIndex..<headerEnd.lowerBound], encoding: .utf8) else {
            return .invalid
        }
        let lines = head.components(separatedBy: "\r\n")
        let requestLine = lines[0].split(separator: " ")
        guard requestLine.count == 3 else {
            return .invalid
        }
        let contentLength = lines.dropFirst().lazy.compactMap(contentLength(fromHeaderLine:)).first ?? 0
        let body = buffer[headerEnd.upperBound...]
        guard body.count >= contentLength else {
            return .incomplete
        }
        let request = LoopbackRequest(
            method: String(requestLine[0]),
            path: String(requestLine[1]),
            body: Data(body.prefix(contentLength))
        )
        return .complete(request)
    }

    private static func contentLength(fromHeaderLine line: String) -> Int? {
        let parts = line.split(separator: ":", maxSplits: 1)
        guard parts.count == 2, parts[0].trimmingCharacters(in: .whitespaces).lowercased() == "content-length" else {
            return nil
        }
        return Int(parts[1].trimmingCharacters(in: .whitespaces))
    }
}
