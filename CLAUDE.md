# GeoDeducr – instructions for Claude

Read this file first, then `docs/HANDOFF.md` (current state + next tasks), `docs/ROADMAP.md` (plan), `docs/PROFESSOR_RULES.md` (lecturer's rules) and `docs/LEARNING_LOG.md` (progress log).

## Who / what
- Student: **German Moll**, index **288388**. Course **Mobile Applications for iOS 2026**, Politechnika Wrocławska, lecturer **mgr inż. Oleksandr Yeroshkin**. Solo project.
- App: **GeoDeducr**: guess a city from clues that go from vague to revealing, by dropping a pin on a **satellite** map. Points = clue maximum − distance penalty. 8 screens designed in Module 1 (Figma + PDF in `docs/GeoDeducr/`).
- Repo: GitHub `mollgerman/GeoDeducr` (public), branch `main`.

## Course rules that decide grades (from the course PDF)
- Module 1 (classes 2–4, Figma mock-up + PDF): **done**.
- **Module 2 (classes 5–12): the app + a PDF describing the project structure.** Assessed in the module's last class, ~15 min oral defence per person.
- Module 3 (classes 13–14): a document describing the tests performed and the results.
- Late module → can be passed at the next class, **max grade 3.0**. Max 2 absences.
- Submit each module via Microsoft Teams as **`IOS_288388_GeoDeducr_2026.zip`** (wrong name/extension = not graded).
- App must: run on a **real iPhone**, contain **≥ 15 images**, **≥ 1 video**, **≥ 1 audio file**, **animations**; solo = ≥ 3 screens (8 designed).

## How the student wants to work (follow strictly)
1. **The student must be able to explain every line** in the oral defence. Work in **small steps**; after each step: short explanation of the concepts + the official source, then a **short multiple-choice quiz** (4–6 questions). Before each assessment: a "mock defence" (student explains files, Claude asks questions).
2. **Check everything against Apple's official documentation** (developer.apple.com; tip: append `.md` to a documentation URL to get markdown) **and the lecture slides** (`docs/PROFESSOR_RULES.md`). The original slides are in `docs/lectures/` (local only, git-ignored; `pdftotext -layout` reads them). Cite the source of each key API. Where Apple and the lecturer differ, follow the lecturer, and say which rules are the lecturer's conventions vs. Apple requirements.
3. **Ask before design decisions** (scoring, what the map shows, cutting features). Short answers. Don't generate whole features unasked.
4. Keep `docs/LEARNING_LOG.md` (session notes) and the Progress table in `docs/ROADMAP.md` up to date at the end of every session.
5. Commit messages in the lecturer's style: "Add … / Fix … / Update …", small commits. **No `Co-Authored-By` line or any other attribution trailer** (asked by the student on 30 Nov 2026).

## Code rules (lecturer W4/W5 + project decisions)
- **MVVM**: View → ViewModel → Model. Views only read ViewModel state and call its methods. ViewModel = `@MainActor @Observable final class`, state `private(set)`. Loading/network in `Services/` (`throws`, `do/catch`, never `try!`, never force-unwrap `!`).
- **One type per file, file name = type name** (lecturer's convention; nested helper types allowed). Extensions in `Type+Topic.swift`.
- `let` by default, `private` by default, small views (split long `body`), `#Preview` in every view file, **`Logger` (Utils/Logger+App.swift) instead of `print`**.
- Screens that load data show loading / error (with retry) / empty / data; use `ContentUnavailableView`.
- Saving: settings → `@AppStorage`; app data (passport) → **SwiftData**.
- `NavigationStack` (never `NavigationView`), `TabView` with the `Tab(…, systemImage:)` API.
- Icons = SF Symbols (never in the app icon). Tappable things are `Button`s. HIG 44×44 pt tap targets. Accessibility labels on custom controls.
- Design system only: fonts `Font.gd…` (Utils/Font+Theme.swift), Color Sets from Assets (`Color.outline`, `.surfaceCard`, `.accent` …), `.chunkyBackground(fill:lip:cornerRadius:lineWidth:lipHeight:)` for the toy look (shadow on the shape, never on text).
- Media: see `docs/PROFESSOR_RULES.md` §4; every file in `docs/CREDITS.md` (TASL + date).

## Environment facts (important)
- **Lab Mac** (user `stud`): project at `~/Documents/288388/GeoDeducr`. **Xcode 27.1**, iOS 27 SDK, deployment target iOS 27.0, **Swift 5 language mode**, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, **buildable (synchronized) folders**: every file under `GeoDeducr/` is compiled/bundled automatically, resources are copied flat into the bundle (`Bundle.main.url(forResource:withExtension:)` finds them by name). Bundle identifier is still the template placeholder → set Team + a real bundle id for the iPhone run.
- **Always open `GeoDeducr.xcodeproj`**, never the folder. Opening the folder gives a "Files.xcfilescontainer" workspace where each file builds alone → fake "cannot find X in scope" errors (happened twice). Destination must be an iPhone simulator, not "My Mac".
- Linker "Undefined symbol" after changing an init → stale build: ⇧⌘K, or delete `~/Library/Developer/Xcode/DerivedData/GeoDeducr-*`.
- MapKit console lines (`satellite.styl`, `default.csv`, CAMetalLayer, PointerUI) are harmless Apple noise. Our own logs: filter the console for "Loaded".
- **Windows PC** (home): clone at `C:\Users\German Moll\source\repos\GeoDeducr`. No iOS build on Windows → code written at home is first compiled at the next lab; plain Swift can be tested on swiftfiddle.com. Windows git uses CRLF (`core.autocrlf`), so files can show as "M" with only line-ending differences: check with `git diff --ignore-cr-at-eol`.
- Figma file key **`Co7Yy33YhODj1iVX3s00fA`** (design system: colour variables, Nunito/Luckiest Guy text styles whose descriptions contain the SwiftUI code, lip effect styles; components Mode Card, Clue Card, Logo; frame "iPhone 17 - Home (Styled)").
