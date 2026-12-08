import SwiftUI

enum ScratchCardLayout {
    static let sectionSpacing: CGFloat = 24
    static let screenPadding: CGFloat = 20
    static let maxContentWidth: CGFloat = 480

    static func summaryLayout(verticalSizeClass: UserInterfaceSizeClass?) -> AnyLayout {
        if verticalSizeClass == .compact {
            return AnyLayout(HStackLayout(spacing: sectionSpacing))
        }
        return AnyLayout(VStackLayout(spacing: sectionSpacing))
    }
}
