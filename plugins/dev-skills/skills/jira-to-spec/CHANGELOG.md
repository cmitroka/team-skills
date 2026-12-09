# Changelog: jira-to-spec

## 1.3.0 - 2026-12-09

- Missing `.jira-spec.json`: before stopping, look on other branches (`git log --all -- .jira-spec.json`). When another branch has the file and the default branch does not, tell the dev which branch has it and that it isn't on the default branch yet, then use that copy for this run with their OK. Don't recreate the file on the story branch. The spec commit stays the spec file only, staged by explicit path.

## 1.2.0 - 2026-12-08

- Test depth: if the repo's spec template has a `Test depth` line in its header, set it to `standard` (don't add the line if the template has none). At the approval step, tell the dev that the dev or team can change it to `extended` during spec review.

## 1.1.0 - 2026-12-08

- Per-story folders: `specPath` supports `<KEY>` and `<n>` and can point into a story folder, for example `specs/<KEY>-<n>/spec.md` (recommended). The skill creates the story folder if needed. If a spec for the story exists in the other layout, it stops instead of creating a second spec.

## 1.0.0 - 2026-12-08

- Initial version. Generic shared skill for every project: reads project key, Human AC field, required status, branch pattern, and spec paths from the repo's config (`.jira-spec.json` or a `jira-to-spec` section in `AGENTS.md`) and repo docs. Stops with a clear message instead of guessing when the config is missing.
