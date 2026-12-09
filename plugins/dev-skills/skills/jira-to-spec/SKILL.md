---
name: jira-to-spec
description: Use when a developer picks up a Jira story and asks to start it, write its spec, or turn the Jira into a spec (for example "spec ABC-12" or "start ABC-12"). Shared team skill: reads the repo's jira-to-spec config, creates the story branch, and writes the spec file from the repo's spec template with Human AC copied word for word, then stops for the dev to approve before any tests or code.
---

# Jira story to spec

Turn a Jira story into a spec file so the work runs off a frozen copy of Human AC. This is the team's shared skill. Don't copy it into a repo or edit it per project; project differences live in the repo's config and docs.

Read `AGENTS.md` and `docs/workflow.md` first; they win if anything here conflicts with how this repo works.

## Repo config contract

This skill has no built-in project key, Jira site, field IDs, status names, branch pattern, or stack. It reads them from the current repo, in this order:

1. `.jira-spec.json` at the repo root.
2. A `jira-to-spec` section in `AGENTS.md`, written as a fenced `json` block under a heading named `jira-to-spec`, with the same keys.
3. Repo docs, for anything still missing: `docs/workflow.md`, `docs/jira-setup.md`, and `specs/_TEMPLATE.md`.

If the same setting appears in more than one place with different values, stop and ask the dev which is right. Don't pick one.

Settings:

| Key | Required | Meaning |
| :- | :- | :- |
| `projectKey` | yes | Jira project key, for example `ABC`. Used to recognize story keys and name branches and specs. |
| `jiraSite` | no | Jira site, for example `example.atlassian.net`. Only needed to build the Jira link in the spec. If missing, use the link the Jira MCP returns. |
| `humanAcField` | yes | The Human AC field: an object with `name` (the label shown in Jira) and, when known, `id` (for example `customfield_12345`). |
| `requiredStatus` | yes | The status the story must be in before a spec is written, the team's "in progress" status. |
| `notReadyStatus` | no | The status just before `requiredStatus`, where the dev picks the story up (for example the team's "ready for dev" status). |
| `branchPattern` | yes | Branch naming pattern with placeholders, for example `<KEY>-<n>-<short-kebab>`. |
| `specPath` | yes | Where the spec goes, with placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>/spec.md` (per-story folder). Older flat style: `specs/<KEY>-<n>.md`. |
| `specTemplate` | yes | The spec template to fill in, for example `specs/_TEMPLATE.md`. |
| `commitMessage` | no | Commit message for the spec, with placeholders. Default: `<KEY>-<n>: add spec`. |

Placeholders: `<KEY>` is the project key, `<n>` is the issue number, `<short-kebab>` is 3 to 5 lowercase words from the story summary.

Example `.jira-spec.json` (placeholders, not a real project):

```json
{
  "projectKey": "<PROJECT>",
  "jiraSite": "<your-site>.atlassian.net",
  "humanAcField": { "name": "Human AC", "id": "customfield_<id>" },
  "requiredStatus": "<in progress status>",
  "notReadyStatus": "<ready for dev status>",
  "branchPattern": "<KEY>-<n>-<short-kebab>",
  "specPath": "specs/<KEY>-<n>/spec.md",
  "specTemplate": "specs/_TEMPLATE.md",
  "commitMessage": "<KEY>-<n>: add spec"
}
```

**Story folder (recommended):** keep each story's files together in `specs/<KEY>-<n>/`: `spec.md`, `pre-implementation.md`, and `post-implementation.md`. Set `"specPath": "specs/<KEY>-<n>/spec.md"`. The older flat style, `"specPath": "specs/<KEY>-<n>.md"`, still works.

**`.jira-spec.json` on another branch:** if that file is not on the current branch, and `AGENTS.md` and the repo docs still leave a required setting missing, look for the file on other branches before stopping. New branches cut from a default branch that lacks the file hit this every time. If `.jira-spec.json` is already on this branch but a required key is missing, skip this search and stop under Missing config. Don't fill the gap from another branch.

- Search with `git log --all -- .jira-spec.json`. To see which branch, use `git log --all --source --oneline -- .jira-spec.json`, then read a branch tip with `git show <branch>:.jira-spec.json`. Don't check out the other branch. If `git show` fails, that branch doesn't have the file.
- The default branch is the one `origin/HEAD` points at (`git symbolic-ref --short refs/remotes/origin/HEAD`). If that ref is missing, use `main`. Check it with `git show <default>:.jira-spec.json`.
- Another branch has the file, and the default branch does not: tell the dev which branch has it, and that it isn't on the default branch yet, so every new branch cut from the default will miss it until that change is merged. Ask whether to use that copy for this run. Don't ask the dev to recreate the file. If more than one branch has it and the copies differ, ask which branch's copy to use. Don't pick one. If the copies match, say so and ask once.
- The default branch has the file and this branch does not: tell the dev, and ask whether to use the default branch's copy for this run.
- With the dev's OK, use the copy you read with `git show` for this run only. Don't check the file out, don't write it into the working tree, and don't commit it on the story branch. Reading this file from another branch of this repo is allowed once the dev agrees. Don't borrow values from a different repo.
- The dev says no, or no branch has the file: stop under Missing config. Don't create `.jira-spec.json` on the story branch.

**Missing config:** if a required setting is still missing, stop before creating a branch, checking out, committing, or writing files. `git log` and `git show` in the search above are read-only. Tell the dev which settings are missing and show the example above, so they can add `.jira-spec.json` or the `AGENTS.md` section to the repo. Don't guess values, and don't borrow them from another repo. If the dev gives a value in chat, use it for this run and suggest adding it to the repo config so the next dev gets the same one. Don't write that file yourself unless the dev asks.

## Steps

1. **Load the config.** Read the settings above. If `.jira-spec.json` is missing on this branch and a required setting is still missing, look for the file on other branches before stopping (see "`.jira-spec.json` on another branch"). Stop if a required setting is still missing after that.
2. **Read the story.** Get the key from the dev (ask if missing). Check it belongs to `projectKey`; if not, ask before continuing. Use the Atlassian (Jira) MCP to read summary, description, status, assignee, and the **Human AC** field named in `humanAcField` (use the `id` when given). Ignore AI Proposed AC and any other draft AC field; they are not the contract.
3. **Check it's ready.**
   - Status must be `requiredStatus`. If it's the configured `notReadyStatus`, ask the dev to assign it to themselves and move it first. For any other status, stop and tell the dev the story must be in `requiredStatus` before a spec is written. If it's earlier in the workflow, the AC isn't final.
   - If Human AC is empty, stop and tell the dev.
   - If the story has no assignee, remind the dev to assign it.
4. **Set up the branch.** If the current branch doesn't already match `branchPattern` for this story, fetch and branch from the latest default branch using `branchPattern`. Never work on the default branch.
5. **Check for an existing spec.** Work out the spec path from `specPath`, replacing `<KEY>` and `<n>`. If the spec is there, don't overwrite it. If it isn't, check the other layout for this story (the older flat `specs/<KEY>-<n>.md`, or the per-story `specs/<KEY>-<n>/spec.md`). If a spec is there, stop and tell the dev, so the story doesn't end up with two specs. When a spec exists, compare its Human AC to Jira's. If they differ, stop, tell the dev, and propose a Jira comment flagging the mismatch.
6. **Understand the change.** Read the code the story touches before planning. Use the layers, components, or modules named in the repo's `AGENTS.md` or `docs/workflow.md`; don't assume a stack. Find existing tests for the area so new tests follow the same patterns.
7. **Write the spec** from `specTemplate`, filling its sections. If the template is missing, stop and tell the dev. If the spec's folder (for example `specs/<KEY>-<n>/`) doesn't exist, create it.
   - **Header:** Jira link, branch name, "Spec approved by dev: not yet", and the layers or areas touched. If the template's header has a `Test depth` line, set it to `standard`. If the template has no such line, don't add one.
   - **Human AC (verbatim):** copy every item word for word, with today's date. Keep the original order. If Jira's items aren't numbered, number them without changing a word and say so in one line.
   - **Plan:** short numbered steps, tests first.
   - **Files touched:** the files or folders per area you expect to change.
   - **Test plan:** exactly one row per Human AC item: the test name, type (unit, integration, e2e, or manual), and where it lives. A manual check is allowed only when automation isn't practical; say why.
   - **Out of scope:** from the description and anything the story clearly doesn't ask for.
   - **Open questions:** anything ambiguous in Human AC. Don't guess an answer into the plan.
8. **Stop for approval.** Show the dev the spec and any open questions. Don't write tests or code yet. If the spec has a `Test depth` line, say in one line that it is `standard` by default and the dev or team can change it to `extended` during spec review. Don't change it yourself. If there are open questions, offer to post them as one Jira comment; post only after the dev says yes.
9. **On approval:** fill in "Spec approved by dev" with the dev's name and today's date, then commit only the spec file by explicit path (`git add -- <spec>`, then `git commit` with `commitMessage`). Don't use `git add -A`, `git add .`, or `git commit -a`. Don't commit `.jira-spec.json` or any other file. Next step is tests for each AC item, then code until they pass.

## Rules

- Never reword, merge, split, or "improve" Human AC. If an item isn't testable, raise it as an open question.
- Never edit Jira fields or change status. Comments are the only Jira write, and only with the dev's OK.
- Never add scope beyond Human AC. Nice-to-haves go under Out of scope or Open questions.
- Every Human AC item must have a row in the test plan. No row, no spec.
- Never overwrite an existing spec.
- Never check `.jira-spec.json` out from another branch. Read it with `git show` only after the dev agrees, and don't commit it.
- Keep secrets and personal data out of the spec (API keys, tokens, connection strings, local databases, sample data with real people).
- LF line endings, no em dashes, plain wording.
