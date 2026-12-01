import Foundation
import Testing
@testable import LoopbackReceiver

struct HTTPRequestParserTests {
    private static func request(body: String, declaredLength: Int? = nil) -> Data {
        let length = declaredLength ?? body.utf8.count
        return Data("POST /claude-code/events HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Length: \(length)\r\n\r\n\(body)".utf8)
    }

    @Test func parsesCompleteRequest() {
        let result = HTTPRequestParser.parse(Self.request(body: #"{"a":1}"#))

        #expect(result == .complete(LoopbackRequest(method: "POST", path: "/claude-code/events", body: Data(#"{"a":1}"#.utf8))))
    }

    @Test func waitsForMissingHeadersAndBody() {
        #expect(HTTPRequestParser.parse(Data("POST / HTTP/1.1\r\nContent-Le".utf8)) == .incomplete)
        #expect(HTTPRequestParser.parse(Self.request(body: "{}", declaredLength: 10)) == .incomplete)
    }

    @Test func treatsMissingContentLengthAsEmptyBody() {
        let result = HTTPRequestParser.parse(Data("GET /health HTTP/1.1\r\n\r\n".utf8))

        #expect(result == .complete(LoopbackRequest(method: "GET", path: "/health", body: Data())))
    }

    @Test func rejectsMalformedRequestLine() {
        #expect(HTTPRequestParser.parse(Data("NOPE\r\n\r\n".utf8)) == .invalid)
    }

    @Test func rejectsOversizedRequests() {
        let oversized = Data(count: HTTPRequestParser.maximumRequestSize + 1)

        #expect(HTTPRequestParser.parse(oversized) == .invalid)
    }
}
