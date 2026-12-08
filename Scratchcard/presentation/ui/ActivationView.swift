import SwiftUI

struct ActivationView: View {

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let viewModel: ScratchCardViewModel

    var body: some View {
        let layout = ScratchCardLayout.summaryLayout(verticalSizeClass: verticalSizeClass)

        layout {
            ScratchCardArtwork(state: viewModel.state)

            Button {
                viewModel.activateScratchCard()
            } label: {
                Group {
                    if viewModel.isActivating {
                        ProgressView(Localization.localize(Localization.activatingCard))
                    } else {
                        Label(Localization.localize(Localization.activateCode), systemImage: "checkmark.shield")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!viewModel.canActivate)
        }
        .frame(maxWidth: ScratchCardLayout.maxContentWidth)
        .padding(ScratchCardLayout.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .navigationTitle(Localization.localize(Localization.activate))
        .background(Color(uiColor: .systemGroupedBackground))
    }
}
