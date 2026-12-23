import SwiftUI
enum Night{
    static let background=Color(red:0.067,green:0.106,blue:0.212)
    static let panel=Color(red:0.125,green:0.165,blue:0.294)
    static let cyan=Color(red:0.424,green:0.914,blue:0.957)
    static let violet=Color(red:0.655,green:0.718,blue:0.988)
    static let text=Color(red:0.957,green:0.969,blue:1)
    static let muted=Color(red:0.714,green:0.77,blue:0.902)
    static let error=Color(red:1,green:0.608,blue:0.62)
    static func title(_ text:String)->some View{Text(text).font(.system(.largeTitle,design:.rounded,weight:.bold)).foregroundStyle(Night.text).fixedSize(horizontal:false,vertical:true)}
    static func code(_ text:String)->some View{Text(text).font(.caption.monospaced().weight(.semibold)).tracking(1).foregroundStyle(cyan)}
}
struct NightPage<Content:View>:View{
    @ViewBuilder var content:Content
    var body:some View{ScrollView{VStack(alignment:.leading,spacing:22){content}.padding(20).frame(maxWidth:720).frame(maxWidth:.infinity)}.scrollDismissesKeyboard(.interactively).background(Night.background)}
}
struct BeamPanel<Content:View>:View{
    @ViewBuilder var content:Content
    var body:some View{VStack(alignment:.leading,spacing:13){content}.frame(maxWidth:.infinity,alignment:.leading).padding(16).background(Night.panel,in:RoundedRectangle(cornerRadius:16)).overlay{RoundedRectangle(cornerRadius:16).stroke(Night.violet.opacity(0.18),lineWidth:1)}}
}
struct PulseButton:ButtonStyle{
    func makeBody(configuration:Configuration)->some View{configuration.label.font(.headline).multilineTextAlignment(.center).foregroundStyle(Night.background).frame(maxWidth:.infinity,minHeight:48).padding(.horizontal,12).background(Night.cyan,in:RoundedRectangle(cornerRadius:12)).opacity(configuration.isPressed ? 0.75:1)}
}
struct EmptySignal:View{
    let title:String,detail:String,icon:String
    var body:some View{BeamPanel{Image(systemName:icon).font(.system(size:30,weight:.semibold)).foregroundStyle(Night.cyan);Text(title).font(.title2.bold());Text(detail).foregroundStyle(Night.muted)}}
}
struct ConstellationMark:View{
    var body:some View{
        Canvas{context,size in
            let spots=[CGPoint(x:size.width*0.15,y:size.height*0.6),CGPoint(x:size.width*0.40,y:size.height*0.24),CGPoint(x:size.width*0.65,y:size.height*0.70),CGPoint(x:size.width*0.86,y:size.height*0.37)]
            for (a,b) in [(0,1),(1,2),(2,3),(0,2)]{var p=Path();p.move(to:spots[a]);p.addLine(to:spots[b]);context.stroke(p,with:.color(Night.cyan.opacity(0.75)),lineWidth:3)}
            for (i,p) in spots.enumerated(){let r:CGFloat=i==2 ? 11:7;context.fill(Path(ellipseIn:CGRect(x:p.x-r,y:p.y-r,width:r*2,height:r*2)),with:.color(i==2 ? Night.text:Night.cyan));context.stroke(Path(ellipseIn:CGRect(x:p.x-r-6,y:p.y-r-6,width:(r+6)*2,height:(r+6)*2)),with:.color(Night.violet.opacity(0.55)),lineWidth:1)}
        }.frame(height:130).accessibilityHidden(true)
    }
}
struct BlueSplash:View{
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var active=false
    var body:some View{VStack(spacing:18){ConstellationMark().frame(width:220).scaleEffect(active || reduce ? 1:0.85).opacity(active || reduce ? 1:0.45);Night.title("Blue String");Night.code("CONNECT WHAT YOU KNOW")}.frame(maxWidth:.infinity,maxHeight:.infinity).background(Night.background.ignoresSafeArea()).onAppear{withAnimation(reduce ? nil:.easeOut(duration:0.4)){active=true}}}
}
struct BlueIntro:View{
    @EnvironmentObject private var store:BoardStore
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var page=0
    var body:some View{
        NightPage{
            Night.code("STUDY CONSTELLATION · 0\(page+1)/02")
            ConstellationMark().padding(.vertical,24)
            Night.title(page==0 ? "Ideas become a map." : "Follow a useful route.")
            Text(page==0 ? "Make a star for each topic you are learning. Connect the concepts that depend on each other." : "Pick a topic and see its prerequisites in order. Record your own notes and mark concepts you have mastered. Your board never leaves this device.").font(.title3).foregroundStyle(Night.muted)
            if page==0{Button("Next"){withAnimation(reduce ? nil:.easeInOut){page=1}}.buttonStyle(PulseButton()).accessibilityIdentifier("introNext")}
            else{
                Button("Begin constellation"){store.introduced=true}.buttonStyle(PulseButton()).accessibilityIdentifier("introBegin")
                #if DEBUG
                Button("Explore examples"){store.examples();store.introduced=true}.frame(maxWidth:.infinity,minHeight:44)
                #endif
                Button("Back"){page=0}.frame(minHeight:44)
            }
        }
    }
}
#if DEBUG
#Preview("Intro"){BlueIntro().environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#Preview("Mark"){ConstellationMark().background(Night.background)}
#endif
