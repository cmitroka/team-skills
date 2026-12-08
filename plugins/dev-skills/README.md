# dev-skills

Shared skills for developers. Every developer on the team uses the same skills from this plugin, installed centrally through the team marketplace, instead of keeping their own copies in each repo.

## Skills

- `jira-to-spec`: turns a Jira story into a spec file in the repo. It reads the story through the Atlassian (Jira) MCP, uses Human AC only (never AI Proposed AC), checks the story is in the team's in-progress status, creates the story branch, and fills the repo's spec template with Human AC copied word for word and one test row per AC item. It stops for the dev to approve, then commits only the spec. It never overwrites an existing spec, and it posts a Jira comment only with the dev's OK.

## Repo config for jira-to-spec

The skill has no built-in project key, field IDs, status names, or branch pattern. Each repo tells it those in one of two places:

1. `.jira-spec.json` at the repo root (preferred).
2. A `jira-to-spec` section in `AGENTS.md`: a heading named `jira-to-spec` followed by a fenced `json` block with the same keys.

Anything still missing can come from `docs/workflow.md`, `docs/jira-setup.md`, or `specs/_TEMPLATE.md`. If a required setting is missing, the skill stops and tells the dev what to add. If two sources disagree, it asks which is right.

| Key | Required | Meaning |
| :- | :- | :- |
| `projectKey` | yes | Jira project key. |
| `jiraSite` | no | Jira site for the Jira link in the spec. |
| `humanAcField` | yes | `{ "name": "...", "id": "customfield_<id>" }`. The `id` is optional but recommended. |
| `requiredStatus` | yes | The status the story must be in, the team's in-progress status. |
| `notReadyStatus` | no | The pickup status just before `requiredStatus`. |
| `branchPattern` | yes | For example `<KEY>-<n>-<short-kebab>`. |
| `specPath` | yes | For example `specs/<KEY>-<n>.md`. |
| `specTemplate` | yes | For example `specs/_TEMPLATE.md`. |
| `commitMessage` | no | Default: `<KEY>-<n>: add spec`. |

Example `.jira-spec.json`:

```json
{
  "projectKey": "<PROJECT>",
  "humanAcField": { "name": "Human AC", "id": "customfield_<id>" },
  "requiredStatus": "<in progress status>",
  "notReadyStatus": "<ready for dev status>",
  "branchPattern": "<KEY>-<n>-<short-kebab>",
  "specPath": "specs/<KEY>-<n>.md",
  "specTemplate": "specs/_TEMPLATE.md"
}
```

The skill also needs the Atlassian (Jira) MCP connected in the dev's editor to read Jira.

## Changes

Change the skill here, through a PR with review. Don't fork it into a project repo. If a project needs different behavior, add it to that project's config or docs.
