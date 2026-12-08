---
name: propose-acceptance-criteria
description: Use when a product owner asks to generate, propose, draft, or write acceptance criteria (AC) for a Jira story (for example "propose AC for LIAP-1"). Reads the story, asks about gaps, drafts testable AC, and saves it to the AI Proposed AC field only after the PO approves. Never writes Human AC.
---

# Propose acceptance criteria

Draft clear, testable acceptance criteria for a Jira story with the PO. The AI proposes; the PO decides. The PO copies what they agree with into Human AC themselves, and only Human AC moves a story to Ready for Dev.

## Steps

1. **Read the issue.** Get the key from the PO (ask if missing). Use the Atlassian connector to read the summary, description, status, comments, linked issues, and the AI Proposed AC and Human AC fields.
2. **Check it's ready for AC.**
   - Only work on issues in Draft or Refinement. If it's in Ready for Dev or later, stop and tell the PO it's locked and needs to go back to Refinement first.
   - If the description has no persona or no "so that" reason, suggest running personafy-description first. Continue only if the PO says to.
   - If AI Proposed AC already has content, ask whether to replace it or revise it.
3. **Ask about gaps.** Ask only what would change the AC, in one message, at most 4 questions. Good topics:
   - Edge cases and error states (empty, invalid, duplicate, offline, too large)
   - Who can do it (roles, permissions)
   - What happens to existing data or users (migration, links, bookmarks, saved state)
   - What is explicitly out of scope
   If the PO says to make assumptions, draft your best guess for each and label it "Assumption:" in the draft so the PO can confirm or cut it.
4. **Draft the AC.** Follow the format and rules below.
5. **Show it and confirm.** Show the draft and ask: "Save this to AI Proposed AC?" Revise until the PO approves.
6. **Write back.** On approval, write the AC to the AI Proposed AC field only, as plain text. Add a one-line comment: "AI Proposed AC drafted with the PO. Copy what you agree with into Human AC."
7. **Remind the PO of the next step.** Tell them to review it and copy the final version into Human AC, since Ready for Dev requires Human AC.

## AC format

Plain text (the field is not rich text). Number each item so specs and tests can reference it.

```
AC-1: Given <starting state>, when <action>, then <observable result>.
AC-2: ...
Out of scope: <one line, only if the PO named anything>
```

## Rules

- **Testable:** each item describes one observable result a tester could pass or fail. One item, one test.
- **Behavior, not design:** say what the user sees or what the system does, never how to build it (no class names, endpoints, or libraries unless the PO requires them).
- **Cover the unhappy path:** include at least one error, edge, or "nothing breaks" item when it applies.
- **Right-sized:** usually 3 to 7 items. More than 8 is a sign the story should be split; suggest it.
- **No new scope:** every item must trace back to the description or the PO's answers. Never add features the PO didn't ask for.
- **Never** write to Human AC, change status, assignee, sprint, summary, or description.
- Write the way a person would: plain words, no em dashes.

## Example

**Story (LIAP-1):** As a job seeker using JobGrid, I want Paste & Parse removed from the web app, so that <PO's reason>.

**Questions asked:** Should the backend parse endpoint be removed too, or only the UI? What should happen if someone opens an old bookmarked Paste & Parse link? Do any other features depend on it?

**Draft (illustrative):**
```
AC-1: Given I'm signed in to the web app, when I view the navigation and menus, then there is no Paste & Parse option.
AC-2: Given I open the old Paste & Parse URL directly, when the page loads, then I'm redirected to the jobs list without an error.
AC-3: Given Paste & Parse is removed, when I add a job through the browser extension, then it is captured as before.
AC-4: Given the change is deployed, when the existing automated tests run, then they all pass with Paste & Parse tests removed.
Out of scope: Removing the backend parse endpoint. (Assumption: confirm with PO)
```
