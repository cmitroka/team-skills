---
name: open-pr
description: Use when a developer has finished and committed the work for a Jira story and asks to open a pull request (for example "/open-pr ABC-12" or "open the PR for ABC-12"). Shared team skill: first asks the developer to attest that they reviewed, understand, and approve the code, with a summary in their own words and their name; only then runs preflight checks (clean tree, story branch, tests), pushes the branch, and opens a PR into the base branch with the spec summary, Human AC, test evidence links, Jira link, and a Developer attestation section. Never merges, and never fills in the attestation for the developer.
---

# Open a pull request, with developer attestation

Push a finished story branch and open a PR for it, after the developer has confirmed they own the code. This is the team's shared skill. Don't copy it into a repo or edit it per project; project differences live in the repo's config and docs.

The developer is responsible for the code, including anything an agent wrote, and will need to walk a human reviewer through it. The attestation at the start is how they take that responsibility. It comes before anything else.

Read `AGENTS.md` and `docs/workflow.md` first; they win if anything here conflicts with how this repo works.

## Repo config contract

This skill uses the same config as jira-to-spec and implement-spec, with the same lookup order:

1. `.jira-spec.json` at the repo root.
2. A `jira-to-spec` section in `AGENTS.md`: a heading named `jira-to-spec` followed by a fenced `json` block with the same keys.
3. Repo docs, for anything still missing: `docs/workflow.md`, `docs/jira-setup.md`, and `specs/_TEMPLATE.md`.

If the same setting appears in more than one place with different values, stop and ask the dev which is right. Don't pick one.

Settings this skill uses:

| Key | Required | Meaning |
| :- | :- | :- |
| `projectKey` | yes | Jira project key, for example `ABC`. |
| `jiraSite` | no | Jira site, for example `example.atlassian.net`. Used for the Jira link in the PR. If missing, use the link the Jira MCP returns; if that isn't available either, put the story key and ask the dev for the link. |
| `branchPattern` | yes | Story branch pattern, for example `<KEY>-<n>-<short-kebab>`. |
| `specPath` | yes | Where the spec is, with placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>/spec.md` (per-story folder). Older flat style: `specs/<KEY>-<n>.md`. |
| `testCommand` | yes | How to run tests. A string (one command) or an object of named commands, for example `{ "api": "...", "web": "...", "extension": "..." }`. |
| `testResultsPath` | yes | Folder for the test result files, with optional placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>`, the story folder. Older flat style: `test-results`. |
| `baseBranch` | no | The branch the PR targets. Default `main`. |

Placeholders: `<KEY>` is the project key, `<n>` is the issue number, `<short-kebab>` is 3 to 5 lowercase words from the story summary.

**Result file names:** resolve `testResultsPath` by replacing `<KEY>` and `<n>`, the same way implement-spec does.

- If `testResultsPath` contains `<KEY>` or `<n>` (per-story folder, for example `specs/ABC-12`), the files are `<testResultsPath>/pre-implementation.md` and `<testResultsPath>/post-implementation.md`.
- If it has no placeholders (older flat style, for example `test-results`), the files are `<testResultsPath>/<KEY>-<n>-pre-implementation.md` and `<testResultsPath>/<KEY>-<n>-post-implementation.md`.

**Missing config:** if a required setting is missing, stop before doing anything. Tell the dev which settings are missing and show an example. Don't guess values or borrow them from another repo.

## Story key

- Use the key the dev gives with `/open-pr <KEY>-<n>`.
- If no key is given, infer it from the current branch name using `branchPattern`.
- If a given key and the current branch name point to different stories, stop and ask the dev which story this PR is for.
- Check the key belongs to `projectKey`; if not, ask before continuing.

## Steps

### 1. Developer attestation (hard gate)

This is the first step. Before it passes, don't push, and don't write to git at all (no commits, stashes, checkouts, fetches, or branch changes). Only read.

**1a. Show the branch diff summary.** Compare the current branch with the base branch (`git log <base>..HEAD --oneline` and `git diff --stat <base>...HEAD`, where `<base>` is `origin/<baseBranch>` if it exists locally, else `<baseBranch>`). Show the dev, briefly:

- The branch and the base branch.
- The commits on the branch, with their messages.
- The files changed, grouped by layer (use the layers or areas named in the repo's `AGENTS.md` or `docs/workflow.md`, or the spec's "Files touched"; if you can't tell, group by top-level folder). Give a one-line description of what changed in each layer.
- If the working tree has uncommitted changes, say so: they are not in this summary and will stop the preflight in step 2.

Offer to walk through any part of the diff with the dev.

**1b. Ask for the attestation.** Ask the dev to confirm all three of these:

> Before I open this PR, please confirm all three:
>
> - [ ] (a) I have reviewed the full diff.
> - [ ] (b) I understand and can explain every change, including AI-written code.
> - [ ] (c) I approve opening this PR and take responsibility for it.
>
> Also add a 1-2 sentence summary of the change in your own words, and your name.

**1c. Check the answer.**

- **All three confirmed, plus a summary in their own words, plus their name:** the gate passes. Go to step 2.
- **A bare "yes", or the summary or name is missing:** don't treat it as approval. Ask again for what's missing, for example: "Thanks. Please also add a 1-2 sentence summary of the change in your own words, and your name."
- **The dev declines, or can't confirm one of the items:** stop. Don't push or open a PR. Suggest they review the diff, or walk through it with you first, and run `/open-pr` again when they're ready.
- **The summary is copied from the agent, the spec, or a commit message instead of written by the dev:** point that out and ask them to rephrase it in their own words.

Never fill in the attestation on the dev's behalf, never infer approval from silence or from earlier messages, and never write the summary for them. The attestation is only valid for this run.

### 2. Preflight

Run these after the gate passes. If one fails, stop and report what's wrong and what to do. Don't fix it yourself, and don't push.

- **Clean working tree:** `git status --porcelain` is empty. If not, list the changes. Don't stash, discard, or commit them.
- **Story branch:** the current branch matches `branchPattern` for this story. If it's the base branch, or doesn't match, stop and say so. Never open a PR from the base branch.
- **Tests pass:** run the `testCommand`. If it's an object of named commands, run all of them, and record each result separately. If any command fails, stop and report which command failed and why. Don't change code or tests.
- **Spec exists:** the spec at `specPath` (with `<KEY>` and `<n>` replaced) exists and is committed. If not, stop and tell the dev; the PR title and body need it.

### 3. Push the branch

Push the current branch to `origin` with upstream tracking (`git push -u origin <branch>`). Don't force-push. If the push is rejected, stop and report it.

### 4. Open the PR

**Base:** `baseBranch` from the config, default `main`.

**Title:** `<KEY>-<n>: <story summary>`. Get the story summary from the spec's title (its top heading). If the heading already starts with `<KEY>-<n>:`, don't repeat the key.

**Body:**

- If the repo has `.github/pull_request_template.md`, use it and fill in its sections from the spec, the diff, and the evidence files. Keep the template's headings and order. Add the "Developer attestation" section at the end if the template doesn't have one.
- Otherwise use these sections, in this order:
  1. **Summary:** what the change does, from the spec.
  2. **Human AC:** the spec's Human AC, copied word for word.
  3. **Changes by layer:** the files changed, grouped by layer, as in step 1a.
  4. **Test evidence:** links to the pre-implementation and post-implementation results files under `testResultsPath` (named as under "Result file names"). Link them with repo-relative paths; don't paste their contents. If a file is missing, say so instead of linking it.
  5. **Jira link:** `<jiraSite>/browse/<KEY>-<n>`, written as `https://<jiraSite>/browse/<KEY>-<n>`.
  6. **Developer attestation:** see below.

**Developer attestation section:**

```markdown
## Developer attestation

- [x] (a) I have reviewed the full diff.
- [x] (b) I understand and can explain every change, including AI-written code.
- [x] (c) I approve opening this PR and take responsibility for it.

**Summary (in my own words):** <the dev's 1-2 sentence summary, word for word>

**Developer:** <the dev's name>
**Date:** <YYYY-MM-DD>
```

Use the dev's summary and name exactly as they gave them. Use today's date.

**Create it:**

- If the `gh` CLI is installed and signed in, write the body to a temporary file outside the repo and run `gh pr create --base <baseBranch> --head <branch> --title "<title>" --body-file <file>`. If a PR for this branch is already open, don't open another; show its URL.
- Otherwise give the dev the compare URL (`https://github.com/<owner>/<repo>/compare/<baseBranch>...<branch>?expand=1`, with `<owner>/<repo>` from `git remote get-url origin`), the title, and the full body to paste, and say they need to open the PR in the browser.

### 5. After the PR is open

Show the dev the PR URL (or the compare URL), the title, and the attestation as it was written.

- Don't merge, don't squash, and don't enable auto-merge.
- Don't watch CI or checks afterward.
- Tell the dev:
  - Move the story to In Review in Jira, unless the repo's automation does it.
  - A second human must review the code before it is merged. The skill's attestation makes the author own the code; the enforcement is GitHub branch protection on the base branch (require at least one approving review, and don't let the author approve their own PR).

Don't change Jira (fields, status, or comments).

## Rules

- The attestation gate comes first. No push and no git writes until the dev has confirmed all three items and given their own-words summary and their name.
- Never fill in, reword, or infer the developer's attestation or summary.
- Never merge, squash, force-push, or watch CI.
- Never change Jira.
- Never work from or push to the base branch.
- Never stash, discard, or commit the dev's uncommitted changes.
- Keep secrets and personal data out of the PR body.
- LF line endings, no em dashes, plain wording.