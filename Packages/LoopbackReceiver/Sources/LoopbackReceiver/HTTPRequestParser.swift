import Foundation

public struct LoopbackRequest: Sendable, Equatable {
    public let method: String
    public let path: String
    public let headers: [String: String]
    public let body: Data

    public func header(_ name: String) -> String? {
        headers[name.lowercased()]
    }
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
        let headers = Dictionary(lines.dropFirst().compactMap(header(fromLine:)), uniquingKeysWith: { first, _ in first })
        let contentLength = headers["content-length"].flatMap(Int.init) ?? 0
        let body = buffer[headerEnd.upperBound...]
        guard body.count >= contentLength else {
            return .incomplete
        }
        let request = LoopbackRequest(
            method: String(requestLine[0]),
            path: String(requestLine[1]),
            headers: headers,
            body: Data(body.prefix(contentLength))
        )
        return .complete(request)
    }

    private static func header(fromLine line: String) -> (String, String)? {
        let parts = line.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            return nil
        }
        return (parts[0].trimmingCharacters(in: .whitespaces).lowercased(), parts[1].trimmingCharacters(in: .whitespaces))
    }
}
