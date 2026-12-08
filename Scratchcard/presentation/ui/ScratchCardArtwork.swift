import SwiftUI

private enum ArtworkStyle {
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

struct ScratchCardArtwork<Footer: View>: View {

    private let state: ScratchCardState?
    private let footer: () -> Footer

    var body: some View {
        VStack(alignment: .leading, spacing: ArtworkStyle.contentSpacing) {
            if let state {
                Image(systemName: "ticket")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color(.scratchCardHighlight))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: ArtworkStyle.statusSpacing) {
                    Text(Localization.localize(Localization.cardStatus))
                        .font(.subheadline)
                        .foregroundStyle(Color(.scratchCardForeground).opacity(ArtworkStyle.statusLabelOpacity))

                    Text(statusTitle(for: state))
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color(.scratchCardForeground))
                }
                .accessibilityElement(children: .combine)
            }

            footer()
        }
        .padding(ArtworkStyle.padding)
        .frame(maxWidth: .infinity, minHeight: state == nil ? nil : ArtworkStyle.minimumHeight, alignment: .leading)
        .background {
            LinearGradient(
                colors: [Color(.scratchCardGradientStart), Color(.scratchCardGradientEnd)],
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )
            .overlay(alignment: .topTrailing) {
                Circle()
                    .strokeBorder(
                        Color(.scratchCardForeground).opacity(ArtworkStyle.ringOpacity),
                        lineWidth: ArtworkStyle.ringLineWidth
                    )
                    .frame(width: ArtworkStyle.ringDiameter, height: ArtworkStyle.ringDiameter)
                    .offset(ArtworkStyle.ringOffset)
                    .accessibilityHidden(true)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: ArtworkStyle.cornerRadius))
    }

    init(state: ScratchCardState? = nil, @ViewBuilder footer: @escaping () -> Footer) {
        self.state = state
        self.footer = footer
    }

    init(state: ScratchCardState) where Footer == EmptyView {
        self.init(state: state) { EmptyView() }
    }

    private func statusTitle(for state: ScratchCardState) -> String {
        switch state {
            case .unscratched:
                Localization.localize(Localization.unscratched)
            case .scratched:
                Localization.localize(Localization.scratched)
            case .activated:
                Localization.localize(Localization.activated)
        }
    }
}
