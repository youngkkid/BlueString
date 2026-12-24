import SwiftUI
@main struct StaivoltApp:App{
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store=BoardStore()
    @State private var splash=true
    @Environment(\.accessibilityReduceMotion) private var reduce
    var body:some Scene{
        WindowGroup{
            ZStack{
                if store.introduced{ConstellationScreen()}else{StaivoltIntro()}
                if splash{StaivoltSplash().transition(.opacity).zIndex(1)}
            }.environmentObject(store)
                .environment(\.locale,Locale(identifier:"en_US"))
                .preferredColorScheme(.dark)
                .tint(Night.accent)
                .task{if !reduce{try? await Task.sleep(for:.milliseconds(500))};withAnimation(reduce ? nil:.easeOut(duration:0.2)){splash=false}}
                .alert("Staivolt",isPresented:Binding(get:{store.error != nil},set:{if !$0{store.error=nil}})){Button("OK"){store.error=nil}}message:{Text(store.error ?? "")}
        }
    }
}
