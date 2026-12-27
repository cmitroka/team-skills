# team-skills

Shared team skills, kept in one repo and installed centrally so everyone on a team uses the same skills instead of their own copies.

- **po-skills**: skills for product owners. POs use these in Claude chat on claude.ai or in the Claude desktop app, not in a code editor.
- **dev-skills**: skills for developers, such as `jira-to-spec`. Developers use these in Cursor, installed through a Cursor team marketplace and set to Required so all developers get the same version.
- **factory-skills**: software factory skills for LIAP: `factory-po-refine`, `factory-eng-implement`, and `factory-qa-verify`. POs can use `factory-po-refine` in Claude, because that skill is Jira-only. Developers and QA use the engineering and QA skills in Cursor, installed through the same Cursor team marketplace, because implementation needs the repository and verification needs UAT access, browser automation, and Jira.

The repo works three ways:

1. **Claude plugin marketplace.** The repo root has `.claude-plugin/marketplace.json`, which lists `po-skills`, `dev-skills`, and `factory-skills`. Anyone can add the repo from **Customize > Plugins > Add > Add marketplace** in Claude, then add `po-skills` or `factory-skills`. Every skill in the plugin comes with it.
2. **Cursor team marketplace.** The repo root also has `.cursor-plugin/marketplace.json`, which lists `dev-skills` and `factory-skills`. A Cursor admin imports the repo from **Dashboard > Plugins & MCPs > Team marketplaces** and sets `dev-skills` to **Required**. See Install for developers and Install for factory skills.
3. **Per-skill zip upload.** Each skill folder can be zipped and uploaded as a single skill from **Customize > Skills**. The release workflow builds these zips when you push a tag.

## Layout

```
team-skills/
├── .claude-plugin/
│   └── marketplace.json          # Claude marketplace catalog, lists po-skills, dev-skills, and factory-skills
├── .cursor-plugin/
│   └── marketplace.json          # Cursor team marketplace catalog, lists dev-skills and factory-skills
├── .github/workflows/
│   ├── validate.yml              # PR and main: structure check + claude plugin validate
│   └── release-skill-zips.yml    # on tag *-v*: zip each skill, attach to a GitHub Release
├── plugins/
│   ├── po-skills/
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json       # plugin manifest, holds the plugin version
│   │   ├── README.md             # short plugin summary shown to installers
│   │   └── skills/
│   │       ├── personafy-description/
│   │       │   ├── SKILL.md      # the skill
│   │       │   └── CHANGELOG.md  # per-skill change history
│   │       └── propose-acceptance-criteria/
│   │           ├── SKILL.md
│   │           └── CHANGELOG.md
│   ├── dev-skills/
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json       # plugin manifest, holds the plugin version
│   │   ├── .cursor-plugin/
│   │   │   └── plugin.json       # same manifest for Cursor, keep version in sync
│   │   ├── README.md             # plugin summary and the jira-to-spec repo config
│   │   └── skills/
│   │       ├── jira-to-spec/
│   │       │    ├── SKILL.md
│   │       │    └── CHANGELOG.md
│   │       ├── implement-spec/
│   │       │    ├── SKILL.md
│   │       │    └── CHANGELOG.md
│   │       └── open-pr/
│   │            ├── SKILL.md
│   │            └── CHANGELOG.md
│   └── factory-skills/
│       ├── .claude-plugin/
│       │   └── plugin.json       # plugin manifest, holds the plugin version
│       ├── .cursor-plugin/
│       │   └── plugin.json       # same manifest for Cursor, keep version in sync
│       ├── README.md             # plugin summary and the factory flow
│       └── skills/
│           ├── factory-po-refine/
│           │    ├── SKILL.md
│           │    └── CHANGELOG.md
│           ├── factory-eng-implement/
│           │    ├── SKILL.md
│           │    └── CHANGELOG.md
│           └── factory-qa-verify/
│                ├── SKILL.md
│                └── CHANGELOG.md
├── scripts/
│   ├── validate-structure.py     # JSON, frontmatter, folder name, LF, BOM, em dash checks
│   ├── install-dev-skills.ps1   # Windows: link dev-skills into ~/.cursor/skills
│   ├── install-dev-skills.sh    # Mac/Linux: same
│   ├── install-factory-skills.ps1    # Windows: link factory-skills into ~/.cursor/skills
│   └── install-factory-skills.sh     # Mac/Linux: same
├── tests/
│   ├── personafy-description.md        # manual test cases for each skill
│   ├── propose-acceptance-criteria.md
│   ├── jira-to-spec.md
│   ├── implement-spec.md
│   ├── open-pr.md
│   ├── factory-po-refine.md
│   ├── factory-eng-implement.md
│   └── factory-qa-verify.md
├── .gitattributes                # forces LF
├── .gitignore
└── README.md
```

## Skills

| Skill | What it does | Version |
| :- | :- | :- |
| `personafy-description` | Interviews the PO about a Jira story and rewrites its description as a persona-based user story. Writes back only after the PO approves. | 1.0.0 |
| `propose-acceptance-criteria` | Reads a Jira story, asks about gaps, and drafts testable acceptance criteria. Saves to AI Proposed AC only after the PO approves. Never writes Human AC. | 1.0.0 |
| `jira-to-spec` (dev-skills) | Turns a Jira story into a spec file from the repo's spec template, with Human AC copied word for word and one test row per AC item. Reads project settings from the repo's config. When `.jira-spec.json` is missing on this branch but present on another, asks before using that copy. Stops for the dev to approve before committing. | 1.3.0 |
| `implement-spec` (dev-skills) | Implements an approved, committed spec test-first: writes failing tests for every test plan row, commits them with the results, then writes code until the new tests and the existing suite pass, within a capped number of attempts. Unrelated uncommitted changes stay uncommitted. A missing test harness is reported, not recreated. Never edits the spec. | 1.3.0 |
| `open-pr` (dev-skills) | Opens a PR for a finished story branch, after the dev attests they reviewed, understand, and approve the code, with a summary in their own words and their name. Then checks a clean tree, the story branch, and the tests, pushes, and opens the PR with a Developer attestation section. Never merges or changes Jira. | 1.0.0 |
| `factory-po-refine` (factory-skills) | Product Owner refinement in Jira: classify and structure the issue, refine problem, scope, acceptance criteria, edge cases, and constraints with the PO, run the Spec-Readiness Gate, and move the issue to its ready state. Jira MCP only. Never writes repository files, and never moves an issue to In Progress. | 1.0.0 |
| `factory-eng-implement` (factory-skills) | Engineering role for a ready LIAP issue: defensive spec check, spec and tests, implementation, pull request and automated review loop, and merge to `main` under the repo Merge Mode toggle. After merge the issue stays In Progress with the `ready-for-qa` label. Never moves an issue to Done. | 1.0.0 |
| `factory-qa-verify` (factory-skills) | QA verification after merge: independent black-box test plan from the issue contract and PR summary, automated and guided checks against the frozen UAT build, and a pass or fail verdict with evidence in Jira. Own-criteria failures go back to engineering in In Progress; unrelated defects are filed as a linked Bug. Never uses the developer's unit tests as the plan, and never builds a fix. | 1.1.0 |

## Dev flow (dev-skills)

1. `/jira-to-spec`: write the spec from the Jira story.
2. Human spec review: the dev reviews and approves the spec.
3. `/implement-spec`: test-first implementation on the story branch.
4. `/open-pr`: developer attestation, preflight, push, and open the PR.

The open-pr attestation makes the author own the code, but the real enforcement is GitHub branch protection on `main`: require at least 1 approving review, and don't allow the author to approve their own PR. See `plugins/dev-skills/README.md`.

## Factory flow (factory-skills)

1. `/factory-po-refine`: classify, refine, run the Spec-Readiness Gate, and move the issue to its ready state.
2. A human moves the issue to In Progress when a dev starts work.
3. `/factory-eng-implement`: defensive spec check, spec and tests, implementation, PR, review loop, merge to `main`, and the `ready-for-qa` label.
4. `/factory-qa-verify`: independent test plan, UAT checks, and a pass or fail verdict with evidence in Jira.
5. Pass: the issue moves to Done for the PO go/no-go. Fail against the issue's own criteria: back to engineering in In Progress. Unrelated defect: linked Bug, and the original issue still follows its own verdict.

See `plugins/factory-skills/README.md`.

## Test depth (in the spec)

The spec can carry a `Test depth` line in its header, for example a table row `| Test depth | standard |`. Allowed values are `standard` and `extended`.

- jira-to-spec sets it to `standard` when the repo's template has the line, and doesn't add it when the template doesn't. During spec review, the dev or team can change it to `extended`.
- implement-spec reads it from the spec. `standard`, or no line, means at least one test per AC item. `extended` adds edge cases, negative and error paths, boundary values, and checks for NFRs the spec or AC calls out, listed separately in the results. Any other value: it stops and asks. It never changes the line and doesn't ask at run time.

## Add a skill

1. Create a branch.
2. Add `plugins/<plugin>/skills/<skill-name>/SKILL.md`, where `<plugin>` is `po-skills`, `dev-skills`, or `factory-skills`. The folder name must match the `name` in the SKILL.md frontmatter, and the frontmatter needs both `name` and `description`. Write the description as the situations a PO, developer, or QA person would be in, so Claude knows when to load it.
3. Add `plugins/<plugin>/skills/<skill-name>/CHANGELOG.md` with a `1.0.0 - YYYY-MM-DD` entry.
4. Add `tests/<skill-name>.md` with 3 or 4 sample prompts and the expected behavior.
5. Bump the plugin version (see Versioning) and open a PR.

## Review norm

- Every change goes through a PR with at least one human review. No direct pushes to `main`.
- The PR validation workflow must pass.
- The reviewer runs the skill's manual test cases in Claude chat or Cursor, matching the plugin, and notes the results in the PR.
- The person using the skill owns the outcome. The skill proposes; the PO, dev, or QA person approves before anything is written to Jira or committed.
- Developers don't copy shared skills into their project repos. Project differences go in the repo's config or docs (see `plugins/dev-skills/README.md`).

## Install for POs

### Marketplace path (recommended)

1. Open Claude (claude.ai or the desktop app) and go to **Customize > Plugins**.
2. Select **Add > Add marketplace**.
3. Enter the repo as `owner/team-skills` or `https://github.com/owner/team-skills`.
4. If the repo is private, connect your GitHub account when asked and give the Claude GitHub App access to the repo.
5. Find **po-skills** in the marketplace and select **Add**. To refine LIAP issues with the factory flow, also add **factory-skills**.

In chat, type `/` in the message box to pick a skill, or just describe the task (for example "personafy LIAP-1" or "refine LIAP-12"). The skills need the Atlassian connector connected in Claude to read and update Jira.


## Install for developers (Cursor team marketplace)

Team marketplaces need a Cursor Teams or Enterprise plan (Teams allows one imported team marketplace).

1. Push or merge the changes to the branch the marketplace will track (usually `main`).
2. In the Cursor dashboard, go to **Dashboard > Plugins & MCPs**.
3. Under **Team marketplaces**, click **New marketplace**, choose **Import from a repository**, and paste `https://github.com/cmitroka/team-skills`.
4. Open **Manage marketplace**, use **Add plugins from a repository**, and add **dev-skills**.
5. Set the installation mode for **dev-skills** to **Required**, so it is installed for everyone and can't be uninstalled.
6. Under **Marketplace access**, keep the whole team or limit it to the developers' group.
7. Optionally turn on **Enable auto refresh** so pushes to the tracked branch update the plugin (needs the Cursor GitHub App on the repo). Otherwise click **Refresh** after a change.

Cursor reads `.cursor-plugin/marketplace.json` at the repo root and `plugins/dev-skills/.cursor-plugin/plugin.json`. Claude reads the `.claude-plugin` files. Keep the two `dev-skills` plugin manifests on the same version.

Each project repo needs the jira-to-spec config (`.jira-spec.json` or a `jira-to-spec` section in `AGENTS.md`). See `plugins/dev-skills/README.md`.

This applies to both developer install paths below.

## Install for factory skills (Cursor team marketplace)

Developers and QA use `factory-skills` in Cursor, the same team marketplace as `dev-skills`. POs who refine in Claude can add the same plugin from the Claude marketplace.

1. Push or merge the changes to the branch the marketplace will track (usually `main`).
2. In the Cursor dashboard, go to **Dashboard > Plugins & MCPs**.
3. Under **Team marketplaces**, import `https://github.com/cmitroka/team-skills` if it is not already imported.
4. Open **Manage marketplace**, use **Add plugins from a repository**, and add **factory-skills**.
5. Set the installation mode for **factory-skills** so developers and QA get the same version. Use **Required** if every person on the factory flow should have it and not be able to uninstall it.
6. Under **Marketplace access**, keep the whole team or limit it to the groups that run the factory flow.
7. Optionally turn on **Enable auto refresh** so pushes to the tracked branch update the plugin. Otherwise click **Refresh** after a change.

Cursor reads `.cursor-plugin/marketplace.json` at the repo root and `plugins/factory-skills/.cursor-plugin/plugin.json`. Claude reads the `.claude-plugin` files. Keep the two `factory-skills` plugin manifests on the same version.

`factory-po-refine` needs the Atlassian (Jira) MCP. `factory-eng-implement` needs that MCP plus repository access, `git`, and `gh`. `factory-qa-verify` needs the Atlassian (Jira) MCP, access to the UAT build and environment, and browser automation (for example Playwright). It uses the existing LIAP workflow statuses and the `ready-for-qa` label. `factory-eng-implement` reads `mergeMode` from `.jira-spec.json`.

This applies to both factory install paths below.

## Install for factory skills without a Cursor team plan

Without a team marketplace, link the factory-skills into your user-level Cursor skills folder, `~/.cursor/skills/`. The scripts create a link to this repo (a directory junction on Windows, a symlink on Mac/Linux), not a copy, so updates are just a `git pull`.

1. Clone the repo once, somewhere permanent:
   ```bash
   git clone https://github.com/cmitroka/team-skills.git
   cd team-skills
   ```
2. Run the install script for your OS:
   - Windows (PowerShell):
     ```powershell
     powershell -ExecutionPolicy Bypass -File scripts\install-factory-skills.ps1
     ```
   - Mac/Linux:
     ```bash
     scripts/install-factory-skills.sh
     ```
3. To update, run `git pull` in your team-skills clone. The links point into the repo, so there is nothing to reinstall.

The scripts link every skill under `plugins/factory-skills/skills/`, create `~/.cursor/skills/` if it's missing, and print what they did. They are safe to re-run: if the correct link is already there, they say so. If a real folder or a link to somewhere else already has that name, they warn and skip it without deleting anything. Add `-Force` (Windows) or `--force` (Mac/Linux) to replace it. If `factory-qa-verify` is still linked to the old `qa-skills` path, re-run with `-Force` or `--force` so the link points at `factory-skills`.

To remove the links, run the same script with `-Uninstall` or `--uninstall`. It removes only links that point into `factory-skills` and leaves real folders, other links, and `dev-skills` links alone.

Note: junctions need the repo on the same drive as your user folder. Don't move or delete your team-skills clone, or the links break.

## Install for developers without a Cursor team plan

Without a team marketplace, link the dev-skills into your user-level Cursor skills folder, `~/.cursor/skills/`. The scripts create a link to this repo (a directory junction on Windows, a symlink on Mac/Linux), not a copy, so updates are just a `git pull`.

1. Clone the repo once, somewhere permanent:
   ```bash
   git clone https://github.com/cmitroka/team-skills.git
   cd team-skills
   ```
2. Run the install script for your OS:
   - Windows (PowerShell):
     ```powershell
     powershell -ExecutionPolicy Bypass -File scripts\install-dev-skills.ps1
     ```
   - Mac/Linux:
     ```bash
     scripts/install-dev-skills.sh
     ```
3. To update, run `git pull` in your team-skills clone. The links point into the repo, so there is nothing to reinstall.

The scripts link every skill under `plugins/dev-skills/skills/`, create `~/.cursor/skills/` if it's missing, and print what they did. They are safe to re-run: if the correct link is already there, they say so. If a real folder or a link to somewhere else already has that name, they warn and skip it without deleting anything. Add `-Force` (Windows) or `--force` (Mac/Linux) to replace it.

To remove the links, run the same script with `-Uninstall` or `--uninstall`. It removes only links that point into this repo and leaves real folders and other links alone.

Note: junctions need the repo on the same drive as your user folder. Don't move or delete your team-skills clone, or the links break.

### Zip path (one skill at a time)

1. Open the repo's **Releases** page on GitHub and download `<skill-name>.zip` (for example `personafy-description.zip`).
2. In Claude, go to **Customize > Skills**, then **Upload skill**, and pick the zip.

The zip's top level is the skill folder, so it contains `personafy-description/SKILL.md`. Claude requires that shape.

To build a zip locally:

```bash
cd plugins/po-skills/skills
zip -r ../../../dist/personafy-description.zip personafy-description
unzip -l ../../../dist/personafy-description.zip
```

On Windows, use Git Bash for these commands, or zip the folder with a tool that keeps the folder as the top level.

## Versioning

- The plugin version lives in `plugins/<plugin>/.claude-plugin/plugin.json` (field `version`), starting at `1.0.0`. For `dev-skills` and `factory-skills`, bump `plugins/<plugin>/.cursor-plugin/plugin.json` to the same version. Marketplace users only get a new copy when this version changes, so bump it on every release.
- Each skill has its own `CHANGELOG.md`. Add an entry for every change.
- Tag releases as `<skill-name>-vX.Y.Z`, for example `personafy-description-v1.1.0`. Pushing the tag builds the skill zips and attaches them to a GitHub Release.

Release steps:

1. Merge the PR that changes the skill, with the plugin version bumped and the changelog updated.
2. Tag the merge commit: `git tag personafy-description-v1.1.0 && git push origin personafy-description-v1.1.0`.

## Validate locally

```bash
python3 scripts/validate-structure.py
claude plugin validate . --strict
claude plugin validate ./plugins/po-skills --strict
claude plugin validate ./plugins/dev-skills --strict
claude plugin validate ./plugins/factory-skills --strict
```

Install the CLI with `npm install -g @anthropic-ai/claude-code`.
