# release-publish

Execute the full release pipeline — git tag, build, package, GitHub release, and changelog update.

## What it does

Runs the mechanical release pipeline from a prepared `release-notes/RELEASE_NOTES.md`. Detects
whether `scripts/build-release.sh` is present and uses it as a single orchestrating command
(Path A) or executes each step manually (Path B): version preflight, binary build, archive
packaging, git tag, push, GitHub Release creation via `gh`, and `scripts/cleanup.sh` to prepend
the notes into `CHANGELOG.md`. Requires `release-prepare` to have run first.

## How to invoke

```
/release-publish v1.9.0
Cut the release for v2.0.0
Tag and publish the release binaries
Run the release pipeline for v1.9.0
Publish the release to GitHub
```

## Example output

Question: `/release-publish v1.22.0`

Normal response:
> ```
> Ready to release:
>   Version:       v1.22.0
>   Script:        scripts/build-release.sh
>   Release notes: release-notes/RELEASE_NOTES.md
>   HEAD:          a3f2c1d
>
> Proceed? (yes / no)
> ```
> After confirmation:
> ```
> ✅ Release v1.22.0 published via build-release.sh
>
>   Tag:       v1.22.0
>   Archives:  release/ (removed by cleanup)
>   Notes:     release-notes/RELEASE_NOTES.md (preserved)
>   Changelog: CHANGELOG.md updated
> ```

## Workflow structure

**Path A — `scripts/build-release.sh` present (preferred):**

1. **Determine version** — from argument or `ask_followup_question`
2. **Confirmation gate** — presents summary; waits for explicit approval
3. **Run the pipeline** — `DRY_RUN=false ./scripts/build-release.sh <VERSION>`
4. **Post-release cleanup** — `./scripts/cleanup.sh` to update `CHANGELOG.md`
5. **Report completion**

**Path B — Manual (no `build-release.sh`):**

1. **Determine version**
2. **Preflight checks** — clean tree, tag absent, test suite passing
3. **Confirmation gate**
4. **Create and push git tag**
5. **Build / package artifacts** — `scripts/build.sh` or language-specific fallback
6. **Package archives** — `scripts/release.sh` or manual
7. **Create GitHub Release** — `gh release create` with `--notes-file`
8. **Post-release cleanup** — `scripts/cleanup.sh` or manual CHANGELOG prepend

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| release-prepare | Prerequisite — must produce `release-notes/RELEASE_NOTES.md` first |
| git-workflows | Tag naming conventions and commit message format |
| gh-cli-workflows | Release creation and asset upload when `build-release.sh` is unavailable |
| sdd-rotate-phase | When this publish concludes an SDD phase boundary |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
