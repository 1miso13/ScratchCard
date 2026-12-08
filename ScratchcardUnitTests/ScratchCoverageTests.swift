import XCTest
@testable import Scratchcard

final class ScratchCoverageTests: XCTestCase {
    @MainActor
    func test_scratch_countsNewAreaOnlyAndCompletesAtThreshold() {
        let size = CGSize(width: 240, height: 120)
        let radius: CGFloat = 20
        var coverage = ScratchCoverage()

        func scratchAcross(y: CGFloat) {
            coverage.scratch(from: CGPoint(x: 0, y: y), to: CGPoint(x: size.width, y: y), in: size, radius: radius)
        }

        scratchAcross(y: 20)
        let firstPass = coverage.fraction
        XCTAssertGreaterThan(firstPass, 0)

        scratchAcross(y: 20)
        XCTAssertEqual(coverage.fraction, firstPass)

        scratchAcross(y: 60)
        XCTAssertLessThan(coverage.fraction, 0.90)
        XCTAssertFalse(coverage.isComplete)

        scratchAcross(y: 96)
        XCTAssertGreaterThanOrEqual(coverage.fraction, 0.90)
        XCTAssertTrue(coverage.isComplete)
    }
}
