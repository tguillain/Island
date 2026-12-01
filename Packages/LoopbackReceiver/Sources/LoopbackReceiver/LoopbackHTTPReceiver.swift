import Foundation
import Network

public enum LoopbackReceiverError: Error {
    case invalidPort(UInt16)
}

@MainActor
public final class LoopbackHTTPReceiver {
    private static let receiveChunkSize = 65_536

    private let port: UInt16
    private let handler: @MainActor (LoopbackRequest, LoopbackResponder) -> Void
    private var listener: NWListener?

    public init(port: UInt16, handler: @escaping @MainActor (LoopbackRequest, LoopbackResponder) -> Void) {
        self.port = port
        self.handler = handler
    }

    public func start() throws {
        guard let endpointPort = NWEndpoint.Port(rawValue: port) else {
            throw LoopbackReceiverError.invalidPort(port)
        }
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: endpointPort)
        parameters.allowLocalEndpointReuse = true
        let listener = try NWListener(using: parameters)
        listener.newConnectionHandler = { [weak self] connection in
            MainActor.assumeIsolated { self?.accept(connection) }
        }
        listener.start(queue: .main)
        self.listener = listener
    }

    public func stop() {
        listener?.cancel()
        listener = nil
    }

    private func accept(_ connection: NWConnection) {
        connection.start(queue: .main)
        receive(on: connection, buffer: Data())
    }

    private func receive(on connection: NWConnection, buffer: Data) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: Self.receiveChunkSize) { [weak self] content, _, isComplete, error in
            MainActor.assumeIsolated {
                var received = buffer
                if let content {
                    received.append(content)
                }
                self?.handle(received, on: connection, canReceiveMore: error == nil && !isComplete)
            }
        }
    }

    private func handle(_ buffer: Data, on connection: NWConnection, canReceiveMore: Bool) {
        switch HTTPRequestParser.parse(buffer) {
        case .complete(let request):
            handler(request, LoopbackResponder(connection: connection))
        case .incomplete where canReceiveMore:
            receive(on: connection, buffer: buffer)
        case .incomplete, .invalid:
            LoopbackResponder(connection: connection).respondBadRequest()
        }
    }
}
