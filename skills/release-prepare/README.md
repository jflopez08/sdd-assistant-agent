# release-prepare

Analyze git history since the last tag, propose the next version bump, and draft `release-notes/RELEASE_NOTES.md` in Keep a Changelog format.

## What it does

Guides you through the full release preparation workflow: detects project type (`skill-repo`, `go`,
`node`, `python`, or `docs-only`), reads the git log and SDD docs since the last tag, proposes a
semantic version bump with justification, drafts `release-notes/RELEASE_NOTES.md`, updates the
`VERSION` file, and syncs `metadata.version` in all `SKILL.md` files (skill-repo only). Hands off
cleanly to `release-publish` once notes are approved.

## How to invoke

```
/release-prepare
Prepare a release
What should the next version be?
Draft release notes for everything since v1.8.0
We finished a workstream, time to tag
What's changed since the last tag?
```

## Example output

Question: `Prepare a release`

Normal response:
> ```
> PROJECT_TYPE: skill-repo
> Last tag: v1.21.0 (23 commits since)
>
> Proposed: v1.22.0 (MINOR — 5 new skills added, 3 workstreams complete)
>
> Drafted: release-notes/RELEASE_NOTES.md
>   ## [v1.22.0] - 2026-07-15
>   ### Added
>   - 12 new skill READMEs (skills/*)
>   ...
>
> VERSION updated: 1.22.0
> Skill versions synced: 18 SKILL.md files
>
> Next: review release-notes/RELEASE_NOTES.md, then run /release-publish 1.22.0
> ```

## Workflow structure

0. **Detect project type** — first-match detection across `SKILL.md` presence, `go.mod`, `package.json`, `pyproject.toml`
1. **Read the last tag and git log** — commits since the most recent tag
2. **Read project docs** — `specs/tasks.md` and `specs/plan.md` for completed workstreams
3. **Read the current version** — `VERSION` file or `git describe --tags`
4. **Propose the version bump** — MAJOR / MINOR / PATCH per semver rules; waits for confirmation
5. **Draft release notes** — writes `release-notes/RELEASE_NOTES.md` in Keep a Changelog format and validates it inline (`./scripts/validate-changelog.sh`)
6. **Update version source** — `VERSION` file (and `package.json` / `pyproject.toml` if applicable)
7. **Sync skill metadata** — runs `scripts/sync-skill-versions.sh` (skill-repo only)
8. **Hand off** — instructs user to run `/release-publish <VERSION>`

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| release-publish | After `RELEASE_NOTES.md` is approved — tag, build, and publish |
| git-workflows | Version bump commit conventions and tag naming |
| gh-cli-workflows | Open a pre-release PR or check CI status before tagging |
| sdd-rotate-phase | When this release concludes an SDD phase boundary |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
