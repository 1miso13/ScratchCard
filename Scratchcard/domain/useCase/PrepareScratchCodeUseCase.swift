import Foundation

final class PrepareScratchCodeUseCase {

    private let repository: any ScratchCardRepository

    init(repository: any ScratchCardRepository) {
        self.repository = repository
    }

    func execute() async throws -> UUID {
        try await repository.generateCode()
    }
}
