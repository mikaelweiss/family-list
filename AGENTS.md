# AGENTS.md

## Overview

Family List is an iOS app that shows a list of people fetched from the public JSON API

## Architecture

Three folders under `FamilyList/`:

- **`Application/`** - API client, stores, logging, errors.
- **`Domain/`** - SwiftData models.
- **`Presentation/`** - views and view models.

`docs/adr/` holds short, dated, immutable records of why a structural decision was made, so it is not relitigated. Write one only for a decision of that weight, and never edit an existing record.

## Swift Conventions

- SwiftUI for all UI. `@Observable` for observable state, not `ObservableObject`/`StateObject`
- Default SwiftUI navigation (`NavigationStack`, `TabView`)
- Swift Testing for unit tests. No XCTest. No UI tests
- No force unwraps
- Accessibility labels on every image
- camelCase for variables and functions, PascalCase for types and protocols
- Concise Swift: `var items = [String]()` over `var items: [String] = []`
- Logging uses the `Log` enum categories: `Log.network`, `Log.storage`, `Log.view`. Interpolation uses `self.`: `Log.storage.error("Failed for: \(self.personId)")`
- Errors are thrown and logged. Never swallow one with `try?`
- Comments say why, never how. No comment narrates history or a past implementation
- Never type an em dash, in code, comments, strings, or docs
- Every Swift file starts with this header

```swift
//
//  FileName.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//
```

## Commands

`scripts/setup.sh` is the one command setup. It installs nothing: it checks that xcodegen, swiftformat, swiftlint, and xcbeautify are on PATH, generates the Xcode project, and points git at `.githooks`.

The pre-commit hook runs swiftformat, swiftlint, and an em dash check on staged files. CI runs those same checks plus the tests on every push to `main` and every pull request.

`FamilyList.xcodeproj` is generated from `project.yml` with `xcodegen generate`, and the generated project is committed. Regenerate it after changing `project.yml` or adding files.

`set -o pipefail` + `xcbeautify` are required. Without them xcodebuild can hang on output buffering.

Build:

```bash
set -o pipefail && xcodebuild -project FamilyList.xcodeproj -scheme FamilyList -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' build 2>&1 | xcbeautify
```

Test:

```bash
set -o pipefail && xcodebuild test -project FamilyList.xcodeproj -scheme FamilyList -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' 2>&1 | xcbeautify
```

Test a single suite:

```bash
set -o pipefail && xcodebuild test -project FamilyList.xcodeproj -scheme FamilyList -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' -only-testing:FamilyListTests/PersonStoreTests 2>&1 | xcbeautify
```
