import SwiftUI

struct ActivationView: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let state: ScratchCardState

    var body: some View {
        let layout = ScratchCardLayout.summaryLayout(verticalSizeClass: verticalSizeClass)

        layout {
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
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .navigationTitle("Activate")
        .background(Color(uiColor: .systemGroupedBackground))
    }
}
