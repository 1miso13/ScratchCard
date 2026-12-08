import Foundation

final class ActivateScratchCardUseCase {

    private static let minimumActivationValue = 6.1
    private let repository: any ScratchCardActivationRepository

    init(repository: any ScratchCardActivationRepository) {
        self.repository = repository
    }

    func execute(code: UUID) async throws -> Bool {
        let value = try await repository.activationValue(for: code)
        return value > Self.minimumActivationValue
    }
}
