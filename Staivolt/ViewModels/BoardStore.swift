import SwiftUI
import UIKit

@MainActor final class BoardStore:ObservableObject{
    @Published private(set) var board=StudyBoard()
    @Published private(set) var protected=false
    @Published var error:String?
    @Published var recentAwards:[String]=[]
    let file:BoardFile
    let defaults:UserDefaults
    @Published var preferredMode:BoardMode{didSet{defaults.set(preferredMode.rawValue,forKey:"mode")}}
    @Published var haptics:Bool{didSet{defaults.set(haptics,forKey:"haptics")}}
    @Published var introduced:Bool{didSet{defaults.set(introduced,forKey:"intro")}}
    init(file:BoardFile = .live(),defaults supplied:UserDefaults?=nil,initial:StudyBoard?=nil){
        self.file=file
        #if DEBUG
        let args=ProcessInfo.processInfo.arguments
        let d=supplied ?? (args.contains("--staivolt-ui") ? UserDefaults(suiteName:"StaivoltUITests")! : .standard)
        if args.contains("--staivolt-ui") && args.contains("--staivolt-reset"){
            try? FileManager.default.removeItem(at:file.url);d.removeObject(forKey:"intro");d.removeObject(forKey:"mode");d.removeObject(forKey:"haptics")
        }
        #else
        let d=supplied ?? .standard
        #endif
        defaults=d;preferredMode=BoardMode(rawValue:d.string(forKey:"mode") ?? "") ?? .graph
        haptics=d.object(forKey:"haptics") as? Bool ?? true;introduced=d.bool(forKey:"intro")
        do{board=try initial ?? file.load()}catch{protected=true;self.error="Your existing board could not be opened and has been protected. No saved data was overwritten."}
    }
    private func transact(_ change:(inout StudyBoard)->Void)->Bool{
        guard !protected else{error="Your existing file is protected. Reopen the app to retry reading it.";return false}
        var candidate=board;change(&candidate);Milestone.award(&candidate)
        do{try file.save(candidate);let added=candidate.earned.subtracting(board.earned);board=candidate;recentAwards=Milestone.allCases.filter{added.contains($0.id)}.map(\.title);if haptics{UIImpactFeedbackGenerator(style:.soft).impactOccurred()};return true}
        catch{self.error="Could not save your board. Your previous data is unchanged.";return false}
    }
    @discardableResult func saveTopic(_ topic:Topic)->Bool{
        guard let title=StudyBoard.text(topic.title,max:70),let subject=StudyBoard.text(topic.subject,max:40) else{error="Enter a valid topic title and subject.";return false}
        var t=topic;t.title=title;t.subject=subject
        guard board.topic(t.id) != nil || board.topics.count<StudyBoard.maxTopics else{error="The board supports up to 36 topics.";return false}
        return transact{if let i=$0.topics.firstIndex(where:{$0.id==t.id}){t.notes=$0.topics[i].notes;$0.topics[i]=t}else{$0.topics.append(t)}}
    }
    @discardableResult func removeTopic(_ id:UUID)->Bool{transact{$0.removeTopic(id)}}
    @discardableResult func addLink(from:UUID,to:UUID)->Bool{
        if let issue=board.validateLink(from:from,to:to){error=issue.localizedDescription;return false}
        return transact{$0.links.append(ThreadLink(from:from,to:to))}
    }
    @discardableResult func removeLink(_ id:UUID)->Bool{transact{$0.links.removeAll{$0.id==id}}}
    @discardableResult func saveNote(_ note:StudyNote,topic id:UUID)->Bool{
        guard let old=board.topic(id),let title=StudyBoard.text(note.title,max:60),let body=StudyBoard.text(note.body,max:1500) else{error="Enter a valid note title and body.";return false}
        guard old.notes.contains(where:{$0.id==note.id}) || old.notes.count<StudyBoard.maxNotes else{error="A topic supports up to 50 study notes.";return false}
        var n=note;n.title=title;n.body=body;n.edited = .now
        return transact{if let i=$0.topics.firstIndex(where:{$0.id==id}){if let j=$0.topics[i].notes.firstIndex(where:{$0.id==n.id}){$0.topics[i].notes[j]=n}else{$0.topics[i].notes.append(n)}}}
    }
    @discardableResult func removeNote(_ note:UUID,topic id:UUID)->Bool{transact{if let i=$0.topics.firstIndex(where:{$0.id==id}){$0.topics[i].notes.removeAll{$0.id==note}}}}
    #if DEBUG
    func examples(){
        guard board.topics.isEmpty else{return}
        let a=Topic(title:"Number systems",subject:"Mathematics",mastered:true),b=Topic(title:"Linear equations",subject:"Algebra"),c=Topic(title:"Functions",subject:"Algebra")
        _=transact{$0.topics=[a,b,c];$0.links=[ThreadLink(from:a.id,to:b.id),ThreadLink(from:b.id,to:c.id)]}
    }
    static func preview()->BoardStore{
        let a=Topic(title:"Number systems",subject:"Mathematics",mastered:true),b=Topic(title:"Linear equations",subject:"Algebra")
        return BoardStore(file:BoardFile(url:FileManager.default.temporaryDirectory.appendingPathComponent("blue-preview-\(UUID()).json")),defaults:UserDefaults(suiteName:"blue-preview-\(UUID())"),initial:StudyBoard(topics:[a,b],links:[ThreadLink(from:a.id,to:b.id)]))
    }
    #endif
}
