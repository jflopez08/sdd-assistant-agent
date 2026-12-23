# File Output — `sdd-plan-next-phase`

Defines the persisted artifact updated by `sdd-plan-next-phase`: the drafted `## Phase N+1`
section appended to `specs/plan.md`, including location rules, operating system commands,
overwrite and duplicate-section safeguards, redaction rules, git tracking expectations,
write-failure handling, and hand-off guidance. See
[`phase-structure-guide.md`](phase-structure-guide.md) for the required five-subsection schema.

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

`sdd-plan-next-phase` writes to exactly **one** repository file:

| Artifact | Path | Write mode |
|----------|------|------------|
| Next phase roadmap section | `specs/plan.md` | Append (or update existing stub) after explicit user approval |

- Never create a standalone `phase-next.md` or `plan.md` at the project root or inside `docs/`.
- Never modify `specs/tasks.md`, `specs/validation.md`, `specs/requirements.md`, or frozen
  `specs/phases/` snapshots during this skill.
- Always present the full drafted `## Phase N+1` section in Step 6 and obtain explicit user
  acceptance via `ask_followup_question` before modifying `specs/plan.md`.

---

## Operating system commands

Prefer native file-read and edit tools. When inspecting `specs/plan.md` line numbers or checking
the target directory via shell, match the detected operating system.

macOS or Linux (bash or zsh):

```bash
test -f specs/plan.md && grep -n '^## Phase ' specs/plan.md
```

Windows (PowerShell):

```powershell
if (Test-Path "specs\plan.md") { Select-String -Path "specs\plan.md" -Pattern '^## Phase ' }
```

---

## Overwrite collision and backup safeguards

- **Duplicate phase check:** Before appending, confirm whether a `## Phase N+1` heading already
  exists in `specs/plan.md`. If a stub or draft already exists, ask the user via
  `ask_followup_question` whether to update that section in place, rename the target phase, or
  abort — never append a duplicate `## Phase N+1` heading.
- **Preserve history:** Never edit, delete, or reorder completed `## Phase 1` through `## Phase N`
  sections when appending `## Phase N+1`.
- **Clean recovery:** Check `git status --short specs/plan.md` before writing so any prior
  uncommitted edits are visible and not silently overwritten. Rely on Git history rather than
  creating stray backup copies inside `specs/`.
- **Post-write readback:** Read back the appended section immediately after editing to confirm
  all five required subsections (`Objectives`, `Deliverables`, `Non-Goals for Phase N+1`,
  `Dependencies`, `Exit Criteria`) are intact and properly formatted.

---

## Write failures

If `specs/plan.md` is missing, unwritable, or fails edit verification:

- Do not create a competing plan file outside `specs/`.
- Display the complete accepted `## Phase N+1` Markdown block in the conversation.
- Explain why the write failed and state the intended target path (`specs/plan.md`) and insertion
  line.
- Note in the hand-off that `specs/plan.md` was not modified.

---

## Redaction rules

Because `specs/plan.md` is version-controlled living documentation, redact sensitive values before
writing:

- **Credentials:** Never include passwords, API keys, tokens, private keys, or connection strings
  with embedded secrets. Replace any accidental secret with `[REDACTED]`.
- **Environment values:** Reference variable names only (never raw values).
- **Local paths:** Use repository-relative paths (`specs/tasks.md`, `skills/sdd-docs/SKILL.md`)
  rather than literal home directories or usernames.
- **When unsure, redact** with `[REDACTED]`.

---

## Git tracking and ignore handling

`specs/plan.md` is **tracked in Git** as the project's canonical multi-phase roadmap. Verify it
is not ignored before handing off to commit delegation:

```bash
git check-ignore -q "specs/plan.md" && echo "WARNING: ignored" || echo "OK: trackable"
```

If `git check-ignore` reports `ignored`, warn the user in the hand-off (do not modify
`.gitignore` automatically). Local branch creation and commit of `specs/plan.md` must be
delegated to `git-workflows-runner`, and remote push/PR opening to `gh-workflows-runner`, per
[`subagent-guide.md`](subagent-guide.md).

---

## Hand-off

After writing `specs/plan.md`, tell the user:

- the updated path (`specs/plan.md`) and the line number where `## Phase N+1` begins;
- confirmation that all five required subsections were read back intact;
- any carried-forward tasks, failing gates, or `.gitignore` warnings;
- whether Git branch/commit delegation succeeded (or fallback reason).

Then use `ask_followup_question` to offer the next step: run `sdd-validate` to verify
`specs/plan.md`, run `sdd-populate-tasks` to generate Phase N+1 tasks, or delegate committing the
plan branch via `git-workflows-runner`.
