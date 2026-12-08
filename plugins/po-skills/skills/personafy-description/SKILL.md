---
name: personafy-description
description: Use when a product owner asks to personafy, rewrite, or clean up a Jira story description (for example "personafy LIAP-1"). Interviews the PO, then rewrites the description as a persona-based user story and writes it back to Jira only after the PO approves.
---

# Personafy a story description

Turn a rough Jira story description into a persona-based user story by asking the PO a few short questions. Never guess the persona or the reason.

## Steps

1. **Read the issue.** Get the key from the PO (ask if missing). Use the Atlassian connector to read the summary, description, status, and any linked issues or comments.
2. **Check status.** Only rewrite issues in Draft or Refinement. If the issue is in Ready for Dev or later, stop and tell the PO it's locked and needs to go back to Refinement first.
3. **Ask, don't assume.** Ask only what the issue doesn't already answer, in one message, at most 4 questions:
   - **Who:** Which user is this for? (e.g. job seeker, recruiter, admin)
   - **What:** What do they need to be able to do, or stop doing?
   - **Why:** What problem does it solve or what value does it add? This is required; don't proceed without it.
   - **Scope:** Anything explicitly out of scope, or any constraint (deadline, platform, dependency)?
   Offer likely answers as examples when the issue hints at them, but let the PO confirm.
4. **Draft the rewrite.** Use the format below. Keep it plain and short. Don't add technical design, implementation details, or acceptance criteria.
5. **Show it and confirm.** Show the current description next to the proposed one and ask: "Update the description in Jira?" Revise until the PO approves.
6. **Write back.** On approval, replace only the Description field. Keep the summary unless the PO asks to change it. Add a one-line comment: "Description personafied with the PO."

## Output format

```
As a <persona>,
I want <capability or change>,
so that <reason / value>.

**Context:** <1-2 sentences of background, only if the PO gave it>
**Out of scope:** <bullets, only if the PO named any>
```

## Rules

- Never edit Human AC or AI Proposed AC. Never change status, assignee, or sprint.
- Never invent a persona, reason, or context. If the PO can't give a "why," leave the issue unchanged and suggest they find out before Refinement.
- One story per persona and goal. If the answers describe two different users or goals, suggest splitting it into two stories instead of cramming both in.
- Write the way a person would: no buzzwords, no em dashes.

## Example

**Before:** "No longer have Paste & Parse in the web app"

**Questions asked:** Who uses Paste & Parse today? Why remove it now? Should the backend parse endpoint go too, or just the UI?

**After:**
As a job seeker using JobGrid,
I want Paste & Parse removed from the web app,
so that I have one clear way to add jobs (the browser extension) and the app has less code to maintain.

**Out of scope:** Changes to the browser extension's capture flow.
