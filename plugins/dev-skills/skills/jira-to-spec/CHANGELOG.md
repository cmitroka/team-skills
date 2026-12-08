# Changelog: jira-to-spec

## 1.1.0 - 2026-12-08

- Per-story folders: `specPath` supports `<KEY>` and `<n>` and can point into a story folder, for example `specs/<KEY>-<n>/spec.md` (recommended). The skill creates the story folder if needed. If a spec for the story exists in the other layout, it stops instead of creating a second spec.

## 1.0.0 - 2026-12-08

- Initial version. Generic shared skill for every project: reads project key, Human AC field, required status, branch pattern, and spec paths from the repo's config (`.jira-spec.json` or a `jira-to-spec` section in `AGENTS.md`) and repo docs. Stops with a clear message instead of guessing when the config is missing.
