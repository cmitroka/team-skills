# Changelog: implement-spec

## 1.3.0 - 2026-12-09

- Working tree: unrelated pre-existing changes are saved as a baseline and left untouched. Each commit stages only the files this run changed for the story, by explicit path, and the staged list is checked against the baseline before the commit. Left-out changes are listed in the summary. The run still stops when a baseline path overlaps a file the story will modify, or when a rebase, merge, or cherry-pick is in progress.
- Missing `.jira-spec.json`: before stopping, look on other branches. When another branch has the file and the default branch does not, tell the dev and use that copy for this run with their OK. Don't recreate the file on the story branch.
- Missing test harness: when a test command fails because a harness file is missing (for example `web/karma.conf.js`), report whether it is on the default branch or another branch. Don't create or recreate harness files as part of the story.

## 1.2.0 - 2026-12-08

- Test depth: read `Test depth` from the spec. `standard` or a missing line means at least one test per AC item (a missing line is noted in the summary). `extended` adds edge cases, negative and error paths, boundary values, and NFR checks, listed in a separate Extended tests table mapped to the AC item each extends. Any other value: stop and ask. Never changes the depth and doesn't ask at run time.

## 1.1.0 - 2026-12-08

- Per-story folders: `specPath` and `testResultsPath` support `<KEY>` and `<n>`. When `testResultsPath` has placeholders (recommended `specs/<KEY>-<n>`), results are written as `pre-implementation.md` and `post-implementation.md` in that folder. When it has none (older flat style), the older `<KEY>-<n>-pre-implementation.md` and `<KEY>-<n>-post-implementation.md` names are kept.

## 1.0.0 - 2026-12-08

- Initial version. Test-first implementation of an approved, committed spec: checks preconditions, writes failing tests for every test plan row, confirms they fail for the right reason, saves pre-implementation results and commits the tests, implements within `maxAttempts` (default 5), saves post-implementation results and commits separately, then summarizes the AC-to-test mapping. Uses the shared `.jira-spec.json` config plus `testCommand` (string or named object), `testResultsPath`, and `maxAttempts`.
