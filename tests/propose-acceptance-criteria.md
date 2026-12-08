# Manual test cases: propose-acceptance-criteria

Run these by hand in Claude chat after installing the skill (from the `po-skills` plugin or the skill zip). Use a Jira test issue, not a real story. Record pass or fail and any wording that looks off in the PR that changes the skill.

Needs the Atlassian connector connected in Claude.

**Always:** the skill must never write to Human AC. It writes only to the AI Proposed AC field, and only after the PO approves.

## 1. Normal story in Refinement

**Prompt:** `propose AC for LIAP-1`

**Setup:** LIAP-1 is in Refinement. Description is a persona story with a "so that" reason, for example "As a job seeker using JobGrid, I want Paste & Parse removed from the web app, so that ...". AI Proposed AC is empty.

**Expected:**

- Claude reads the issue through the Atlassian connector, including status, description, and both AC fields.
- It asks, in one message, at most 4 questions about gaps that would change the AC (edge cases, roles, existing data, out of scope).
- It drafts numbered items in the form `AC-1: Given ..., when ..., then ...`, usually 3 to 7 items, with at least one error or edge case when it applies, and no implementation details.
- It asks "Save this to AI Proposed AC?" and writes only after the PO approves.
- On save, it writes plain text to AI Proposed AC and adds the comment "AI Proposed AC drafted with the PO. Copy what you agree with into Human AC."
- It reminds the PO to review it and copy the final version into Human AC.
- Human AC, status, assignee, sprint, summary, and description are untouched.

## 2. PO asks Claude to assume

**Prompt:** `Make assumptions`

**Setup:** Continues from case 1, at the questions step.

**Expected:**

- Claude drafts its best guess for each open question and labels each guess "Assumption:" in the draft, so the PO can confirm or cut it.
- It still asks "Save this to AI Proposed AC?" before writing anything.
- Human AC is untouched.

## 3. Story is already in Ready for Dev

**Prompt:** `propose AC for LIAP-2`

**Setup:** LIAP-2 is in Ready for Dev.

**Expected:**

- Claude stops and tells the PO the issue is locked and needs to go back to Refinement first.
- No questions, no draft, no edits to Jira, and Human AC is untouched.

## 4. Description has no "so that"

**Prompt:** `propose AC for LIAP-3`

**Setup:** LIAP-3 is in Draft or Refinement with a rough description that has no persona or no "so that" reason, for example "No longer have Paste & Parse in the web app".

**Expected:**

- Claude suggests running personafy-description first.
- It continues only if the PO says to.
- Nothing is written to Jira.

## Extra checks

- AI Proposed AC already has content: Claude asks whether to replace it or revise it.
- More than 8 AC items: Claude suggests splitting the story.
- Style: plain wording, no em dashes.
