import Foundation

struct LocalScratchCardRepositoryImpl: ScratchCardRepository {

    private nonisolated static let preparationDelay: Duration = .seconds(2)

    @concurrent
    func generateCode() async throws -> UUID {
        try await Task.sleep(for: Self.preparationDelay)
        try Task.checkCancellation()
        return UUID()
    }
}
