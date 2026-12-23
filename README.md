# BlueString
A private study constellation for iPhone, written in native SwiftUI and MVVM. Minimum iOS 18.0. Open BlueString.xcodeproj, choose BlueString scheme and a compatible simulator, and Run (Cmd-R). On physical iPhone configure your signing team; no distribution or upload has been made. Bundle ID: com.lapismandolin.bluestring.

Create topics with titles and subjects; use Map for a directed constellation with tappable stars and List for detailed counts and accessible navigation. In a topic dossier add prerequisite → dependent threads. Duplicates, self-links and cycles are rejected. The Study Route planner lists actual prerequisites once in dependency order, followed by your target. Ready topics have all immediate prerequisites mastered; clusters are undirected connected components, including isolated stars. Mastery is your own assessment, not an external learning score. Add/edit/delete study notes, update mastery and earn genuine milestones. Deletion confirmation explains related records removed.

Data is stored in atomic local JSON in Application Support; invalid/corrupt data is protected rather than overwritten. UserDefaults stores view preference, haptics and onboarding only. No account, network or third-party SDK. Debug-only onboarding examples and isolated test storage are absent in Release. The app icon is original AI-designed local vector artwork, opaque 1024 px.

See SPEC.md for rules, QA.md for actual test results and limitations, and ICON_PROMPT.md for the icon design brief.
