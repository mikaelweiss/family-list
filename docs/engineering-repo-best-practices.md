# Engineering Repo Best Practices

Best practices that set a repo up for success with agent engineering — so you can effectively deploy coding agents against the repo and get good results.

**Rubric version:** `item-credit-v1` · **Effective date:** 2026-09-04

## Documentation & Context

1. **Skills / reusable prompt workflows** — saved, repeatable instructions an agent can invoke like a function, instead of re-explaining a task each time.
2. **AGENTS.md** — tells AI coding agents how to work in the repo (conventions, build commands, do's/don'ts). The tool-agnostic sibling of CLAUDE.md.
3. **Architecture decision records (ADRs)** — short, dated, immutable docs capturing _why_ a structural decision was made, so it isn't relitigated.
4. **Runbooks** — step-by-step operational guides for recurring tasks (roll back a deploy, rotate keys).
5. **API contract docs (OpenAPI / protobuf)** — the formal definition of the wire shape; clients and servers generate from it to stay in sync.
6. **README with setup & run instructions** — the front door: what it is, how to install, how to run it.
7. **Changelog with migration notes** — user-facing record of what changed per release, including upgrade steps.
8. **On-call playbooks** — incident-response scripts: what to check, who to page, how to triage.
9. **CODEOWNERS** — maps paths to the people/teams who must review changes there; auto-assigns reviewers.

## Guardrails & Enforcement

10. **Linters (ESLint, golangci-lint, ruff)** — flag suspicious or non-idiomatic code automatically.
11. **Formatters (Prettier, gofmt, Black)** — auto-rewrite code to a canonical style, ending style debates.
12. **Type checking (TypeScript strict, mypy)** — static verification that values are used as the right types before runtime.
13. **Pre-commit hooks** — checks that run automatically on `git commit` to catch problems before they're recorded.
14. **Commit message conventions** — agreed format (e.g., Conventional Commits) enabling automation like changelog generation.
15. **Branch protection rules** — block direct pushes/force-pushes to important branches and require review.
16. **Required CI checks before merge** — gates that prevent merging until tests/builds pass.
17. **Dependency allow-lists / deny-lists** — explicit rules for which third-party packages may or may not be used.
18. **License compliance scanning** — automated checks that dependency licenses are legally compatible.
19. **Secret scanning (truffleHog)** — detect leaked API keys/passwords/tokens in code and history.
20. **SAST / static analysis gates** — security-focused static scanning that blocks merges on detected vulnerabilities.
21. **Max complexity limits** — enforced ceilings on how convoluted a function can be (e.g., cyclomatic complexity), forcing refactors.
22. **Import boundary enforcement** — rules preventing modules from importing across architectural layers they shouldn't.

## Testing & Feedback Loops

23. **Unit tests** — fast tests of individual functions/components in isolation.
24. **Integration tests** — verify multiple components work together (e.g., code + database).
25. **Snapshot / golden-file tests** — compare output against a stored "known-good" reference; fail on unexpected diffs.
26. **Contract tests (Pact)** — verify a service's API matches consumer expectations, independently on both sides.
27. **End-to-end tests (Playwright)** — drive the whole app like a real user through a browser to confirm full flows.
28. **Visual regression tests** — screenshot-diffing to catch unintended UI changes.
29. **Test coverage thresholds** — minimum % of code exercised by tests, enforced in CI.
30. **Mutation testing** — deliberately introduces bugs to check whether tests actually catch them (tests the tests).
31. **Load / performance benchmarks** — measure throughput/latency under stress to catch performance regressions.
32. **Flaky test quarantine** — isolate intermittently-failing tests so they don't block everyone while being fixed.
33. **Structured CI output** — machine-readable test/build results so failures are easy to parse and act on.
34. **Deterministic test fixtures** — fixed, reproducible test data/state so tests behave identically every run.
35. **Smoke tests for deploys** — a handful of quick "is it alive?" checks run right after deploy.

## Environment & Tooling

36. **Devcontainer config** — a defined, containerized dev environment so everyone (and CI) develops in identical conditions.
37. **One-command setup (make dev)** — a single command that bootstraps the whole project, minimizing onboarding friction.
38. **Seed scripts for local databases** — populate a local DB with realistic starter data.
39. **MCP servers for external tools** — repo-local or centrally managed Model Context Protocol access to external systems/APIs.
40. **Scoped secrets per environment** — credentials separated and limited per environment (dev/staging/prod) to limit blast radius.
41. **Preview environments per PR** — a live, disposable deployment per pull request so reviewers and tests can exercise changes in isolation.
42. **Hot-reload / watch mode** — auto-rebuild/refresh on file save for tight feedback while developing.
43. **Structured logging (JSON)** — logs emitted as structured data instead of plain text, making them queryable.
44. **Observable traces and metrics** — instrumentation that shows what the system is doing in production.
45. **Feature flags with local overrides** — runtime toggles to turn features on/off, with local override for testing.
46. **Database migration tooling** — versioned, repeatable schema-change management.
47. **Dependency update automation** — Pattern repos are covered automatically by org-wide Wiz; treat this item as Met and do not recommend enabling Dependabot. For other owners, look for Dependabot, Renovate, or equivalent automation.
48. **Reproducible builds (lockfiles)** — pinned dependency versions so a build produces identical output anywhere, anytime.

## Documentation & Context (agent dispatch)

49. **Agent-dispatch manifest (`.agents/pattern-agents.json`)** — machine-readable repo metadata (GitHub repo, ClickUp list, Slack channel, Datadog service, skills plugins, optional per-account AWS profiles) letting a dispatched agent self-configure instead of guessing IDs.
