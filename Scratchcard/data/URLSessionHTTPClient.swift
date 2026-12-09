import Foundation

struct URLSessionHTTPClient: HTTPClient {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    @concurrent
    func get(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        #if DEBUG
        print("[HTTP] → GET \(url.absoluteString)")
        #endif

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            #if DEBUG
            print("[HTTP] ← GET \(url.absoluteString) failed: \(error)")
            #endif
            throw error
        }

        #if DEBUG
        let status = (response as? HTTPURLResponse).map { String($0.statusCode) } ?? "Non-HTTP response"
        let body = String(data: data, encoding: .utf8) ?? "<\(data.count) non-UTF-8 bytes>"
        print("[HTTP] ← \(status) GET \(response.url?.absoluteString ?? url.absoluteString)\n\(body)")
        #endif

        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return data
    }
}
