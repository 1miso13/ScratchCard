import SwiftUI

struct ScratchFoil: View {
    private enum Style {
        static let brushRadius: CGFloat = 24
        static let captionSpacing: CGFloat = 8
    }

    let code: UUID
    let onComplete: () -> Void

    @State private var coverage = ScratchCoverage()
    @State private var erasedArea = Path()
    @State private var previousLocation: CGPoint?
    @GestureState private var isDragging = false

    var body: some View {
        VStack(spacing: Style.captionSpacing) {
            ScratchCodePanel(code: code, isConcealed: true)
                .overlay {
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
                                    layer.blendMode = .destinationOut
                                    layer.fill(
                                        erasedArea.applying(CGAffineTransform(scaleX: size.width, y: size.height)),
                                        with: .color(.white)
                                    )
                                }
                            }

                            if coverage.fraction == 0 {
                                Image(systemName: "hand.draw")
                                    .font(.title2)
                                    .foregroundStyle(Color(.scratchCardGradientStart))
                            }
                        }
                        .contentShape(Rectangle())
                        .highPriorityGesture(scratchGesture(in: geometry.size))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(Localization.localize(Localization.scratchFoil)))
                        .accessibilityIdentifier("scratchFoil")
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: ScratchCodePanel.cornerRadius))

            HStack {
                Text(Localization.localize(Localization.swipeToScratch))
                Spacer()
                Text(coverage.fraction, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
                    .monospacedDigit()
                    .accessibilityLabel(Text(Localization.localize(Localization.areaScratched)))
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(Color(.scratchCardForeground))
        }
        .onChange(of: isDragging) { _, isDragging in
            if !isDragging {
                previousLocation = nil
            }
        }
    }

    private func scratchGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($isDragging) { _, isDragging, _ in
                isDragging = true
            }
            .onChanged { drag in
                guard !coverage.isComplete, size.width > 0, size.height > 0 else { return }

                let start = previousLocation ?? drag.startLocation
                eraseFoil(from: start, to: drag.location, in: size)
                coverage.scratch(
                    from: start,
                    to: drag.location,
                    in: size,
                    radius: Style.brushRadius
                )
                previousLocation = drag.location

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
