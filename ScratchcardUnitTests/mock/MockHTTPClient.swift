import Foundation
@testable import Scratchcard

@MainActor
final class MockHTTPClient: HTTPClient {

    private let response: (URL) throws -> Data
    private(set) var requestedURLs: [URL] = []

    init(response: @escaping (URL) throws -> Data) {
        self.response = response
    }

    func get(_ url: URL) async throws -> Data {
        requestedURLs.append(url)
        try Task.checkCancellation()
        return try response(url)
    }
}
