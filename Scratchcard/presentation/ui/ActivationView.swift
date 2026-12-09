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
                Label(Localization.localize(Localization.activateCode), systemImage: "checkmark.shield")
                    .frame(maxWidth: .infinity)
                    .opacity(viewModel.isActivating ? 0 : 1)
                    .accessibilityHidden(viewModel.isActivating)
                    .overlay {
                        if viewModel.isActivating {
                            ProgressView()
                                .controlSize(.small)
                                .accessibilityLabel(Text(Localization.localize(Localization.activatingCard)))
                        }
                    }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(.scratchCardGradientEnd))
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
