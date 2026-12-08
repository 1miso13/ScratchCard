import SwiftUI

struct ScratchView: View {
    let viewModel: ScratchCardViewModel
    @State private var preparedCode: UUID?

    var body: some View {
        ScratchCardArtwork {
            switch viewModel.state {
            case .unscratched:
                if let preparedCode {
                    ScratchFoil(code: preparedCode) {
                        viewModel.revealScratchCode(preparedCode)
                    }
                } else {
                    ScratchCodePanel(code: nil)
                }
            case .scratched(let code), .activated(let code):
                ScratchCodePanel(code: code)
            }
        }
        .frame(maxWidth: ScratchCardLayout.maxContentWidth)
        .padding(ScratchCardLayout.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if viewModel.state == .unscratched {
                Button {
                    guard let preparedCode else { return }
                    viewModel.revealScratchCode(preparedCode)
                } label: {
                    Label(Localization.localize(Localization.scratchCard), systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(preparedCode == nil)
                .accessibilityIdentifier("scratchAction")
                .frame(maxWidth: ScratchCardLayout.maxContentWidth)
                .padding(.horizontal, ScratchCardLayout.screenPadding)
                .padding(.bottom, ScratchCardLayout.screenPadding)
            }
        }
        .navigationTitle(Localization.localize(Localization.scratch))
        .background(Color(uiColor: .systemGroupedBackground))
        .task {
            guard preparedCode == nil,
                  let code = await viewModel.prepareScratchCode(),
                  !Task.isCancelled else { return }
            preparedCode = code
        }
    }
}
