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

- The agent checks the config, the committed spec, the branch, and the clean tree, and checks the Jira status if the MCP is available.
- It writes tests for all 3 rows and runs the `web` command (not `api`, since the spec doesn't touch the API).
- The new tests fail on assertions. It saves `specs/ABC-12/pre-implementation.md` with the commands, a per-AC summary, and the output, and commits the tests and results as `ABC-12: add failing tests`.
- It implements, rerunning the new tests and the full suite, until everything passes.
- It saves `specs/ABC-12/post-implementation.md` and commits as `ABC-12: implement`, separately.
- It summarizes the commits, files changed, and an AC-item to passing-test table.
- The spec is unchanged. Nothing is pushed, no PR is opened, and Jira is untouched.

## 2. Preconditions fail

**Prompt:** `/implement-spec ABC-13`

**Setup:** Run three times: (a) `specs/ABC-13/spec.md` exists but is untracked, (b) the spec is committed but the working tree has other uncommitted changes, (c) on `main` with no `ABC-13-*` branch anywhere.

**Expected:**

- (a) The agent stops and says the spec must be committed first.
- (b) The agent stops and lists the uncommitted changes. It doesn't stash or discard them.
- (c) The agent stops and says there is no story branch; jira-to-spec creates it.
- No tests, code, or commits in any case.

## 3. New tests pass before implementation, or fail for setup reasons

**Prompt:** `/implement-spec ABC-14`

**Setup:** The spec's behavior already exists, so the new tests pass. Then repeat with a `testCommand` that fails because a test config or dependency is missing.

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

## Extra checks

- `testCommand` is a string: the agent runs that one command.
- `testCommand` is an object and the spec touches two areas: the agent runs both commands and records each separately.
- A test plan row is a manual check: the agent doesn't automate it and lists it as "manual check" in the results and summary.
- `testCommand` or `testResultsPath` missing: the agent stops and lists the missing settings.
- Jira MCP unavailable: the agent says so and continues.
- Old flat layout: with `"specPath": "specs/<KEY>-<n>.md"` and `"testResultsPath": "test-results"`, the agent reads `specs/ABC-12.md` and writes `test-results/ABC-12-pre-implementation.md` and `test-results/ABC-12-post-implementation.md`.
- Style: plain wording, no em dashes, LF line endings.
