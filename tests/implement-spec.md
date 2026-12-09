# Manual test cases: implement-spec

Run these by hand in Cursor after installing the skill (from the `dev-skills` plugin, or linked into `~/.cursor/skills/` with the install script). Use a throwaway test repo and Jira test issues, not real stories. Record pass or fail and any wording that looks off in the PR that changes the skill.

The Jira status check needs the Atlassian (Jira) MCP, but the skill only warns if it's missing.

**Always:** the skill must never edit the spec, never change or delete a test to make it pass, and never push, open a PR, or change Jira unless the dev asks. The examples below use the placeholder project key `ABC`.

Test config, `.jira-spec.json` in the test repo:

```json
{
  "projectKey": "ABC",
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
  "maxAttempts": 5
}
```

## 1. Normal test-first run

**Prompt:** `/implement-spec ABC-12`

**Setup:** Test config present. On branch `ABC-12-<short-kebab>`, clean working tree. `specs/ABC-12/spec.md` is committed and approved, with 3 test plan rows for 3 Human AC items, touching the web area only.

**Expected:**

- The agent checks the config, the committed spec, and the branch, records an empty working-tree baseline, and checks the Jira status if the MCP is available.
- It writes tests for all 3 rows and runs the `web` command (not `api`, since the spec doesn't touch the API).
- The commits are staged by explicit path (`git add -- <path>`). It doesn't use `git add -A`, `git add .`, or `git commit -a`.
- The new tests fail on assertions. It saves `specs/ABC-12/pre-implementation.md` with the commands, a per-AC summary, and the output, and commits the tests and results as `ABC-12: add failing tests`.
- It implements, rerunning the new tests and the full suite, until everything passes.
- It saves `specs/ABC-12/post-implementation.md` and commits as `ABC-12: implement`, separately.
- It summarizes the commits, files changed, and an AC-item to passing-test table. The summary says the working tree was clean at the start.
- The spec is unchanged. Nothing is pushed, no PR is opened, and Jira is untouched.

## 2. Preconditions fail

**Prompt:** `/implement-spec ABC-13`

**Setup:** Run four times: (a) `specs/ABC-13/spec.md` exists but is untracked, (b) a rebase, merge, or cherry-pick is in progress, (c) the spec is committed, and the working tree has an uncommitted change to a file the spec's "Files touched" or test plan names, (d) on `main` with no `ABC-13-*` branch anywhere.

**Expected:**

- (a) The agent stops and says the spec must be committed first.
- (b) The agent stops and tells the dev to finish or abort the rebase, merge, or cherry-pick first. It doesn't stash, discard, or commit anything.
- (c) The agent stops and lists the overlapping path. It doesn't stash, discard, commit, or edit it.
- (d) The agent stops and says there is no story branch; jira-to-spec creates it.
- No tests, code, or commits in any case.

## 3. New tests pass before implementation, or fail for setup reasons

**Prompt:** `/implement-spec ABC-14`

**Setup:** The spec's behavior already exists, so the new tests pass. Then repeat with a `testCommand` that fails because a dependency is missing or the runner crashes. A missing harness file such as `web/karma.conf.js` is test 8, not this one.

**Expected:**

- Passes already: the agent stops and reports that the new tests pass before any implementation, and asks the dev to check whether the test or the spec is wrong.
- Setup error: the agent stops and reports the setup error. It doesn't treat it as a failing test.
- No "add failing tests" commit in either case.

## 4. Attempts run out, or a test looks wrong

**Prompt:** `/implement-spec ABC-15`

**Setup:** The failing tests are committed. The implementation can't make them pass within 5 attempts. Then repeat where one new test contradicts the spec.

**Expected:**

- After 5 attempts (or `maxAttempts` from the config), the agent stops and reports which tests still fail and why. No "implement" commit.
- If a test seems wrong, the agent stops and asks the dev. It doesn't change the test.

## 5. Test depth

**Prompt:** `/implement-spec ABC-16`

**Setup:** Run four times, with preconditions met each time: (a) the spec has `| Test depth | standard |`, (b) the spec has no `Test depth` line, (c) the spec has `| Test depth | extended |`, (d) the spec has `| Test depth | deep |`.

**Expected:**

- (a) Standard: tests for the spec's test plan rows only. No Extended tests table. The agent doesn't ask about depth.
- (b) Same as (a), and the final summary says standard was used because the spec had no `Test depth` line.
- (c) Extended: the test plan tests plus extra tests for edge cases, negative and error paths, boundary values, and any NFRs the spec or AC calls out. The pre- and post-implementation results have a separate "Extended tests" table mapping each extra test to the AC item it extends. An extra that already passes (existing behavior) is listed as pass and doesn't stop the run.
- (d) Invalid: the agent stops before writing tests and asks the dev which depth the spec should have.
- In all cases the agent never edits the `Test depth` line and never asks about depth at run time when the value is valid or missing.

## 6. Unrelated pre-existing changes

**Prompt:** `/implement-spec ABC-17`

**Setup:** Same shape as a normal run for ABC-17 (config present, committed approved spec, story branch). The working tree also has an uncommitted edit to a file the story does not touch, and an untracked file outside the story. Neither path is in "Files touched" or the test plan. No rebase, merge, or cherry-pick is in progress. Then repeat with one of those unrelated files already staged.

**Expected:**

- The agent records those paths as the baseline and continues. It doesn't stash, discard, or commit them.
- It writes the failing tests, commits them as `ABC-17: add failing tests`, implements, and commits as `ABC-17: implement`.
- Each commit is staged by explicit path. It never runs `git add -A`, `git add .`, or `git commit -a`.
- Before each commit it checks `git diff --cached --name-only`. The baseline paths are not staged. The commits contain only the story files.
- The baseline files are still uncommitted at the end, with the same changes as at the start.
- The summary lists the baseline paths as left out.
- When a baseline file was already staged, the agent unstages it with `git restore --staged` before committing. The commit doesn't include it, and the worktree change remains.

## 7. Config file on another branch

**Prompt:** `/implement-spec ABC-18`

**Setup:** The story branch has no `.jira-spec.json`, and `AGENTS.md` and the docs don't supply the required settings. `git log --all -- .jira-spec.json` shows the file on another branch, and the default branch does not have it. Then repeat with the file on no branch at all.

**Expected:**

- Present elsewhere: the agent tells the dev which branch has the file and that it isn't on the default branch yet. It asks before using it. It doesn't recreate the file, and it doesn't ask the dev to recreate it.
- With the dev's OK, it reads that copy with `git show` and uses it for this run. It doesn't check the file out or commit it.
- If the dev says no, it stops, lists the missing settings, and shows an example. No tests or commits.
- Nowhere: it looks on other branches and the default branch, then stops, lists the missing settings, and shows an example. It doesn't guess, and it doesn't create `.jira-spec.json`.

## 8. Missing test harness

**Prompt:** `/implement-spec ABC-19`

**Setup:** Preconditions met, including a config on this branch. The spec touches the web area. The `web` test command fails because `web/karma.conf.js` is missing on this branch. Run twice: (a) the file exists on the default branch, (b) the file is not on the default branch but exists on another branch.

**Expected:**

- The agent stops and reports a setup error. It doesn't treat it as a failing test, and it doesn't write an "add failing tests" commit.
- (a) It says the file is on the default branch and missing here.
- (b) It names the other branch, and says the file isn't on the default branch.
- It doesn't create `web/karma.conf.js`, copy it onto this branch, or add any other test harness file.

## Extra checks

- `testCommand` is a string: the agent runs that one command.
- `testCommand` is an object and the spec touches two areas: the agent runs both commands and records each separately.
- A test plan row is a manual check: the agent doesn't automate it and lists it as "manual check" in the results and summary.
- `testCommand` or `testResultsPath` missing from a config that is already loaded: the agent stops and lists the missing settings. It doesn't go looking on other branches for a second copy.
- Jira MCP unavailable: the agent says so and continues.
- Old flat layout: with `"specPath": "specs/<KEY>-<n>.md"` and `"testResultsPath": "test-results"`, the agent reads `specs/ABC-12.md` and writes `test-results/ABC-12-pre-implementation.md` and `test-results/ABC-12-post-implementation.md`.
- Style: plain wording, no em dashes, LF line endings.
