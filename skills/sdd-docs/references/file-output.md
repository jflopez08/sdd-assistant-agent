# File Output — `sdd-docs`

Defines the persisted SDD specification artifacts written by `sdd-docs`: canonical locations under
`specs/`, operating system commands, overwrite and snapshot safeguards, redaction rules, git
tracking expectations, write-failure handling, and hand-off guidance. See
[`doc-conventions.md`](doc-conventions.md) for document schemas and
[`subagent-guide.md`](subagent-guide.md) for phase snapshot delegation (`sdd-snapshot-agent`).

---

## Contents

- [Output locations](#output-locations)
- [Operating system commands](#operating-system-commands)
- [Overwrite collision and backup safeguards](#overwrite-collision-and-backup-safeguards)
- [Write failures](#write-failures)
- [Redaction rules](#redaction-rules)
- [Git tracking and ignore handling](#git-tracking-and-ignore-handling)
- [Hand-off](#hand-off)

---

## Output locations

All SDD specification files **must** live inside `specs/` relative to the repository root — never
at the project root and never inside `docs/`. Confirm the target scope with
`ask_followup_question` before creating or modifying files in an existing workspace.

| Artifact | Path | Lifecycle |
|----------|------|-----------|
| Requirements | `specs/requirements.md` | Living; never rotated |
| Roadmap / Plan | `specs/plan.md` | Living; snapshotted each phase |
| Current tasks | `specs/tasks.md` | Active phase; rotated at phase close |
| Validation gates | `specs/validation.md` | Active phase; rotated at phase close |
| Constitution | `specs/constitution.md` | Living governance; never rotated |
| Decision register | `specs/decisions.md` | Optional; append-only |
| Risk register | `specs/risk-register.md` | Optional; updated in place |
| Capability map | `specs/spec-index.md` | Optional; append-only |
| Phase snapshot index | `specs/phases/README.md` | Updated at phase close |
| Phase snapshot files | `specs/phases/phase-XX/{plan,tasks,validation,notes}.md` | Frozen archive (written via `sdd-snapshot-agent`) |

User-facing documentation stays in `docs/`, and root files (`README.md`, `CONTRIBUTING.md`,
`VERSION`, `CHANGELOG.md`) remain at the repository root.

---

## Operating system commands

Detect the operating system from the session context before running shell commands to inspect or
create directories. Use native file tools whenever available.

macOS or Linux (bash or zsh):

```bash
mkdir -p specs/phases
ls -la specs/
```

Windows (PowerShell):

```powershell
New-Item -ItemType Directory -Force -Path "specs\phases"
Get-ChildItem -Path "specs"
```

Verify that every planned output path begins with `specs/` before writing.

---

## Overwrite collision and backup safeguards

- **New workspace:** Create missing files from `templates/*.md.template` after confirming the
  requested document set.
- **Existing files:** Never silently overwrite `specs/requirements.md`, `specs/plan.md`,
  `specs/tasks.md`, `specs/validation.md`, `specs/constitution.md`, or optional governance logs.
  Inspect existing content first and ask the user via `ask_followup_question` whether to merge
  updates, append entries, keep existing content, or abort.
- **Phase snapshots:** Existing `specs/phases/phase-XX/` directories are frozen history — never
  overwrite, rename, or delete a completed phase snapshot.
- **Backup before major rewrite:** If the user explicitly authorizes replacing an existing root
  spec file, confirm clean Git history first (`git status --short specs/`) so the prior revision
  remains recoverable via Git rather than leaving stray `.bak` files in `specs/`.

---

## Write failures

If a directory cannot be created or a file cannot be written:

- Do not silently skip the file or write it to the project root as a workaround.
- Output the full proposed Markdown content directly in the conversation.
- State the exact failure reason and the intended `specs/` path so the user can save it manually.
- Clearly note in the hand-off which files were not written.

---

## Redaction rules

Because `specs/` files are committed to version control and shared with collaborators, redact
sensitive values before writing:

- **Credentials:** Never write passwords, API keys, tokens, private keys, session cookies, or
  connection strings containing secrets. Replace any accidental secret with `[REDACTED]`.
- **Environment values:** Never print or record raw environment variable values in spec examples;
  use variable names (such as `GH_TOKEN`) only.
- **Local user paths:** Use repository-relative paths (`specs/plan.md`) instead of literal home
  directories or personal usernames.
- **When unsure, redact** and mark the removal clearly with `[REDACTED]`.

---

## Git tracking and ignore handling

All files under `specs/` are **intended to be tracked in Git** as the project's canonical
specification and audit history. Do **not** add `specs/` to `.gitignore`.

After creating or updating `specs/` files inside a Git repository, verify they are not
accidentally ignored:

```bash
git check-ignore -q "specs/plan.md" && echo "WARNING: ignored" || echo "OK: tracked/trackable"
```

If `git check-ignore` reports that `specs/` files are ignored, warn the user in the hand-off and
suggest inspecting `.gitignore` (do not edit `.gitignore` without explicit permission).

---

## Hand-off

After writing `specs/` files, report:

- every created or updated path under `specs/`;
- whether any existing file was preserved, appended, or left untouched;
- any skipped files or write failures;
- any `.gitignore` warning, if applicable.

Then use `ask_followup_question` to offer the next step: run `sdd-validate` to verify structure,
proceed to `sdd-plan-next-phase` or `sdd-populate-tasks`, or review the drafted specs first.
