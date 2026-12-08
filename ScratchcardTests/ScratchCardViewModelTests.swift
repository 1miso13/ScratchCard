import XCTest
@testable import Scratchcard

final class ScratchCardViewModelTests: XCTestCase {
    @MainActor
    func test_prepareAndRevealScratchCode_keepsCardUnscratchedUntilRevealAndPreservesCode() async throws {
        let viewModel = ScratchCardViewModel()

        let preparedCode = await viewModel.prepareScratchCode()
        let code = try XCTUnwrap(preparedCode)
        XCTAssertEqual(viewModel.state, .unscratched)

        viewModel.revealScratchCode(code)
        viewModel.revealScratchCode(UUID())
        XCTAssertEqual(viewModel.state, .scratched(code: code))
    }

    @MainActor
    func test_cancelScratchCodePreparation_returnsNilAndKeepsCardUnscratched() async {
        let viewModel = ScratchCardViewModel()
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
