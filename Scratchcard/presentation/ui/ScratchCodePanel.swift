import SwiftUI

struct ScratchCodePanel: View {

    private enum Style {
        static let padding: CGFloat = 18
    }

    static let cornerRadius: CGFloat = 14

    let code: UUID?
    var isConcealed = false

    var body: some View {
        GeometryReader { geometry in
            if let code, !isConcealed {
                ScrollView {
                    codeContent(code)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(Style.padding)
                        .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .accessibilityIdentifier("scratchCodeScroll")
            } else {
                Group {
                    if let code {
                        codeContent(code)
                            .accessibilityHidden(true)
                    } else {
                        ProgressView(Localization.localize(Localization.preparingCard))
                            .tint(Color(.scratchCardHighlight))
                    }
                }
                .padding(Style.padding)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .foregroundStyle(Color(.scratchCardForeground))
        .aspectRatio(1, contentMode: .fit)
        .background(Color(.scratchCardGradientStart), in: RoundedRectangle(cornerRadius: Self.cornerRadius))
    }

    private func codeContent(_ code: UUID) -> some View {
        VStack {
            Text(Localization.localize(Localization.cardCode))
                .font(.subheadline)

            Text(code.uuidString)
                .accessibilityIdentifier("scratchCodeValue")
                .font(.title3.monospaced().weight(.semibold))
                .multilineTextAlignment(.center)
        }
    }
}
