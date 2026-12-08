# Changelog: jira-to-spec

## 1.0.0 - 2026-12-08

- Initial version. Generic shared skill for every project: reads project key, Human AC field, required status, branch pattern, and spec paths from the repo's config (`.jira-spec.json` or a `jira-to-spec` section in `AGENTS.md`) and repo docs. Stops with a clear message instead of guessing when the config is missing.
