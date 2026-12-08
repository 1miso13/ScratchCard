import Foundation
import Observation

@MainActor
@Observable
final class ScratchCardViewModel {
    private let repository: any ScratchCardRepository

    private(set) var state: ScratchCardState = .unscratched

    init(repository: any ScratchCardRepository) {
        self.repository = repository
    }

    func prepareScratchCode() async -> UUID? {
        guard state == .unscratched else { return nil }

        do {
            let code = try await repository.generateCode()
            try Task.checkCancellation()
            return code
        } catch {
            return nil
        }
    }

    func revealScratchCode(_ code: UUID) {
        guard state == .unscratched else { return }
        state = .scratched(code: code)
    }
}
