import Foundation

protocol ScratchCardRepository {
    func generateCode() async throws -> UUID
}
