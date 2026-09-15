# XcodeGen with a committed project

Date: 2026-09-14
Status: Accepted

## Context

A hand-managed Xcode project file produces noisy diffs and merge conflicts, so hand-editing the project was rejected. Generating the project on demand and leaving it out of git was also rejected, because requiring xcodegen to open the project would block anyone without it.

## Decision

`project.yml` is the source of truth, and the setup script regenerates the project. The generated Xcode project is committed, so the app opens in Xcode with no tooling.

## Consequences

Project edits happen in a short YAML file. Anyone can clone and press run. The cost is that a change to `project.yml` must be followed by regeneration, and the generated project's diff comes along with it.
