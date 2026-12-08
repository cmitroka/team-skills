# Changelog: implement-spec

## 1.1.0 - 2026-12-08

- Per-story folders: `specPath` and `testResultsPath` support `<KEY>` and `<n>`. When `testResultsPath` has placeholders (recommended `specs/<KEY>-<n>`), results are written as `pre-implementation.md` and `post-implementation.md` in that folder. When it has none (older flat style), the older `<KEY>-<n>-pre-implementation.md` and `<KEY>-<n>-post-implementation.md` names are kept.

## 1.0.0 - 2026-12-08

- Initial version. Test-first implementation of an approved, committed spec: checks preconditions, writes failing tests for every test plan row, confirms they fail for the right reason, saves pre-implementation results and commits the tests, implements within `maxAttempts` (default 5), saves post-implementation results and commits separately, then summarizes the AC-to-test mapping. Uses the shared `.jira-spec.json` config plus `testCommand` (string or named object), `testResultsPath`, and `maxAttempts`.
