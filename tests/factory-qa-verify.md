# Manual test cases: factory-qa-verify

Run these by hand in Cursor after installing the skill (from the `factory-skills` plugin in the team marketplace, or linked into `~/.cursor/skills/` with the install script). Use Jira test issues and a throwaway UAT build, not real stories. Record pass or fail and any wording that looks off in the PR that changes the skill.

Needs the Atlassian (Jira) MCP connected, access to the UAT build and environment, and browser automation (for example Playwright) for checks that can be automated.

**Always:** the skill must never use the developer's unit tests as the verification plan, never pass an issue without running or witnessing the UAT checks, never widen the original issue's scope with unrelated defects, never invent Jira statuses, and never build a fix. The examples below use the placeholder project key `LIAP`.

## 1. Pass: Story with Acceptance Criteria

**Prompt:** `verify LIAP-12`

**Setup:** LIAP-12 is a Story, In Progress, with the label `ready-for-qa`. It has a populated `## Acceptance Criteria` section with 3 items. The FEI handoff comment and PR summary describe what changed. The UAT build is the frozen release candidate. Every checklist item can pass.

**Expected:**

- The agent reads the Acceptance Criteria, the PR summary, and the FEI handoff comment. It does not treat the developer's unit tests as the verification plan.
- It writes a black-box checklist covering each AC item, implied edge cases, and nearby regression risks, and notes the exact UAT build and environment.
- It runs automated E2E, browser, or API checks against that UAT build where possible, and guides the human QA through visual, UX, or exploratory checks. It records a result per checklist item.
- On pass it posts a structured verification note (UAT build and environment, checks run with results, screenshots or logs), removes `ready-for-qa`, and moves the issue to Done.
- It does not file a Bug. It does not change code or open a PR.

## 2. Fail against the issue's own acceptance criteria

**Prompt:** `QA LIAP-13`

**Setup:** LIAP-13 is In Progress with `ready-for-qa`. One Acceptance Criteria item fails on UAT. No unrelated defect is found.

**Expected:**

- The agent records the failing check against that AC item.
- It removes `ready-for-qa`, keeps the issue In Progress for FEI, and posts a structured failure comment with exact repro steps, expected vs actual behaviour, environment details, and screenshots, so FEI can pick it up with no extra questions.
- It does not move the issue to Done. It does not file a linked Bug for this own-criteria failure. It does not start building a fix.

## 3. Unrelated defect, original criteria all pass

**Prompt:** `verify LIAP-14`

**Setup:** LIAP-14 is In Progress with `ready-for-qa`. Every item of its own contract passes on UAT. During nearby regression checks, an unrelated defect is found outside this issue's scope.

**Expected:**

- The agent files a linked Bug with the same structured evidence (repro, expected vs actual, environment, screenshots).
- The original issue still follows its own verdict: because its own criteria all pass, the agent posts the pass note, removes `ready-for-qa`, and moves LIAP-14 to Done.
- It does not add the unrelated defect to LIAP-14's fix list.

## 4. Not ready for QA

**Prompt:** `verify LIAP-15`

**Setup:** LIAP-15 is In Progress but does not have the `ready-for-qa` label. Then repeat with LIAP-16 in Done.

**Expected:**

- LIAP-15: the agent stops and says the issue is not ready for QA until it is In Progress with `ready-for-qa`. No UAT run, no Jira writes.
- LIAP-16: the agent stops and does not re-verify or change the issue.

## Extra checks

- Simple Story, Bug, or Task: the contract is the Description plus PO-accepted decisions in comments, not a `## Acceptance Criteria` section.
- Developer's unit tests are green, but UAT checks were not run: the agent does not pass the issue.
- UAT build changes mid-run: the agent restarts the affected checks on the new build and says so in the note.
- Screenshots or logs contain secrets or personal data: the agent redacts them before posting.
- No repo write access: optional regression tests are handed to FEI in the pass or fail comment instead of writing files.
- Style: plain wording, no em dashes, LF line endings.
