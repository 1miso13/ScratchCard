import SwiftUI

struct ScratchView: View {

    private static let revealDuration = 0.35
    private static let buttonRevealDelay: Duration = .seconds(2)

    let viewModel: ScratchCardViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var preparedCode: UUID?
    @State private var isRevealingWithButton = false

    #if DEBUG
    @State private var scratchProgress = 0.0
    #endif

    var body: some View {
        VStack(spacing: ScratchCardLayout.sectionSpacing) {
            ScratchCardArtwork {
                if let displayedCode {
                    ScratchFoil(code: displayedCode, isRevealed: isRevealed, onProgress: updateScratchProgress) {
                        guard !isRevealingWithButton else { return }
                        reveal(displayedCode)
                    }
                    .allowsHitTesting(!isRevealingWithButton)
                } else {
                    ScratchCodePanel(code: nil)
                }
            }

            #if DEBUG
            Text(scratchProgress, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .opacity(preparedCode != nil && !isRevealed ? 1 : 0)
                .accessibilityLabel(Text(Localization.localize(Localization.areaScratched)))
                .accessibilityHidden(preparedCode == nil || isRevealed)
            #endif
        }
        .frame(maxWidth: ScratchCardLayout.maxContentWidth)
        .padding(ScratchCardLayout.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if isRevealed {
                    scratchButton.hidden()
                } else {
                    scratchButton
                        .accessibilityIdentifier("scratchAction")
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: ScratchCardLayout.maxContentWidth)
            .padding(.horizontal, ScratchCardLayout.screenPadding)
            .padding(.bottom, ScratchCardLayout.screenPadding)
        }
        .navigationTitle(Localization.localize(Localization.scratch))
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(uiColor: .systemGroupedBackground))
        .task {
            guard
                preparedCode == nil,
                let code = await viewModel.prepareScratchCode(),
                !Task.isCancelled
            else { return }
            preparedCode = code
        }
        .task(id: isRevealingWithButton) {
            guard isRevealingWithButton, let preparedCode else { return }
            defer { isRevealingWithButton = false }

            do {
                try await Task.sleep(for: Self.buttonRevealDelay)
                try Task.checkCancellation()
                reveal(preparedCode)
            } catch {
                return
            }
        }
    }

    private var isRevealed: Bool {
        viewModel.state != .unscratched
    }

    private var displayedCode: UUID? {
        switch viewModel.state {
            case .unscratched:
                preparedCode
            case .scratched(let code), .activated(let code):
                code
        }
    }

    private var scratchButton: some View {
        Button {
            isRevealingWithButton = true
        } label: {
            Label(Localization.localize(Localization.scratchCard), systemImage: "sparkles")
                .frame(maxWidth: .infinity)
                .opacity(isRevealingWithButton ? 0 : 1)
                .accessibilityHidden(isRevealingWithButton)
                .overlay {
                    if isRevealingWithButton {
                        ProgressView()
                            .controlSize(.small)
                            .accessibilityLabel(Text(Localization.localize(Localization.revealingCard)))
                    }
                }
        }
        .buttonStyle(.borderedProminent)
        .tint(Color(.scratchCardGradientEnd))
        .controlSize(.large)
        .disabled(preparedCode == nil || isRevealingWithButton)
    }

    private func reveal(_ code: UUID) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: Self.revealDuration)) {
            viewModel.revealScratchCode(code)
        }
    }

    private func updateScratchProgress(_ fraction: Double) {
        #if DEBUG
        scratchProgress = fraction
        #endif
    }
}
