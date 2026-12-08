import SwiftUI

struct ActivationView: View {
    let state: ScratchCardState

    var body: some View {
        ScrollView {
            VStack(spacing: ScratchCardLayout.sectionSpacing) {
                ScratchCardArtwork(state: state)

                Button {} label: {
                    Label("Activate Code", systemImage: "checkmark.shield")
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
        .navigationTitle("Activate")
        .background(Color(uiColor: .systemGroupedBackground))
    }
}
