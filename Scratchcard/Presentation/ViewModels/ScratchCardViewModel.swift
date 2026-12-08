import Foundation
import Observation

@MainActor
@Observable
final class ScratchCardViewModel {
    private static let codePreparationDelay: Duration = .seconds(2)

    private(set) var state: ScratchCardState = .unscratched

    func prepareScratchCode() async -> UUID? {
        guard state == .unscratched else { return nil }

        do {
            try await Task.sleep(for: Self.codePreparationDelay)
            try Task.checkCancellation()
        } catch {
            return nil
        }

        return UUID()
    }

    func revealScratchCode(_ code: UUID) {
        guard state == .unscratched else { return }
        state = .scratched(code: code)
    }
}
