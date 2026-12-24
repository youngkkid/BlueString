# Staivolt developer QA

## Verification before the Staivolt rebrand
## Build and metadata
- Xcode 27.3 / SDK 27.3. Exact final source Debug build as part of tests, simulator Release and unsigned generic iPhone Release: PASS.
- Built iPhone Info.plist verified bundle ID com.lapismandolin.bluestring, display BlueString, minimum OS 18.0, encryption declaration false. No network, third-party SDK, account or permissions. Privacy manifest bundled (UserDefaults reason CA92.1, no tracking, no data collection). Release contains no Debug sample/reset strings.
- AppIcon source 1024×1024, no alpha. No upload or publication; unsigned device build requires own signing setup.
## Final exact-revision testing
- iPhone 17e iOS 26.5, serial tests: **7 unit + 1 UI, 8/8 PASS**, UI 68.746s. Evidence Final.xcresult, test-final.log, FinalScreens; final Release logs preserved.
- Unit: diamond route/readiness, duplicate/self/cycle checks, connected clusters and deletion cascade, true milestones, persistence, invalid graph and corrupt-file protection, topic text and limits, direct missing-file vs existing unreadable/dangling entry regression.
- UI: onboarding, invalid then corrected topic, two real topics, list switching, self-link rejection, valid incoming thread, mastery, note, relaunch and route progress 1/2.
- No invalid-frame or unsupported-symbol warning.
## Independent QA (iOS 26.5)
- iPhone SE diamond scenario PASS 175.872s on original initial source, before file-read hardening and width adaptation. Four directed edges, one cluster, tappable map and list, duplicate/self/cycle exact rejection and cancellation, A mastered, B/C ready, D pending, route A,B,C,D once, persisted JSON and relaunch.
- Later independent SE edit/cascade PASS 146.619s on updated source: edit/rename topic and persistence, notes create/edit/delete, delete cascade incident connections/notes, five earned milestones, settings persistence.
- SE AX large-text PASS 14.466s: list fallback is usable. iPhone 11 XR-size clean Release PASS 7.855s: onboarding no sample choice and empty state. 33 screenshots and all four independent result bundles/logs archived. 
- QA source request: narrow missing storage check, adaptive graph columns measured (2 cols width <540pt, 3 otherwise), detail preview. Latest exact-source unit and modern UI all pass; actual wider-column runtime not exercised.
## Acceptance cases
| ID | Result |
|---|---|
| AC01 | PASS independent clean Release |
| AC02 | PASS independent and modern UI, persisted rename |
| AC03 | PASS independent directed creation/rejection/removal and map arrows; unit |
| AC04 | PASS independent diamond and dependency path/progress + unit |
| AC05 | PASS independent mastery/notes/delete/settings/badges |
| AC06 | PASS final corrupt and missing-vs-unreadable unit regressions |
| AC07 | PASS compact, AX large list and XR-size smoke, modern automated flow; full VoiceOver/Reduce Motion and three-column wider runtime not performed |
| AC08 | PASS exact current builds, 8/8 automated tests, 4/4 independent UI; iOS18 runtime unavailable |
## Remaining limitations
Deployment target 18.0 verified; only installed iOS 26.5 runtime used for actual tests, so native iOS 18 execution unverified. XR-size iPhone 11 substitute, no physical iPhone test, hardware haptic and full VoiceOver sweep not performed, three-column width >540pt runtime not inspected. Study mastery is self-assessed, route reflects user's own dependency graph, not an external learning assessment. No unresolved blocking defects identified.

Repository packaging: QA evidence (logs, screenshots and result bundles) is retained locally under `QA/` and intentionally excluded from public source control.

## iPhone-only destination compatibility — 2026-12-23
- Xcode build settings verified for the app target in Debug and Release: TARGETED_DEVICE_FAMILY = 1 (iPhone), SUPPORTED_PLATFORMS = iphoneos iphonesimulator, SUPPORTS_MACCATALYST = NO, SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO, SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD = NO. Original bundle ID and iOS 18.0 deployment target retained.
- Exact intended revision: simulator Release build **PASS**; unsigned generic iPhone Release build **PASS**; both generated Info.plist UIDeviceFamily = [1]. No native iPad destination is declared. Xcode can list iPad as an executable compatibility destination even for an iPhone-only app.
- Independent compatibility check, iPad Air 11-inch (M4), iOS 26.5 simulator: exact unmodified Release app installed, launched and relaunched alive; core interaction flow **PASS** (30.277s): topic creation, topic list and mastery, relaunch and planner. No crash observed in these paths.
- This is simulator compatibility smoke/interaction testing, not native iPad layout validation, exhaustive crash assurance, physical iPad testing, an iOS 18 runtime run (not installed), or App Store review. Temporary build and test outputs are not added to source control.

## Display name and public privacy policy — 2026-12-23
- CFBundleDisplayName = Blue String. Existing bundle identifier, iPhone-only device family, iOS 18.0 minimum, targets, scheme, product file names and signing settings retained. Simulator and unsigned generic iPhone Release builds of the final hit-target correction **PASS**; Debug build-for-testing before the cosmetic hit-area refinement **PASS** with spaced display name and bundled policy. Newly added routing/resource unit test compiled, not executed in this check.
- Settings/Field kit contains full-width accessible Privacy Policy and separate Read offline. The in-app WKWebView uses a nonpersistent data store, JavaScript disabled, fixed HTTPS navigation, blocks redirects, handles non-2xx/errors/termination with bundled fallback and allows only explicit documented HTTPS external links in the default browser. The bundled policy bytes match the source of the public URL https://youngkkid.github.io/ios-app-privacy-policies/blue-string/. Direct host checks returned HTTP 200 at verification time.
- Independent runtime QA, exact corrected Release on iPad Air 11-inch (M4), iOS 26.5 compatibility simulator: **PASS (38.442s)**. Center tap of privacy row opens the sheet; correct document heading rendered; The online request used the automatic bundled fallback; the live page was not rendered in this simulator run. Manual offline, Close back to Settings and relaunch passed. Initial plain HStack hit-area issue fixed with 44-point full rectangular label contentShape; offline/retry controls also have 44-point targets.
- No native iPad or physical iPhone test, iOS 18 runtime not installed, no App Store review or published app build. Temporary QA outputs and build caches remain outside source control.
