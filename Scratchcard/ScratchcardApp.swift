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
            ContentView(viewModel: ScratchCardViewModel(repository: LocalScratchCardRepository()))
        }
    }
}
