import Foundation

struct RemoteScratchCardActivationRepositoryImpl: ScratchCardActivationRepository {

    private struct Response: Decodable {

        let ios: String
    }

    private let endpoint: URL?
    private let httpClient: any HTTPClient

    init(endpoint: URL?, httpClient: any HTTPClient) {
        self.endpoint = endpoint
        self.httpClient = httpClient
    }

    func activationValue(for code: UUID) async throws -> Double {
        guard
            let endpoint,
            var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false),
            let scheme = components.scheme,
            ["http", "https"].contains(scheme.lowercased()),
            components.host != nil
        else { throw URLError(.badURL) }

        var queryItems = components.queryItems ?? []
        queryItems.removeAll { $0.name == "code" }
        queryItems.append(URLQueryItem(name: "code", value: code.uuidString))
        components.queryItems = queryItems

        guard let url = components.url else { throw URLError(.badURL) }

        let data = try await httpClient.get(url)
        let response = try JSONDecoder().decode(Response.self, from: data)

        guard let value = Double(response.ios), value.isFinite else {
            throw URLError(.cannotDecodeContentData)
        }

        return value
    }
}
