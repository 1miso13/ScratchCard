import Foundation

protocol ScratchCardActivationRepository {
    func activationValue(for code: UUID) async throws -> Double
}
