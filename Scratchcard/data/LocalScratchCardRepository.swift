import Foundation

struct LocalScratchCardRepository: ScratchCardRepository {

    private static let preparationDelay: Duration = .seconds(2)

    func generateCode() async throws -> UUID {
        try await Task.sleep(for: Self.preparationDelay)
        try Task.checkCancellation()
        return UUID()
    }
}
