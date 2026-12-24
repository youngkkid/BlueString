import SwiftUI

struct TopicDossier:View{
    @EnvironmentObject private var store:BoardStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduce
    let id:UUID
    @State private var edit=false
    @State private var addThread=false
    @State private var deleteTopic=false
    @State private var removeLink:ThreadLink?
    @State private var removeNote:StudyNote?
    @State private var noteRoute:NoteRoute?
    struct NoteRoute:Identifiable{let id=UUID();let note:StudyNote?}
    var body:some View{
        NightPage{
            if let topic=store.board.topic(id){
                Night.code("TOPIC DOSSIER")
                Night.title(topic.title)
                Text(topic.subject).font(.title3).foregroundStyle(Night.muted)
                BeamPanel{
                    HStack{Label(topic.mastered ? "Mastered":store.board.isReady(id) ? "Ready to study":"Prerequisites pending",systemImage:topic.mastered ? "checkmark.seal.fill":"star.circle").font(.headline).foregroundStyle(Night.accent).accessibilityIdentifier("topicStatus");Spacer(minLength:0)}
                    Text("Mastery is your own assessment. You can revise it at any time.").font(.caption).foregroundStyle(Night.muted)
                    Button(topic.mastered ? "Mark unmastered":"Mark mastered"){
                        var changed=topic;changed.mastered.toggle()
                        withAnimation(reduce ? nil:.easeInOut(duration:0.22)){_ = store.saveTopic(changed)}
                    }.buttonStyle(PulseButton()).disabled(store.protected).accessibilityIdentifier("masteryToggle")
                }
                BeamPanel{
                    HStack{Text("Threads").font(.title2.bold());Spacer();Button{addThread=true}label:{Label("Add",systemImage:"plus.circle").frame(minHeight:44)}.disabled(store.protected).accessibilityIdentifier("addLink")}
                    Text("PREREQUISITES").font(.caption.monospaced().bold()).foregroundStyle(Night.blueText)
                    relations(topic:topic,incoming:true)
                    Divider().overlay(Night.blueText.opacity(0.2))
                    Text("DEPENDING ON THIS").font(.caption.monospaced().bold()).foregroundStyle(Night.blueText)
                    relations(topic:topic,incoming:false)
                }
                BeamPanel{
                    Text("Study notes").font(.title2.bold())
                    Button{noteRoute=NoteRoute(note:nil)}label:{Label("New note",systemImage:"plus.circle").frame(minHeight:44)}.disabled(store.protected || topic.notes.count>=StudyBoard.maxNotes).accessibilityIdentifier("newNote")
                    if topic.notes.isEmpty{Text("No notes yet. Capture a question, summary or reminder.").foregroundStyle(Night.muted)}
                    if topic.notes.count>=StudyBoard.maxNotes{Text("50-note limit reached.").font(.caption).foregroundStyle(Night.muted)}
                    ForEach(topic.notes.sorted{$0.edited>$1.edited}){note in
                        VStack(alignment:.leading,spacing:9){
                            Text(note.title).font(.headline)
                            Text(note.body).foregroundStyle(Night.muted).fixedSize(horizontal:false,vertical:true)
                            Text(note.edited,format:.dateTime.month(.abbreviated).day().year().hour().minute()).font(.caption2).foregroundStyle(Night.blueText)
                            HStack{
                                Button("Edit note"){noteRoute=NoteRoute(note:note)}.frame(minHeight:44).accessibilityIdentifier("editNote-\(note.id.uuidString)")
                                Spacer()
                                Button("Delete note",role:.destructive){removeNote=note}.frame(minHeight:44).accessibilityIdentifier("deleteNote-\(note.id.uuidString)")
                            }.buttonStyle(.borderless)
                        }
                        Divider()
                    }
                }
                Button("Delete topic",role:.destructive){deleteTopic=true}.frame(minHeight:44).disabled(store.protected).accessibilityIdentifier("deleteTopic")
            }else{EmptySignal(title:"Topic removed",detail:"Return to the constellation to continue.",icon:"star")}
        }.navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.topBarTrailing){Button("Edit"){edit=true}.disabled(store.protected || store.board.topic(id)==nil).accessibilityIdentifier("editTopic")}}
        .sheet(isPresented:$edit){if let topic=store.board.topic(id){TopicEditor(original:topic)}}
        .sheet(isPresented:$addThread){LinkComposer(anchor:id)}
        .sheet(item:$noteRoute){route in NoteEditor(topicID:id,original:route.note)}
        .confirmationDialog("Delete this topic, all its notes, and connected threads?",isPresented:$deleteTopic,titleVisibility:.visible){Button("Delete topic and connections",role:.destructive){if store.removeTopic(id){dismiss()}}}
        .confirmationDialog("Remove this thread?",isPresented:Binding(get:{removeLink != nil},set:{if !$0{removeLink=nil}}),titleVisibility:.visible){Button("Remove thread",role:.destructive){if let l=removeLink{_=store.removeLink(l.id)};removeLink=nil}}
        .confirmationDialog("Delete this study note?",isPresented:Binding(get:{removeNote != nil},set:{if !$0{removeNote=nil}}),titleVisibility:.visible){Button("Delete note",role:.destructive){if let n=removeNote{_=store.removeNote(n.id,topic:id)};removeNote=nil}}
    }
    @ViewBuilder private func relations(topic:Topic,incoming:Bool)->some View{
        let links=store.board.links.filter{incoming ? $0.to==id:$0.from==id}
        if links.isEmpty{Text(incoming ? "No prerequisites":"No dependent topics").font(.subheadline).foregroundStyle(Night.muted)}
        ForEach(links){link in
            if let linked=store.board.topic(incoming ? link.from:link.to){
                HStack(alignment:.center){
                    NavigationLink{TopicDossier(id:linked.id)}label:{VStack(alignment:.leading,spacing:3){Text(linked.title).font(.headline);Text(linked.mastered ? "Mastered":linked.subject).font(.caption).foregroundStyle(Night.muted)}.frame(minHeight:44)}
                    Spacer(minLength:4)
                    Button{removeLink=link}label:{Image(systemName:"minus.circle").frame(width:44,height:44)}.buttonStyle(.borderless).accessibilityLabel("Remove thread to \(linked.title)").accessibilityIdentifier("removeLink-\(link.id.uuidString)")
                }
            }
        }
    }
}
struct TopicEditor:View{
    @EnvironmentObject private var store:BoardStore
    @Environment(\.dismiss) private var dismiss
    enum Field:Hashable{case title,subject}
    @FocusState private var focus:Field?
    let original:Topic?
    @State private var title:String
    @State private var subject:String
    @State private var attempted=false
    @State private var discard=false
    init(original:Topic?){self.original=original;_title=State(initialValue:original?.title ?? "");_subject=State(initialValue:original?.subject ?? "")}
    var dirty:Bool{title != (original?.title ?? "") || subject != (original?.subject ?? "")}
    var valid:Bool{StudyBoard.text(title,max:70) != nil && StudyBoard.text(subject,max:40) != nil}
    var body:some View{
        NavigationStack{
            NightPage{
                Night.title(original == nil ? "Plant a star":"Rename the star")
                BeamPanel{
                    Text("Topic title").font(.headline)
                    TextField("e.g. Linear equations",text:$title).textFieldStyle(.roundedBorder).focused($focus,equals:.title).submitLabel(.next).onSubmit{focus = .subject}.accessibilityLabel("Topic title").accessibilityIdentifier("topicTitle")
                    Text("Subject").font(.headline)
                    TextField("e.g. Algebra",text:$subject).textFieldStyle(.roundedBorder).focused($focus,equals:.subject).submitLabel(.done).onSubmit{focus=nil}.accessibilityLabel("Subject").accessibilityIdentifier("topicSubject")
                    Button("Done typing"){focus=nil}.frame(minHeight:44)
                    if attempted && !valid{Text("Enter a title (1–70 characters) and subject (1–40 characters).").foregroundStyle(Night.error).accessibilityIdentifier("topicError")}
                }
                Button("Save topic"){save()}.buttonStyle(PulseButton())
            }.navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.cancellationAction){Button("Cancel"){if dirty{discard=true}else{dismiss()}}};ToolbarItem(placement:.confirmationAction){Button("Save"){save()}.accessibilityIdentifier("saveTopic")}}
        }.interactiveDismissDisabled(dirty).confirmationDialog("Discard unsaved topic?",isPresented:$discard,titleVisibility:.visible){Button("Discard",role:.destructive){dismiss()}}
    }
    private func save(){attempted=true;guard let t=StudyBoard.text(title,max:70),let s=StudyBoard.text(subject,max:40) else{return};var result=original ?? Topic(title:t,subject:s);result.title=t;result.subject=s;if store.saveTopic(result){dismiss()}}
}
struct LinkComposer:View{
    @EnvironmentObject private var store:BoardStore
    @Environment(\.dismiss) private var dismiss
    let anchor:UUID
    @State private var from:UUID?
    @State private var to:UUID?
    @State private var attempted=false
    @State private var discard=false
    private var issue:LinkIssue?{guard let from,let to else{return .missing};return store.board.validateLink(from:from,to:to)}
    private var dirty:Bool{from != nil || to != anchor}
    var body:some View{
        NavigationStack{
            NightPage{
                Night.code("DIRECTION MATTERS")
                Night.title("Tie a thread")
                Text("Choose the concept that should come first, then the topic it supports.").foregroundStyle(Night.muted)
                BeamPanel{
                    Picker("Prerequisite",selection:$from){Text("Choose topic").tag(UUID?.none);ForEach(store.board.sorted){Text("\($0.title) · \($0.subject)").tag(Optional($0.id))}}.accessibilityIdentifier("linkFrom")
                    HStack{Spacer();Image(systemName:"arrow.down").font(.title2).foregroundStyle(Night.accent);Spacer()}
                    Picker("Dependent",selection:$to){Text("Choose topic").tag(UUID?.none);ForEach(store.board.sorted){Text("\($0.title) · \($0.subject)").tag(Optional($0.id))}}.accessibilityIdentifier("linkTo")
                    if attempted,let issue{Text(issue.localizedDescription).foregroundStyle(Night.error).accessibilityIdentifier("linkError")}
                }
                if store.board.topics.count<2{EmptySignal(title:"One more star needed",detail:"Create another topic on the board before connecting two concepts.",icon:"link")}
                Button("Connect topics"){save()}.buttonStyle(PulseButton())
                Text("Self-links, duplicate threads and circular prerequisites are rejected. You can remove a thread from either topic dossier.").font(.caption).foregroundStyle(Night.muted)
            }.navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.cancellationAction){Button("Cancel"){if dirty{discard=true}else{dismiss()}}};ToolbarItem(placement:.confirmationAction){Button("Save"){save()}.accessibilityIdentifier("saveLink")}}
              .onAppear{if to==nil{to=anchor}}
        }.interactiveDismissDisabled(dirty).confirmationDialog("Discard unsaved thread?",isPresented:$discard,titleVisibility:.visible){Button("Discard",role:.destructive){dismiss()}}
    }
    private func save(){attempted=true;guard issue==nil,let from,let to else{return};if store.addLink(from:from,to:to){dismiss()}}
}
struct NoteEditor:View{
    @EnvironmentObject private var store:BoardStore
    @Environment(\.dismiss) private var dismiss
    enum Focus:Hashable{case title,body}
    @FocusState private var focus:Focus?
    let topicID:UUID
    let original:StudyNote?
    @State private var title:String
    @State private var bodyText:String
    @State private var attempted=false
    @State private var discard=false
    init(topicID:UUID,original:StudyNote?){self.topicID=topicID;self.original=original;_title=State(initialValue:original?.title ?? "");_bodyText=State(initialValue:original?.body ?? "")}
    var dirty:Bool{title != (original?.title ?? "") || bodyText != (original?.body ?? "")}
    var valid:Bool{StudyBoard.text(title,max:60) != nil && StudyBoard.text(bodyText,max:1500) != nil}
    var body:some View{
        NavigationStack{
            NightPage{
                Night.title(original == nil ? "Capture a thought":"Refine the thought")
                BeamPanel{
                    Text("Note title").font(.headline);TextField("A key idea",text:$title).textFieldStyle(.roundedBorder).focused($focus,equals:.title).submitLabel(.next).onSubmit{focus = .body}.accessibilityLabel("Note title").accessibilityIdentifier("noteTitle")
                    HStack{Text("Study note").font(.headline);Spacer(minLength:0);Button("Done typing"){focus=nil}.frame(minHeight:44)}
                    TextField("What did you learn?",text:$bodyText,axis:.vertical).lineLimit(4...9).textFieldStyle(.roundedBorder).focused($focus,equals:.body).accessibilityLabel("Study note").accessibilityIdentifier("noteBody")
                    Text("\(bodyText.count) / 1500 characters").font(.caption.monospacedDigit()).foregroundStyle(Night.muted)
                    if attempted && !valid{Text("Enter a title (1–60 characters) and note (1–1500 characters).").foregroundStyle(Night.error).accessibilityIdentifier("noteError")}
                }
                Button("Save note"){save()}.buttonStyle(PulseButton())
            }.navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.cancellationAction){Button("Cancel"){if dirty{discard=true}else{dismiss()}}};ToolbarItem(placement:.confirmationAction){Button("Save"){save()}.accessibilityIdentifier("saveNote")}}
        }.interactiveDismissDisabled(dirty).confirmationDialog("Discard unsaved note?",isPresented:$discard,titleVisibility:.visible){Button("Discard",role:.destructive){dismiss()}}
    }
    private func save(){attempted=true;guard let t=StudyBoard.text(title,max:60),let b=StudyBoard.text(bodyText,max:1500) else{return};var n=original ?? StudyNote(title:t,body:b);n.title=t;n.body=b;if store.saveNote(n,topic:topicID){dismiss()}}
}
#if DEBUG
#Preview("Dossier"){let studio=BoardStore.preview();NavigationStack{TopicDossier(id:studio.board.topics[0].id)}.environmentObject(studio).preferredColorScheme(.dark)}
#Preview("Topic editor"){TopicEditor(original:nil).environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#Preview("Link composer"){LinkComposer(anchor:UUID()).environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#Preview("Note editor"){NoteEditor(topicID:UUID(),original:nil).environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#endif
