import SwiftUI
struct MilestoneScreen:View{
    @EnvironmentObject private var store:BoardStore
    var body:some View{
        NightPage{
            Night.code("REAL PROGRESS")
            Night.title("Milestones")
            Text("Mark actual learning actions. Earned milestones remain even if you revise the board.").foregroundStyle(Night.muted)
            ForEach(Milestone.allCases){badge in
                let earned=store.board.earned.contains(badge.id)
                BeamPanel{
                    HStack(alignment:.top,spacing:14){
                        Image(systemName:badge.icon).font(.title).foregroundStyle(earned ? Night.background:Night.violet).frame(width:54,height:54).background(earned ? Night.cyan:Night.background,in:RoundedRectangle(cornerRadius:12)).accessibilityHidden(true)
                        VStack(alignment:.leading,spacing:6){Text(badge.title).font(.title3.bold());Text(badge.hint).font(.subheadline).foregroundStyle(Night.muted);Text(earned ? "Earned":"\(badge.progress(store.board)) / \(badge.goal)").font(.caption.bold()).foregroundStyle(Night.cyan).accessibilityIdentifier("milestone-\(badge.id)")}
                        Spacer(minLength:0)
                    }
                    ProgressView(value:Double(badge.progress(store.board)),total:Double(badge.goal)).tint(Night.cyan)
                }
            }
        }.navigationBarTitleDisplayMode(.inline)
    }
}
struct BluePreferences:View{
    @EnvironmentObject private var store:BoardStore
    var body:some View{
        NightPage{
            Night.code("YOUR WORKSPACE")
            Night.title("Settings")
            BeamPanel{
                Text("Board view").font(.title2.bold())
                Picker("Preferred board view",selection:$store.preferredMode){ForEach(BoardMode.allCases){Text($0.rawValue).tag($0)}}.pickerStyle(.segmented).accessibilityIdentifier("preferredMode")
                Text("Large accessibility text always uses the list so no topic is hidden.").font(.caption).foregroundStyle(Night.muted)
            }
            BeamPanel{Toggle("Haptic feedback",isOn:$store.haptics).accessibilityIdentifier("haptics");Text("Tactile feedback after successful changes.").font(.caption).foregroundStyle(Night.muted)}
            BeamPanel{Text("Your data stays yours").font(.title2.bold());Text("Topics, threads, notes and milestones are saved privately on this device. No account or internet required.").foregroundStyle(Night.muted)}
            Text("BlueString · Version 1.0").font(.footnote).foregroundStyle(Night.muted)
        }.navigationBarTitleDisplayMode(.inline)
    }
}
#if DEBUG
#Preview("Milestones"){MilestoneScreen().environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#Preview("Settings"){BluePreferences().environmentObject(BoardStore.preview()).preferredColorScheme(.dark)}
#endif
