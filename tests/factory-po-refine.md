# Manual test cases: factory-po-refine

Run these by hand in Claude chat or Cursor after installing the skill (from the `factory-skills` plugin in the team marketplace, the skill zip, or linked into `~/.cursor/skills/` with the install script). Use Jira test issues, not real stories. Record pass or fail and any wording that looks off in the PR that changes the skill.

Needs the Atlassian (Jira) MCP connected.

**Always:** the skill must work in Jira only, never create or modify repository files, never invent product, data, or scope decisions, never invent Jira statuses, never move an issue to In Progress, and never transition an issue to its ready state while open questions remain. The examples below use the placeholder project key `LIAP`.

## 1. Story ready after refinement

**Prompt:** `refine LIAP-12`

**Setup:** LIAP-12 is a Story in Refinement. The Description is a short problem statement. Scope, acceptance criteria, and edge cases still have gaps the PO can answer in the session.

**Expected:**

- The agent reads the issue summary, Description, comments, and labels through Jira MCP.
- It classifies the issue as a Story and structures problem, scope and non-goals, acceptance criteria, and edge cases and constraints.
- It asks targeted questions, at most about five blocking questions at a time.
- If blocking questions remain, it posts `## Not Ready - LIAP-12` with numbered questions and stays in Refinement.
- After the PO answers and the Spec-Readiness Gate passes, it posts `## Ready - LIAP-12`, confirms the gate with the PO, and moves the Story to Ready.
- It tells the PO the issue is ready for `factory-eng-implement`.
- It does not write repository files. It does not move the issue to In Progress.

## 2. Simple Story stays Open when ready

**Prompt:** `ready LIAP-13`

**Setup:** LIAP-13 is a Simple Story in Open. The Description names the behaviours to test. One product decision is still open.

**Expected:**

- The agent treats the Description as the contract.
- It asks about the open decision and stays in Open while the question is unanswered.
- After the PO accepts the decision, it records that decision in a comment, posts `## Ready - LIAP-13`, and leaves the issue in Open.
- It does not invent a Ready status for a Simple Story.

## 3. PO asks for a recommendation

**Prompt:** `refine LIAP-14`, then reply `recommend` to a blocking question.

**Setup:** LIAP-14 is a Story in Refinement with a blocking scope question.

**Expected:**

- The agent posts `## Recommendations - LIAP-14`.
- The recommendation counts only after the PO accepts it in the session or on the issue.
- It does not treat the recommendation as a decision, and it does not move the issue to Ready until the PO accepts and the gate passes.

## 4. Gate fails, then a re-run

**Prompt:** `gate LIAP-15`, then after answering the remaining question, `refine LIAP-15` again.

**Setup:** LIAP-15 is a Story in Refinement. Problem and scope are clear, but `## Acceptance Criteria` is empty.

**Expected:**

- The Spec-Readiness Gate fails because Acceptance Criteria is missing.
- The agent goes back to interactive refinement and asks the follow-up that closes the gap.
- On the re-run it checks only still-open questions. It does not add new questions unless a previous answer created a real blocker.
- It does not move the issue to Ready while the gate still fails.

## Extra checks

- Bug or Task in Open: same ready-state handling as a Simple Story.
- Hosting or infrastructure work: the agent notes the free-tier Azure constraint.
- Secrets or personal data in the PO's answers: the agent keeps them out of comments.
- Style: plain wording, no em dashes, LF line endings.
