import XCTest

@MainActor
final class IslandPopUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app.launch()
    }

    private func card(_ text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", text)).firstMatch
    }

    func testClosesByItself() {
        app.buttons["Ferry is leaving"].tap()
        XCTAssertTrue(card("Kadıköy ferry").waitForExistence(timeout: 2))
        XCTAssertTrue(card("Kadıköy ferry").waitForNonExistence(timeout: 6))
    }

    func testStaysUntilTapped() {
        app.buttons["Stays until dismissed"].tap()
        let card = card("No connection")
        XCTAssertTrue(card.waitForExistence(timeout: 2))
        XCTAssertFalse(card.waitForNonExistence(timeout: 4))
        card.tap()
        XCTAssertTrue(card.waitForNonExistence(timeout: 2))
    }

    func testNewPopReplacesTheOpenOne() {
        app.buttons["Stays until dismissed"].tap()
        XCTAssertTrue(card("No connection").waitForExistence(timeout: 2))
        app.buttons["Long message"].tap()
        XCTAssertTrue(card("Your ticket was moved").waitForExistence(timeout: 2))
        XCTAssertFalse(card("No connection").exists)
    }

    func testFitsInLandscape() {
        XCUIDevice.shared.orientation = .landscapeLeft
        app.buttons["Long message"].tap()
        let card = card("Your ticket was moved")
        XCTAssertTrue(card.waitForExistence(timeout: 2))
        keepScreenshot("Landscape")
        XCTAssertTrue(app.windows.firstMatch.frame.contains(card.frame), "\(card.frame)")
        XCTAssertLessThanOrEqual(card.frame.width, 400)
    }

    func testPassesTheAccessibilityAudit() throws {
        app.buttons["Long message"].tap()
        XCTAssertTrue(card("Your ticket was moved").waitForExistence(timeout: 2))
        keepScreenshot("Long message")
        try app.performAccessibilityAudit { issue in
            // Only the card is ours. The rest of the screen is the example's plain list.
            guard let element = issue.element else { return true }
            return !element.label.hasPrefix("Your ticket") && !element.label.hasPrefix("The 18:40")
        }
    }

    private func keepScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
