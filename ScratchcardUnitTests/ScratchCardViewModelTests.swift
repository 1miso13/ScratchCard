import XCTest
@testable import Scratchcard

final class ScratchCardViewModelTests: XCTestCase {

    private struct StubRepository: ScratchCardRepository {

        let code: UUID

        func generateCode() async throws -> UUID {
            code
        }
    }

    @MainActor
    func test_prepareAndRevealScratchCode_keepsCardUnscratchedUntilRevealAndPreservesCode() async throws {
        let repository = StubRepository(code: UUID())
        let useCase = PrepareScratchCodeUseCase(repository: repository)
        let viewModel = ScratchCardViewModel(prepareScratchCodeUseCase: useCase)

        let preparedCode = await viewModel.prepareScratchCode()
        let code = try XCTUnwrap(preparedCode)
        XCTAssertEqual(code, repository.code)
        XCTAssertEqual(viewModel.state, .unscratched)

        viewModel.revealScratchCode(code)
        viewModel.revealScratchCode(UUID())
        XCTAssertEqual(viewModel.state, .scratched(code: code))
    }

    @MainActor
    func test_cancelScratchCodePreparation_returnsNilAndKeepsCardUnscratched() async {
        let useCase = PrepareScratchCodeUseCase(repository: LocalScratchCardRepository())
        let viewModel = ScratchCardViewModel(prepareScratchCodeUseCase: useCase)
        let started = expectation(description: "Code preparation started")
        let task = Task {
            started.fulfill()
            return await viewModel.prepareScratchCode()
        }

        await fulfillment(of: [started], timeout: 1)
        task.cancel()
        let code = await task.value

        XCTAssertNil(code)
        XCTAssertEqual(viewModel.state, .unscratched)
    }
}
