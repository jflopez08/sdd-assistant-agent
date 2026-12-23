# File Output — `sdd-populate-tasks`

Defines the persisted artifact produced by `sdd-populate-tasks`: the dependency-ordered task
list written to `specs/tasks.md`, including output locations, operating system commands,
overwrite and task-ID collision safeguards, redaction rules, git tracking expectations,
write-failure handling, and hand-off guidance. See
[`task-ordering-guide.md`](task-ordering-guide.md) for topological BFS ordering and
[`quick-reference.md`](quick-reference.md) for task-block formatting rules.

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

`sdd-populate-tasks` writes to a single active task-list artifact:

| Artifact | Path | Default behavior |
|----------|------|------------------|
| Current phase task list | `specs/tasks.md` | Draft shown first; written only after user approval |

- Accept an alternate path only when explicitly requested by the user (and keep it inside
  `specs/` unless the user overrides that explicitly).
- Never create `tasks.md` at the project root or inside `docs/`.
- Never archive, rotate, or overwrite files under `specs/phases/phase-XX/` — rotation belongs to
  `sdd-rotate-phase`.

---

## Operating system commands

Use native file tools for reading `specs/plan.md` and writing `specs/tasks.md`. When inspecting
existing task IDs or validating the target path via shell, match the detected operating system.

macOS or Linux (bash or zsh):

```bash
test -f specs/tasks.md && grep -E '^### T[0-9]+-[0-9]+' specs/tasks.md || echo "No existing tasks"
```

Windows (PowerShell):

```powershell
if (Test-Path "specs\tasks.md") { Select-String -Path "specs\tasks.md" -Pattern '^### T[0-9]+-[0-9]+' }
```

---

## Overwrite collision and backup safeguards

- **Existing active `specs/tasks.md`:** Never overwrite a populated `specs/tasks.md` silently.
  Check whether it belongs to the previous phase (needs `sdd-rotate-phase` first) or already
  contains tasks for the target phase.
  - If unrotated previous-phase tasks remain, stop and ask the user via `ask_followup_question`
    whether to run `sdd-rotate-phase` first.
  - If target-phase tasks already exist, show a diff or propose resuming IDs at
    `max(existing ID) + 1` to avoid task-ID collisions.
- **Cycle guard:** If a circular dependency is detected during topological ordering, halt without
  writing a partial or invalid `specs/tasks.md`.
- **Backup via Git:** Check `git status --short specs/tasks.md` before replacing an existing file
  so uncommitted user edits are never lost. Do not drop stray `.bak` files in `specs/`.
- **Draft review:** Present the complete drafted `specs/tasks.md` content for review and wait for
  explicit approval via `ask_followup_question` (unless the user explicitly asked to write
  directly).

---

## Write failures

If `specs/tasks.md` cannot be created or updated:

- Do not fall back to writing at the repository root.
- Output the full dependency-ordered Markdown content in the conversation.
- State the failure reason and intended path (`specs/tasks.md`) so the user can save it manually.
- Clearly note in the hand-off that `specs/tasks.md` was not written.

---

## Redaction rules

Because `specs/tasks.md` is committed to Git and read by engineers and subagents, redact sensitive
values before writing:

- **Credentials:** Never embed passwords, API tokens, private keys, session cookies, or secret
  connection strings inside task steps or validation commands. Use `[REDACTED]` if encountered.
- **Environment values:** Reference variable names only (for example `$GH_TOKEN`), never raw
  values.
- **Local paths:** Use repository-relative paths (`skills/sdd-docs/SKILL.md`, `specs/plan.md`)
  instead of personal usernames or home directories.
- **When unsure, redact** with `[REDACTED]`.

---

## Git tracking and ignore handling

`specs/tasks.md` is **tracked in Git** while a phase is active (and later snapshotted to
`specs/phases/phase-XX/tasks.md`). Confirm it is not ignored:

```bash
git check-ignore -q "specs/tasks.md" && echo "WARNING: ignored" || echo "OK: trackable"
```

If `git check-ignore` reports `ignored`, warn the user in the hand-off without editing
`.gitignore` automatically. Delegate pre-commit Git validation to `git-workflows-runner` and
remote PR/CI monitoring to `gh-workflows-runner` per [`subagent-guide.md`](subagent-guide.md).

---

## Hand-off

After writing `specs/tasks.md`, report:

- the saved path (`specs/tasks.md`), target phase number, and total task count by tier/workstream;
- any missing sections noted in `specs/plan.md` (for example absent `Exit Criteria`);
- confirmation that zero circular dependencies and zero task-ID collisions remain;
- any `.gitignore` warning, if applicable.

Then use `ask_followup_question` to offer the next step: run `sdd-validate`, commit `specs/tasks.md`
via `git-workflows-runner`, or begin executing the first Tier 0 task with `task-implement`.
