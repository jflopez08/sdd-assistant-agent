# Status Commit Guide — `sdd-status`

Normative reference for **opt-in `--sync` mode** only. Default `/sdd-status` is strictly
read-only and never edits files, stages, commits, or pushes. Every write, commit, and push in
`--sync` mode requires explicit user approval via `ask_followup_question`.

---

## Contents

- [1. What to Stage](#1-what-to-stage)
- [2. Commit Message Format](#2-commit-message-format)
- [3. Push / Defer Rules](#3-push--defer-rules)
- [4. Upstream Branch Handling](#4-upstream-branch-handling)
- [5. CHANGELOG.md Update Rules](#5-changelogmd-update-rules)
- [6. Release Trigger Rules](#6-release-trigger-rules)
- [Quick Reference](#quick-reference)

---

## 1. What to Stage

Stage **only** files that are direct outputs of the current `--sync` checkpoint. Before
running `git add`, scan `git status --short` and categorize each changed file:

| Category | Action |
|----------|--------|
| SDD documents (`specs/phases/phase-<NN>/tasks.md`, `specs/plan.md`, `CHANGELOG.md`) | ✅ Stage (after approval) |
| Legacy root `specs/tasks.md` (only during fallback repos) | ✅ Stage (only if user approved editing) |
| Skill files modified as part of the task (`skills/<skill>/...`) | ✅ Stage |
| New reference or template files created by the task | ✅ Stage |
| Unrelated working-tree changes (other tasks, experiments, scratch files) | ❌ Do not stage |
| Build artifacts, IDE config, or temp files | ❌ Do not stage |

**Procedure:**
```bash
git status --short          # review all changed files
git add <file1> <file2>     # prefer explicit file paths
```

Always prefer explicit file paths over blind `git add .` when unrelated or untracked files
may be present. Never mutate a `Status: 🔒 Frozen` phase directory (`phase-01`–`phase-31`).

---

## 2. Commit Message Format

All `--sync` commits use Conventional Commits:

```text
<type>(<scope>): <imperative subject, ≤72 chars>

<optional body — what changed and why, wrapped at 72 chars>

Refs <TASK-ID>
```

### 2.1 Type Selection

| Type | Use when |
|------|----------|
| `feat` | A new deliverable file or capability is added |
| `docs` | Only `.md` files or comments are changed; no runnable code altered |
| `chore` | Config, tooling, directory restructuring, housekeeping |
| `fix` | A previously committed SDD output is corrected |
| `refactor` | Structural change to an existing skill or reference with no new capability |
| `test` | Eval or test-only changes |

### 2.2 Scope Selection

Use the primary workstream or module as the scope:

| Workstream | Scope |
|-----------|-------|
| Reference Files | `references` |
| Templates | `templates` |
| Script Modernization | `scripts` |
| Skill Authoring | `skills` (or the specific skill directory name) |
| SDD Phase Close | `sdd` |

### 2.3 Subject Line Rules

- Imperative mood: "add", "create", "update" — not "added", "adding".
- `<= 72` characters.
- No trailing period.
- No markdown in the subject line.

### 2.4 Body Rules

Include a body when multiple files changed across different areas, when the rationale is not
obvious from the subject, or when the commit covers multiple tasks. Wrap lines at 72
characters.

### 2.5 Task ID Trailer

End every `--sync` commit with a task ID trailer matching the resolved `tasks.md` exactly:

```text
Refs T32-09
```

For multiple tasks:

```text
Refs T32-09, T32-10
```

---

## 3. Push / Defer Rules

Always confirm push vs. defer with the user via `ask_followup_question`.

### 3.1 Push Immediately

Recommend pushing immediately when **any** of the following hold:
- The commit marks a confirmed task complete (`[x]` in `tasks.md`).
- The session is ending at a stable checkpoint.
- Another contributor or CI workflow needs the branch state.

```bash
git push
# or, if no upstream is set:
git push --set-upstream origin <branch>
```

### 3.2 Defer the Push

Recommend deferring (local commit only) when:
- More task steps will follow in the same session.
- The commit is an intermediate draft to be refined before review.

> **Do not** force-push (`--force` or `-f`) to fix a non-fast-forward rejection.
> Stop and resolve upstream divergence cleanly via `git pull --rebase origin <branch>`.

---

## 4. Upstream Branch Handling

| Situation | Action |
|-----------|--------|
| Feature branch is new (no upstream) | `git push --set-upstream origin <branch>` |
| Feature branch already has an upstream | `git push` |
| Push rejected (non-fast-forward) | `git pull --rebase origin <branch>`, then retry |
| Push rejected for any other reason | Stop and report — do not force-push |

Status checkpoint commits always go to the active feature branch — never push directly to
`main`.

---

## 5. CHANGELOG.md Update Rules

Update `CHANGELOG.md` during `--sync` mode (after `ask_followup_question` approval) when:
- A confirmed task is **fully complete** — add a `### Added` / `### Changed` / `### Fixed`
  entry under `## [Unreleased]`.
- Meaningful in-progress work has accumulated since the last log entry — add or update a
  one-line bullet under `### In Progress`.

Skip `CHANGELOG.md` updates for trivial checkpoints (e.g., fixing a typo in a draft file).

Format for an in-progress note:
```markdown
### In Progress
- T32-09: add `sdd-status/references/cross-doc-validation.md`
```

Format for a completed task entry:
```markdown
### Changed
- `sdd-status` — consolidated cross-doc validation into read-only default audit (T32-09)
```

---

## 6. Release Trigger Rules

A `--sync` checkpoint commit does **not** trigger a release. A release is triggered only when:
1. All phase tasks and gates pass **and** the release workflow runs, **or**
2. The user explicitly invokes `release-prepare`.

Checkpoints accumulate in `CHANGELOG.md` under `[Unreleased]` until `release-prepare`
promotes them into a versioned release section.

---

## Quick Reference

```text
# Minimal --sync commit — single reference file added
docs(references): add cross-doc-validation.md

Consolidate structural VR-* checks, traceability matrix, line ceiling,
and bracket-form gate counting conventions into sdd-status.

Refs T32-09
```

```text
# Multi-file --sync commit
docs(sdd-status): update commit guide and troubleshooting refs

Align opt-in --sync rules with permanent phase directories and
ask_followup_question approval gates.

Refs T32-09
```
