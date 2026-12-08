---
name: implement-spec
description: Use when a developer has an approved, committed spec for a Jira story and asks to implement it test-first (for example "/implement-spec ABC-12" or "implement the spec for ABC-12"). Shared team skill: checks the preconditions, writes failing tests for every row of the spec's test plan and commits them with the test results, then writes code until the new tests and the existing suite pass, within a capped number of attempts, and commits the implementation separately.
---

# Implement a spec, test-first

Turn an approved spec into failing tests, then code, until every Human AC item has a passing test. This is the team's shared skill. Don't copy it into a repo or edit it per project; project differences live in the repo's config and docs.

The spec is the contract. Never edit it. Build from the spec's Human AC copy and its test plan only.

Read `AGENTS.md` and `docs/workflow.md` first; they win if anything here conflicts with how this repo works.

## Repo config contract

This skill uses the same config as jira-to-spec, with the same lookup order:

1. `.jira-spec.json` at the repo root.
2. A `jira-to-spec` section in `AGENTS.md`: a heading named `jira-to-spec` followed by a fenced `json` block with the same keys.
3. Repo docs, for anything still missing: `docs/workflow.md`, `docs/jira-setup.md`, and `specs/_TEMPLATE.md`.

If the same setting appears in more than one place with different values, stop and ask the dev which is right. Don't pick one.

Settings this skill uses:

| Key | Required | Meaning |
| :- | :- | :- |
| `projectKey` | yes | Jira project key, for example `ABC`. |
| `branchPattern` | yes | Story branch pattern, for example `<KEY>-<n>-<short-kebab>`. |
| `specPath` | yes | Where the spec is, with placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>/spec.md` (per-story folder). Older flat style: `specs/<KEY>-<n>.md`. |
| `requiredStatus` | yes | The status the story should be in. Checked only as a warning (see step 1). |
| `testCommand` | yes | How to run tests. A string (one command) or an object of named commands, for example `{ "api": "...", "web": "...", "extension": "..." }`. |
| `testResultsPath` | yes | Folder for the test result files, with optional placeholders `<KEY>` and `<n>`. Recommended: `specs/<KEY>-<n>`, the story folder. Older flat style: `test-results`. |
| `maxAttempts` | no | How many fix-and-rerun attempts in the implementation loop. Default 5. |

Placeholders: `<KEY>` is the project key, `<n>` is the issue number, `<short-kebab>` is 3 to 5 lowercase words from the story summary.

**`testCommand` as an object:** each key names a layer, package, or suite. Run every command whose area the spec touches (its "Layers touched", "Files touched", or test plan locations). If you can't tell which are relevant, run all of them and say so. Record each command's result separately in the results file. If a named area has no command, or its command can't run because that area has no test setup, don't invent one. Tell the dev, and handle those rows as described under "Rows that can't be automated".

**Result file names:** resolve `testResultsPath` by replacing `<KEY>` and `<n>`.

- If `testResultsPath` contains `<KEY>` or `<n>` (per-story folder, for example `specs/ABC-12`), the files are `<testResultsPath>/pre-implementation.md` and `<testResultsPath>/post-implementation.md`.
- If it has no placeholders (older flat style, for example `test-results`), keep the older names: `<testResultsPath>/<KEY>-<n>-pre-implementation.md` and `<testResultsPath>/<KEY>-<n>-post-implementation.md`.

Create the folder if it's missing.

**Missing config:** if a required setting is missing, including `testCommand` or `testResultsPath`, stop before changing anything. Tell the dev which settings are missing and show an example. Don't guess values or borrow them from another repo.

## Steps

### 1. Preconditions

Check all of these before writing anything. If one fails, stop and tell the dev what's wrong and what to do.

- **Config:** loaded as above, with `testCommand` and `testResultsPath` present.
- **Story key:** from the dev (ask if missing). Check it belongs to `projectKey`.
- **Spec exists and is committed:** the file at `specPath` (with `<KEY>` and `<n>` replaced) exists, is tracked by git, and has no uncommitted changes (`git ls-files --error-unmatch <spec>` and `git status --porcelain -- <spec>`). If it's missing or uncommitted, stop: run jira-to-spec and get the dev's approval first.
- **Spec approved:** if the spec has a "Spec approved by dev" line that still says "not yet", stop and ask the dev to approve it first.
- **Story branch:** the current branch matches `branchPattern` for this story. If not, look for a local or remote branch that matches it for this story. If exactly one exists, check it out. If none exists, stop: jira-to-spec creates the branch. If more than one matches, ask the dev which one. Never work on the default branch.
- **Clean working tree:** `git status --porcelain` is empty. If not, stop and list the changes. Don't stash, discard, or commit them.
- **Test depth:** read the `Test depth` line in the spec's header (for example a table row `| Test depth | standard |`).
  - `standard`, or no `Test depth` line: use standard. If the line is missing, note "Test depth: standard (no Test depth line in spec)" in the final summary.
  - `extended`: use extended (see "Test depth" below).
  - Any other value: stop and ask the dev which depth the spec should have. Don't pick one.
  - Never change the `Test depth` line, and don't ask the dev about depth at run time when the line is valid or missing.
- **Jira status (warning only):** if the Atlassian (Jira) MCP is available, check the story is in `requiredStatus`. If it isn't, warn the dev and ask whether to continue. If the MCP isn't available, say so and continue.

## Test depth

Test depth is decided in the spec, during spec review, not at run time.

- **standard:** at least one test per AC item, from the spec's test plan, as described in step 2.
- **extended:** everything in standard, plus extra tests for:
  - edge cases
  - negative and error paths
  - boundary values
  - any non-functional requirements (NFRs) the spec or Human AC calls out, such as security, performance, audit, or accessibility, as relevant to the layer

  Pick extras that extend a specific AC item. Don't add tests for behavior outside the spec's Human AC and stated NFRs. If an extra can't be automated, list it as a manual check.

  In both results files, list the extra tests in a separate "Extended tests" table, each mapped to the AC item it extends. In the final summary, show them separately too.

### 2. Write the failing tests

- Read the spec's test plan. Every row is one AC item with one or more tests.
- For each row, write the test or tests it names, in the location it names, following the repo's existing test patterns. If a row names more than one test, write them all.
- **Rows that can't be automated:** if a row is a documented manual check, don't write an automated test for it. List it in the results and the summary as "manual check". If a row needs automation but its area has no test setup, stop and ask the dev how to proceed.
- **Never edit the spec.** If the test plan is unclear or looks wrong, stop and ask the dev.
- Don't write implementation code in this step.
- If the depth is `extended`, also write the extra tests described under "Test depth".

### 3. Confirm the tests fail for the right reason

- Run the relevant `testCommand`s.
- The new tests must **fail**, and fail for the right reason: an assertion that shows the behavior isn't there yet.
- **Extended extras:** an extra test that covers behavior the current code already has (for example a regression or NFR check) may already pass. That's fine for extras; list it as "pass" in the Extended tests table. The tests from the spec's test plan must still fail.
- If a new test from the spec's test plan **passes** already, stop and report. Either the behavior already exists or the test doesn't test the AC item.
- If the run fails for a **setup reason** (build error, missing dependency, missing test config, test runner crash, syntax error in the test), stop and report the error. Don't count it as a failing test.
- Save the pre-implementation results file, named as described under "Result file names", in the format below.
- Commit the new tests and the results file as `<KEY>-<n>: add failing tests`.

### 4. Implement

- Write code, following the spec's plan, until the new tests pass. Change only what the story needs.
- After each change, run the new tests and the full existing suite (all relevant `testCommand`s).
- **On failure, fix the code, not the tests.** If a test itself seems wrong, stop and ask the dev. Don't change or delete a test to make it pass.
- Count each fix-and-rerun as one attempt. After `maxAttempts` attempts (default 5) without all tests passing, stop and report which tests still fail and why.
- If the existing suite breaks because of the change, fix the code. If an existing test needs changing because the story intentionally changes that behavior, stop and ask the dev.

### 5. Save results and commit

When all new tests and the existing suite pass:

- Save the post-implementation results file, named as described under "Result file names", in the same format as the pre-implementation file.
- Commit the code and the post-implementation results as `<KEY>-<n>: implement`, separate from the failing-tests commit.

### 6. Summarize

Show the dev:

- The commits made, with their messages.
- Files changed, grouped by area.
- A table mapping each AC item to its passing test or tests, and marking manual checks.
- The test depth used. If the spec had no `Test depth` line, say standard was used because the line was missing.
- For `extended`, the extra tests, listed separately and mapped to the AC item each extends.
- Anything left open: manual checks to run, skipped commands, warnings.

Don't push, open a PR, or change Jira (fields, status, or comments) unless the dev asks.

## Test results file format

Use this for both the pre-implementation and post-implementation results files.

```markdown
# <KEY>-<n>: <pre-implementation | post-implementation> test results

- Date: <YYYY-MM-DD>
- Branch: <branch>
- Commit before this step: <short hash>
- Test depth: <standard | extended>< (no Test depth line in spec), if missing>

## Commands

| Name | Command | Exit code | Result |
| --- | --- | --- | --- |
| <name> | `<command>` | <code> | <failed as expected / passed / setup error> |

## Per-AC summary

| AC # | Test | Result | Reason |
| --- | --- | --- | --- |
| 1 | `<test name>` | fail / pass / manual | <assertion that failed, or why> |

## Extended tests (only when Test depth is extended)

| AC # extended | Extra test | Kind | Result | Reason |
| --- | --- | --- | --- | --- |
| 1 | `<test name>` | edge case / negative / boundary / NFR (<which>) | fail / pass / manual | <why> |

## Output

<trimmed test runner output per command, enough to show each result>
```

## Rules

- Never edit the spec, including its `Test depth` line.
- Never change or delete a test to make it pass. On failure, fix the code, or stop and ask the dev.
- Never add scope beyond the spec's Human AC.
- Never work on the default branch, and never stash or discard the dev's uncommitted changes.
- Don't push, open PRs, or transition Jira unless the dev asks.
- Keep secrets and personal data out of tests and results files.
- LF line endings, no em dashes, plain wording.
