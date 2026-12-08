import Foundation
import Observation

@MainActor
@Observable
final class ScratchCardViewModel {

    private let prepareScratchCodeUseCase: PrepareScratchCodeUseCase

    private(set) var state: ScratchCardState = .unscratched

    init(prepareScratchCodeUseCase: PrepareScratchCodeUseCase) {
        self.prepareScratchCodeUseCase = prepareScratchCodeUseCase
    }

    func prepareScratchCode() async -> UUID? {
        guard state == .unscratched else { return nil }

        do {
            let code = try await prepareScratchCodeUseCase.execute()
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
