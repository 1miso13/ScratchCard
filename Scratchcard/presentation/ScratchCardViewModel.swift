import Observation

@MainActor
@Observable
final class ScratchCardViewModel {
    private(set) var state: ScratchCardState = .unscratched
}
