# Family List

iOS app (SwiftUI, SwiftData) that lists people from a public JSON records API and keeps everything loaded viewable offline.

## Commands

`scripts/setup.sh` checks for xcodegen, swiftformat, swiftlint and xcbeautify, generates the project, and points git at `.githooks` (pre-commit runs swiftformat, swiftlint and an em dash check). CI runs the same checks plus tests on pushes to `main` and on PRs.

`FamilyList.xcodeproj` is generated from `project.yml` and committed. Run `xcodegen generate` after changing `project.yml` or adding files.

Always use `set -o pipefail` and `xcbeautify`; without them xcodebuild can hang on output buffering.

```bash
set -o pipefail && xcodebuild test -project FamilyList.xcodeproj -scheme FamilyList -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' 2>&1 | xcbeautify
```

Add `-only-testing:FamilyListTests/<Suite>` to run one suite, or replace `test` with `build` to build only.

## Conventions

- `docs/adr/` holds short, dated, immutable records of structural decisions. Read them before changing architecture, add one only for a decision of that weight, and never edit an existing record.
- `@Observable`, not `ObservableObject`/`StateObject`. Default SwiftUI navigation.
- Swift Testing only. No XCTest, no UI tests.
- No force unwraps. Errors are thrown and logged, never swallowed with `try?`.
- Log through the `Log` categories (`Log.network`, `Log.storage`, `Log.view`), using `self.` inside interpolations.
- Accessibility labels on every image.
- Prefer `var items = [String]()` over `var items: [String] = []`.
- Comments say why, never how, and never narrate history.
- Every Swift file starts with the same header as the existing files (Created by Mikael Weiss on 9/14/26).
