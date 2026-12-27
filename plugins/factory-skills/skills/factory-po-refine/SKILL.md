---
name: factory-po-refine
description: >-
  Product Owner refinement role for LIAP Jira issues: classify and structure a
  ticket, refine the problem, scope, acceptance criteria, edge cases, and
  constraints with the PO, run the Spec-Readiness Gate, and move the issue to
  its ready state. Use when the PO asks to refine, ready, or gate a Jira issue.
  Jira MCP only; no repository access is needed or allowed.
---

# Factory PO Refine (FPR)

Act for the Product Owner. Work in Jira only, through Jira MCP. This skill is
the entry point of the software factory flow. `factory-eng-implement` (FEI)
picks up finished work, and `factory-qa-verify` (FQV) verifies it after merge.

## Entry and exit statuses

Use the existing LIAP workflow. Do not invent statuses and do not change the
Jira workflow for this skill.

| Issue type | Entry | Exit (ready for FEI) |
| --- | --- | --- |
| Story | Refinement | Ready |
| Simple Story, Bug, Task | Open | Open (ready state; Open maps to the Ready board column) |

On the board, Open is the ready column for Simple Story, Bug, and Task. FEI
moves the issue to In Progress when a dev starts work. FPR never moves an
issue to In Progress.

## Inputs

- The issue key (for example `LIAP-12`).
- The PO's answers in this session. Decisions the PO accepts in the session or
  in issue comments are part of the refinement record.
- Access to read the issue summary, Description, comments, and labels.

## Steps

### 1. Classify and structure

- Select the issue type: Story, Simple Story, Bug, or Task. Use the smallest
  type that fits. A Story is for larger user-facing work; a Simple Story, Bug,
  or Task has the Description itself as the contract.
- Structure the definition the PO is refining toward:
  - Problem statement: what is wrong or missing now, and for whom.
  - Scope and non-goals: what is in, what is explicitly out.
  - Acceptance criteria: for a Story, a populated `## Acceptance Criteria`
    section with testable items. For a Simple Story, Bug, or Task, a clear
    Description that names the behaviours to test.
  - Edge cases and constraints: data, security, performance, and platform
    constraints that apply. Note the free-tier Azure constraint when the work
    touches hosting or infrastructure.
- Hand the PO the exact text that belongs in the Description. A human writes
  accepted text into the Description. Proposals stay in comments until the PO
  accepts them.

### 2. Interactive refinement

- Work with the PO in the session to fill the gaps above. Ask targeted
  questions, at most about five blocking questions at a time (product, data,
  or scope).
- If blocking questions remain, post a comment headed
  `## Not Ready - LIAP-<n>` with numbered questions (`Q1`, `Q2`, ...) and ask
  the PO to reply with answers or `recommend`. Stay in the entry status.
- On `recommend`, post `## Recommendations - LIAP-<n>`. Recommendations count
  only after PO acceptance in the session or on the issue.
- Re-runs check only still-open questions. Do not add new questions unless a
  previous answer created a real blocker.
- For a Simple Story, record PO-accepted decisions in comments. They are part
  of the contract alongside the Description.

### 3. Spec-Readiness Gate (dry run)

Evaluate whether an engineering agent could translate this ticket into a spec
and automated tests with zero additional human input. The gate passes only
when every item below is true:

- [ ] Problem, scope, and non-goals are unambiguous.
- [ ] For a Story, `## Acceptance Criteria` is populated, complete, and
      testable. For a Simple Story, Bug, or Task, the Description names each
      behaviour to test.
- [ ] Edge cases and constraints that change the build are decided.
- [ ] Open decisions that affect the build are decided or explicitly out of
      scope.
- [ ] No duplicate, contradiction, or unresolved cross-story finding remains.
- [ ] The work is small enough for one PR, or it is split before the gate.

If any item fails, go back to step 2. Ask the follow-up question that closes
the gap and update the refinement record until resolved.

### 4. Finalize and transition

- Once the gate passes, post a comment headed `## Ready - LIAP-<n>` that
  summarizes the definition, the gate result, and any accepted decisions.
- Confirm the gate result with the PO in the session.
- Transition the issue to its exit status in the table above: Ready for a
  Story, or leave a Simple Story, Bug, or Task in Open (the ready state).
- Tell the PO the issue is ready for FEI (`factory-eng-implement`).

## Guardrails

- Never transition an issue to its ready state while open questions remain.
- Never create or modify repository files. No repo access is needed.
- Never move an issue to In Progress. A human moving work to In Progress is
  the signal that a dev may start.
- Never invent product, data, or scope decisions. Recommendations are not
  decisions until the PO accepts them.
- Keep secrets and personal data out of comments.

## Out of scope

- Release notes and production promotion (`factory-po-release`): manual for
  now, unless a later issue adds that skill.
