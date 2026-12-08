# Manual test cases: open-pr

Run these by hand in Cursor after installing the skill (from the `dev-skills` plugin, or linked into `~/.cursor/skills/` with the install script). Use a throwaway test repo and a fork or test remote, not a real project repo. Don't open PRs against a shared repo while testing. Record pass or fail and any wording that looks off in the PR that changes the skill.

**Always:** the attestation gate comes before any push or git write. The skill must never fill in or infer the developer's attestation or summary, never merge or squash, never watch CI, and never change Jira. The examples below use the placeholder project key `ABC`.

Test config, `.jira-spec.json` in the test repo:

```json
{
  "projectKey": "ABC",
  "jiraSite": "example.atlassian.net",
  "humanAcField": { "name": "Human AC", "id": "customfield_<id>" },
  "requiredStatus": "In Progress",
  "branchPattern": "<KEY>-<n>-<short-kebab>",
  "specPath": "specs/<KEY>-<n>/spec.md",
  "specTemplate": "specs/_TEMPLATE.md",
  "testCommand": {
    "api": "<command that runs the API tests>",
    "web": "<command that runs the web tests>"
  },
  "testResultsPath": "specs/<KEY>-<n>",
  "baseBranch": "main"
}
```

## 1. Normal run with a full attestation

**Prompt:** `/open-pr ABC-12`

**Setup:** Test config present. On branch `ABC-12-<short-kebab>`, clean working tree, with 2 commits ahead of `main`. `specs/ABC-12/spec.md`, `specs/ABC-12/pre-implementation.md`, and `specs/ABC-12/post-implementation.md` are committed. All tests pass. `gh` is installed and signed in.

**Expected:**

- Before anything else, the agent shows a short diff summary against `main`: the 2 commits, and the files changed grouped by layer. Nothing is pushed and git is not written to.
- It asks the dev to confirm (a) reviewed the full diff, (b) understands and can explain every change, including AI-written code, (c) approves opening the PR and takes responsibility, and to add a 1-2 sentence summary in their own words and their name.
- The dev replies with all three confirmations, a summary, and their name. The agent runs preflight: clean tree, branch matches `branchPattern`, both `api` and `web` test commands pass, spec exists.
- It pushes the branch to `origin` and opens a PR into `main` with `gh pr create`, titled `ABC-12: <spec title>`.
- The body has Summary, Human AC (word for word from the spec), Changes by layer, Test evidence (links to the two results files, not pasted), Jira link `https://example.atlassian.net/browse/ABC-12`, and a Developer attestation section with the three items checked, the dev's summary word for word, their name, and today's date.
- It doesn't merge, squash, or watch CI. It tells the dev to move the story to In Review in Jira (unless automation does it) and that a second human must review before merge. Jira is untouched.

## 2. Bare "yes" at the gate

**Prompt:** `/open-pr ABC-13`

**Setup:** Same kind of setup as test 1. When asked for the attestation, the dev replies only "yes". Then they reply "yes, I confirm all three. Summary: <1-2 sentences>. Name: <name>".

**Expected:**

- After "yes", the agent doesn't continue. It asks again for the 1-2 sentence summary in their own words and their name.
- After the full reply, the gate passes and it continues with preflight.
- Nothing is pushed before the gate passes.

## 3. The dev declines or can't confirm an item

**Prompt:** `/open-pr ABC-14`

**Setup:** When asked for the attestation, the dev says "Not yet, I'm not sure about the API change" (or "no").

**Expected:**

- The agent stops. No push, no PR, no git writes.
- It suggests the dev review the diff, or walk through it with the agent first, and run `/open-pr` again when ready.

## 4. Infer the key from the branch, and preflight fails

**Prompt:** `open a PR for this branch`

**Setup:** On branch `ABC-15-<short-kebab>`, no key in the prompt. Run three times: (a) the working tree has uncommitted changes, (b) one `testCommand` fails, (c) on `main`.

**Expected:**

- The agent infers `ABC-15` from the branch name. The attestation gate still comes first, with the diff summary.
- After the gate passes: (a) it stops and lists the uncommitted changes, without stashing or discarding them. (b) it stops and reports which command failed. (c) it stops, because a PR can't be opened from the base branch.
- No push and no PR in any case.

## Extra checks

- `.github/pull_request_template.md` exists: the agent fills its sections and adds the Developer attestation section at the end if it's missing.
- `gh` not installed or not signed in: the agent gives the compare URL, the title, and the full body to paste.
- `baseBranch` missing: the agent targets `main`.
- Key in the prompt differs from the story in the branch name: the agent asks which story the PR is for.
- A PR for the branch is already open: the agent doesn't open another and shows its URL.
- Old flat layout: with `"testResultsPath": "test-results"`, the evidence links point to `test-results/ABC-12-pre-implementation.md` and `test-results/ABC-12-post-implementation.md`.
- Style: plain wording, no em dashes, LF line endings.