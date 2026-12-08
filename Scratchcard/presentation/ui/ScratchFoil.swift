import SwiftUI

struct ScratchFoil: View {
    private enum Style {
        static let brushRadius: CGFloat = 12
        static let hintPadding: CGFloat = 12
        static let hintMinimumScale = 0.18
        static let hintLineLimit = 3
    }

    private enum CanvasSymbol: Hashable {
        case hint
    }

    let code: UUID
    var isRevealed = false
    var onProgress: (Double) -> Void = { _ in }
    let onComplete: () -> Void

    @State private var coverage = ScratchCoverage()
    @State private var erasedArea = Path()
    @State private var previousLocation: CGPoint?
    @GestureState private var isDragging = false

    var body: some View {
        ScratchCodePanel(code: code, isConcealed: !isRevealed)
            .overlay {
                if !isRevealed {
                    foil
                        .transition(.opacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: ScratchCodePanel.cornerRadius))
            .onChange(of: isDragging) { _, isDragging in
                if !isDragging {
                    previousLocation = nil
                }
            }
            #if DEBUG
            .onChange(of: coverage.fraction) { _, fraction in
                onProgress(fraction)
            }
            #endif
    }

    private var foil: some View {
        GeometryReader { geometry in
            ZStack {
                Canvas { context, size in
                    context.drawLayer { layer in
                        layer.fill(
                            Path(CGRect(origin: .zero, size: size)),
                            with: .linearGradient(
                                Gradient(colors: [Color(.scratchFoilLight), Color(.scratchFoilDark)]),
                                startPoint: .zero,
                                endPoint: CGPoint(x: size.width, y: size.height)
                            )
                        )
                        if let hint = layer.resolveSymbol(id: CanvasSymbol.hint) {
                            layer.draw(hint, at: CGPoint(x: size.width / 2, y: size.height / 2))
                        }
                        layer.blendMode = .destinationOut
                        layer.fill(
                            erasedArea.applying(CGAffineTransform(scaleX: size.width, y: size.height)),
                            with: .color(.white)
                        )
                    }
                } symbols: {
                    Text(Localization.localize(Localization.swipeToScratch))
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(Style.hintLineLimit)
                        .minimumScaleFactor(Style.hintMinimumScale)
                        .foregroundStyle(Color(.scratchCardGradientStart))
                        .padding(Style.hintPadding)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .tag(CanvasSymbol.hint)
                }
            }
            .contentShape(Rectangle())
            .highPriorityGesture(scratchGesture(in: geometry.size))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(Localization.localize(Localization.scratchFoil)))
            .accessibilityIdentifier("scratchFoil")
        }
    }

    private func scratchGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($isDragging) { _, isDragging, _ in
                isDragging = true
            }
            .onChanged { drag in
                guard size.width > 0, size.height > 0 else { return }

                let start = previousLocation ?? drag.startLocation
                eraseFoil(from: start, to: drag.location, in: size)
                coverage.scratch(
                    from: start,
                    to: drag.location,
                    in: size,
                    radius: Style.brushRadius
                )
                previousLocation = drag.location
            }
            .onEnded { _ in
                if coverage.isComplete {
                    onComplete()
                }
            }
    }

    private func eraseFoil(from start: CGPoint, to end: CGPoint, in size: CGSize) {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let radius = Style.brushRadius
        let diameter = radius + radius
        let footprint = Path(
            roundedRect: CGRect(x: -radius, y: -radius, width: hypot(dx, dy) + diameter, height: diameter),
            cornerRadius: radius,
            style: .circular
        )
        let transform = CGAffineTransform(rotationAngle: atan2(dy, dx))
            .concatenating(CGAffineTransform(translationX: start.x, y: start.y))
            .concatenating(CGAffineTransform(scaleX: 1 / size.width, y: 1 / size.height))

        erasedArea.addPath(footprint, transform: transform)
    }
}
