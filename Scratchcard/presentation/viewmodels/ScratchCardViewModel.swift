import Foundation
import Observation

@MainActor
@Observable
final class ScratchCardViewModel {

    private let prepareScratchCodeUseCase: PrepareScratchCodeUseCase
    private let activateScratchCardUseCase: ActivateScratchCardUseCase

    private(set) var state: ScratchCardState = .unscratched
    private(set) var isActivating = false
    var showsActivationError = false

    var canActivate: Bool {
        guard case .scratched = state else { return false }
        return !isActivating
    }

    init(prepareScratchCodeUseCase: PrepareScratchCodeUseCase, activateScratchCardUseCase: ActivateScratchCardUseCase) {
        self.prepareScratchCodeUseCase = prepareScratchCodeUseCase
        self.activateScratchCardUseCase = activateScratchCardUseCase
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

    @discardableResult
    func activateScratchCard() -> Task<Void, Never>? {
        guard canActivate, case let .scratched(code) = state else { return nil }
        isActivating = true
        showsActivationError = false

        return Task {
            defer { isActivating = false }

            do {
                if try await activateScratchCardUseCase.execute(code: code) {
                    state = .activated(code: code)
                } else {
                    showsActivationError = true
                }
            } catch {
                showsActivationError = true
            }
        }
    }
}
