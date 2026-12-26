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

    func testShowsAboveASheet() {
        app.buttons["Open a sheet"].tap()
        app.buttons["Show from the sheet"].tap()
        let card = card("Above the sheet")
        XCTAssertTrue(card.waitForExistence(timeout: 2))
        keepScreenshot("Above a sheet")
        // The sheet still gets touches while the pop is open, and the pop gets its own.
        app.buttons["Close sheet"].tap()
        XCTAssertTrue(app.staticTexts["This is a sheet"].waitForNonExistence(timeout: 2))
        XCTAssertTrue(card.exists)
        card.tap()
        XCTAssertTrue(card.waitForNonExistence(timeout: 2))
    }

    func testButtonRunsAndCanOpenAnotherPop() {
        app.buttons["Delete ticket"].tap()
        XCTAssertTrue(app.buttons["Undo"].waitForExistence(timeout: 2))
        keepScreenshot("Button")
        app.buttons["Undo"].tap()
        XCTAssertTrue(card("Ticket restored").waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["Delete ticket"].exists)
    }

    func testProgressEndsInSuccess() {
        app.buttons["Download"].tap()
        XCTAssertTrue(card("Connecting").waitForExistence(timeout: 2))
        XCTAssertTrue(card("Downloading map").waitForExistence(timeout: 3))
        // VoiceOver reads the progress as the card's value.
        XCTAssertNotNil(card("Downloading map").value as? String)
        XCTAssertNotEqual(card("Downloading map").value as? String, "")
        keepScreenshot("Progress")
        XCTAssertTrue(card("Map downloaded").waitForExistence(timeout: 6))
        XCTAssertTrue(card("Map downloaded").waitForNonExistence(timeout: 6))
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
