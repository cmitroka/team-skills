# Changelog: implement-spec

## 1.0.0 - 2026-12-08

- Initial version. Test-first implementation of an approved, committed spec: checks preconditions, writes failing tests for every test plan row, confirms they fail for the right reason, saves pre-implementation results and commits the tests, implements within `maxAttempts` (default 5), saves post-implementation results and commits separately, then summarizes the AC-to-test mapping. Uses the shared `.jira-spec.json` config plus `testCommand` (string or named object), `testResultsPath`, and `maxAttempts`.
