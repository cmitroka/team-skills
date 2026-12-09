# dev-skills

Shared skills for developers. Every developer on the team uses the same skills from this plugin, installed centrally through the team marketplace, instead of keeping their own copies in each repo.

## Skills

- `jira-to-spec`: turns a Jira story into a spec file in the repo. It reads the story through the Atlassian (Jira) MCP, uses Human AC only (never AI Proposed AC), checks the story is in the team's in-progress status, creates the story branch, and fills the repo's spec template with Human AC copied word for word and one test row per AC item. It stops for the dev to approve, then commits only the spec. It never overwrites an existing spec, and it posts a Jira comment only with the dev's OK.

- `implement-spec`: implements an approved, committed spec test-first. It checks the preconditions (spec committed, on the story branch). Unrelated uncommitted changes stay as they are: it records them as a baseline and commits only this run's story files by explicit path. It stops if one of those changes touches a file the story will modify, or if a rebase, merge, or cherry-pick is in progress. It writes tests for every row of the spec's test plan, and confirms they fail on assertions rather than setup errors. It saves the pre-implementation results and commits the tests as `<KEY>-<n>: add failing tests`. Then it writes code until the new tests and the existing suite pass, within `maxAttempts` (default 5), fixing code rather than tests. It saves the post-implementation results and commits separately as `<KEY>-<n>: implement`, then shows an AC-item to passing-test mapping, including any baseline changes left out of the commits. If a test command fails because a harness file is missing (for example `web/karma.conf.js`), it reports whether that file is on the default branch or another branch, and doesn't create the harness on the story branch. It never edits the spec, and it doesn't push, open PRs, or change Jira unless the dev asks.

- `open-pr`: opens a PR for a finished story branch. Its first step is a hard gate: it shows a short summary of the branch diff against the base branch (commits, and files changed by layer), then asks the dev to confirm they reviewed the full diff, understand and can explain every change (including AI-written code), and approve opening the PR and take responsibility for it, plus a 1-2 sentence summary in their own words and their name. A bare "yes" isn't enough, and it never fills in the attestation for the dev. After the gate, it checks the working tree is clean, the branch matches `branchPattern`, and all `testCommand`s pass, then pushes and opens the PR into `baseBranch` (default `main`) with `gh pr create`, or gives the compare URL and body if `gh` isn't available. The PR body uses `.github/pull_request_template.md` if the repo has one, else Summary, Human AC, Changes by layer, Test evidence (links to the pre- and post-implementation results), and the Jira link, plus a Developer attestation section with the dev's summary, name, and date. It never merges, squashes, watches CI, or changes Jira.

## Repo config for the dev-skills

All three skills share one config. They have no built-in project key, field IDs, status names, or branch pattern. Each repo tells them those in one of two places:

1. `.jira-spec.json` at the repo root (preferred).
2. A `jira-to-spec` section in `AGENTS.md`: a heading named `jira-to-spec` followed by a fenced `json` block with the same keys.

Anything still missing can come from `docs/workflow.md`, `docs/jira-setup.md`, or `specs/_TEMPLATE.md`. If a required setting is missing, the skill stops and tells the dev what to add. Before that stop, when `.jira-spec.json` is not on the current branch, jira-to-spec and implement-spec look for it on other branches (`git log --all -- .jira-spec.json`). When another branch has it and the default branch doesn't yet, they tell the dev which branch has it and, with the dev's OK, use that copy for this run. They don't ask the dev to recreate the file, and they don't write it onto the story branch. If two sources disagree, the skill asks which is right.

| Key | Required | Meaning |
| :- | :- | :- |
| `projectKey` | yes | Jira project key. |
| `jiraSite` | no | Jira site for the Jira link in the spec. |
| `humanAcField` | yes | `{ "name": "...", "id": "customfield_<id>" }`. The `id` is optional but recommended. |
| `requiredStatus` | yes | The status the story must be in, the team's in-progress status. |
| `notReadyStatus` | no | The pickup status just before `requiredStatus`. |
| `branchPattern` | yes | For example `<KEY>-<n>-<short-kebab>`. |
| `specPath` | yes | Path to the spec, with placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>/spec.md`. Older flat style: `specs/<KEY>-<n>.md`. |
| `specTemplate` | yes | For example `specs/_TEMPLATE.md`. |
| `commitMessage` | no | Default: `<KEY>-<n>: add spec`. Used by jira-to-spec. |
| `testCommand` | yes, for implement-spec | How to run tests. A string, or an object of named commands (for example per layer). implement-spec runs all commands relevant to the spec. |
| `testResultsPath` | yes, for implement-spec | Folder for the test results, with optional placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>`, giving `specs/<KEY>-<n>/pre-implementation.md` and `specs/<KEY>-<n>/post-implementation.md`. With no placeholders (older flat style, for example `test-results`), the files keep the older names `<KEY>-<n>-pre-implementation.md` and `<KEY>-<n>-post-implementation.md`. |
| `maxAttempts` | no | implement-spec's fix-and-rerun limit. Default 5. |
| `baseBranch` | no | open-pr's PR target branch. Default `main`. |

**Per-story folder (recommended):** each story's spec and test results sit together:

```
specs/
├── _TEMPLATE.md
└── <KEY>-<n>/
    ├── spec.md
    ├── pre-implementation.md
    └── post-implementation.md
```

The template stays at `specs/_TEMPLATE.md`. Repos on the older flat layout (`specs/<KEY>-<n>.md` and `test-results/<KEY>-<n>-*.md`) keep working without changes.

Example `.jira-spec.json` (per-story folder):

```json
{
  "projectKey": "<PROJECT>",
  "humanAcField": { "name": "Human AC", "id": "customfield_<id>" },
  "requiredStatus": "<in progress status>",
  "notReadyStatus": "<ready for dev status>",
  "branchPattern": "<KEY>-<n>-<short-kebab>",
  "specPath": "specs/<KEY>-<n>/spec.md",
  "specTemplate": "specs/_TEMPLATE.md",
  "testCommand": {
    "<layer-1>": "<command>",
    "<layer-2>": "<command>"
  },
  "testResultsPath": "specs/<KEY>-<n>",
  "maxAttempts": 5
}
```

## Test depth (in the spec)

The spec can carry a `Test depth` line in its header, for example a table row `| Test depth | standard |`. Allowed values are `standard` and `extended`.

- jira-to-spec sets it to `standard` when the repo's template has the line, and doesn't add it when the template doesn't. During spec review, the dev or team can change it to `extended`.
- implement-spec reads it from the spec. `standard`, or no line, means at least one test per AC item. `extended` adds edge cases, negative and error paths, boundary values, and checks for NFRs the spec or AC calls out, listed separately in the results. Any other value: it stops and asks. It never changes the line and doesn't ask at run time.

jira-to-spec needs the Atlassian (Jira) MCP connected in the dev's editor to read Jira. implement-spec uses it only to warn if the story isn't in `requiredStatus`, and continues if it's unavailable.

## Dev flow

1. `/jira-to-spec`: write the spec from the Jira story.
2. Human spec review: the dev reviews and approves the spec (and sets `Test depth` if needed).
3. `/implement-spec`: test-first implementation, committed on the story branch.
4. `/open-pr`: developer attestation, preflight, push, and open the PR for a second human to review.

**Developer accountability:** the open-pr attestation makes the author own the code, but a skill is only instructions, so it can be skipped by opening a PR another way. The real enforcement is GitHub branch protection on `main`: require at least 1 approving review, and don't allow the author to approve their own PR.

## Changes

Change the skill here, through a PR with review. Don't fork it into a project repo. If a project needs different behavior, add it to that project's config or docs.
