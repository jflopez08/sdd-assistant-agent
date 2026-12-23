# Status Commit Guide — `sdd-status`

Normative reference for the content and Git behavior of an SDD status commit. Follow these
rules whenever `sdd-status` produces a checkpoint commit or a completed-task commit.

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

Stage **only** files that are direct outputs of the current status run. Before running
`git add`, scan `git status --short` and categorise each changed file:

| Category | Action |
|----------|--------|
| SDD documents (`specs/tasks.md`, `specs/plan.md`, `CHANGELOG.md`) | ✅ Stage |
| Skill files modified as part of the task (`sdd-status/...`, `<skill>/SKILL.md`) | ✅ Stage |
| New reference or template files created by the task | ✅ Stage |
| Unrelated working-tree changes (other tasks, experiments, scratch files) | ❌ Do not stage |
| Build artifacts, IDE config, or temp files | ❌ Do not stage |

**Procedure:**
```bash
git status --short          # review all changed files
git add <file1> <file2>     # stage only SDD-related files
# OR, if all working-tree changes belong to this status run:
git add .
```

When in doubt, stage individual files explicitly rather than using `git add .`.

---

## 2. Commit Message Format

All status commits use [Conventional Commits](https://www.conventionalcommits.org/). The full
format is:

```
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

Status commits for reference-file creation (Workstream C) use `docs`.
Status commits that add a new script or capability use `feat`.

### 2.2 Scope Selection

Use the primary workstream or module as the scope:

| Workstream | Scope |
|-----------|-------|
| Reference Files | `references` |
| Templates | `templates` |
| Script Modernization | `scripts` |
| Skill Rewrite | `skills` (or the specific skill directory name) |
| SDD Phase Close | `sdd` |

### 2.3 Subject Line Rules

- Imperative mood: "add", "create", "update" — not "added", "adding".
- ≤72 characters.
- No trailing period.
- No markdown in the subject line.

### 2.4 Body Rules

The body is optional for single-file commits with self-evident subject lines. Include a body
when:
- Multiple files were changed across different areas.
- The reason for the change is not obvious from the subject.
- The commit covers a multi-task scope.

Wrap body lines at 72 characters.

### 2.5 Task ID Trailer

End every status commit with a task ID trailer:

```
Refs T23-07
```

When a single commit covers multiple tasks, list them all:

```
Refs T23-07, T23-08
```

Use the task IDs exactly as they appear in `specs/tasks.md`.

---

## 3. Push / Defer Rules

### 3.1 Push Immediately

Push the commit immediately when **any** of the following are true:
- The commit marks a task as fully complete (`[x]` in `tasks.md`).
- The current session is ending and the work is at a stable checkpoint.
- Another contributor or CI process needs the changes.

```bash
git push
# or, if no upstream is set:
git push --set-upstream origin <branch>
```

### 3.2 Defer the Push

Defer the push (commit locally, do not push yet) when:
- More task steps will follow in the same session and the commit is a mid-task checkpoint.
- The commit is an intermediate draft that will be amended before review.

> **Do not** force-push (`--force` or `-f`) to fix a non-fast-forward rejection.
> If `git push` fails with a non-fast-forward error, stop and resolve the upstream divergence
> by rebasing: `git pull --rebase origin <branch>`.

---

## 4. Upstream Branch Handling

| Situation | Action |
|-----------|--------|
| Feature branch is new (no upstream) | `git push --set-upstream origin <branch>` |
| Feature branch already has an upstream | `git push` |
| Push rejected (non-fast-forward) | `git pull --rebase origin <branch>`, then retry |
| Push rejected for any other reason | Stop and report — do not force-push |

Status commits always go to the current feature branch. Never push a status commit directly to
`main`.

---

## 5. CHANGELOG.md Update Rules

Update [`CHANGELOG.md`](../../CHANGELOG.md) as part of a status commit when:
- A task is **fully complete** — add a `### Added` / `### Changed` / `### Fixed` entry under
  the current `[Unreleased]` section.
- Meaningful in-progress work has accumulated since the last log entry — add or update a
  `### In Progress` subsection under the current phase heading.

Do **not** update `CHANGELOG.md` for trivial in-progress checkpoints (e.g., adding a single
comment or fixing a typo in a draft file).

Format for an in-progress note:
```markdown
### In Progress
- T23-07: add `sdd-status/references/status-commit-guide.md`
```

Format for a completed task entry:
```markdown
### Added
- `sdd-status/references/status-commit-guide.md` — normative status commit reference (T23-07)
```

---

## 6. Release Trigger Rules

A status commit does **not** automatically trigger a release. A release is triggered when:
1. A phase is fully complete (all tasks `[x]`) **and** `sdd-rotate-phase` is run, **or**
2. The user explicitly invokes the `sdd-workflower` mode release pipeline or `release-prepare`.

Status commits accumulate in `CHANGELOG.md` under `[Unreleased]`. The release pipeline
promotes `[Unreleased]` to a versioned section and tags the repository.

> If you are unsure whether a status commit should trigger a release, it should not.
> Use [`release-prepare`](../../release-prepare/SKILL.md) to determine the next version and
> draft release notes before tagging.

---

## Quick Reference

```
# Minimal status commit — single reference file added
docs(references): create status-commit-guide.md

Normative guide for staging, commit format, push rules, CHANGELOG
updates, and release triggers for sdd-status checkpoints.

Refs T23-07
```

```
# Multi-task status commit
docs(references): add status-commit-guide and troubleshooting refs

Covers all required sections for Workstream C reference files.

Refs T23-07, T23-08
```
