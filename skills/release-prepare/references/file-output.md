# File Output — `release-prepare`

Defines the persisted release-preparation artifact written by `release-prepare`: the draft
`release-notes/RELEASE_NOTES.md` consumed by `release-publish` and `scripts/cleanup.sh`, plus
version-source sync rules, operating system commands, overwrite safeguards, redaction rules,
ephemeral git-tracking/ignore handling, write-failure handling, and hand-off guidance. See
[`changelog-format.md`](changelog-format.md) for Keep a Changelog format rules and
[`project-detection.md`](project-detection.md) for `PROJECT_TYPE` version targets.

---

## Contents

- [Output location](#output-location)
- [Operating system commands](#operating-system-commands)
- [Overwrite collision and backup safeguards](#overwrite-collision-and-backup-safeguards)
- [Write failures](#write-failures)
- [Redaction rules](#redaction-rules)
- [Git tracking and ignore handling](#git-tracking-and-ignore-handling)
- [Hand-off](#hand-off)

---

## Output location

| Artifact | Path | Lifecycle |
|----------|------|-----------|
| Draft release notes | `release-notes/RELEASE_NOTES.md` | **Ephemeral** — consumed by `release-publish` and prepended into `CHANGELOG.md` by `scripts/cleanup.sh`; not committed permanently per `specs/constitution.md` |
| Version file (after approval in Step 6) | `VERSION` (and `package.json` / `pyproject.toml` when applicable) | Tracked in Git |
| Release build archives | `release/` (created later by `scripts/release.sh`) | Never write notes here; gitignored build output |

- Always create `release-notes/` on demand before writing `release-notes/RELEASE_NOTES.md`.
- Never write release notes into `release/`, `dist/`, `specs/`, or the repository root.
- Do not update `VERSION`, `README.md`, or `SKILL.md` metadata until the user confirms the
  proposed SemVer version bump in Step 4 via `ask_followup_question`.

---

## Operating system commands

Detect the operating system from session details before creating directories or checking the
current ISO date for the `## [vX.Y.Z] - YYYY-MM-DD` heading. Prefer native file tools for writing.

macOS or Linux (bash or zsh):

```bash
mkdir -p release-notes
date +%Y-%m-%d
```

Windows (PowerShell):

```powershell
New-Item -ItemType Directory -Force -Path "release-notes"
Get-Date -Format yyyy-MM-dd
```

Never hard-code or guess the release date; use the command output directly.

---

## Overwrite collision and backup safeguards

- **Existing `release-notes/RELEASE_NOTES.md`:** Check whether a draft already exists before
  writing. If one is present (for example from a prior unreleased run), inspect its heading line
  (`head -n 3 release-notes/RELEASE_NOTES.md`) and ask the user via `ask_followup_question`
  whether to replace it, revise it for the new version, or abort.
- **Duplicate version check:** Confirm the target heading `## [vX.Y.Z]` does not already exist in
  `CHANGELOG.md` before proceeding past Step 5.
- **Validation gate:** Validate the written file via `release-changelog-validator` (see
  [`subagent-guide.md`](subagent-guide.md)), or run the fallback
  `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` when delegation
  cannot complete. Do not advance to Step 6 on a `FAIL` result.
- **Preservation:** Do not delete `release-notes/RELEASE_NOTES.md` during `release-prepare`; it
  must remain intact for `release-publish` and `scripts/cleanup.sh`.

---

## Write failures

If `release-notes/` cannot be created or `release-notes/RELEASE_NOTES.md` cannot be written:

- Do not write release notes into `release/` or overwrite `CHANGELOG.md` directly.
- Print the full Keep a Changelog draft inside the conversation.
- State the exact failure reason and intended path (`release-notes/RELEASE_NOTES.md`).
- Clearly state in the hand-off that the file was not saved and `release-publish` cannot proceed
  until it exists and passes validation.

---

## Redaction rules

Because `release-notes/RELEASE_NOTES.md` is published verbatim into `CHANGELOG.md` and GitHub
Releases, scrub sensitive or internal data before writing:

- **Credentials:** Never include passwords, API keys, tokens, private keys, or secret URLs.
  Replace any accidental secret with `[REDACTED]`.
- **Environment values:** Never copy raw environment variable values into release bullets.
- **Local paths and usernames:** Use repository-relative paths (`scripts/validate-skill.sh`) only;
  never include literal home paths or personal usernames.
- **Internal commit noise:** Summarize user-visible and repository-relevant changes clearly; omit
  internal scratch filenames or sensitive hostnames.
- **When unsure, redact** with `[REDACTED]`.

---

## Git tracking and ignore handling

`release-notes/` holds the **ephemeral** `RELEASE_NOTES.md` draft — per `specs/constitution.md`,
it is not committed permanently. After `release-publish` runs `scripts/cleanup.sh`, the contents
are prepended into the tracked `CHANGELOG.md`.

Check whether the draft is ignored by Git in the active repository:

```bash
git check-ignore -q "release-notes/RELEASE_NOTES.md" && echo ignored || echo not-ignored
```

- If `not-ignored`: include a brief reminder in the hand-off noting that `release-notes/` is
  ephemeral and should not be accidentally committed permanently (or should be ignored/cleaned up
  according to the repository's release policy). Do **not** edit `.gitignore` automatically.
- Note that `release/` is already gitignored for generated build artifacts; do not conflate
  `release/` with `release-notes/`.

---

## Hand-off

After writing and validating `release-notes/RELEASE_NOTES.md`, report:

- the saved path (`release-notes/RELEASE_NOTES.md`) and target version heading (`## [vX.Y.Z] - YYYY-MM-DD`);
- the `release-changelog-validator` result (`PASS`, or fallback validation outcome and reason);
- the `PROJECT_TYPE`, updated version sources (`VERSION`, manifests, synced `SKILL.md` metadata if
  `skill-repo`), and whether `scripts/release.sh` is present;
- the `git check-ignore` reminder for ephemeral `release-notes/RELEASE_NOTES.md`, when applicable.

Then use `ask_followup_question` to offer the next step: review/edit the drafted notes, proceed
to `release-publish` with the approved version, or adjust the version bump before publishing.
