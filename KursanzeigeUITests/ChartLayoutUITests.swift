import XCTest

/// The place of the percent change on the chart page in each orientation.
@MainActor
final class ChartLayoutUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.startCursorsOnFirstRow()
    }

    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
    }

    func testChangeIsBelowTheChartInPortrait() {
        XCUIDevice.shared.orientation = .portrait
        let (change, chart) = openChart()

        XCTAssertGreaterThan(change.frame.minY, chart.frame.maxY)
    }

    /// In landscape, a change below the chart takes height that the chart needs.
    func testChangeIsLeftOfTheChartInLandscape() {
        XCUIDevice.shared.orientation = .landscapeLeft
        let (change, chart) = openChart()

        XCTAssertLessThan(change.frame.maxX, chart.frame.minX)
        XCTAssertGreaterThan(change.frame.midY, chart.frame.minY)
        XCTAssertLessThan(change.frame.midY, chart.frame.maxY)
    }

    /// Opens the chart of the top row and waits for its data.
    private func openChart() -> (change: XCUIElement, chart: XCUIElement) {
        app.launch()
        app.descendants(matching: .any)["tableRow"].firstMatch.tap()
        let change = app.staticTexts["chartRangeChange"]
        let chart = app.descendants(matching: .any)["chartPlot"].firstMatch
        XCTAssertTrue(change.waitForExistence(timeout: 15))
        XCTAssertTrue(chart.waitForExistence(timeout: 5))
        return (change, chart)
    }
}
