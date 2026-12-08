import CoreGraphics

struct ScratchCoverage {

    private static let columns = 96
    private static let rows = 64
    private static let completionThreshold = 0.80
    private static let cellCount = columns * rows

    private var scratchedCells: Set<Int> = []

    var fraction: Double {
        Double(scratchedCells.count) / Double(Self.cellCount)
    }

    var isComplete: Bool {
        fraction >= Self.completionThreshold
    }

    mutating func scratch(from start: CGPoint, to end: CGPoint, in size: CGSize, radius: CGFloat) {
        guard size.width > 0, size.height > 0 else { return }

        let cellWidth = size.width / CGFloat(Self.columns)
        let cellHeight = size.height / CGFloat(Self.rows)
        let firstColumn = max(0, Int(floor((min(start.x, end.x) - radius) / cellWidth)))
        let lastColumn = min(Self.columns - 1, Int(floor((max(start.x, end.x) + radius) / cellWidth)))
        let firstRow = max(0, Int(floor((min(start.y, end.y) - radius) / cellHeight)))
        let lastRow = min(Self.rows - 1, Int(floor((max(start.y, end.y) + radius) / cellHeight)))
        guard firstColumn <= lastColumn, firstRow <= lastRow else { return }

        let dx = end.x - start.x
        let dy = end.y - start.y
        let lengthSquared = dx * dx + dy * dy
        let radiusSquared = radius * radius

        for row in firstRow...lastRow {
            let y = (CGFloat(row) + 0.5) * cellHeight - start.y

            for column in firstColumn...lastColumn {
                let index = row * Self.columns + column
                guard !scratchedCells.contains(index) else { continue }

                let x = (CGFloat(column) + 0.5) * cellWidth - start.x
                let projection = lengthSquared == 0 ? 0 : (x * dx + y * dy) / lengthSquared
                let position = min(max(projection, 0), 1)
                let distanceX = x - position * dx
                let distanceY = y - position * dy

                if distanceX * distanceX + distanceY * distanceY <= radiusSquared {
                    scratchedCells.insert(index)
                }
            }
        }
    }
}
