# Troubleshooting — `release-publish`

Common failure modes encountered when executing the release pipeline through `release-publish`
(Path A `scripts/build-release.sh` or Path B manual steps), with diagnostic steps and
remediation actions for each.

---

## Contents

- [Failure Mode 1 — Missing `release-notes/RELEASE_NOTES.md` Prerequisite](#failure-mode-1--missing-release-notesrelease_notesmd-prerequisite)
- [Failure Mode 2 — Dirty Working Tree or Existing Release Tag](#failure-mode-2--dirty-working-tree-or-existing-release-tag)
- [Failure Mode 3 — Preflight Subagent Persona Missing or Output Malformed](#failure-mode-3--preflight-subagent-persona-missing-or-output-malformed)
- [Failure Mode 4 — `scripts/build-release.sh` Exits Non-Zero or `gh release create` Fails](#failure-mode-4--scriptsbuild-releasesh-exits-non-zero-or-gh-release-create-fails)
- [Failure Mode 5 — Installer Archive Naming Mismatch or `cleanup.sh` Failure](#failure-mode-5--installer-archive-naming-mismatch-or-cleanupsh-failure)
- [See Also](#see-also)

---

## Failure Mode 1 — Missing `release-notes/RELEASE_NOTES.md` Prerequisite

**Symptom**

`release-publish` stops at preflight because `release-notes/RELEASE_NOTES.md` does not exist or
is empty.

**Diagnosis**

1. Verify the file exists and is non-empty:
   ```bash
   ls -lh release-notes/RELEASE_NOTES.md 2>/dev/null || echo "Missing RELEASE_NOTES.md"
   ```
2. Check whether it sits in the wrong directory (for example `release/` instead of `release-notes/`):
   ```bash
   find . -maxdepth 3 -iname '*RELEASE_NOTES*'
   ```

**Remediation**

- Stop immediately — do not create a tag or release without validated notes.
- Tell the user to run `release-prepare` first to generate and validate `release-notes/RELEASE_NOTES.md`.
- If the file was accidentally placed in `release/` (gitignored build artifacts), confirm with the user before moving it to `release-notes/RELEASE_NOTES.md` and re-validating.

---

## Failure Mode 2 — Dirty Working Tree or Existing Release Tag

**Symptom**

Preflight reports uncommitted changes from `git status --short`, or the target tag (for example
`v1.9.0`) already exists locally or on `origin`.

**Diagnosis**

1. Check working tree status:
   ```bash
   git status --short
   ```
2. Check both local and remote tags for the target version:
   ```bash
   git tag --list "v1.9.0"
   git ls-remote --tags origin "refs/tags/v1.9.0"
   ```

**Remediation**

- For a dirty working tree, stop and ask the user via `ask_followup_question` whether to commit, stash, or discard uncommitted changes before retrying. Never run destructive cleanup silently.
- For an existing release tag, **never** overwrite it with `git tag -f` or `git push --force`. Report the conflict and ask the user to bump to a new patch/minor version via `release-prepare`.

---

## Failure Mode 3 — Preflight Subagent Persona Missing or Output Malformed

**Symptom**

Path B parallel preflight fails because one or more personas (`release-preflight-clean-tree`,
`release-preflight-tag-check`, `release-preflight-test-suite`) are missing from
`~/.bob/agents/`, or returned malformed output lacking exit code and exact output.

**Diagnosis**

1. Check installation of all three personas:
   ```bash
   ls -la "$HOME/.bob/agents/release-preflight-clean-tree.md" \
          "$HOME/.bob/agents/release-preflight-tag-check.md" \
          "$HOME/.bob/agents/release-preflight-test-suite.md"
   ```
2. Review which specific preflight check failed or returned an incomplete contract against [`subagent-guide.md`](subagent-guide.md).

**Remediation**

- On malformed or failed output, re-delegate **once** for the affected check with specific corrections.
- If a persona is missing or fails twice, run only that check inline applying the exact same read-only rules, and report to the user that delegation did not complete along with the reason.
- Never make a third delegation attempt, and never skip the confirmation gate in Step A2 or Step B3.

---

## Failure Mode 4 — `scripts/build-release.sh` Exits Non-Zero or `gh release create` Fails

**Symptom**

`DRY_RUN=false ./scripts/build-release.sh 1.9.0` stops mid-pipeline, or `gh release create`
fails with authentication, permissions, missing `gh`, or missing asset errors.

**Diagnosis**

1. Inspect the failing step from the script output and verify whether a tag was already created or pushed:
   ```bash
   git tag --list "v1.9.0"
   git ls-remote --tags origin "refs/tags/v1.9.0"
   ```
2. Verify `gh` availability and authentication (without printing token values):
   ```bash
   which gh && gh auth status
   ```
3. Check generated release artifacts (if applicable):
   ```bash
   ls -lh release/ dist/ 2>/dev/null || echo "No build artifact directories"
   ```

**Remediation**

- Report the full error output and stop immediately. Do not delete or force-push a tag without explicit user confirmation via `ask_followup_question`.
- If `VERSION` disagreed with the requested release version, fix the mismatch via `release-prepare` before retrying.
- If `gh` is unavailable or unauthenticated, print the exact manual `gh release create` command (including `GH_HOST` if targeting Enterprise Server) and stop so the user can authenticate or publish manually.

---

## Failure Mode 5 — Installer Archive Naming Mismatch or `cleanup.sh` Failure

**Symptom**

Root `install.sh` / `install.ps1` cannot find expected release archives or `SHA256SUMS.txt`, or
`./scripts/cleanup.sh` fails to prepend `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md`.

**Diagnosis**

1. Check root installer scripts and archive contents:
   ```bash
   ls -la install.sh install.ps1 2>/dev/null || echo "No root install scripts"
   ls -lh release/ 2>/dev/null || echo "No release/ directory"
   ```
2. Confirm `CHANGELOG.md` contains an existing `## [` heading marker and `release-notes/RELEASE_NOTES.md` ends with `---`:
   ```bash
   grep -n '^## \[' CHANGELOG.md | head -n 5
   tail -n 5 release-notes/RELEASE_NOTES.md
   ```

**Remediation**

- Match archive names and checksum filenames strictly against [`install-script-guide.md`](install-script-guide.md) before publishing assets.
- If `scripts/cleanup.sh` is absent or cannot locate the insertion marker, prepend `release-notes/RELEASE_NOTES.md` immediately before the first `## [` heading in `CHANGELOG.md` manually (keeping the `---` separator) and remove generated `dist/` and `release/` build directories.
- Preserve `release-notes/RELEASE_NOTES.md` until the user confirms cleanup is complete.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `release-publish`
- [`script-reference.md`](script-reference.md) — execution path decision tree and per-script interfaces
- [`install-script-guide.md`](install-script-guide.md) — installer patterns and archive naming conventions
- [`subagent-guide.md`](subagent-guide.md) — parallel preflight persona contracts and fallback rules
