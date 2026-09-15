# Family List

An iPhone app that lists people from a records service and shows a profile for each one. Everything you have loaded stays viewable offline.

## How to run it

Open `FamilyList.xcodeproj` in Xcode, pick an iPhone simulator, and press Run.

Tests: Product > Test in Xcode, or from the terminal:

```sh
set -o pipefail && xcodebuild test -project FamilyList.xcodeproj -scheme FamilyList -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' 2>&1 | xcbeautify
```

If you want the linters and the git hooks, `scripts/setup.sh` checks for the tools and wires them up. That is optional and only for devx/working on the code.

## How it is put together

Three folders under `FamilyList/`:

- `Application/`: Application logic specific to iOS as a client.
- `Domain/`: Domain logic that is client agnostic.
- `Presentation/`: UI code; what the user sees.

Structural decisions are recorded in `docs/adr/`.

## Decisions I made

### Which store, and how the app talks to it

I went with SwiftData. It's built in, I get a real schema and predicates, and `@Query` means the views update after a save without me wiring anything up. All the writes go through one `ModelActor` that runs on a background context. It fetches the list, upserts by id, deletes anything the response doesn't have anymore, and saves once. The views just read with `@Query`. I would go with GRDB if I had more time. Since I haven't used GRDB before, I'd have to learn it.

### If the list were 100,000 people

I'd sync using `updated` and `lastModified` and save in batches. Search would move out of memory and into a predicate. Portraits would load when a row shows up on screen instead of all at once during refresh. The structure would stay the same, it's really just the bodies of the store methods that would change.

### When to fetch

The list refreshes on launch and on pull to refresh. A profile gets fetched every time you open it. In both cases whatever is already cached shows up first and then the fetch updates it. A list refresh never touches the profile fields, so a profile you already opened survives the next refresh.

### Offline portraits

Portraits are files on disk under Application Support, one per person, downloaded once. The database only keeps the path.

### Loading, empty, and failure

Loading is a spinner. If there's nothing stored yet you get a "No People" view that tells you to pull to refresh once you're online. If the list refresh fails you get an alert. If a profile fails and isn't cached you get an unavailable view with a Retry button. If a profile fails but is cached, you just see the cached one and the failure only gets logged.

### A response that isn't what I expected

Decoding is currently strict. If a field is missing or a value isn't one the app knows, the whole response is rejected, nothing on the device changes, and the user gets an error they can retry. Cached data always survives a bad response. That's too blunt: one bad row shouldn't take out the other fifteen. I ran out of time to fix this. For this specific case, even if most fields were missing, then you could still display a lot of data. I'd ideally like to handle that correctly.

### Sorting and display

The list is sorted by surname, then given name. Birth and death dates show the display string from the server as is. Anything that sorts or computes uses the integer year. Lifespans read like "1868 to 1941", or "Born 1868" for the living person.

### Tapping a relative

Navigation is by person id, so tapping a relative just opens the same profile screen. If that relative was never opened before, the screen fetches them and shows whatever it already has in the meantime.

### Other

- iOS 18 in case someone running the code is using an older phone.
- Given the fixed list, I chose to leave out cursors, watermarks, and pending deletions. Also no incremental sync or local edits. I would implement all of that if I were dealing with normal CRUD. See `docs/adr/0005-refresh-replaces-the-list.md`.
- AppError currently covers every area of code. Everything that throws is `throws(AppError)`, so a view model only has to catch one type. In the future, each area of code would get its own Error type.
- I usually use singletons, which lets me init the ViewModel inside the view. I decided here to not use singletons, so the App is the composition root and passes the store down. The upside is every test builds its own in-memory container and mock API and they all run in parallel. The downside is a few more init parameters.
- I used xcodegen to generate the project. This helps in a lot of ways. You can review the yaml, less merge conflicts, the folder tree is the truth, agents and scripts can add files safely, settings are explicit and searchable, and it also helps with reproducibility. There are some cons as well (need xcodegen, two sources of truth, extra work every once in a while), but the pros outweigh the cons. The generated project is committed, so you don't need xcodegen to open it.
- No UI tests. I don't think UI tests are worth it in 99% of cases.

## Tests

Fifty tests, all Swift Testing, no UI tests. Here's what I tested and why.

- Decoding, against the real responses I saved under `FamilyListTests/Fixtures/`. This covers the count, the one living person with a null death, imprecise birth dates staying as text while the year stays an integer, portrait paths being relative, and an unknown relationship failing to decode instead of being guessed at.
- The API client, with the transport injected so there's no real network. URL building, resolving the portrait path, and every failure mapping.
- The store, against an in-memory container and a mock API. Insert, update, delete what's missing, a failed fetch leaves the rows alone, two refreshes at once still leave one row per person, a refresh keeps a loaded profile, and one failed portrait doesn't fail the whole refresh.
- The portrait store, against a temp directory.
- The view models, for error and loading state and the search filter.

## Dependencies

None. The dev tools (xcodegen, swiftlint, swiftformat, xcbeautify) are optional and only for devx/working on the repo.

## Known gaps

- If a portrait changes on the server it never gets refetched.
- A profile is fetched every time you open it, even when it's cached.
- Search only matches given name and surname, and it's in memory.
- Refresh downloads all sixteen portraits up front. Fine for sixteen, wrong at scale.
- First launch with no network shows the empty state and an alert, and there's nothing else to do until you're online.
- One bad row rejects the whole response. With more time I'd decode rows independently, keep the ones that work, store an unknown `relationship` as the raw string, and only prune the local list against a complete response. I'd also add better resilience for malformed or unexpected data. There's still a lot you can display in the UI with missing or incorrect data.

## What I'd do with another day

- Make the UI prettier
- Get rid of `@Query`. Fetching should happen through the ViewModel. Takes more time to set up, but better final result. By using `@Query` you're locked in to the limitations it has
- Performance improvements - cursor, GRDB.
- Switch to GRDB. SwiftData has caused me many a headache. See: [SwiftData](https://vault.mikaelweiss.dev/developer/learnings/swift-data/)
- Spend more time verifying tests are focused and helpful
- Personal preference: Given: Click Person A, Click Relative (Person B), Click Person A; Current: Navigate forward to Person A; My preference: Navigate back to Person A instead of adding to the stack.
- Organize Applications folder better
- Fix github CI. It currently fails.

## Roughly how long I spent

4 hours
