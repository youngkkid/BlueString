import XCTest
@testable import BlueString
final class StudyGraphTests:XCTestCase{
    func testDiamondRouteAndReadiness(){
        let a=Topic(title:"A",subject:"Math",mastered:true),b=Topic(title:"B",subject:"Math"),c=Topic(title:"C",subject:"Math"),d=Topic(title:"D",subject:"Math")
        let board=StudyBoard(topics:[d,c,b,a],links:[ThreadLink(from:a.id,to:b.id),ThreadLink(from:a.id,to:c.id),ThreadLink(from:b.id,to:d.id),ThreadLink(from:c.id,to:d.id)])
        XCTAssertEqual(board.route(to:d.id).map(\.title),["A","B","C","D"])
        XCTAssertEqual(board.ready.map(\.title),["B","C"]);XCTAssertEqual(board.clusters,1);XCTAssertEqual(board.mastery,0.25)
        XCTAssertTrue(board.valid)
    }
    func testLinkValidation(){
        let a=Topic(title:"A",subject:"Math"),b=Topic(title:"B",subject:"Math"),c=Topic(title:"C",subject:"Math")
        let board=StudyBoard(topics:[a,b,c],links:[ThreadLink(from:a.id,to:b.id),ThreadLink(from:b.id,to:c.id)])
        XCTAssertEqual(board.validateLink(from:a.id,to:a.id),.same)
        XCTAssertEqual(board.validateLink(from:a.id,to:b.id),.duplicate)
        XCTAssertEqual(board.validateLink(from:c.id,to:a.id),.cycle)
        XCTAssertEqual(board.validateLink(from:UUID(),to:a.id),.missing)
        XCTAssertNil(board.validateLink(from:a.id,to:c.id))
        var corrupt=board;corrupt.links.append(ThreadLink(from:c.id,to:a.id));XCTAssertFalse(corrupt.valid)
    }
    func testClustersCascadeAndMilestones(){
        let a=Topic(title:"A",subject:"X",mastered:true,notes:[StudyNote(title:"N",body:"Summary")]),b=Topic(title:"B",subject:"X"),c=Topic(title:"C",subject:"X")
        var board=StudyBoard(topics:[a,b,c],links:[ThreadLink(from:a.id,to:b.id)])
        Milestone.award(&board);XCTAssertEqual(board.clusters,2);XCTAssertTrue(board.earned.contains("note"))
        board.removeTopic(a.id)
        XCTAssertEqual(board.links.count,0);XCTAssertEqual(board.clusters,2);XCTAssertEqual(board.ready.map(\.title),["B","C"])
        XCTAssertTrue(board.earned.contains("note"));XCTAssertTrue(board.earned.contains("thread"))
        XCTAssertEqual(StudyBoard().clusters,0)
    }
    func testPersistAndInvalidGraph(){
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString),file=BoardFile(url:folder.appendingPathComponent("board.json"))
        defer{try? FileManager.default.removeItem(at:folder)}
        let a=Topic(title:"A",subject:"Math",notes:[StudyNote(title:"N",body:"Study")]),b=Topic(title:"B",subject:"Math")
        var graph=StudyBoard(topics:[a,b],links:[ThreadLink(from:a.id,to:b.id)])
        Milestone.award(&graph)
        XCTAssertNoThrow(try file.save(graph));XCTAssertEqual(try file.load(),graph)
        var malformed=graph;malformed.links.append(ThreadLink(from:UUID(),to:b.id))
        XCTAssertThrowsError(try file.save(malformed));XCTAssertEqual(try file.load(),graph)
    }
    func testMissingFileAndExistingUnreadableEntry() throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:folder) }
        let absent=BoardFile(url:folder.appendingPathComponent("missing.json"))
        XCTAssertEqual(try absent.load(),StudyBoard())
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        XCTAssertThrowsError(try BoardFile(url:folder).load())
        let link=folder.appendingPathComponent("dangling.json")
        try FileManager.default.createSymbolicLink(at:link,withDestinationURL:folder.appendingPathComponent("nonexistent.json"))
        XCTAssertThrowsError(try BoardFile(url:link).load())
    }
    @MainActor func testCorruptFileProtected()throws{
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let file=BoardFile(url:folder.appendingPathComponent("board.json"))
        let suite="blue-test-\(UUID())",defaults=try XCTUnwrap(UserDefaults(suiteName:suite))
        defer{try? FileManager.default.removeItem(at:folder);defaults.removePersistentDomain(forName:suite)}
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        let bytes=Data("not JSON".utf8);try bytes.write(to:file.url)
        let store=BoardStore(file:file,defaults:defaults)
        XCTAssertTrue(store.protected);XCTAssertFalse(store.saveTopic(Topic(title:"A",subject:"B")))
        XCTAssertEqual(try Data(contentsOf:file.url),bytes)
    }
    func testTextAndLimits(){
        XCTAssertNil(StudyBoard.text("  ",max:70));XCTAssertEqual(StudyBoard.text(" A ",max:70),"A")
        XCTAssertNil(StudyBoard.text(String(repeating:"x",count:71),max:70))
        XCTAssertFalse(StudyBoard(topics:(0..<37).map{Topic(title:"T\($0)",subject:"S")}).valid)
    }
}

// Privacy settings use a single fixed document and explicit known HTTPS links.
extension StudyGraphTests {
    func testPrivacyPolicyRoutingAndBundle() throws {
        XCTAssertTrue(PrivacyPolicyDocument.permitsOnline(PrivacyPolicyDocument.online))
        XCTAssertFalse(PrivacyPolicyDocument.permitsOnline(URL(string:PrivacyPolicyDocument.online.absoluteString+"?tracking=1")))
        XCTAssertFalse(PrivacyPolicyDocument.permitsOnline(URL(string:"https://example.com/")))
        XCTAssertFalse(PrivacyPolicyDocument.permitsOnline(URL(string:PrivacyPolicyDocument.online.absoluteString.replacingOccurrences(of:"https:",with:"http:"))))
        XCTAssertTrue(PrivacyPolicyDocument.permitsExplicitExternalLink(URL(string:"https://github.com/youngkkid/ios-app-privacy-policies/issues")!))
        XCTAssertFalse(PrivacyPolicyDocument.permitsExplicitExternalLink(URL(string:"https://example.com/")!))
        let file=try XCTUnwrap(PrivacyPolicyDocument.bundled)
        let html=try String(contentsOf:file,encoding:.utf8)
        XCTAssertTrue(html.contains("Blue String — Privacy Policy"))
    }
}
