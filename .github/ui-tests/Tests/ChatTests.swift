import XCTest

/// CI has no GoogleService-Info.plist, so these tests run in the demo mode.
final class ChatTests: AppTestCase {
    func testAsksForANameAndSendsAMessage() throws {
        let alert = app.alerts["What is your name?"]
        waitFor(alert)
        alert.textFields.firstMatch.typeText("Halil")
        alert.buttons["Save"].tap()
        waitFor(app.staticTexts["No messages yet"])

        let field = app.textFields["Message"].exists ? app.textFields["Message"] : app.textViews["Message"]
        field.tap()
        field.typeText("Hello from the simulator")
        app.buttons["Send"].tap()
        waitFor(app.staticTexts["Hello from the simulator"])
        waitFor(app.staticTexts["ChatApp"])
        sleep(1)
        try screenshot("chat")
    }
}
