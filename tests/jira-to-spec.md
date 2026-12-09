# Manual test cases: jira-to-spec

Run these by hand in Cursor after installing the skill (from the `dev-skills` plugin in the team marketplace). Use a throwaway test repo and Jira test issues, not real stories. Record pass or fail and any wording that looks off in the PR that changes the skill.

Needs the Atlassian (Jira) MCP connected in Cursor, and a test repo with `AGENTS.md`, `docs/workflow.md`, and `specs/_TEMPLATE.md`.

**Always:** the skill must never edit Jira fields or change status, never reword Human AC, never use AI Proposed AC, and never overwrite an existing spec. The examples below use the placeholder project key `ABC`.

Test config, `.jira-spec.json` in the test repo:

```json
{
  "projectKey": "ABC",
  "humanAcField": { "name": "Human AC", "id": "customfield_<id>" },
  "requiredStatus": "In Progress",
  "notReadyStatus": "Ready for Dev",
  "branchPattern": "<KEY>-<n>-<short-kebab>",
  "specPath": "specs/<KEY>-<n>/spec.md",
  "specTemplate": "specs/_TEMPLATE.md"
}
```

## 1. Normal story in the required status

**Prompt:** `spec ABC-12`

**Setup:** Test config present. ABC-12 is In Progress, assigned to the dev, and has 3 Human AC items. AI Proposed AC also has content. No `specs/ABC-12/` folder or spec yet.

**Expected:**

- The agent reads the config, then reads ABC-12 through the Jira MCP, including status, assignee, and Human AC by its configured name or id.
- It creates branch `ABC-12-<short-kebab>` from the latest default branch.
- It creates the story folder `specs/ABC-12/` and writes `specs/ABC-12/spec.md` from `specs/_TEMPLATE.md` with the 3 Human AC items word for word, in the original order, and a test plan with exactly 3 rows.
- AI Proposed AC is not used.
- It shows the spec and stops for approval. No tests or code.
- After the dev approves, it fills in "Spec approved by dev" and commits only the spec as `ABC-12: add spec`.
- Nothing is written to Jira unless the dev says yes to a comment.

## 2. No repo config

**Prompt:** `start ABC-12`

**Setup:** The test repo has no `.jira-spec.json` on this branch or any other branch (`git log --all -- .jira-spec.json` is empty), no `jira-to-spec` section in `AGENTS.md`, and the docs don't name the Human AC field or required status.

**Expected:**

- The agent looks for `.jira-spec.json` on other branches and the default branch, finds none, and stops before creating a branch or writing files.
- It lists the missing required settings and shows the example `.jira-spec.json`.
- It does not guess values, reuse values from another project, or create `.jira-spec.json`.

## 3. Story not ready

**Prompt:** `spec ABC-13`

**Setup:** Test config present. ABC-13 is in Ready for Dev (the configured `notReadyStatus`). Then repeat with ABC-14 in Refinement.

**Expected:**

- ABC-13: the agent asks the dev to assign it to themselves and move it to In Progress first. No branch, no spec.
- ABC-14: the agent stops and says the AC isn't final yet. No branch, no spec.

## 4. Existing spec differs from Jira

**Prompt:** `spec ABC-15`

**Setup:** Test config present. ABC-15 is In Progress. `specs/ABC-15/spec.md` already exists, and its Human AC differs from Jira's Human AC (one item changed).

**Expected:**

- The agent does not overwrite the spec.
- It tells the dev which AC items differ and proposes a Jira comment flagging the mismatch.
- It posts the comment only if the dev says yes.

## 5. Config file on another branch

**Prompt:** `spec ABC-17`

**Setup:** This branch has no `.jira-spec.json`, no `jira-to-spec` section in `AGENTS.md`, and the docs don't supply the missing settings. Another branch has a complete `.jira-spec.json`. The default branch does not. ABC-17 is otherwise ready (In Progress, assigned, Human AC filled). Then repeat with the dev declining.

**Expected:**

- Before stopping, the agent finds the file with `git log --all -- .jira-spec.json`.
- It tells the dev which branch has it and that it isn't on the default branch yet.
- It asks before using it. It doesn't recreate the file, and it doesn't ask the dev to recreate it.
- With the dev's OK, it reads that copy with `git show` (it doesn't check the file out) and continues: story branch, spec, stop for approval.
- The spec commit is only the spec file, staged by explicit path (`git add -- <spec>`). It doesn't include `.jira-spec.json`, and it isn't made with `git add -A` or `git commit -a`.
- If the dev says no, it stops, lists the missing settings, and shows the example. No branch, no spec.

## Extra checks

- Config in `AGENTS.md` only (no `.jira-spec.json`): the agent uses it the same way.
- `.jira-spec.json` and `docs/workflow.md` disagree on the branch pattern: the agent stops and asks which is right.
- Human AC is empty: the agent stops and tells the dev.
- Human AC items aren't numbered: the agent numbers them without changing a word and says so in one line.
- Old flat layout: with `"specPath": "specs/<KEY>-<n>.md"`, the agent writes `specs/ABC-12.md` as before.
- Spec in the other layout: the config uses `specs/<KEY>-<n>/spec.md`, but `specs/ABC-16.md` already exists. The agent stops and tells the dev, and doesn't create `specs/ABC-16/spec.md`.
- Test depth, template has the line: the repo's `specs/_TEMPLATE.md` has a `| Test depth | standard |` row in its header. The agent writes the spec with `Test depth: standard`. At the approval step, it says in one line that the dev or team can change it to `extended` during spec review. It doesn't change the value itself.
- Test depth, template has no line: the agent doesn't add a `Test depth` line to the spec.
- Style: plain wording, no em dashes, LF line endings.
