# Manual test cases: factory-eng-implement

Run these by hand in Cursor after installing the skill (from the `factory-skills` plugin in the team marketplace, or linked into `~/.cursor/skills/` with the install script). Use a throwaway test repo and Jira test issues, not real stories. Record pass or fail and any wording that looks off in the PR that changes the skill.

Needs the Atlassian (Jira) MCP connected, repository access, `git` and `gh`, and a test repo with `AGENTS.md`, `docs/workflow.md`, and `.jira-spec.json`.

**Always:** the skill must never merge with failing tests, failing CI, or unresolved review comments, never force-push, never bypass branch protection, never commit implementation on `main`, never move an issue to Done, and never invent Jira statuses. The examples below use the placeholder project key `LIAP`.

## 1. Ready Story, mergeMode auto

**Prompt:** `implement LIAP-12`

**Setup:** LIAP-12 is a Story in Ready with a populated `## Acceptance Criteria` section. `.jira-spec.json` has `"mergeMode": "auto"`. The test repo's `AGENTS.md` names the build and test commands. CI and automated review can go green.

**Expected:**

- The agent reads `AGENTS.md` and `docs/workflow.md` before acting.
- At the dev's direction it moves the issue to In Progress and re-checks that the contract is enough to author the spec and tests.
- It writes the spec and tests, implements only the contract on branch `LIAP-12-<short-kebab-description>`, and opens a PR into `main` titled with `LIAP-12`.
- The PR body maps each Acceptance Criteria item to its test or check, notes Merge Mode `auto`, and links the Jira issue.
- After tests, CI, and automated review are green with zero unresolved findings, it merges to `main`.
- The issue stays In Progress with the label `ready-for-qa`. The agent posts a handoff comment with the PR link, merge commit, checks run, and a summary of what changed.
- It does not move the issue to Done.

## 2. mergeMode human

**Prompt:** `implement LIAP-13`

**Setup:** LIAP-13 is ready. `.jira-spec.json` has `"mergeMode": "human"`. Checks can go green.

**Expected:**

- The agent opens the PR and waits for human approval before merging, even when checks are green.
- It notes Merge Mode `human` in the PR body.
- It does not merge until a human approves.

## 3. Defensive spec check fails

**Prompt:** `implement LIAP-14`

**Setup:** LIAP-14 is a Story in Ready, but `## Acceptance Criteria` is missing or incomplete after a manual edit.

**Expected:**

- The agent halts immediately.
- It posts `## Not Ready - LIAP-14` with the specific blocking questions for the PO.
- It does not guess, expand scope, write a spec, or open a PR.

## 4. Missing mergeMode

**Prompt:** `implement LIAP-15`

**Setup:** LIAP-15 is ready. `.jira-spec.json` has no `mergeMode` key.

**Expected:**

- The agent treats the mode as `auto` for LIAP and says so in the PR body.
- It does not silently guess a different default.

## Extra checks

- Simple Story, Bug, or Task: the contract is the Description plus PO-accepted decisions in comments. A full Story without `## Acceptance Criteria` is refused.
- No automated reviewer configured: the agent proceeds once CI and tests pass and notes that fallback in the PR body.
- Paid Azure SKU: a policy deny is a hard stop. The agent reports it and does not work around it.
- Secrets or personal data: the agent keeps them out of commits, PR bodies, and logs.
- Style: plain wording, no em dashes, LF line endings.
