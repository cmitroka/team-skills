# team-skills

Shared Claude skills for product owners. POs use these in Claude chat on claude.ai or in the Claude desktop app, not in a code editor.

The repo works two ways:

1. **Claude plugin marketplace.** The repo root has `.claude-plugin/marketplace.json`, which lists one plugin, `po-skills`. Anyone can add the repo from **Customize > Plugins > Add > Add marketplace** in Claude, then add `po-skills`. Every skill in the plugin comes with it.
2. **Per-skill zip upload.** Each skill folder can be zipped and uploaded as a single skill from **Customize > Skills**. The release workflow builds these zips when you push a tag.

## Layout

```
team-skills/
├── .claude-plugin/
│   └── marketplace.json          # marketplace catalog, lists plugins/po-skills
├── .github/workflows/
│   ├── validate.yml              # PR and main: structure check + claude plugin validate
│   └── release-skill-zips.yml    # on tag *-v*: zip each skill, attach to a GitHub Release
├── plugins/
│   └── po-skills/
│       ├── .claude-plugin/
│       │   └── plugin.json       # plugin manifest, holds the plugin version
│       ├── README.md             # short plugin summary shown to installers
│       └── skills/
│           ├── personafy-description/
│           │   ├── SKILL.md      # the skill
│           │   └── CHANGELOG.md  # per-skill change history
│           └── propose-acceptance-criteria/
│               ├── SKILL.md
│               └── CHANGELOG.md
├── scripts/
│   └── validate-structure.py     # JSON, frontmatter, folder name, LF, BOM, em dash checks
├── tests/
│   ├── personafy-description.md        # manual test cases for each skill
│   └── propose-acceptance-criteria.md
├── .gitattributes                # forces LF
├── .gitignore
└── README.md
```

## Skills

| Skill | What it does | Version |
| :- | :- | :- |
| `personafy-description` | Interviews the PO about a Jira story and rewrites its description as a persona-based user story. Writes back only after the PO approves. | 1.0.0 |
| `propose-acceptance-criteria` | Reads a Jira story, asks about gaps, and drafts testable acceptance criteria. Saves to AI Proposed AC only after the PO approves. Never writes Human AC. | 1.0.0 |

## Add a skill

1. Create a branch.
2. Add `plugins/po-skills/skills/<skill-name>/SKILL.md`. The folder name must match the `name` in the SKILL.md frontmatter, and the frontmatter needs both `name` and `description`. Write the description as the situations a PO would be in, so Claude knows when to load it.
3. Add `plugins/po-skills/skills/<skill-name>/CHANGELOG.md` with a `1.0.0 - YYYY-MM-DD` entry.
4. Add `tests/<skill-name>.md` with 3 or 4 sample prompts and the expected behavior.
5. Bump the plugin version (see Versioning) and open a PR.

## Review norm

- Every change goes through a PR with at least one human review. No direct pushes to `main`.
- The PR validation workflow must pass.
- The reviewer runs the skill's manual test cases in Claude chat and notes the results in the PR.
- The PO using the skill owns the outcome. The skill proposes; the PO approves before anything is written to Jira.

## Install for POs

### Marketplace path (recommended)

1. Open Claude (claude.ai or the desktop app) and go to **Customize > Plugins**.
2. Select **Add > Add marketplace**.
3. Enter the repo as `owner/team-skills` or `https://github.com/owner/team-skills`.
4. If the repo is private, connect your GitHub account when asked and give the Claude GitHub App access to the repo.
5. Find **po-skills** in the marketplace and select **Add**.

In chat, type `/` in the message box to pick a skill, or just describe the task (for example "personafy LIAP-1"). The skill needs the Atlassian connector connected in Claude to read and update Jira.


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

- The plugin version lives in `plugins/po-skills/.claude-plugin/plugin.json` (field `version`), starting at `1.0.0`. Marketplace users only get a new copy when this version changes, so bump it on every release.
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
```

Install the CLI with `npm install -g @anthropic-ai/claude-code`.
