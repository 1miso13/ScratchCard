import XCTest
@testable import Scratchcard

final class ScratchCardViewModelTests: XCTestCase {

    @MainActor
    func test_prepareAndRevealScratchCode_keepsCardUnscratchedUntilRevealAndPreservesCode() async throws {
        let expectedCode = UUID()
        let repository = MockScratchCardRepository(code: expectedCode)
        let useCase = PrepareScratchCodeUseCase(repository: repository)
        let viewModel = try makeViewModel(prepareScratchCodeUseCase: useCase)

        let preparedCode = await viewModel.prepareScratchCode()
        let code = try XCTUnwrap(preparedCode)
        XCTAssertEqual(repository.generateCodeCallCount, 1)
        XCTAssertEqual(code, expectedCode)
        XCTAssertEqual(viewModel.state, .unscratched)

        viewModel.revealScratchCode(code)
        viewModel.revealScratchCode(UUID())
        XCTAssertEqual(viewModel.state, .scratched(code: code))
    }

    @MainActor
    func test_cancelScratchCodePreparation_returnsNilAndKeepsCardUnscratched() async throws {
        let useCase = PrepareScratchCodeUseCase(repository: LocalScratchCardRepositoryImpl())
        let viewModel = try makeViewModel(prepareScratchCodeUseCase: useCase)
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

    @MainActor
    func test_activateScratchCard_sendsRevealedCodeAndActivatesCard() async throws {
        let code = UUID()
        let httpClient = MockHTTPClient { _ in Data(#"{"ios":"6.24"}"#.utf8) }
        let viewModel = try makeViewModel(httpClient: httpClient)

        XCTAssertNil(viewModel.activateScratchCard())
        XCTAssertTrue(httpClient.requestedURLs.isEmpty)

        viewModel.revealScratchCode(code)

        let activation = try XCTUnwrap(viewModel.activateScratchCard())
        XCTAssertTrue(viewModel.isActivating)
        XCTAssertNil(viewModel.activateScratchCard())
        await activation.value

        let requests = httpClient.requestedURLs
        XCTAssertEqual(requests.count, 1)
        let url = try XCTUnwrap(requests.first)
        let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        XCTAssertEqual(queryItems, [URLQueryItem(name: "code", value: code.uuidString)])

        XCTAssertEqual(viewModel.state, .activated(code: code))
        XCTAssertFalse(viewModel.isActivating)
        XCTAssertFalse(viewModel.showsActivationError)
    }

    @MainActor
    func test_activateScratchCard_atThresholdKeepsCardScratchedAndShowsError() async throws {
        let code = UUID()
        let httpClient = MockHTTPClient { _ in Data(#"{"ios":"6.1"}"#.utf8) }
        let viewModel = try makeViewModel(httpClient: httpClient)
        viewModel.revealScratchCode(code)

        let activation = try XCTUnwrap(viewModel.activateScratchCard())
        await activation.value

        XCTAssertEqual(viewModel.state, .scratched(code: code))
        XCTAssertTrue(viewModel.showsActivationError)
        XCTAssertTrue(viewModel.canActivate)
    }

    @MainActor
    func test_activateScratchCard_networkFailureKeepsCardScratchedAndAllowsRetry() async throws {
        let code = UUID()
        let httpClient = MockHTTPClient { _ in throw URLError(.notConnectedToInternet) }
        let viewModel = try makeViewModel(httpClient: httpClient)
        viewModel.revealScratchCode(code)

        let activation = try XCTUnwrap(viewModel.activateScratchCard())
        await activation.value

        XCTAssertEqual(viewModel.state, .scratched(code: code))
        XCTAssertTrue(viewModel.showsActivationError)
        XCTAssertTrue(viewModel.canActivate)
    }

    @MainActor
    func test_activateScratchCard_completesWhenCallingTaskIsCancelled() async throws {
        let code = UUID()
        let httpClient = MockHTTPClient { _ in Data(#"{"ios":"6.24"}"#.utf8) }
        let viewModel = try makeViewModel(httpClient: httpClient)
        viewModel.revealScratchCode(code)

        let caller = Task {
            let activation = viewModel.activateScratchCard()
            withUnsafeCurrentTask { $0?.cancel() }
            await activation?.value
        }
        await caller.value

        XCTAssertEqual(viewModel.state, .activated(code: code))
        XCTAssertFalse(viewModel.showsActivationError)
    }

    @MainActor
    private func makeViewModel(
        prepareScratchCodeUseCase: PrepareScratchCodeUseCase? = nil,
        httpClient: (any HTTPClient)? = nil
    ) throws -> ScratchCardViewModel {
        let endpoint = try XCTUnwrap(URL(string: "https://example.invalid/activate"))
        let repository = RemoteScratchCardActivationRepositoryImpl(
            endpoint: endpoint,
            httpClient: httpClient ?? MockHTTPClient { _ in throw URLError(.unsupportedURL) }
        )
        let preparation = prepareScratchCodeUseCase ?? PrepareScratchCodeUseCase(repository: LocalScratchCardRepositoryImpl())

        return ScratchCardViewModel(
            prepareScratchCodeUseCase: preparation,
            activateScratchCardUseCase: ActivateScratchCardUseCase(repository: repository)
        )
    }
}
