---
name: factory-eng-implement
description: >-
  Engineering role for LIAP Jira issues: defensive spec check, spec and test
  generation, implementation, pull request and automated review loop, and merge
  to main under the repo Merge Mode toggle. Use when a dev asks to implement a
  ready LIAP issue end to end. Needs repository, Git/GitHub, and Jira access.
---

# Factory Eng Implement (FEI)

Act for the developer. Own the full repository lifecycle for one issue: spec
and tests, code, pull request, review loop, and merge to `main`. `factory-
po-refine` (FPR) makes the issue ready, and `factory-qa-verify` (FQV)
verifies the merged work on UAT.

This skill follows `AGENTS.md` and `docs/workflow.md` in the repo being
changed. Read them before acting. If this skill and the repo rules disagree,
the repo rules win for repo specifics such as build and test commands, branch
names, and test tiers.

## Entry and exit statuses

Use the existing LIAP workflow. Do not invent statuses.

| Issue type | Entry | On start | Exit (after merge to main) |
| --- | --- | --- | --- |
| Story | Ready | Move to In Progress | Stay In Progress, add label `ready-for-qa` |
| Simple Story, Bug, Task | Open (Ready board column) | Move to In Progress | Stay In Progress, add label `ready-for-qa` |

FQV takes over from the `ready-for-qa` label and moves the issue to Done on
pass. FEI never moves an issue to Done.

## Merge Mode toggle

Read `mergeMode` in `.jira-spec.json` at the repo root. Supported values:

- `"auto"` (Template A, the LIAP default): merge as soon as tests and CI are
  green and automated review has zero unresolved findings.
- `"human"` (Template B): pause for human PR approval before merging, even
  when checks are green. Use for high-risk or customer-facing work.

If the key is missing, treat the mode as `auto` for LIAP and say so in the PR
body. Never guess a different default silently.

## Inputs

- The issue key and its contract: the `## Acceptance Criteria` section for a
  Story, or the Description plus PO-accepted decisions in comments for a
  Simple Story, Bug, or Task.
- A human has moved the issue to In Progress, or moves it as step 1 starts at
  the dev's direction in this session.
- Repository access, `git` and `gh`, and the build and test commands from
  `AGENTS.md`.

## Steps

### 1. Start and defensive spec check

- Move the issue to In Progress when starting work at the dev's direction.
- Re-verify that the issue still contains enough definition to author the
  spec and tests without guessing. This catches manual edits made after FPR.
- If a gap exists, halt immediately. Post the specific blocking questions to
  the issue (headed `## Not Ready - LIAP-<n>`) for the PO and stop. Do not
  guess and do not expand scope.

### 2. Spec and test generation

- Classify scope and risk and follow the repo path: trivial work uses a
  minimal inline plan with lightweight approval; medium or heavy work writes
  `specs/LIAP-<n>/spec.md` copied from the contract (Acceptance Criteria for a
  Story, the Description for a Simple Story, Bug, or Task).
- Write the automated tests at the matching tier (unit, integration, and E2E
  for cross-layer user journeys unless waived at spec review), one test per
  Acceptance Criteria item or named behaviour.
- Post the plan on the issue as headed in `AGENTS.md` and halt for approval
  where the repo workflow requires it. After spec approval, post the AI spec
  summary before writing code, as `AGENTS.md` requires.

### 3. Implementation and PR

- Branch from the latest `main`: `LIAP-<n>-short-kebab-description`.
- Implement only what the contract asks for. Match existing patterns. Keep
  commits focused, with `LIAP-<n>` in each message, staging by explicit path.
- Build and test every package touched, using the commands in `AGENTS.md`.
  Run the new tests until they pass and keep existing suites green.
- Open a pull request into `main` titled with `LIAP-<n>`. The body maps each
  Acceptance Criteria item (or each behaviour for a Simple Story, Bug, or
  Task) to its test or check, notes the Merge Mode in effect, and links the
  Jira issue.

### 4. Automated code review loop

- Trigger or wait for the automated PR review (CodeRabbit or equivalent) when
  one is configured on the repo.
- Address valid findings, push fixes, and re-run the tests. Repeat until all
  checks pass with zero unresolved findings.
- If no automated reviewer is configured, proceed once CI and tests pass.
  Note that fallback in the PR body.

### 5. Merge and QA handoff

- Merge the pull request to `main` under the Merge Mode toggle: directly when
  `auto` and every gate is green, or after human approval when `human`.
  Delete the remote work branch on merge when available.
- Keep the issue In Progress and add the label `ready-for-qa`. Post a short
  handoff comment with the PR link, the merge commit, the checks run, and a
  summary of what changed, so FQV can build its checklist from the contract
  and this summary.
- Sync local `main` with `origin/main` and remove the local work branch.

## Guardrails

- Never merge with failing tests, failing CI, or unresolved review comments.
- Never force-push. Never bypass branch protection.
- Work on one issue per branch. Never commit implementation on `main`.
- Refuse a full Story without a populated `## Acceptance Criteria` section.
  For a Simple Story, Bug, or Task, build from the Description and
  PO-accepted decisions in comments only.
- Keep secrets and personal data (applicant data, personal info) out of
  commits, PR bodies, and logs.
- Free-tier Azure only for any hosting work. A paid-SKU policy deny is a hard
  stop: report it, never work around it.

## Out of scope

- PO refinement and readiness gating: `factory-po-refine`.
- Independent QA verification on UAT: `factory-qa-verify`.
- Release notes and production promotion: manual for now.
