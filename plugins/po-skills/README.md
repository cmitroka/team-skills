# po-skills

Skills for product owners who write and refine Jira stories in Claude chat. The AI proposes; the PO decides what gets saved.

## Skills

- `personafy-description`: interviews the PO about a rough story description and rewrites it as a persona-based user story in the form "As a / I want / so that". It asks who the story is for, what they need, and why, and it writes the new description back to Jira only after the PO approves. It never edits acceptance criteria, status, or assignee.
- `propose-acceptance-criteria`: reads the story, asks about gaps such as edge cases, roles, and existing data, and drafts numbered, testable acceptance criteria. It saves them to the AI Proposed AC field only after the PO approves. It never writes Human AC; the PO copies what they agree with into Human AC themselves.

Setup: connect the Atlassian connector in Claude so the skills can read and update Jira issues. In chat, type `/` to pick a skill, or just say "personafy LIAP-1" or "propose AC for LIAP-1".
