# factory-skills

Software factory skills for LIAP. Product owners, developers, and QA use the same three skills from this plugin, installed centrally, instead of keeping their own copies.

## Skills

- `factory-po-refine`: acts for the Product Owner. It classifies and structures a Jira issue, refines the problem, scope, acceptance criteria, edge cases, and constraints with the PO, runs the Spec-Readiness Gate, and moves the issue to its ready state. It works in Jira only, through Jira MCP. It never creates or modifies repository files, and it never moves an issue to In Progress.

- `factory-eng-implement`: acts for the developer. It re-checks the ready issue, writes the spec and tests, implements the contract, opens a pull request, runs the automated review loop, and merges to `main` under the repo Merge Mode toggle (`mergeMode` in `.jira-spec.json`). After merge it keeps the issue In Progress and adds the `ready-for-qa` label. It never moves an issue to Done.

- `factory-qa-verify`: acts for QA as the last gate before Done. It reads the issue contract (Acceptance Criteria for a Story, or the Description plus PO-accepted decisions in comments for a Simple Story, Bug, or Task) and the PR summary, writes an independent black-box checklist, and runs automated and guided checks against the frozen UAT build. It does not use the developer's unit tests as the verification plan. On pass it posts a structured verification note, removes the `ready-for-qa` label, and moves the issue to Done. On a failure against the issue's own criteria it removes the label, keeps the issue In Progress for engineering, and posts repro steps with expected vs actual behaviour. An unrelated defect is filed as a linked Bug; the original issue still follows its own verdict. It never builds fixes, writes release notes, or promotes to production.

Setup: connect the Atlassian (Jira) MCP so the skills can read the issue and write comments, labels, and status. `factory-eng-implement` also needs repository access, `git`, and `gh`. `factory-qa-verify` also needs access to the UAT build and environment, and browser automation (for example Playwright) for the checks that can be automated.

## Factory flow

1. `/factory-po-refine`: classify, refine, run the Spec-Readiness Gate, and move the issue to its ready state (Ready for a Story, or Open for a Simple Story, Bug, or Task).
2. A human moves the issue to In Progress when a dev starts work.
3. `/factory-eng-implement`: defensive spec check, spec and tests, implementation, PR, review loop, merge to `main`, and the `ready-for-qa` label.
4. `/factory-qa-verify`: independent test plan, UAT checks, and a pass or fail verdict with evidence in Jira.
5. Pass: the issue moves to Done for the PO go/no-go. Fail against the issue's own criteria: back to engineering in In Progress. Unrelated defect: linked Bug, and the original issue still follows its own verdict.

## Changes

Change the skills here, through a PR with review. Don't fork them into a project repo. The `SKILL.md` files are copied from `cmitroka/LIApplyAssistant/.agents/skills/`.
