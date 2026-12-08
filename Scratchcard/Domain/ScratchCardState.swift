//
//  ScratchCardState.swift
//  Scratchcard
//
//  Created by Michal Ondrejo on 08.12.2026.
//

import Foundation

enum ScratchCardState: Equatable {

    case unscratched
    case scratched(code: UUID)
    case activated(code: UUID)
}
