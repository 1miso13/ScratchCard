import SwiftUI

struct ScratchCardArtwork: View {
    private enum Style {
        static let contentSpacing: CGFloat = 22
        static let statusSpacing: CGFloat = 4
        static let padding: CGFloat = 24
        static let minimumHeight: CGFloat = 180
        static let cornerRadius: CGFloat = 26
        static let statusLabelOpacity = 0.82
        static let ringOpacity = 0.14
        static let ringLineWidth: CGFloat = 26
        static let ringDiameter: CGFloat = 180
        static let ringOffset = CGSize(width: 55, height: -64)
    }

    let state: ScratchCardState

    var body: some View {
        VStack(alignment: .leading, spacing: Style.contentSpacing) {
            Image(systemName: "ticket")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color(.scratchCardHighlight))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Style.statusSpacing) {
                Text("Card Status")
                    .font(.subheadline)
                    .foregroundStyle(Color(.scratchCardForeground).opacity(Style.statusLabelOpacity))

                Text(statusTitle)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Color(.scratchCardForeground))
            }
            .accessibilityElement(children: .combine)
        }
        .padding(Style.padding)
        .frame(maxWidth: .infinity, minHeight: Style.minimumHeight, alignment: .leading)
        .background {
            LinearGradient(
                colors: [Color(.scratchCardGradientStart), Color(.scratchCardGradientEnd)],
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )
            .overlay(alignment: .topTrailing) {
                Circle()
                    .strokeBorder(Color(.scratchCardForeground).opacity(Style.ringOpacity), lineWidth: Style.ringLineWidth)
                    .frame(width: Style.ringDiameter, height: Style.ringDiameter)
                    .offset(Style.ringOffset)
                    .accessibilityHidden(true)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Style.cornerRadius))
    }

    private var statusTitle: LocalizedStringKey {
        switch state {
        case .unscratched: "Unscratched"
        case .scratched: "Scratched"
        case .activated: "Activated"
        }
    }
}
