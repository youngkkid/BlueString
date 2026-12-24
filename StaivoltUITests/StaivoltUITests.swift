import XCTest
final class StaivoltUITests:XCTestCase{
    override func setUpWithError()throws{continueAfterFailure=false}
    func button(_ app:XCUIApplication,_ id:String)->XCUIElement{let b=app.buttons[id];XCTAssertTrue(b.waitForExistence(timeout:8),id);return b}
    func openTopic(_ app:XCUIApplication,index:Int){
        let matching=app.buttons.matching(NSPredicate(format:"identifier BEGINSWITH %@", "topic-"))
        XCTAssertTrue(matching.element(boundBy:index).waitForExistence(timeout:8))
        matching.element(boundBy:index).tap()
    }
    func addTopic(_ app:XCUIApplication,title:String,subject:String,invalid:Bool=false){
        button(app,"newTopic").tap()
        if invalid{button(app,"saveTopic").tap();XCTAssertTrue(app.staticTexts["topicError"].waitForExistence(timeout:4))}
        let t=app.textFields["topicTitle"];t.tap();t.typeText(title)
        let s=app.textFields["topicSubject"];s.tap();s.typeText(subject)
        XCTAssertFalse(app.staticTexts["topicError"].exists)
        button(app,"saveTopic").tap()
    }
    func choose(_ app:XCUIApplication,picker:String,option:String){
        let p=app.buttons[picker]
        if p.waitForExistence(timeout:5){p.tap()}else{app.descendants(matching:.any)[picker].firstMatch.tap()}
        let optionButton=app.buttons[option]
        if optionButton.waitForExistence(timeout:4){optionButton.tap()}else{app.staticTexts[option].tap()}
    }
    func testTopicLinkRouteAndNotes(){
        let app=XCUIApplication();app.launchArguments=["--staivolt-ui","--staivolt-reset"];app.launch()
        button(app,"introNext").tap();button(app,"introBegin").tap()
        addTopic(app,title:"Alpha",subject:"Math",invalid:true)
        addTopic(app,title:"Beta",subject:"Math")
        app.buttons["List"].tap()
        openTopic(app,index:1)
        button(app,"addLink").tap()
        button(app,"saveLink").tap();XCTAssertTrue(app.staticTexts["linkError"].waitForExistence(timeout:4))
        choose(app,picker:"linkFrom",option:"Beta · Math")
        button(app,"saveLink").tap();XCTAssertTrue(app.staticTexts["linkError"].waitForExistence(timeout:4))
        choose(app,picker:"linkFrom",option:"Alpha · Math")
        button(app,"saveLink").tap()
        XCTAssertTrue(app.buttons["addLink"].waitForExistence(timeout:5))
        button(app,"masteryToggle").tap()
        let newNote=app.buttons["newNote"];if !newNote.isHittable{app.swipeUp()};newNote.tap()
        let title=app.textFields["noteTitle"];title.tap();title.typeText("Revision")
        let body=app.textFields["noteBody"];body.tap();body.typeText("Review definitions.")
        button(app,"saveNote").tap()
        XCTAssertTrue(app.staticTexts["Revision"].waitForExistence(timeout:5))
        let attachment=XCTAttachment(screenshot:app.screenshot());attachment.name="Study note and dossier";attachment.lifetime = .keepAlways;add(attachment)
        app.terminate();app.launchArguments=["--staivolt-ui"];app.launch()
        XCTAssertTrue(app.staticTexts["Your constellation"].waitForExistence(timeout:8))
        button(app,"openPlanner").tap()
        choose(app,picker:"routeTarget",option:"Beta · Math")
        XCTAssertTrue(app.staticTexts["routeProgress"].waitForExistence(timeout:5))
        XCTAssertEqual(app.staticTexts["routeProgress"].label,"1 / 2 mastered on route")
        let path=XCTAttachment(screenshot:app.screenshot());path.name="Study route";path.lifetime = .keepAlways;add(path)
    }
}
