import Foundation
@testable import Scratchcard

@MainActor
final class MockScratchCardRepository: ScratchCardRepository {

    private let code: UUID
    private(set) var generateCodeCallCount = 0

    init(code: UUID) {
        self.code = code
    }

    func generateCode() async throws -> UUID {
        generateCodeCallCount += 1
        return code
    }
}
