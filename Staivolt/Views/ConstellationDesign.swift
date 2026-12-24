import SwiftUI
enum Night{
    static let background = color(StaivoltMonogram.background)
    static let panel = color(0x213D4E)
    static let accent = color(StaivoltMonogram.green)
    static let blueText = color(0x75BEFF)
    static let text = color(0xF2F7FB)
    static let muted = color(0xBED2DE)
    static let error = color(0xFFAAA7)

    static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255,
              green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }
    static func title(_ text:String)->some View{Text(text).font(.system(.largeTitle,design:.rounded,weight:.bold)).foregroundStyle(Night.text).fixedSize(horizontal:false,vertical:true)}
    static func code(_ text:String)->some View{Text(text).font(.caption.monospaced().weight(.semibold)).tracking(1).foregroundStyle(accent)}
}
struct NightPage<Content:View>:View{
    @ViewBuilder var content:Content
    var body:some View{ScrollView{VStack(alignment:.leading,spacing:22){content}.padding(20).frame(maxWidth:720).frame(maxWidth:.infinity)}.scrollDismissesKeyboard(.interactively).background(Night.background)}
}
struct BeamPanel<Content:View>:View{
    @ViewBuilder var content:Content
    var body:some View{VStack(alignment:.leading,spacing:13){content}.frame(maxWidth:.infinity,alignment:.leading).padding(16).background(Night.panel,in:RoundedRectangle(cornerRadius:16)).overlay{RoundedRectangle(cornerRadius:16).stroke(Night.blueText.opacity(0.18),lineWidth:1)}}
}
struct PulseButton:ButtonStyle{
    func makeBody(configuration:Configuration)->some View{configuration.label.font(.headline).multilineTextAlignment(.center).foregroundStyle(Night.background).frame(maxWidth:.infinity,minHeight:48).padding(.horizontal,12).background(Night.accent,in:RoundedRectangle(cornerRadius:12)).opacity(configuration.isPressed ? 0.75:1)}
}
struct EmptySignal:View{
    let title:String,detail:String,icon:String
    var body:some View{BeamPanel{Image(systemName:icon).font(.system(size:30,weight:.semibold)).foregroundStyle(Night.accent);Text(title).font(.title2.bold());Text(detail).foregroundStyle(Night.muted)}}
}
struct ConstellationMark:View{
    var body:some View{
        Canvas{context,size in
            let spots=[CGPoint(x:size.width*0.15,y:size.height*0.6),CGPoint(x:size.width*0.40,y:size.height*0.24),CGPoint(x:size.width*0.65,y:size.height*0.70),CGPoint(x:size.width*0.86,y:size.height*0.37)]
            for (a,b) in [(0,1),(1,2),(2,3),(0,2)]{var p=Path();p.move(to:spots[a]);p.addLine(to:spots[b]);context.stroke(p,with:.color(Night.blueText.opacity(0.8)),lineWidth:3)}
            for (i,p) in spots.enumerated(){let r:CGFloat=i==2 ? 11:7;context.fill(Path(ellipseIn:CGRect(x:p.x-r,y:p.y-r,width:r*2,height:r*2)),with:.color(i==2 ? Night.text:Night.accent));context.stroke(Path(ellipseIn:CGRect(x:p.x-r-6,y:p.y-r-6,width:(r+6)*2,height:(r+6)*2)),with:.color(Night.blueText.opacity(0.55)),lineWidth:1)}
        }.frame(height:130).accessibilityHidden(true)
    }
}
enum StaivoltMonogram {
    static let background: UInt32 = 0x192B38
    static let green: UInt32 = 0x2DEB16
    static let blue: UInt32 = 0x2788F2
    static let blend: UInt32 = 0x35E3B3
    static let start = CGPoint(x: 71, y: 25)
    static let end = CGPoint(x: 29, y: 75)
    static let strokeWidth: CGFloat = 13
    static let terminalRadius: CGFloat = 8.25
    static let insetRadius: CGFloat = 2.8

    static let route: CGPath = {
        let path = CGMutablePath()
        path.move(to: start)
        path.addCurve(to: CGPoint(x: 51, y: 17), control1: CGPoint(x: 66, y: 20), control2: CGPoint(x: 59, y: 17))
        path.addCurve(to: CGPoint(x: 28, y: 34), control1: CGPoint(x: 38, y: 17), control2: CGPoint(x: 28, y: 24))
        path.addCurve(to: CGPoint(x: 51, y: 50), control1: CGPoint(x: 28, y: 45), control2: CGPoint(x: 40, y: 48))
        path.addCurve(to: CGPoint(x: 72, y: 66), control1: CGPoint(x: 62, y: 52), control2: CGPoint(x: 72, y: 56))
        path.addCurve(to: CGPoint(x: 49, y: 83), control1: CGPoint(x: 72, y: 76), control2: CGPoint(x: 62, y: 83))
        path.addCurve(to: end, control1: CGPoint(x: 41, y: 83), control2: CGPoint(x: 34, y: 80))
        return path
    }()
}

struct StaivoltMark: View {
    var body: some View {
        Canvas { context, size in
            let mark = StaivoltMonogram.self
            let scale = min(size.width, size.height) / 100
            let transform = CGAffineTransform(
                a: scale, b: 0, c: 0, d: scale,
                tx: (size.width - 100 * scale) / 2, ty: (size.height - 100 * scale) / 2
            )
            let shading = GraphicsContext.Shading.linearGradient(
                Gradient(stops: [
                    .init(color: Night.accent, location: 0),
                    .init(color: Night.color(mark.blend), location: 0.52),
                    .init(color: Night.color(mark.blue), location: 1),
                ]),
                startPoint: CGPoint(x: 50, y: 15).applying(transform),
                endPoint: CGPoint(x: 50, y: 85).applying(transform)
            )
            func terminal(_ point: CGPoint, radius: CGFloat) -> Path {
                let bounds = CGRect(x: point.x - radius, y: point.y - radius,
                                    width: radius * 2, height: radius * 2)
                return Path(ellipseIn: bounds.applying(transform))
            }

            context.stroke(Path(mark.route).applying(transform), with: shading,
                           style: StrokeStyle(lineWidth: mark.strokeWidth * scale, lineCap: .round, lineJoin: .round))
            for point in [mark.start, mark.end] {
                context.fill(terminal(point, radius: mark.terminalRadius), with: shading)
                context.fill(terminal(point, radius: mark.insetRadius), with: .color(Night.background))
            }
        }
        .accessibilityHidden(true)
    }
}

struct StaivoltSplash:View{
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var active=false
    var body:some View{VStack(spacing:18){StaivoltMark().frame(width:148,height:148).scaleEffect(active || reduce ? 1:0.85).opacity(active || reduce ? 1:0.45);Night.title("Staivolt");Night.code("CONNECT WHAT YOU KNOW")}.frame(maxWidth:.infinity,maxHeight:.infinity).background(Night.background.ignoresSafeArea()).onAppear{withAnimation(reduce ? nil:.easeOut(duration:0.4)){active=true}}}
}
struct StaivoltIntro:View{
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
#Preview("Intro"){StaivoltIntro().environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#Preview("Mark"){ConstellationMark().background(Night.background)}
#endif
