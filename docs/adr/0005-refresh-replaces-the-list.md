# Refresh replaces the list

Date: 2026-09-14
Status: Accepted

## Context

The API is read-only and returns the entire set of people in one response. An incremental sync engine with cursors, watermarks, and pending deletions was the rejected alternative: it is far more than a read-only feed needs.

## Decision

A refresh fetches the whole list, upserts each person by id, deletes any stored person whose id is absent from the response along with that person's portrait file, and saves once. There is no incremental sync and no local edits.

## Consequences

The store is idempotent, so two overlapping refreshes leave the same rows, and a failed refresh leaves the previous rows untouched because the save happens only after decoding succeeds. The cost is one full download per refresh, which is fine for a few kilobytes.
