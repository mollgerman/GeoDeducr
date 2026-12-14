# GeoDeducr – Learning Log

Single source of truth between sessions. Read this first in every new session.

## How we work (agreed 2026-10-26)
1. Claude explains one concept briefly, **with an official source link**.
2. You write the code yourself (or copy-paste when Claude says it's boilerplate).
3. Claude reviews, you run it, we log the decision here.
4. Claude never generates whole features without you asking. Claude asks before every decision.
5. Short answers. No teaching without a source.

## Official guides we follow
- Swift language: [A Swift Tour](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/guidedtour/)
- SwiftUI step by step: [Apple SwiftUI Tutorials (Landmarks)](https://developer.apple.com/tutorials/swiftui)
- Files & folders: [Managing files and folders in your Xcode project](https://developer.apple.com/documentation/xcode/managing-files-and-folders-in-your-xcode-project)
- Fonts: [Applying custom fonts to text](https://developer.apple.com/documentation/swiftui/applying-custom-fonts-to-text)
- Reusable styles: [ViewModifier](https://developer.apple.com/documentation/swiftui/viewmodifier), [ButtonStyle](https://developer.apple.com/documentation/swiftui/buttonstyle)
- Colors: [Asset management](https://developer.apple.com/documentation/xcode/asset-management) + Xcode 15 release notes (generated asset symbols, e.g. `Color(.myColor)`)
- Data/state: [Managing model data in your app](https://developer.apple.com/documentation/swiftui/managing-model-data-in-your-app)

## Decisions
| # | Date | Decision | Why |
|---|------|----------|-----|
| 1 | 2026-10-26 | First screen to build: **Home** | Covers layout, colors, fonts and a reusable component |
| 2 | 2026-10-26 | Log lives in `docs/LEARNING_LOG.md` | Next to the design docs |
| 3 | 2026-10-26 | Fonts (Nunito, Luckiest Guy): **you download them** | — |
| 4 | 2026-10-26 | Run on **Simulator** | — |
| 5 | 2026-10-26 | Structure **by layer**: `Views/`, `Model/`, `Resources/` | Same as Apple's Landmarks tutorial ("Building lists and navigation" step: group files into Views, Model, Resources). Alternative (by feature) was rejected: not in Apple docs, more than we need now |

## Project facts (verified)
- Xcode 16+ **buildable folders**: folders on disk = groups in Xcode; any `.swift` file you drop in `GeoDeducr/` is compiled automatically. Source: Xcode 16 release notes.
- Deployment target iOS 27. Main-actor isolation by default (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`).
- Asset symbol generation is ON: a color set named `Wood` becomes `Color.wood` in code.
- Your Mac points to Command Line Tools instead of Xcode. Fix once (needs your password):
  `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`

## Progress
- [x] Read the functional design (PDF)
- [x] Choose structure (by layer)
- [x] Lesson 1: anatomy of the starter project (`MyApp.swift`, `ContentView.swift`) + Swift basics. You wrote `let totalScore` + string interpolation in `ContentView`. Tip: `.formatted()` for thousands separators.
- [x] Lesson 2: colors in the asset catalog (you add the palette)
- [x] Lesson 3: first view, `HomeView` layout (VStack/HStack/ZStack)
- [x] Lesson 4: model `GameMode` (enum, switch, computed properties)
- [x] Lesson 5: reusable component `ModeCard` (struct with inputs)
- [x] Lesson 6: reusable style (`ViewModifier`) for the chunky outline + lip
- [x] Lesson 7: custom fonts (Info.plist `UIAppFonts`, `Font.custom(_:size:relativeTo:)`)
- [ ] Later: tabs, game screen, map, data JSON, audio/video, animations, persistence

## Session notes
### 2026-10-26
- Claude got ahead and generated a full Home screen. You stopped it; code was removed (backup kept outside the repo). We restart with the step-by-step method above.

### 2026-11-17 (lab, class 1)
- Folders reorganised (Models, Views, Utils, Resources/Fonts). Build failure was caused by opening the folder instead of `GeoDeducr.xcodeproj`: always open the .xcodeproj.
- Theme: 4 missing text styles. ModeCard, ChunkyBackground (ViewModifier), GameMode + GameMode+Style, SkyBackground (own sun), ModeBoard, ScorePanel, HomeView.
- Lesson: a shadow at the end of a view chain also shadows the text inside; put it on the background shape.

### 2026-11-22 (home, Windows, Claude session – nothing compiled yet, test in the lab)
- Rules followed: docs/PROFESSOR_RULES.md (lectures W2–W5) + Apple docs. Plan: docs/ROADMAP.md.
- Part 1 (class 1 · 1.1, 1.2, 1.6, 1.7): .gitignore + xcuserdata untracked; MyApp → GeoDeducrApp; HomeBoard.swift → ModeBoard.swift; ContentView = TabView (Home, Passport, Settings) with `.tint(Color.accent)`; mode cards are Buttons → `@Binding selectedMode` → `fullScreenCover(item:)`; Passport/Settings placeholders with ContentUnavailableView.
- Part 2 (homework A): models ClueKind, Clue, CityFacts, City (Codable) + Resources/cities.json (5 cities, snake_case keys).
- Part 3 (class 2 · 2.1, 2.2): CityService (Bundle + JSONDecoder .convertFromSnakeCase, throws), Logger+App, Scoring (0.4 pt/km beyond 25 km – to confirm), RoundResult (CLLocation.distance), City+Clues (random facts, Few hints = first 3, Blitz = 2 random, live clue = local time), GameViewModel (@MainActor @Observable, private(set) state).
- Part 4 (class 2 · 2.3–2.5): GameView (Map + MapReader tap-to-pin, MapCameraBounds 1,500 km, .imagery style, quit alert, error state), CluePanel (bottom panel instead of a sheet), ClueCard, RoundResultView (photo placeholder, breakdown, Next round).
- Quizzes for parts 1–3 done.
- Still open: 1.8 iPhone run, 2.6 the 15 photos (+ CREDITS.md), cities.json to 15 cities, delete empty GeoDeducr/Model folder.

### 2026-11-23 (lab, class 2 test)
- Classes 1 + 2 built and tested after opening the .xcodeproj (not the folder). Added Natural Earth borders + country names to the SwiftUI Map: app froze (too many MapPolygons). Zoom minimum changed to 5 km.

### 2026-11-30 (home, Windows, Claude session)
- Map rewritten with UIKit MKMapView (UIViewRepresentable): one MKMultiPolygon for all borders, country names decluttered by displayPriority, satellite imagery, no city names. Not compiled yet: test first at the next lab.
- Handoff for Claude Code written: CLAUDE.md (rules) + docs/HANDOFF.md (state, decisions, parallel plan, test checklist).

### 2026-11-30 (Claude Code session, during the lab – written on Windows, nothing below compiled when written)
- Map v3 checked API by API against Apple's documentation (declarations match); pushed for the lab. Whether it is still heavy / good-looking can only be judged on the Mac.
- Class 3 written in parallel and pushed: WeatherService + CurrentWeather (Open-Meteo, 3.7), SoundPlayer + SoundEffect (3.4), RootView + SplashView + OnboardingView with VideoPlayer and @AppStorage (3.5, splash of 3.6), GameSummaryView + stars, timed rounds with tick(now:), PauseOverlay, small animations (3.1–3.3, 3.6). Sounds and weather are called from GameViewModel.
- cities.json: 15 cities, facts checked (Paris and Tokyo facts corrected). docs/MEDIA_TODO.md lists candidate photos, greetings and sound effects with licences; nothing downloaded yet.
- Decisions taken by Claude to keep moving, to confirm: every revealed clue (automatic too) costs 1,000; clues arrive every seconds ÷ clues; Restart restarts the whole game; auto-pause when the app leaves the foreground; splash 1.5 s with "Loading…".
- Still open: media files (15 photos, tutorial.mp4, 3 sound effects, hello clips), Open-Meteo credit in the app, distance-penalty decision, 1.8 iPhone run, merging ChunkyButton and GameButtonLabel.
- Not yet taught or quizzed: UIViewRepresentable + Coordinator + delegate, MKMultiPolygon, annotation views; and everything written today (async/await + URLSession, AVAudioPlayer, VideoPlayer, @AppStorage, the timer, transitions).

### 2026-12-07 (home, Windows, Claude Code session)
- Read the original lecture slides W1–W5 and the course rules (docs/lectures/, not in Git) and corrected docs/PROFESSOR_RULES.md.
- First build on a Mac away from the lab: GitHub Actions with Xcode 27.1. Builds without warnings; tests and a scripted run on 13 mini, 17 and 18 Pro Max pass. The screenshots led to seven fixes (see HANDOFF).
- New: Daily Challenge (GKMersenneTwisterRandomSource with the day number as seed, TimelineView on the Home card), License enum with links, app icon and splash globe from the Figma drawing, Passport grouped by continent.
- New topics to teach and quiz: seeded random numbers, TimelineView, ViewThatFits, onGeometryChange, MKMapView layoutMargins and edgePadding, SwiftData (@Model, @Query, ModelContext), Duration formatting.

### 2026-12-14 (class 10, Claude Code session)
- Three read-only reviews (lecture slides, Apple API docs, HIG) and their fixes on `feature/review-fixes`; start animation with KeyframeAnimator; launch screen colour.
- Tests split into 7 suites, one per tested type (W4 slide 32), with a parameterized test for the stars.
- New topics to teach and quiz: KeyframeAnimator / KeyframeTrack / SpringKeyframe, launch screen vs splash (HIG Launching), Info.plist keys (UILaunchScreen, UIUserInterfaceStyle), privacy manifest and required-reason APIs, AVAudioSession categories (.ambient vs .playback), AccessibilityNotification.Announcement, Logger privacy, registerForTraitChanges, Swift Testing: @Test(arguments:), #require, suites as structs.
