import SwiftUI

struct ScratchCodePanel: View {
    private enum Style {
        static let padding: CGFloat = 18
    }

    static let cornerRadius: CGFloat = 14

    let code: UUID?
    var isConcealed = false

    var body: some View {
        Group {
            if let code, !isConcealed {
                revealedPanel(code)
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
                .aspectRatio(1, contentMode: .fit)
            }
        }
        .foregroundStyle(Color(.scratchCardForeground))
        .background(Color(.scratchCardGradientStart), in: RoundedRectangle(cornerRadius: Self.cornerRadius))
    }

    private func revealedPanel(_ code: UUID) -> some View {
        let content = codeContent(code)
            .textSelection(.enabled)
            .padding(Style.padding)
            .frame(maxWidth: .infinity)

        return ViewThatFits(in: .vertical) {
            content.fixedSize(horizontal: false, vertical: true)

            ScrollView {
                content
            }
        }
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
