import Testing
@testable import KursanzeigeKit

/// The change goes below the chart or left of it, at the place that gives
/// the larger chart.
@Suite("ChartArrangement")
struct ChartArrangementTests {
    private let change = ChartSize(width: 340, height: 100)
    private let spacing = 16.0

    @Test("a tall space, as in portrait, puts the change below the chart")
    func tallSpacePutsChangeBelow() {
        let arrangement = ChartArrangement.fit(width: 720, height: 600, change: change, spacing: spacing)

        #expect(arrangement.placement == .below)
        #expect(arrangement.chartSize == ChartShape.fit(width: 720, height: 600 - 100 - 16))
    }

    @Test("a wide and low space, as in landscape, puts the change left of the chart")
    func wideLowSpacePutsChangeBeside() {
        let arrangement = ChartArrangement.fit(width: 976, height: 264, change: change, spacing: spacing)

        #expect(arrangement.placement == .beside)
        #expect(arrangement.chartSize == ChartShape.fit(width: 976 - 340 - 16, height: 264))
    }

    @Test("the chart beside the change uses the full height of the space")
    func chartBesideChangeUsesFullHeight() {
        let arrangement = ChartArrangement.fit(width: 1328, height: 528, change: change, spacing: spacing)

        #expect(arrangement.placement == .beside)
        #expect(arrangement.chartSize.height == 528)
    }

    @Test("two places with the same chart size put the change below")
    func equalSizesPutChangeBelow() {
        let arrangement = ChartArrangement.fit(width: 900, height: 600, change: ChartSize(width: 0, height: 0), spacing: 0)

        #expect(arrangement.placement == .below)
    }

    @Test("a space smaller than the change gives no chart")
    func tooSmallSpaceGivesNoChart() {
        let arrangement = ChartArrangement.fit(width: 300, height: 90, change: change, spacing: spacing)

        #expect(arrangement.chartSize == ChartSize(width: 0, height: 0))
    }
}
