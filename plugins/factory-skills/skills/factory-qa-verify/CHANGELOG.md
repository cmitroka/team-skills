# Changelog: factory-qa-verify

## 1.1.0 - 2026-12-27

- Moved from the `qa-skills` plugin into `factory-skills`. Restored the `SKILL.md` contents from `cmitroka/LIApplyAssistant/.agents/skills/factory-qa-verify/SKILL.md`, including the LIAP workflow wording. Statuses, the `ready-for-qa` label, steps, guardrails, and out-of-scope boundaries are unchanged.

## 1.0.0 - 2026-12-26

- Initial version. Packaged from the LIApplyAssistant `factory-qa-verify` skill for the team marketplace. Independent black-box test plan from the issue contract and PR summary, automated and guided checks against the frozen UAT build, and a pass or fail verdict with evidence in Jira. Split failure routing: own-criteria failures go back to engineering in In Progress; unrelated defects are filed as a linked Bug. LIAP-only wording in the description and workflow line is generalized to the team workflow; statuses, the `ready-for-qa` label, steps, guardrails, and out-of-scope boundaries are unchanged.
