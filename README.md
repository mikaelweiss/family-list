# Family List

## What

Reads from an endpoint and displays individuals and family members in a list

## How to run it

Open in Xcode and click run
OR
Run from the terminal using xcbuild

## Decisions I made

- iOS 18 in case someone running the code is using an older phone.
- I used xcodegen to generate the project. This helps in a lot of ways. You can review the yaml, less merge conflicts, the folder tree is the truth, agents and scripts can add files safely, settings are explicit and searchable, and it also helps with reproducibility. There are some cons as well (need xcodegen, two source of truth, extra work every once in a while), but the pros outweigh the cons.
- @../family-list/docs/adr/0005-refresh-replaces-the-list.md . Given the fixed list, I chose to leave out cursors, watermarks, and pending deletions. Also no incremental sync or local edits. I would implement all of that if I were dealing with normal CRUD.
- AppError currently covers every area of code. In the future, each area of code would get it's own Error type.
- @../family-list/FamilyList/FamilyListApp.swift I usually use singletons allowing me to init the ViewModel inside the view. I decided here to not use singletons, which requires I pass in the ViewModel upstream. I think this could be improved with more time.

## Known gaps

- @../family-list/docs/adr/0005-refresh-replaces-the-list.md . Given the fixed list, I chose to leave out cursors, watermarks, and pending deletions. Also no incremental sync and no local edits.

## What I'd do with another day

- @../family-list/FamilyList/FamilyListApp.swift I usually use singletons allowing me to init the ViewModel inside the view. I decided here to not use singletons, which requires I pass in the ViewModel upstream. I think this could be improved with more time. With another day I'd think more about how I could implement the ViewModel in a way that doesn't require upstream injection. Just for simplicity's sake.
- Make the UI prettier

## Roughly how long I spent
