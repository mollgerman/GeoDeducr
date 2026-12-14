# GeoDeducr – handoff (updated 2026-12-14)

**Read this section first. Everything from "0. Update, 30 Nov" on is history** and describes older states of the code.

## Update, 14 Dec 2026 (class 10)
- Branch `feature/review-fixes` (on top of `feature/start-animation`), not merged into `main` yet:
  - **Start animation:** the splash's globe grows in and the logo jumps into place (`KeyframeAnimator`, W3 slide 11; `Views/Splash/SplashIntro.swift`). 1 s as in the design, a tap skips it, Reduce Motion shows it without movement. The system launch screen is the `skyTop` colour (`Info.plist` → `UILaunchScreen` → `UIColorName`) and the app is light-only in `Info.plist` (`UIUserInterfaceStyle`), as HIG Launching asks.
  - **Three reviews** (slides, Apple API docs, HIG) and their fixes: MVVM (new `HomeViewModel`, `GameViewModel.distanceText(for:)`, Passport filtering in the ViewModel), real Commons titles in the in-app credits, text never below 11 pt, privacy manifest (`PrivacyInfo.xcprivacy`, UserDefaults CA92.1), `Font+Theme.swift`, hello clips play in silent mode (`.playback`), VoiceOver announcements, Reduce Motion, 28/44 pt links, comments on undocumented MapKit behaviour now say "observed", weather task cancelled on close, `privacy: .public` in logs.
- **Tests:** 7 suites, one per tested type (W4 slide 32), ready in `build-check/GeoDeducrTests/`. To move them to `main`, the student creates the target in Xcode (File → New → Target → Unit Testing Bundle, Swift Testing, `GeoDeducrTests`) and pushes; then the files replace Xcode's template.
- **Sound effects:** Epidemic Sound is not on W3 p.32's list and its plans are for videos/podcasts; use Freesound (CC0 / CC BY, no NC) or own recordings (GarageBand).
- **Review points not changed, to decide or defend:** light-only (design; HIG Dark Mode says people expect both; Apple's "Choosing a specific interface style" calls the Info.plist opt-out temporary); Bold Text not followed by the custom fonts; no VoiceOver way to drop a pin. (Quit confirmation, Swift 6, tab bar colour: done on `feature/design-system-ui`; photos: see below.)
- **Later on 14 Dec, branch `feature/design-system-ui`** (on top of `main`):
  - **Settings** in the design system: sky background, cream chunky cards (`SettingsCard`, `SettingsRowButton`/`SettingsRowLabel`), `ResetProgressCard`; Acknowledgements on the same sky. The system Toggle stays (HIG Toggles; it turns to Liquid Glass while moving).
  - **`SegmentedSwitch`** (`Views/Components`): the app's own segmented control, one Button per segment with the `.isSelected` trait; used for the units and for Stamps / List in the Passport.
  - **Tab bar:** still Apple's `TabView` on Liquid Glass (HIG Materials: system components get it automatically). Only the selected colour changed to `textPrimary` (dark brown): HIG Tab bars and Color ask for a monochromatic tab bar or an accent that differs from colourful content; the green accent was 1.7:1 on the lawn, the brown is 9.6:1 on the glass over the lawn. Content keeps the green tint.
  - **Quit / Restart confirmation:** a `confirmationDialog` over the pause card, only when finished rounds would be lost (HIG Modality "avoid data loss", Action sheets). This reverses the earlier "no second quit confirmation" decision: the student can drop commit "Confirm Restart and Quit…" if they prefer the old way.
  - **Swift 6 language mode** (W4 p.5): `SWIFT_VERSION = 6.0`. Only two errors appeared: the `MKPointAnnotation` subclasses are now `nonisolated`.
  - **Tutorial video:** compressed (HEVC `hvc1`, CRF 28, 30 fps, no metadata) from 63 MB to 4 MB, credited as own work (`License.ownWork`, CREDITS.md "Video").
- **Found in the student's pushes on 14 Dec:** commit "changes lab 10" added `GeoDeducrTests/GeoDeducrTests.swift` but not `project.pbxproj`, so the test target does not exist on GitHub yet: commit the project file from the Mac.
- **Photos:** Las Vegas shows readable casino names ("Encore", W3 p.48 / Guideline 5.2.1); Hanoi shows two recognisable visitors posing (W3 p.31, not "a person in a crowd"). Blurring looked bad; replacing is better. Hanoi: Turtle Tower photos on Commons have no people. Las Vegas: every Strip photo has casino names, so a distant or blurred view is needed.
- CI flake: on GitHub's simulators the pause card over the round result can time out (material blur over a live map, no GPU). Passed on rerun before; check on a real iPhone.

## Current state (7 Dec 2026)
- `main` holds everything (`feature/hundred-cities` and `feature/clue-scroll-hint` were merged on 7 Dec).
- **Verified with Xcode 27.1 on GitHub's macOS runner** (temporary branch `build-check`, not for `main`): the app builds without errors or compiler warnings, 11 Swift Testing tests pass (one starts all 15 hello clips), and a scripted run plays the app on iPhone 13 mini, 17 and 18 Pro Max and takes screenshots. A real iPhone has not been tried yet.
- **Done:** Class 3 and Class 4 (saving, Passport by continent, Settings, Acknowledgements), app icon, MIT licence, hello clips for 15 cities, Daily Challenge (same 5 random cities for everyone, once a day; `Models/DailyChallenge.swift`, GameplayKit's seeded random source).
- **100 cities** with checked clues, one licensed photo each and their credits (30 Europe, 25 Asia, 14 North America, 13 Africa, 11 South America, 7 Oceania). Only the first 15 have a hello clip.

## What the screenshots showed and how it was fixed
- The result camera hid the city behind the card: SwiftUI's `safeAreaInset` does not reach `MKMapView`. `GameView` now measures where the drawer begins (`onGeometryChange`) and the Coordinator keeps that part free. MapKit adds the map's `layoutMargins` to `edgePadding`, so they are subtracted.
- The flat map can't zoom out further than about 85° of longitude on an upright iPhone: for farther guesses the camera shows the city.
- The Apple Maps logo and "Legal" link were behind the drawer (HIG, Maps): placed with `layoutMargins`.
- The status bar was unreadable on the satellite photos (HIG, Status bars): a material strip behind it.
- Home did not fit on the 13 mini: `ViewThatFits` drops the tagline there.
- Found by the student: the open drawer gave no sign that it scrolls → `ScrollHint` (HIG, Scroll views) and `defaultScrollAnchor(.bottom)`; the tutorial video had black bars → its frame takes the proportions from the file (HIG, Playing video).

## Decisions by the student
0.4 points per km beyond 25 km; every revealed clue costs 1,000 (also automatic ones); pause card restarts the whole game; no second quit confirmation; 100 cities; Wikimedia Commons downloads approved; MIT; no attribution lines in commits.

## Decisions by Claude, to confirm
Stamp within 100 km; City detail is pushed, not a sheet; the Daily Challenge has no "Restart" or "Play again" (the answers would be known), but quitting it halfway still allows another try; no music toggle.

## Left for Module 2
1. **The student:** push `tutorial.mp4` (recorded on 7 Dec, so far only on the Mac; then check format, size, metadata and add it to CREDITS.md and `Credit+All.swift`); three sound effects (`pin_drop`, `clue_reveal`, `round_result` as `.m4a`; Freesound CC0/CC BY or own recordings; Epidemic Sound is not on W3's list); listen to the 15 hello clips; Team + real bundle identifier + a run on an iPhone with iOS 27.
2. **Module 2 PDF** (project structure), including the changes since the Module 1 design: no Share, no world map on the summary, no music, clue cards without audio or pictures, satellite map with a 5 km zoom limit, restart game instead of round.
3. **Teaching and mock defence** for everything in LEARNING_LOG's "not yet taught" list.

Module 3 (tests): the tests on `build-check` (`GeoDeducrTests/`) can be the start; the Xcode project on `main` has no test target yet.

---


Everything a new Claude Code session needs to continue without losing anything. Rules and environment are in `/CLAUDE.md`; the plan is `docs/ROADMAP.md`; lecturer rules `docs/PROFESSOR_RULES.md`; progress `docs/LEARNING_LOG.md`.

---

## 0. Update, 30 Nov evening (Claude Code session) – read this before §1

- GitHub `main` now also contains, on top of the map v3 (`61d2b82`): WeatherService (`546daa8`), SoundPlayer (`3ee8c04`), splash + onboarding (`34f2d4a`), game summary + timed rounds + pause (`eb3fc6a`), sounds + live weather called from GameViewModel (`fd4ae2b`), and `cities.json` with 15 cities + `docs/MEDIA_TODO.md`. **All of it was written on Windows and was not compiled when written**; the first lab build decides what needs fixing. The parallel plan of §7 has been carried out (agents A–D); §1 and §6 below describe the state *before* it.
- New files: `Services/WeatherService`, `Services/SoundPlayer`, `Models/CurrentWeather(+ClueText)`, `Models/SoundEffect`, `Models/RoundResult+Preview`, `Views/Splash/` (RootView, SplashView, LaunchState), `Views/Onboarding/` (OnboardingView, OnboardingVideoPage, OnboardingRuleCard), `Views/Components/` (ChunkyButton, PageDots), `Views/Game/` (GameSummaryView, PauseOverlay, CountdownLabel, UnlockClueButton, GameButtonLabel). `GeoDeducrApp` opens `RootView`. `RoundResult.guess`/`distanceKm` are optional (time-out with no pin). `GameMapView` takes `roundsStarted` instead of `roundIndex`.
- **Map:** only the API usage was checked against Apple's docs. The student's real concern (borders + country names heavy and not good-looking) is still unanswered until it runs on the Mac. Also check: does a double-tap zoom move the pin.
- **Decisions Claude took to keep moving – the student has not confirmed them:** every revealed clue costs 1,000, automatic ones too (so a time-out guess is worth at most 1,000; Blitz 4,000); clue k arrives at (k−1) × seconds ÷ clues; "Restart" restarts the whole game (design says round), no confirmation; auto-pause when the app leaves the foreground; splash 1.5 s with "Loading…"; rule cards use SF Symbols.
- **Still missing:** all media files (15 photos, `tutorial.mp4`, `pin_drop/clue_reveal/round_result.m4a`, hello clips; candidates and commands in `docs/MEDIA_TODO.md`, **downloads need the student's OK**); the required "Weather data by Open-Meteo.com" credit in the app; 3.6 leftovers (card flip, pin drop feel); merging `ChunkyButton` and `GameButtonLabel`; lecture PDFs in `docs/lectures/`; teaching + quizzes for everything written on 30 Nov (see LEARNING_LOG).
- Still open from §4: 1.8 iPhone run, Module 2 assessment date.

### Later on 30 Nov (same session, after the lab build)
- The student built and ran everything up to `753d0c9` on the lab Mac: map v3, Class 3 code, drawer, palette colours. "Looks good."
- **Decisions confirmed by the student (30 Nov):** distance penalty stays **0.4 points per km** beyond 25 km; a time-out guess is **capped** (every revealed clue costs 1,000, automatic ones too); the pause card's button **restarts the whole game**; "Quit to Home" has **no second confirmation**; downloads from **Wikimedia Commons are approved**.
- Changed after the build (uncompiled when written): full-screen map with the clue drawer added by `safeAreaInset` (handle to minimize it), "Confirm guess" floating above the drawer, HUD pills (countdown, max points) at the top of the map, clue progress bar and dots, clue icons (`ClueKind+Style`), Open-Meteo credit on the live clue, `ChunkyButton` replaces `GameButtonLabel`, `StorageKey` for UserDefaults keys, app locked to light mode in `RootView`.
- **Reminder for the student (asked on 30 Nov): check Epidemic Sound for the sound effects.** Before using it, check that its licence allows bundling audio inside an app and that it fits the lecturer's W3 source rules; otherwise use the CC0 Freesound candidates in `docs/MEDIA_TODO.md`.
- Running at the time of writing: Class 4 (saving + Passport, Settings), media downloads from Wikimedia Commons, and a three-part adversarial review (Apple API correctness; lecturer rules + requirements; UX/UI). Their results are in the commits and notes that follow this one.
- Found missing while re-reading the requirements: **no app icon**, **no LICENSE file**, **no test target** (Module 3), bundle identifier still the template placeholder, the project still allows iPad/landscape, the Daily mode says "Same 5 cities for everyone" but picks random cities, the design promised about 100 cities (the app has 15).

---

## 1. State on 30 Nov, before the Claude Code session

| Where | State |
|---|---|
| GitHub `main` | `58a7669` "map modifications in lab" (23 Nov, lab). Before it: `53701a6` game screen, `65683b5` service + ViewModel, `947c035` models + cities.json, `3285bd9` tab bar, `36f96ac` home view |
| Windows clone (`C:\Users\German Moll\source\repos\GeoDeducr`) | at `58a7669` **plus uncommitted changes**: the new MKMapView map (`GeoDeducr/Views/Game/Map/*` 5 files, `GameView.swift` simplified, old `Views/Game/GameMapView.swift` moved into `Map/`), and this handoff (`CLAUDE.md`, `docs/HANDOFF.md`). Other "M" files are only CRLF line endings (`git diff --ignore-cr-at-eol` is empty for them) |
| Lab Mac | at `58a7669` |

**First actions in the new session**
1. `git status`, `git diff --ignore-cr-at-eol --stat`: confirm only the map files + handoff differ.
2. Commit: `Draw the game map with MKMapView: one border overlay, decluttered country names` (+ a separate commit `Add Claude handoff and project instructions`). Push.
3. Ask the student: **next lab date**, **Module 2 assessment date (class 12)**, **did step 1.8 (run on iPhone) happen**, and **distance-penalty decision** (§4).
4. The map rewrite has **never been compiled**. It's the first thing to build and test at the next lab (§8).

---

## 2. Architecture (MVVM, by layer)

```
GeoDeducr/
├── GeoDeducrApp.swift            @main → WindowGroup → ContentView
├── Info.plist                    UIAppFonts (Nunito-SemiBold/Bold/ExtraBold/Black.ttf, LuckiestGuy-Regular.ttf)
├── Assets.xcassets               Color Sets (generated symbols Color.x): Cream Wood accent brand brandAccent
│                                 feedbackDanger/Success/Warning ground modeBlitz/Classic/Daily/Hints/Speed Fill+Lip
│                                 modeDailyText outline skyBottom skyTop surfaceBoard surfaceCard surfaceLip
│                                 textOnBoard textPrimary textSecondary. NO city photos yet.
├── Models/
│   ├── GameMode.swift            enum daily/classic/speedRun/fewHints/blitz: title, subtitle, clueCount (5/5/5/3/2),
│   │                             secondsPerRound (60/nil/30/nil/15), icon (SF Symbol). CaseIterable, Identifiable
│   ├── ClueKind.swift            enum live/geography/language/food/famousFor (Int raw 0–4 = reveal order), title
│   ├── Clue.swift                kind + text, id = kind
│   ├── CityFacts.swift           Codable lists: geography, language, food, famousFor
│   ├── City.swift                Codable: id, name, country, latitude, longitude, timeZone, photo, helloAudio?, funFact, facts; coordinate
│   ├── City+Clues.swift          makeClues(for:now:): one random fact per kind; fewHints = first 3; blitz = 2 random in order;
│   │                             live clue = "Local time is HH:MM." (Date.FormatStyle with the city's TimeZone)
│   ├── Scoring.swift             caseless enum: maxPointsPerRound 5,000; −1,000 per extra clue; full points ≤ 25 km;
│   │                             penaltyPerKm 0.4 (DECISION PENDING, see §4)
│   ├── RoundResult.swift         city, guess, distanceKm (CLLocation.distance/1000), maxPoints, penalty, score ≥ 0; id UUID
│   └── Country.swift             name, labelCoordinate, labelRank (2–7), outlines [[CLLocationCoordinate2D]]
├── Services/
│   ├── CityService.swift         loads Resources/cities.json (Bundle + JSONDecoder .convertFromSnakeCase), throws LoadError
│   └── CountryService.swift      loads Resources/countries.geojson with MKGeoJSONDecoder; Properties via CodingKeys (NAME, LABEL_X, LABEL_Y, LABELRANK)
├── ViewModels/
│   └── GameViewModel.swift       @MainActor @Observable final. State: cities (5 random), roundIndex, clues, cluesShown, pin,
│                                 lastResult, results, errorMessage, countries. Derived: currentCity, roundNumber,
│                                 visibleClues, canUnlockClue, currentMaxPoints, canConfirmGuess, isLastRound, totalScore.
│                                 Actions: startGame(), unlockNextClue(), placePin(at:), confirmGuess(), nextRound().
│                                 Countries load failure is only logged (borders are decoration).
├── Utils/
│   ├── Font+Theme.swift          Font.gdLogo (LuckiestGuy 52), gdLargeTitle (Nunito-Black 34), gdTitle1 28 / gdTitle2 22 /
│   │                             gdTitle3 20 / gdHeadline 17 (ExtraBold), gdBody 17 / gdCallout 16 (SemiBold),
│   │                             gdSubheadline 15 / gdFootnote 13 (Bold), gdCaption 12 (ExtraBold); all relativeTo: Dynamic Type
│   └── Logger+App.swift          Logger.cities / .game / .map (subsystem = bundle id)
├── Resources/                    Fonts/ (5 ttf), cities.json (5 cities: paris, wroclaw, tokyo, lisbon, buenos-aires), countries.geojson (Natural Earth 1:110m, 177 countries, public domain)
└── Views/
    ├── ContentView.swift         TabView: Tab Home (house.fill), Passport (book.closed.fill), Settings (gearshape.fill); .tint(Color.accent)
    ├── LogoView.swift            "Geo"(brandAccent) + "Deducr"(brand), Luckiest Guy, 4 hard shadows = outline + lip
    ├── Components/               ChunkyBackground (ViewModifier + .chunkyBackground), ModeCard, GameMode+Style (fill/lip/textColor), SkyBackground (gradient, sun, lawn)
    ├── Home/                     HomeView (@State selectedMode → fullScreenCover(item:) → GameView(viewModel: GameViewModel(mode:))), ModeBoard (@Binding selectedMode, wooden board, nails), ScorePanel (sample 999,999)
    ├── Game/                     GameView (error state, map, CluePanel in safeAreaInset(edge: .bottom), quit ✕ + alert), CluePanel (round header, ★ max points, newest/all clues, Unlock −1,000, Confirm guess), ClueCard, RoundResultView (photo placeholder, km, breakdown, Next round / Back to Home)
    │   └── Map/                  GameMapView (UIViewRepresentable around MKMapView), GameMapView+Coordinator (MKMapViewDelegate, tap, sync), CountryLabelAnnotation, CountryLabelView, GameMarkerAnnotation
    ├── Passport/PassportView     placeholder ContentUnavailableView
    └── Settings/SettingsView     placeholder ContentUnavailableView
docs/  ROADMAP.md, PROFESSOR_RULES.md, LEARNING_LOG.md, CREDITS.md, HANDOFF.md, GeoDeducr/ (Module 1 PDF, .fig, 13 screenshots), swiftfiddle/ (old practice exercise, outside the build)
```

Not yet existing: SoundPlayer, Onboarding, Splash, GameSummary, Pause, timer, WeatherService, persistence (SwiftData), Passport, Settings content, tests.

---

## 3. Design decisions already taken (don't re-open without the student)

1. Folder names follow the lecturer: `Models` (not Apple's `Model`). `ContentView` keeps Apple's template name. `MyApp` was renamed `GeoDeducrApp`.
2. Home is the **first** tab (Figma had Passport left, Home middle; design text lists Home first).
3. `GameView` receives its ViewModel as `@State var viewModel` (lecturer's W5 "Good MVVM" pattern); `@State` keeps the first instance.
4. Clue panel = bottom panel (`safeAreaInset`), **not** a draggable sheet (sheet over fullScreenCover complicates dismiss). Noted in ROADMAP 2.4.
5. Clue order: live → geography → language & culture → food → famous for (vague → revealing). Live clue = local time; live weather comes in 3.7.
6. **Map (final, after a long investigation, §5):** satellite imagery, **country borders + country names**, **no city names, no city dots, no subdivisions**. Zoom minimum **5 km** (student changed it from 1,500 km so players can find the city on the satellite).
7. Media licensing: CC0, public domain, CC BY and CC BY-SA only. Lecture W3 says to avoid NC; ND is not allowed. Credits in `docs/CREDITS.md`.

---

## 4. Open decisions (ask the student)

- **Distance penalty**: currently 0.4 pt/km beyond 25 km (412 km → −155, matches the design doc example −150). Problem raised: choosing Warsaw instead of Wrocław (~300 km) costs only ~110 points, so a wrong deduction scores almost like a right one. Option discussed: steeper, e.g. **2 pt/km** (Warsaw vs Wrocław ≈ −550) or a fixed penalty beyond 25 km. One constant in `Models/Scoring.swift`. Not decided.
- Stars thresholds from the design doc: 1★ ≥ 5,000, 2★ ≥ 12,000, 3★ ≥ 20,000 (verify in the PDF).
- Whether 1.8 (iPhone run) was done; bundle id + Team.

---

## 5. The map: what was tried and why the current design

- v1 (22 Nov): SwiftUI `Map` + `MapReader` tap-to-pin + `MapCameraBounds` + `.mapStyle(.imagery)`. Worked.
- v2 (23 Nov): + Natural Earth borders as ~290 `MapPolygon`s + country names as SwiftUI `Annotation`s (zoom-dependent by label rank). **App froze** (button stays pressed, satellite never loads). Also: `.annotationTitles(.hidden)` is a **MapContent** modifier, not a View modifier (compile error fixed); `.automatic` camera frames all content (whole world with borders), so a custom framing rect was needed.
- Research: many separate MapKit overlays are a known performance problem; Apple's answer is **one `MKMultiPolygon` + `MKMultiPolygonRenderer`**, which **SwiftUI's Map cannot take** (Apple Frameworks Engineer, forum thread 756877) → only UIKit's `MKMapView`.
- Rejected: Apple standard/hybrid styles (always show city names; no option to hide only city labels); InteractiveMap / FSInteractiveMap SVG libraries (tap gives region id, **no lat/lon**, so km scoring impossible); **Mapbox** (proprietary Terms of Service since Dec 2020 → breaks lecturer's MIT/BSD/Apache rule; needs access token in a public repo; mandatory wordmark + telemetry opt-out); own `Canvas` map (no satellite imagery); **MapLibre + EOX Sentinel-2 cloudless** (BSD engine is fine, but the EOX imagery is CC BY-NC-SA: NC was rejected, because lecture W3 p.43 says an app with ads or paid features is commercial, so avoid NC; also a third-party SDK + 2 online services (imagery + label glyphs) and not Apple docs). Student prefers Apple-official.
- **v3 (30 Nov, current, uncompiled):** `GameMapView: UIViewRepresentable` around `MKMapView`:
  - `preferredConfiguration = MKImageryMapConfiguration()` (satellite, no labels), `cameraZoomRange` min 5,000 m, compass hidden, region = world (center 30,10; span 100×140).
  - Coordinator (`MKMapViewDelegate`): `UITapGestureRecognizer` → `mapView.convert(_:toCoordinateFrom:)` → `onTap` → `viewModel.placePin(at:)`; borders added once as **one `MKMultiPolygon`** (white 0.8 alpha, 1 pt, clear fill) at `.aboveLabels`; one `CountryLabelAnnotation` per country, view `CountryLabelView` (UILabel Nunito-ExtraBold 12 white + shadow, `collisionMode = .rectangle`, `isEnabled = false`, `displayPriority = 1000 − rank×100`); pin = `GameMarkerAnnotation(.guess)` red `mappin`, moved by setting `coordinate`; result = green `star.fill` marker + dashed `MKPolyline` (outline colour, 3 pt, [8,6]) + `setVisibleMapRect(line rect inset −50,000, edgePadding top 120 / sides 60 / **bottom 380** for the panel)`; new round → back to world region. Markers `displayPriority = .required`.
  - `GameView` passes plain values: `GameMapView(countries:pin:result:roundIndex:onTap:)`; all SwiftUI camera code removed.
  - Things to verify at compile: `MKMapView.CameraZoomRange(minCenterCoordinateDistance:)` is failable (assigned to an IUO property, should be fine); `required init?(coder:) { return nil }` in CountryLabelView; MKPointAnnotation subclasses calling `super.init()`; label collision behaviour; marker titles; tap on a label must still drop a pin.
  - If it's still slow on device: only add labels with rank ≤ 4, or skip borders below a zoom level.

---

## 6. Roadmap status (details in docs/ROADMAP.md)

| Step | Status |
|---|---|
| Class 1 (1.1–1.7) | ✅ done and tested in lab 23 Nov |
| 1.8 run on iPhone + smallest/largest simulator | ❓ ask |
| Homework A models + cities.json | ✅ (5 cities; needs 15) |
| Class 2 (2.1–2.5) | ✅ tested 23 Nov (map v1) |
| Map polish (borders + names) | ⏳ v3 written, untested |
| **2.6 15 city photos** + CREDITS | ❌ |
| Homework B: stars + timer logic, tutorial video (OBS screen recording), sound effects | ❌ |
| **Class 3**: 3.1 GameSummaryView, 3.2 timed modes, 3.3 pause overlay, 3.4 SoundPlayer, 3.5 onboarding with VideoPlayer + @AppStorage, 3.6 animations (splash globe, clue reveal, pin drop, symbolEffect, score count-up), 3.7 WeatherService (Open-Meteo, loading/error, fallback local time) | ❌ (Class 3 is now due) |
| Homework C: Module 2 PDF (structure, MVVM layers, file per requirement, screen map, credits) | ❌ |
| Class 4: 4.1 SwiftData + @AppStorage, 4.2 Passport (stats, LazyVGrid stamps, Picker, NavigationStack → City detail, Hear hello, empty state), 4.3 Settings (Form, sound/units/replay tutorial/reset with confirmationDialog, Acknowledgements), 4.4 polish + rules check + remove #Playground, 4.5 reinstall on iPhone (free Apple ID = 7 days), PDF, zip, Teams | ❌ |
| Module 3: Swift Testing on GameViewModel / Scoring / City+Clues / stars, ⌘U, screenshots | ❌ |

Cut list (in order, if behind): 1 Daily "same cities for everyone", 2 Share emoji grid, 3 Passport List view, 4 pause blur + timer pulse, 5 live weather (keep local time).

Course requirement coverage: images → 15 city photos (2.6); video → tutorial.mp4 in onboarding (3.5); audio → SoundPlayer (sound effects + hello clips) (3.4); animations (3.6 + map markers); device run (1.8, 4.5).

---

## 7. Parallel work plan for Claude Code (no stepping on each other)

Use **one git worktree + branch per agent** (`git worktree add ../gd-<name> -b <name>` from the commit that contains the map v3), and **strict file ownership**. Merge order: D content → B multimedia → A game flow → C weather (C last because its integration touches GameViewModel). Each agent commits small "Add/Fix/Update" commits and ends with: files changed, teaching explanation with Apple doc URLs, 5 quiz questions, risks to check at compile. There is no compiler on Windows: every API must be checked against developer.apple.com (append `.md` to doc URLs), and code re-read for typos/imports/labels.

| Agent | Owns (may edit/create) | Must NOT touch |
|---|---|---|
| **A – game flow** (3.1, 3.2, 3.3, game part of 3.6, Homework B stars/timer) | `ViewModels/GameViewModel.swift`, `Models/Scoring.swift` (+ new Models files), `Views/Game/**` incl. `Map/` | Home, Settings, Passport, App/ContentView, Services, cities.json, Assets, City+Clues.swift |
| **B – multimedia shell** (3.4 SoundPlayer, 3.5 onboarding, splash part of 3.6) | new files in `Services/` (SoundPlayer only), `Views/Onboarding/`, `Views/Splash/`, new files in `Views/Components/`; edit `GeoDeducrApp.swift`, `Views/ContentView.swift`, `Utils/Logger+App.swift` | Views/Game, Views/Home, ViewModels, Models, cities.json, Assets |
| **C – live weather** (3.7) | new `Services/WeatherService.swift`, new `Models/CurrentWeather.swift` (+ a pure text-formatting function in a new Models file); integration into GameViewModel/City+Clues only **after A is merged** | everything else |
| **D – content & media** (2.6, cities to 15, hello audio, sound effects, CREDITS) | `Resources/cities.json`, `Resources/Audio/**`, `Assets.xcassets/<city>.imageset`, `docs/CREDITS.md`, `docs/MEDIA_TODO.md` | all Swift files |

Shared file names agreed between agents: video `tutorial.mp4` (Resources/); sound effects `pin_drop.m4a`, `clue_reveal.m4a`, `round_result.m4a` (Resources/Audio/); greetings `hello_<cityid>.m4a` referenced by `hello_audio` in cities.json (`SoundEffect` enum in SoundPlayer: pinDrop = "pin_drop", clueReveal = "clue_reveal", roundResult = "round_result"); photos = asset name equal to the city `id`. UserDefaults keys: `isSoundOn` (default true), `hasSeenOnboarding`.

### Agent A brief
Implement 3.1, 3.2, 3.3 and the game-screen part of 3.6 following the Module 1 PDF (`pdftotext -layout docs/GeoDeducr/IOS_288388_GeoDeducr_2026.pdf -`: modes, Pause, Round result, Game summary, transitions, accessibility).
1. **Game summary**: after round 5 → `GameSummaryView`: stars (rule as a static func in Scoring, thresholds from the PDF: 5,000 / 12,000 / 20,000), total, list of the 5 rounds (city, km, points), "Play again" (same mode) and "Home". ViewModel gets e.g. `isGameOver`, `stars`, `restartGame()`.
2. **Timed modes** (Daily 60 s, Speed run 30 s, Blitz 15 s): countdown in the panel header; behaviour at time-out and any clue auto-reveal exactly as the PDF says (if a pin exists score it, else 0, unless the PDF says otherwise). Testable timing in the ViewModel (`roundDeadline: Date?` / `tick(now:)`), driven from the View by `TimelineView(.periodic(from:by:))` or a `.task` loop with `Task.sleep(for:)`. Stops while paused and after the result. Last 10 s in `.feedbackDanger`.
3. **Pause**: pause button (pause.fill) replaces ✕ → `PauseOverlay` (`.ultraThinMaterial`): Resume, Restart, Quit to Home (existing confirmation alert). Pause freezes the timer.
4. **Animations**: clue insertion transition, score count-up with `.contentTransition(.numericText())`, `MKMarkerAnnotationView.animatesWhenAdded = true`; respect `accessibilityReduceMotion`.

### Agent B brief
1. **`Services/SoundPlayer.swift`**: class wrapping `AVAudioPlayer` (AVFAudio), `play(_:)` by name from the bundle, keeps the current player alive, logs missing files/errors, respects `isSoundOn`, audio session category chosen and justified from Apple docs (e.g. `.ambient`: mixes with music, respects the silent switch), `enum SoundEffect: String`. Don't wire into game screens; document where A/the student should call it (pin placed, clue unlocked, result shown, "Hear hello").
2. **Onboarding** (`Views/Onboarding/`): paged `TabView` `.tabViewStyle(.page)`: page 1 `VideoPlayer` with `AVPlayer` from `tutorial.mp4` (placeholder if missing), rule cards from the PDF, "Let's play". Shown once via `@AppStorage("hasSeenOnboarding")`; Settings can replay by resetting the flag.
3. **Splash** (`Views/Splash/SplashView.swift`): SkyBackground + LogoView + spinning `globe.europe.africa.fill` (no spin with Reduce Motion) + "Loading…", ~1.5 s, then onboarding (first launch) or the tabs. Small launch-state enum in the root view.

### Agent C brief
`WeatherService` with `URLSession` async/await against **Open-Meteo** (`https://api.open-meteo.com/v1/forecast?latitude=…&longitude=…&current=temperature_2m,weather_code`; no key; verify current API + terms/attribution on open-meteo.com and add to CREDITS), `Codable` response model, HTTP status check, errors thrown and logged, a pure function turning (weather?, local time) into the live clue text, e.g. "It's 14°C and cloudy. Local time is 15:40." (WMO weather codes → words), fallback to local time only. Loading/error states as in W5. Integration after A: fetch at round start (`.task`/async in the ViewModel), replace clue 1 text when it arrives; never block the round.

### Agent D brief
1. cities.json → **15 cities** across continents (keep the 5; e.g. New York, Cairo, Sydney, Rio de Janeiro, Mumbai, Rome, Istanbul, Cape Town, Mexico City, Seoul); same schema (snake_case, 4-decimal coordinates, IANA time zone, photo = id, hello_audio only if the file exists); ≥2 geography, ≥2 language (greeting + currency), ≥1 food, ≥1 famous_for; clues never name city or country; early clues genuinely ambiguous; **fact-check every fact** (and the existing 5); validate JSON.
2. One photo per city from Wikimedia Commons (API `action=query&prop=imageinfo&iiprop=url|extmetadata&iiurlwidth=1200`) or Openverse: landmark/skyline, no recognizable people, CC0/PD/CC BY/CC BY-SA; JPEG ~1200 px, quality ~80, **metadata stripped**; asset `Assets.xcassets/<id>.imageset/` (+ Contents.json in Apple's format).
3. Greetings `hello_<id>.m4a` from Wikimedia Commons pronunciation recordings (Lingua Libre), converted to AAC with ffmpeg; 3 CC0/CC BY sound effects.
4. `docs/CREDITS.md` rows (TASL + license URL + date + file path); check Nunito (OFL) and Luckiest Guy licenses on Google Fonts. Tutorial video row = own recording.
5. Anything blocked → `docs/MEDIA_TODO.md` with direct URLs, target names and conversion commands.

---

## 8. Next lab test checklist

1. Pull; open **GeoDeducr.xcodeproj**; iPhone simulator; ⇧⌘K; ⌘B (send screenshots of the first error).
2. Game: satellite loads; thin white borders; country names, more when zooming, never overlapping; zoom stops at ~5 km; tapping a country name still drops the pin; Confirm → green star + dashed line, camera shows both above the panel; Next round → back to world; Few hints max 3 clues, Blitz 2; ✕ → alert. Console: "Loaded 5 cities", "Loaded 177 country outlines", "Round N: … points".
3. Performance smooth when panning (Simulator and iPhone).
4. Step 1.8: Signing & Capabilities → Team (Apple Account), real bundle id, Developer Mode on the iPhone, run. Check iPhone 13 mini and a Pro Max simulator.
5. Commit + push from Xcode.

---

## 9. Teaching record (quizzes already done)

Part 1 (tabs, @Binding, fullScreenCover(item:), Button vs onTapGesture, ContentUnavailableView, git rm --cached), Part 2 (optionals in Codable, convertFromSnakeCase, model without SwiftUI, computed property, ClueKind order, Clue id), Part 3 (throws + do/catch, private(set), scoring example 3 clues + 412 km = 2,845, Few hints prefix(3), caseless enum namespace, time zone formatting), Part 4 (MapProxy convert, imagery style, MapCameraBounds, @Observable child as plain property, missing asset placeholder, .task start once), map polish (why custom borders, CodingKeys, borders failure only logged, .automatic framing). **Not yet taught:** `UIViewRepresentable` + Coordinator + delegate pattern, MKMultiPolygon/renderers, annotation views, displayPriority/collision; teach and quiz these before the defence.

Lecture slides (W2 devices/UI-UX, W3 multimedia/copyright, W4 Xcode rules/structure/MVVM/Git, W5 Swift basics/core libraries) were uploaded in the claude.ai chat; their rules are summarised in `docs/PROFESSOR_RULES.md`. Ask the student to copy the PDFs into `docs/lectures/` so Claude Code can read them.
