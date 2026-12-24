import Foundation

struct StudyNote: Codable, Identifiable, Equatable {
    var id=UUID()
    var title:String
    var body:String
    var edited:Date = .now
}
struct Topic: Codable, Identifiable, Equatable {
    var id=UUID()
    var title:String
    var subject:String
    var mastered=false
    var notes:[StudyNote]=[]
}
struct ThreadLink: Codable, Identifiable, Equatable {
    var id=UUID()
    let from:UUID
    let to:UUID
}
struct StudyBoard: Codable, Equatable {
    var topics:[Topic]=[]
    var links:[ThreadLink]=[]
    var earned:Set<String>=[]
    static let maxTopics=36, maxLinks=90, maxNotes=50
    var sorted:[Topic] { topics.sorted{ let a=$0.title.lowercased(),b=$1.title.lowercased();return a==b ? $0.id.uuidString < $1.id.uuidString : a < b } }
    func topic(_ id:UUID)->Topic?{topics.first{$0.id==id}}
    var mastered:Int { topics.filter(\.mastered).count }
    var mastery:Double { topics.isEmpty ? 0 : Double(mastered)/Double(topics.count) }
    func incoming(_ id:UUID)->[Topic]{let ids=Set(links.filter{$0.to==id}.map(\.from));return sorted.filter{ids.contains($0.id)}}
    func outgoing(_ id:UUID)->[Topic]{let ids=Set(links.filter{$0.from==id}.map(\.to));return sorted.filter{ids.contains($0.id)}}
    func reaches(_ start:UUID,_ end:UUID)->Bool{
        var seen=Set<UUID>()
        var queue=[start]
        while let next=queue.popLast(){
            guard seen.insert(next).inserted else{continue}
            if next==end{return true}
            queue += links.filter{$0.from==next}.map(\.to)
        }
        return false
    }
    func validateLink(from:UUID,to:UUID)->LinkIssue?{
        guard topic(from) != nil,topic(to) != nil else{return .missing}
        guard from != to else{return .same}
        guard !links.contains(where:{$0.from==from && $0.to==to}) else{return .duplicate}
        guard !reaches(to,from) else{return .cycle}
        guard links.count<Self.maxLinks else{return .limit}
        return nil
    }
    func route(to target:UUID)->[Topic] {
        guard topic(target) != nil else{return []}
        var seen=Set<UUID>();var result:[Topic]=[]
        func walk(_ id:UUID){
            guard seen.insert(id).inserted else{return}
            for p in incoming(id){walk(p.id)}
            if let t=topic(id){result.append(t)}
        }
        walk(target);return result
    }
    func isReady(_ id:UUID)->Bool {
        guard let t=topic(id),!t.mastered else{return false}
        return incoming(id).allSatisfy(\.mastered)
    }
    var ready:[Topic]{sorted.filter{isReady($0.id)}}
    var clusters:Int {
        var seen=Set<UUID>();var count=0
        for t in topics where !seen.contains(t.id){
            count += 1
            var queue=[t.id]
            while let next=queue.popLast(){
                guard seen.insert(next).inserted else{continue}
                queue += links.filter{$0.from==next}.map(\.to)
                queue += links.filter{$0.to==next}.map(\.from)
            }
        }
        return count
    }
    mutating func removeTopic(_ id:UUID){topics.removeAll{$0.id==id};links.removeAll{$0.from==id || $0.to==id}}
    static func text(_ input:String,max:Int)->String? {let t=input.trimmingCharacters(in:.whitespacesAndNewlines);return !t.isEmpty && t.count<=max ? t:nil}
    var valid:Bool {
        guard topics.count<=Self.maxTopics,links.count<=Self.maxLinks,Set(topics.map(\.id)).count==topics.count,Set(links.map(\.id)).count==links.count else{return false}
        guard topics.allSatisfy({t in Self.text(t.title,max:70) != nil && Self.text(t.subject,max:40) != nil && t.notes.count<=Self.maxNotes && Set(t.notes.map(\.id)).count==t.notes.count && t.notes.allSatisfy{Self.text($0.title,max:60) != nil && Self.text($0.body,max:1500) != nil}}) else{return false}
        var temp=StudyBoard(topics:topics)
        for link in links { guard temp.validateLink(from:link.from,to:link.to)==nil else{return false};temp.links.append(link) }
        return true
    }
}
enum LinkIssue: Error, LocalizedError, Equatable {
    case missing,same,duplicate,cycle,limit
    var errorDescription:String?{switch self{
    case .missing:return "Choose two existing topics."
    case .same:return "A topic cannot depend on itself."
    case .duplicate:return "This directed thread already exists."
    case .cycle:return "That thread would create a circular prerequisite. Choose another direction."
    case .limit:return "The board supports up to 90 threads."
    }}
}
enum BoardMode:String,CaseIterable,Identifiable {case graph="Map",list="List";var id:String{rawValue}}
enum Milestone:String,CaseIterable,Identifiable{
    case star,thread,note,progress,three
    var id:String{rawValue}
    var title:String{switch self{case .star:return "First Star";case .thread:return "First Thread";case .note:return "Focus Note";case .progress:return "Made Progress";case .three:return "Three Stars"}}
    var hint:String{switch self{case .star:return "Create a topic";case .thread:return "Connect two topics";case .note:return "Write a study note";case .progress:return "Master a topic";case .three:return "Master three topics"}}
    var icon:String{switch self{case .star:return "star";case .thread:return "link";case .note:return "note.text";case .progress:return "checkmark.seal";case .three:return "sparkles"}}
    var goal:Int{self == .three ? 3:1}
    func progress(_ board:StudyBoard)->Int{
        let n:Int
        switch self{case .star:n=board.topics.count;case .thread:n=board.links.count;case .note:n=board.topics.reduce(0){$0+$1.notes.count};case .progress,.three:n=board.mastered}
        return board.earned.contains(id) ? goal:min(goal,n)
    }
    static func award(_ board:inout StudyBoard){for badge in allCases where badge.progress(board)>=badge.goal{board.earned.insert(badge.id)}}
}
