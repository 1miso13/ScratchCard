import SwiftUI

struct ActivationView: View {

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let state: ScratchCardState

    var body: some View {
        let layout = ScratchCardLayout.summaryLayout(verticalSizeClass: verticalSizeClass)

        layout {
            ScratchCardArtwork(state: state)

            Button {} label: {
                Label(Localization.localize(Localization.activateCode), systemImage: "checkmark.shield")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(true)
        }
        .frame(maxWidth: ScratchCardLayout.maxContentWidth)
        .padding(ScratchCardLayout.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .navigationTitle(Localization.localize(Localization.activate))
        .background(Color(uiColor: .systemGroupedBackground))
    }
}
