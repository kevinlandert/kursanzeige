/// The place of the change label on the chart page.
public enum ChangePlacement: Equatable, Sendable {
    /// Under the chart, for a high space as in portrait.
    case below
    /// Left of the chart, for a wide and low space as in landscape.
    case beside
}

/// The place of the change label and the size of the chart in the free
/// space of the chart page. In a low space, a change below the chart takes
/// height that the chart needs. Thus the change goes to the side.
public struct ChartArrangement: Equatable, Sendable {
    public let placement: ChangePlacement
    public let chartSize: ChartSize

    /// The place that gives the larger chart. With the same size, the change
    /// goes below the chart.
    public static func fit(width: Double, height: Double, change: ChartSize, spacing: Double) -> ChartArrangement {
        let below = ChartShape.fit(width: width, height: height - change.height - spacing)
        let beside = ChartShape.fit(width: width - change.width - spacing, height: height)
        if area(of: beside) > area(of: below) {
            return ChartArrangement(placement: .beside, chartSize: beside)
        }
        return ChartArrangement(placement: .below, chartSize: below)
    }

    private static func area(of size: ChartSize) -> Double {
        size.width * size.height
    }
}
