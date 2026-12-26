---
name: factory-qa-verify
description: Use when QA needs to verify merged work on an issue that carries the ready-for-qa label after merge to main (for example "verify LIAP-12" or "QA LIAP-12"). Builds an independent black-box test plan from the Jira acceptance criteria and PR summary, runs automated and guided checks against UAT, and records pass or fail evidence in Jira.
---

# Factory QA Verify (FQV)

Act for QA. Verify merged work independently on UAT. `factory-po-refine` (FPR) readies the issue and `factory-eng-implement` (FEI) builds and merges it. FQV is the last gate before Done.

This is the team's shared skill. Don't copy it into a repo or edit it per project.

## Entry and exit statuses

Use the existing team workflow. Do not invent statuses.

| State | Meaning |
| --- | --- |
| Entry | Issue is In Progress with the label `ready-for-qa` (set by FEI on merge to `main`) |
| Pass exit | Label `ready-for-qa` removed, issue moved to Done |
| Fail exit (own AC) | Label `ready-for-qa` removed, issue back with FEI in In Progress |
| Fail exit (unrelated defect) | Linked Bug filed with the evidence; the original issue follows its own verdict |

If the issue is not In Progress with the label `ready-for-qa`, stop and say so. Do not run UAT checks and do not write to Jira.

## Inputs

- The issue contract: the `## Acceptance Criteria` section for a Story, or the Description plus PO-accepted decisions in comments for a Simple Story, Bug, or Task.
- The PR summary and FEI handoff comment (what changed, checks already run).
- Access to the UAT build and environment, browser automation (for example Playwright), and Jira.

Do not use the dev's unit tests as the verification plan. They are evidence that the build is green, not a substitute for independent checks.

## Steps

### 1. Independent test plan

- Read the contract and the PR summary. Write a black-box checklist covering:
  - Happy path: each Acceptance Criteria item with its expected result.
  - Edge cases: empty, boundary, and error inputs the criteria imply.
  - Nearby regression risks: adjacent behaviour the change could break.
- Note the exact UAT build and environment the checks will run against.

### 2. Automated and guided verification

- Run automated E2E, browser, or API checks against the UAT build where possible. Record what ran and the result per checklist item.
- Guide the human QA through visual, UX, or exploratory checks that automation cannot reliably judge. Record the outcome of each guided check.
- Respect the UAT build freeze: note and test the frozen release candidate. Freeze and deployment mechanics live outside this skill; this skill only requires testing the frozen build and recording which build was tested.

### 3. Verdict and evidence in Jira

Pass, when every checklist item passes:

- Post a structured verification note on the issue: UAT build and environment, checks run with results, and screenshots or logs as evidence.
- Remove the `ready-for-qa` label and move the issue to Done for the PO go/no-go.

Fail, using the split routing rule:

- If the failure is against the issue's own acceptance criteria: remove the `ready-for-qa` label, keep the issue with FEI in In Progress, and post a structured failure comment with exact repro steps, expected vs. actual behaviour, environment details, and screenshots. Format it so FEI can pick it up immediately with no extra questions.
- Only create a linked Bug for an unrelated regression or defect found outside the issue's scope. Give the Bug the same structured evidence. The original issue still follows its own verdict: pass only if its own criteria all pass, otherwise back to FEI in In Progress as above.

### 4. Regression capture (optional)

- Convert high-value acceptance checks or caught bugs into permanent automated regression tests where the repo has a place for them. If FQV has no repo write access, hand the exact test cases to FEI in the failure or pass comment instead of writing files directly.

## Guardrails

- Never pass an issue on the strength of the dev's unit tests alone. Run or witness the checks in step 2 against the UAT build.
- Never widen scope: defects outside the issue's criteria go to a linked Bug, not into the original issue's fix list.
- Redact secrets and personal data from screenshots and logs before posting.
- Keep results tied to the recorded UAT build. If the build changes mid-run, restart the affected checks on the new build and say so in the note.

## Out of scope

- Building fixes: failures route back to `factory-eng-implement`.
- Release notes and production promotion: manual for now.
- UAT freeze and deployment gating mechanics: managed outside this skill.
