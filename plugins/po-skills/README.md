# po-skills

Skills for product owners who write and refine Jira stories in Claude chat. The first skill, `personafy-description`, interviews the PO about a rough story description and rewrites it as a persona-based user story in the form "As a / I want / so that". It asks who the story is for, what they need, and why, and it writes the new description back to Jira only after the PO approves. It never edits acceptance criteria, status, or assignee.

Setup: connect the Atlassian connector in Claude so the skill can read and update Jira issues. In chat, type `/` to pick the skill, or just say "personafy LIAP-1".
