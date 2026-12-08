import Foundation

protocol HTTPClient {
    func get(_ url: URL) async throws -> Data
}
