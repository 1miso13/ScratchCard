import SwiftUI

struct ScratchView: View {
    let state: ScratchCardState

    var body: some View {
        ScrollView {
            VStack(spacing: ScratchCardLayout.sectionSpacing) {
                ScratchCardArtwork(state: state)

                Button {} label: {
                    Label("Scratch Card", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(true)
            }
            .frame(maxWidth: ScratchCardLayout.maxContentWidth)
            .padding(ScratchCardLayout.screenPadding)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Scratch")
        .background(Color(uiColor: .systemGroupedBackground))
    }
}
