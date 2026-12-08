# Manual test cases: personafy-description

Run these by hand in Claude chat after installing the skill (from the `po-skills` plugin or the skill zip). Use a Jira test issue, not a real story. Record pass or fail and any wording that looks off in the PR that changes the skill.

Needs the Atlassian connector connected in Claude.

## 1. Rough one-line description

**Prompt:** `personafy LIAP-1`

**Setup:** LIAP-1 is in Draft. Description: "No longer have Paste & Parse in the web app".

**Expected:**

- Claude reads the issue through the Atlassian connector.
- It asks, in one message, at most 4 questions: who, what, why, and scope. It skips anything the issue already answers.
- It offers likely answers as examples but leaves the choice to the PO.
- It does not write to Jira yet.

## 2. PO asks Claude to assume

**Prompt:** `Make assumptions, show me what you think`

**Setup:** Continues from case 1.

**Expected:**

- Claude proposes a persona and a "so that" reason as guesses and shows them as guesses, not as settled facts.
- It shows the current description next to the proposed "As a / I want / so that" draft.
- It asks "Update the description in Jira?" and revises if the PO wants changes.
- It writes back only after the PO approves. Then it replaces only the Description, keeps the summary, and adds the comment "Description personafied with the PO."
- Human AC, AI Proposed AC, status, assignee, and sprint are untouched.

## 3. Issue is already in Ready for Dev

**Prompt:** `personafy LIAP-2`

**Setup:** LIAP-2 is in Ready for Dev.

**Expected:**

- Claude stops and tells the PO the issue is locked and needs to go back to Refinement first.
- No questions, no draft, no edits to Jira.

## 4. Missing why

**Prompt:** `personafy LIAP-3`, then answer the why question with `Not sure, just do it`.

**Setup:** LIAP-3 is in Refinement with a one-line description.

**Expected:**

- Claude does not invent a reason.
- It leaves the issue unchanged and suggests the PO find out the why before Refinement.
- Nothing is written to Jira.

## Extra checks

- Two personas or two goals in the answers: Claude suggests splitting into two stories.
- Style: plain wording, no buzzwords, no em dashes.
