import SwiftUI

struct ConstellationScreen:View{
    @EnvironmentObject private var store:BoardStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var creating=false
    @State private var showAward=false
    var body:some View{
        NavigationStack{
            NightPage{
                HStack{Night.code("STAIVOLT / BOARD");Spacer(minLength:4);NavigationLink{MilestoneScreen()}label:{Image(systemName:"rosette").font(.title2).frame(width:44,height:44)}.accessibilityLabel("Achievements");NavigationLink{StaivoltPreferences()}label:{Image(systemName:"gearshape").font(.title2).frame(width:44,height:44)}.accessibilityLabel("Settings")}
                Night.title("Your constellation")
                Text("A map of concepts and the paths between them.").foregroundStyle(Night.muted)
                if store.protected{EmptySignal(title:"Saved board protected",detail:"The existing file could not be read. Reopen to retry. New changes are disabled.",icon:"lock")}
                metricPanel
                Button{creating=true}label:{Label("New topic",systemImage:"plus.circle")}.buttonStyle(PulseButton()).disabled(store.protected || store.board.topics.count>=StudyBoard.maxTopics).accessibilityIdentifier("newTopic")
                if store.board.topics.count>=StudyBoard.maxTopics{Text("36-topic limit reached. Delete a topic to create another.").font(.caption).foregroundStyle(Night.muted)}
                NavigationLink{RoutePlanner()}label:{Label("Study route planner",systemImage:"arrow.triangle.branch").font(.headline).frame(minHeight:44)}.accessibilityIdentifier("openPlanner")
                Picker("Board view",selection:$store.preferredMode){ForEach(BoardMode.allCases){Text($0.rawValue).tag($0)}}.pickerStyle(.segmented).accessibilityIdentifier("boardMode")
                if store.board.topics.isEmpty{EmptySignal(title:"A quiet sky",detail:"Create your first topic, then link another concept as its prerequisite.",icon:"sparkle")}
                else if store.preferredMode == .graph && !typeSize.isAccessibilitySize{StringMap(board:store.board)}
                else{
                    if typeSize.isAccessibilitySize && store.preferredMode == .graph{Text("List view for larger text. All topics remain available.").font(.caption).foregroundStyle(Night.muted)}
                    ForEach(store.board.sorted){topic in NavigationLink{TopicDossier(id:topic.id)}label:{TopicRow(topic:topic,board:store.board)}.buttonStyle(.plain).accessibilityIdentifier("topic-\(topic.id.uuidString)")}
                }
                if !store.recentAwards.isEmpty{
                    BeamPanel{Label("New milestone",systemImage:"sparkles").font(.headline).foregroundStyle(Night.accent);Text(store.recentAwards.joined(separator:", "));Button("Dismiss"){store.recentAwards=[]}.frame(minHeight:44)}
                }
            }.toolbar(.hidden,for:.navigationBar).sheet(isPresented:$creating){TopicEditor(original:nil)}
        }
    }
    private var metricPanel:some View{
        BeamPanel{
            Night.code("LIVE BOARD")
            ViewThatFits(in:.horizontal){
                HStack(alignment:.top,spacing:12){metrics}
                VStack(alignment:.leading,spacing:10){metrics}
            }
            ProgressView(value:store.board.mastery).tint(Night.blueText)
            Text("\(store.board.mastered) of \(store.board.topics.count) topics mastered").font(.caption).foregroundStyle(Night.muted).accessibilityIdentifier("boardProgress")
        }
    }
    @ViewBuilder private var metrics:some View{
        VStack(alignment:.leading){Text("\(store.board.topics.count)").font(.title.monospacedDigit().bold()).accessibilityIdentifier("topicCount");Text("Topics").font(.caption).foregroundStyle(Night.muted)}
        Spacer(minLength:2)
        VStack(alignment:.leading){Text("\(store.board.links.count)").font(.title.monospacedDigit().bold()).accessibilityIdentifier("linkCount");Text("Threads").font(.caption).foregroundStyle(Night.muted)}
        Spacer(minLength:2)
        VStack(alignment:.leading){Text("\(store.board.clusters)").font(.title.monospacedDigit().bold()).accessibilityIdentifier("clusterCount");Text("Clusters").font(.caption).foregroundStyle(Night.muted)}
    }
}
struct TopicRow:View{
    let topic:Topic,board:StudyBoard
    var body:some View{
        BeamPanel{
            HStack(alignment:.top){
                Image(systemName:topic.mastered ? "checkmark.seal.fill":"star.circle").font(.title2).foregroundStyle(Night.accent).accessibilityHidden(true)
                VStack(alignment:.leading,spacing:4){Text(topic.title).font(.headline).foregroundStyle(Night.text);Text(topic.subject).font(.subheadline).foregroundStyle(Night.muted)}
                Spacer(minLength:0);Image(systemName:"chevron.right").foregroundStyle(Night.blueText).accessibilityHidden(true)
            }
            Text("\(board.incoming(topic.id).count) prerequisites · \(board.outgoing(topic.id).count) dependents · \(topic.mastered ? "Mastered":board.isReady(topic.id) ? "Ready":"Waiting")").font(.caption).foregroundStyle(Night.muted)
        }.accessibilityElement(children:.combine)
    }
}
struct StringMap:View{
    let board:StudyBoard
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var mapWidth:CGFloat=0
    var cols:Int{mapWidth>=540 ? 3:2}
    let rowHeight:CGFloat=116
    private var rows:Int{max(1,(board.topics.count+cols-1)/cols)}
    var body:some View{
        VStack(alignment:.leading,spacing:8){
            Night.code("PREREQUISITE → DEPENDENT")
            GeometryReader{geo in
                let width=max(160,geo.size.width)
                let tileW=max(68,(width-42)/CGFloat(cols))
                let topics=board.sorted
                ZStack(alignment:.topLeading){
                    RoundedRectangle(cornerRadius:18).fill(Night.panel.opacity(0.65))
                    Canvas{context,_ in
                        for link in board.links{
                            guard let i=topics.firstIndex(where:{$0.id==link.from}),let j=topics.firstIndex(where:{$0.id==link.to}) else{continue}
                            let a=spot(i,width),b=spot(j,width)
                            let dx=b.x-a.x,dy=b.y-a.y,len=max(1,hypot(dx,dy))
                            let ux=dx/len,uy=dy/len
                            let tx=min((tileW/2+3)/max(abs(ux),0.0001),39/max(abs(uy),0.0001))
                            let start=CGPoint(x:a.x+ux*tx,y:a.y+uy*tx),end=CGPoint(x:b.x-ux*tx,y:b.y-uy*tx)
                            var path=Path();path.move(to:start);path.addLine(to:end)
                            context.stroke(path,with:.color(Night.blueText.opacity(0.8)),style:StrokeStyle(lineWidth:2,lineCap:.round))
                            var arrow=Path();arrow.move(to:end);arrow.addLine(to:CGPoint(x:end.x-ux*8-uy*4,y:end.y-uy*8+ux*4));arrow.move(to:end);arrow.addLine(to:CGPoint(x:end.x-ux*8+uy*4,y:end.y-uy*8-ux*4))
                            context.stroke(arrow,with:.color(Night.blueText),lineWidth:2)
                        }
                    }.accessibilityHidden(true)
                    ForEach(Array(topics.enumerated()),id:\.element.id){i,topic in
                        NavigationLink{TopicDossier(id:topic.id)}label:{
                            VStack(spacing:4){Image(systemName:topic.mastered ? "checkmark.circle.fill":"star.circle").font(.headline);Text(topic.title).font(.caption.bold()).lineLimit(2).multilineTextAlignment(.center);Text(topic.mastered ? "Mastered":board.isReady(topic.id) ? "Ready":"Waiting").font(.caption2).lineLimit(1)}
                                .foregroundStyle(topic.mastered ? Night.accent:Night.text).padding(6).frame(width:tileW,height:76)
                                .background(Night.panel,in:RoundedRectangle(cornerRadius:13)).overlay{RoundedRectangle(cornerRadius:13).stroke(topic.mastered ? Night.accent:Night.blueText.opacity(0.65),lineWidth:1)}
                        }.buttonStyle(.plain).position(spot(i,width)).accessibilityLabel("\(topic.title), \(topic.subject), \(topic.mastered ? "mastered":board.isReady(topic.id) ? "ready":"waiting"), \(board.incoming(topic.id).count) prerequisites").accessibilityIdentifier("topic-\(topic.id.uuidString)")
                    }
                }
            }.frame(height:CGFloat(rows)*rowHeight).onGeometryChange(for:CGFloat.self,of:{$0.size.width},action:{mapWidth=$0}).clipShape(RoundedRectangle(cornerRadius:18))
            Text("Tap any star to edit its topic. Use List for full titles and counts.").font(.caption).foregroundStyle(Night.muted)
        }
    }
    private func spot(_ index:Int,_ width:CGFloat)->CGPoint{CGPoint(x:(CGFloat(index%cols)+0.5)*width/CGFloat(cols),y:(CGFloat(index/cols)+0.5)*rowHeight)}
}
struct RoutePlanner:View{
    @EnvironmentObject private var store:BoardStore
    @State private var selected:UUID?
    var body:some View{
        NightPage{
            Night.code("PATH FINDER")
            Night.title("Study route")
            Text("Prerequisites appear before the target, with shared topics listed once.").foregroundStyle(Night.muted)
            if store.board.topics.isEmpty{EmptySignal(title:"No route yet",detail:"Create topics on the board first.",icon:"arrow.triangle.branch")}
            else{
                BeamPanel{
                    Picker("Target topic",selection:$selected){Text("Choose a topic").tag(UUID?.none);ForEach(store.board.sorted){Text("\($0.title) · \($0.subject)").tag(Optional($0.id))}}.accessibilityIdentifier("routeTarget")
                    if let selected,store.board.topic(selected) != nil{
                        let route=store.board.route(to:selected)
                        let mastered=route.filter(\.mastered).count
                        Text("\(mastered) / \(route.count) mastered on route").font(.headline).accessibilityIdentifier("routeProgress")
                        ProgressView(value:Double(mastered),total:Double(max(1,route.count))).tint(Night.blueText)
                        ForEach(Array(route.enumerated()),id:\.element.id){i,t in
                            NavigationLink{TopicDossier(id:t.id)}label:{
                                HStack(alignment:.top,spacing:12){Text(String(format:"%02d",i+1)).font(.caption.monospaced().bold()).foregroundStyle(Night.accent);VStack(alignment:.leading){Text(t.title).font(.headline);Text(t.mastered ? "Mastered":store.board.isReady(t.id) ? "Ready to study":"Prerequisites pending").font(.caption).foregroundStyle(Night.muted)};Spacer(minLength:0);Image(systemName:t.mastered ? "checkmark.circle.fill":"circle").foregroundStyle(Night.accent)}
                                .padding(.vertical,8).frame(minHeight:44)
                            }.accessibilityIdentifier("routeStep-\(i)")
                        }
                    }else{Text("Select a target to see the route.").foregroundStyle(Night.muted)}
                }
                BeamPanel{
                    Text("Ready across the board").font(.title2.bold())
                    if store.board.ready.isEmpty{Text("No unmastered topic has all prerequisites completed.").foregroundStyle(Night.muted)}
                    ForEach(store.board.ready){t in NavigationLink{TopicDossier(id:t.id)}label:{Label(t.title,systemImage:"arrow.right.circle").frame(minHeight:44)}.accessibilityIdentifier("ready-\(t.id.uuidString)")}
                }
            }
        }.navigationBarTitleDisplayMode(.inline).onChange(of:store.board){_,new in if let selected,new.topic(selected)==nil{self.selected=nil}}
    }
}
#if DEBUG
#Preview("Board"){ConstellationScreen().environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#Preview("Route"){NavigationStack{RoutePlanner()}.environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#endif
