import Foundation
import Network

@MainActor
public final class LoopbackResponder {
    private let connection: NWConnection
    private var hasResponded = false

    init(connection: NWConnection) {
        self.connection = connection
    }

    public func respondNoContent() {
        respond(status: "204 No Content", body: Data())
    }

    public func respondJSON(_ body: Data) {
        respond(status: "200 OK", body: body, contentType: "application/json")
    }

    func respondBadRequest() {
        respond(status: "400 Bad Request", body: Data())
    }

    private func respond(status: String, body: Data, contentType: String? = nil) {
        guard !hasResponded else {
            return
        }
        hasResponded = true
        var head = "HTTP/1.1 \(status)\r\nContent-Length: \(body.count)\r\nConnection: close\r\n"
        if let contentType {
            head += "Content-Type: \(contentType)\r\n"
        }
        let response = Data((head + "\r\n").utf8) + body
        let connection = connection
        connection.send(content: response, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }
}
