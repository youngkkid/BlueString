import Foundation
enum BoardFileError:Error {case invalid}
struct BoardFile{
    let url:URL
    func load() throws -> StudyBoard{
        let bytes:Data
        do { bytes=try Data(contentsOf:url) }
        catch let failure as CocoaError where failure.code == .fileReadNoSuchFile {
            // Missing and unreadable are distinct. Refuse an existing entry (including
            // a dangling symbolic link) even if reading its target reports missing.
            do { _ = try FileManager.default.attributesOfItem(atPath:url.path) }
            catch let metadata as CocoaError where metadata.code == .fileReadNoSuchFile || metadata.code == .fileNoSuchFile { return StudyBoard() }
            throw failure
        }
        let board=try JSONDecoder().decode(StudyBoard.self,from:bytes)
        guard board.valid else{throw BoardFileError.invalid}
        return board
    }
    func save(_ board:StudyBoard)throws{
        guard board.valid else{throw BoardFileError.invalid}
        try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
        try JSONEncoder().encode(board).write(to:url,options:.atomic)
    }
    static func live()->BoardFile{
        let support=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--staivolt-ui"){return BoardFile(url:support.appendingPathComponent("StaivoltUITests/graph.json"))}
        #endif
        return BoardFile(url:support.appendingPathComponent("BlueString/graph.json"))
    }
}
