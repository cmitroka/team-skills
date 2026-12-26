# qa-skills

Skills for QA who verify merged work on UAT. Every QA person on the team uses the same skills from this plugin, installed centrally through the team marketplace, instead of keeping their own copies.

## Skills

- `factory-qa-verify`: acts for QA as the last gate before Done. It reads the issue contract (Acceptance Criteria for a Story, or the Description plus PO-accepted decisions in comments for a Simple Story, Bug, or Task) and the PR summary, writes an independent black-box checklist, and runs automated and guided checks against the frozen UAT build. It does not use the developer's unit tests as the verification plan. On pass it posts a structured verification note, removes the `ready-for-qa` label, and moves the issue to Done. On a failure against the issue's own criteria it removes the label, keeps the issue In Progress for engineering, and posts repro steps with expected vs actual behaviour. An unrelated defect is filed as a linked Bug; the original issue still follows its own verdict. It never builds fixes, writes release notes, or promotes to production.

Setup: connect the Atlassian (Jira) MCP so the skill can read the issue and write comments, labels, and status. QA also needs access to the UAT build and environment, and browser automation (for example Playwright) for the checks that can be automated.

## QA flow

1. Engineering merges the work to `main` and adds the `ready-for-qa` label. The issue stays In Progress.
2. `/factory-qa-verify`: independent test plan, UAT checks, and a pass or fail verdict with evidence in Jira.
3. Pass: the issue moves to Done for the PO go/no-go. Fail against the issue's own criteria: back to engineering in In Progress. Unrelated defect: linked Bug, and the original issue still follows its own verdict.

## Changes

Change the skill here, through a PR with review. Don't fork it into a project repo.
