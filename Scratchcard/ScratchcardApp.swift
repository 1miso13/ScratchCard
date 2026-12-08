//
//  ScratchcardApp.swift
//  Scratchcard
//
//  Created by Michal Ondrejo on 08.12.2026.
//

import SwiftUI

@main
struct ScratchcardApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: Self.makeViewModel())
        }
    }

    static func makeViewModel() -> ScratchCardViewModel {
        let endpoint = URL(string: "https://api.o2.sk/version")
        let activationRepository = RemoteScratchCardActivationRepositoryImpl(endpoint: endpoint, httpClient: URLSessionHTTPClient())

        return ScratchCardViewModel(
            prepareScratchCodeUseCase: PrepareScratchCodeUseCase(repository: LocalScratchCardRepositoryImpl()),
            activateScratchCardUseCase: ActivateScratchCardUseCase(repository: activationRepository)
        )
    }
}
