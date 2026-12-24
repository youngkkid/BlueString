# Staivolt — a private study constellation
## Product
Bundle com.lapismandolin.bluestring; display Staivolt; iOS 18+; English; offline. For learners mapping concepts and choosing a sensible study order, no AI-generated content, app-data network access, account, purchases, teaching claims or notifications. Only the optional user-selected online privacy policy uses the web; bundled offline reading is available. Create topics, connect prerequisites, inspect the map or accessible list, choose a target and see its actual prerequisite order, add study notes, mark topics mastered.
## Screen map
| Screen | Content/actions | Empty and error |
|---|---|---|
| Constellation | live directed graph, graph/list switch, topic creation, open planner, awards/settings, board counts | empty prompt; graph unavailable at accessibility Dynamic Type falls back to interactive list |
| Topic dossier | title, category, mastery status, incoming/outgoing relations, notes, edit/delete, add/remove links and notes | empty relations/notes; if deleted return to board |
| Topic editor | title, subject; create/edit with validation and explicit Save/Cancel/discard | whitespace/length and max topics rejected |
| Link composer | choose prerequisite and downstream topic; existing relations; reset/Save | reject self, duplicate, cycle and missing endpoints, display exact reason |
| Route planner | select target, ordered ancestor+target study path, mastered/total count, ready topics, connected clusters | empty prompt, target reset after deletion; no fake path |
| Note editor | title and body, create/edit, save/discard | required text; over-limit explained |
| Milestones | genuine persistently earned badges and live progress bars | locked progress, no fabricated awards |
| Settings | default board view and haptics | settings persistence |
Navigation: independent NavigationStack, graph/list switch at root; topic/route/notes/links open from existing screens, forms are sheets with Save/Cancel and discard confirmation. Links using prerequisite → dependent convention. No redundant Tab Bar. Splash animated 0.5s, onboarding two pages, debug-only examples on last page.
## Domain
Topic UUID,title trimmed 1–70 chars, subject trimmed 1–40, mastered boolean false initially, note array. Note UUID,title 1–60, body 1–1500 trimmed, date actual creation or edit timestamp. Limit 36 topics, 90 links, 50 notes per topic; duplicate topic titles allowed (distinguished by subject). Links UUID, prerequisite/downstream IDs. Reject self and direct duplicate; reject cycle when path exists from downstream to prerequisite. Add/edit/delete topic, toggle mastery, add/delete link, add/edit/delete notes. Deleting a topic removes incident links and its notes after confirmation. Every delete confirmation states effect. Update counts and analysis after edits. JSON atomic storage Application Support; failed write retains prior data, unreadable/semantically invalid file protected from overwrite. UserDefaults only settings/onboarding. Debug UI test storage isolated. No sensitive permissions.
- Directed graph represented by positions: two/three columns according to width, stable ordering by title and UUID; graph is visually connected by arrowed strings and all nodes tappable. Accessible list alternative includes incoming/outgoing counts. At AX sizes list used automatically.
- Planner: topological DFS visits incoming prerequisites sorted by title, recursively appends each once after its own prerequisites, then target. Cycle prevented globally; no recommendation when missing target. Path progress = mastered count / path count, includes target. Readiness = all immediate prerequisites mastered AND topic not mastered; mastered is self-reported, so manual status can be changed even with pending prerequisites. Clusters = connected components ignoring edge directions, isolated topic = 1 cluster, empty = 0. Overall progress count/total, zero when empty. 
- Example A→B, A→C, B→D, C→D: D route A,B,C,D (alphabetical adjacency), one cluster, no repeated A. B→A rejected cycle; B→B and A→B repeated rejected. Delete A removes A→B and A→C; route D B,C,D, ready B/C if not mastered. Independent isolated topic creates second cluster.
## Achievements
First Star (1 topic), First Thread (1 link), Focus Note (1 note), Made Progress (1 mastered topic), Three Stars (3 mastered topics). Genuine current counts unlock permanently, earned stays when deleting/editing. Progress clamped to threshold.
## Style
Midnight blue #192B38, slate panels #213D4E, vivid green #2DEB16 for primary actions, light blue #75BEFF for progress and graph annotations, near-white #F2F7FB, secondary text #BED2DE, and coral error #FFAAA7. Graphic constellation stars/strings and a monospaced small navigation vocabulary; sans rounded large titles, graph field and node tiles with real dependency arrows. Detail is subject/connection dossier with targeted actions. Route planner vertical chronological study stops. Onboarding illustrates connections; the splash monogram animates opacity and scale with a Reduce Motion fallback. Topic mastery animates real state with Reduce Motion fallback; successful changes optional haptic. Dynamic Type list alternative and scroll, labeled buttons. The opaque 1024 × 1024 icon shows a continuous S with circular graph nodes and a green-to-blue transition ending in #2788F2.
## Acceptance cases
- AC01 fresh Release onboarding → empty board, debug example not visible.
- AC02 invalid title/subject → error/no save, valid topic → board visible, edit & relaunch preserves.
- AC03 link create A→B → real graph arrow/list counts; duplicate/self/cycle rejected; delete link updates path.
- AC04 target D in A→B/A→C/B→D/C→D → A,B,C,D once, 1 cluster; mastering A makes B,C ready; isolated topic increments cluster count.
- AC05 note creation/edit/delete, mastery toggle, topic deletion cascade, real earned badges remain after deletion, persisted settings.
- AC06 corrupt storage cannot be overwritten; atomic writes keep previous data on failure.
- AC07 SE, XR-size and modern runtime visual/keyboard/AX list; accessibility labels and Reduce Motion handling.
- AC08 Debug/simulator Release/unsigned device Release and automated tests, bundle minimum OS/privacy manifest; unavailable tests explicitly documented.

## Actual verification
Final source Xcode 27.3 SDK 27.3, min target iOS 18.0. Debug + both Release builds succeeded. Seven unit tests and one modern iPhone17e UI test succeeded, iOS 26.5. Independent iPhone SE and XR-size iPhone11 ran four successful UI tests on iOS 26.5 (original diamond before storage hardening, subsequent edit/cascade, AX fallback, clean Release). Actual iOS18, wider three-column runtime, hardware haptics and full VoiceOver sweep unavailable or unverified. See QA.md for details.
