---
name: sdd-status
description: Update project status, commit progress, and sync documentation in a spec-driven development project. Use this skill whenever you need to commit in-progress SDD work, sync tasks.md status, update CHANGELOG.md, or push a progress snapshot without completing a full phase. Also trigger for "/sdd-status", "update the project status and commit progress", "sync SDD docs and push a status commit", "commit my SDD progress", or "checkpoint the current work".
metadata:
  author: "Product Excellence Office"
  version: "1.24.0"
  display_name: Status (SDD)
  short_description: Updates project status, syncs SDD documentation, and commits progress in a spec-driven development project.
  iconName: status
  example_prompts:
    - "/sdd-status"
    - "Update the project status and commit progress"
    - "Sync the SDD docs and push a status commit"
    - "/sdd-status \"feat(utils): implement network utilities\""
    - "Commit my SDD progress with a status update"
  user-invocable: true
  disable-model-invocation: false
---

# Status Update (SDD)

Sync the current state of the SDD project, update documentation, and commit progress.

For commit message conventions and scope guidance, see
[`references/commit-patterns.md`](references/commit-patterns.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Mid-Phase Checkpoint — syncs `specs/tasks.md` and `CHANGELOG.md` with Git |
| Runs after | task-implement or in-progress work |
| Runs before | task-commit (when finished) or sdd-rotate-phase (at phase close) |
| Inputs expected | Active `specs/tasks.md`, working tree changes, and optional commit message |

## Operating Assumptions

- Commands run at the repository root with `specs/tasks.md` and `CHANGELOG.md` present.
- Tasks are marked `[x]` only after explicit user confirmation.
- All analysis, documentation updates, commits, and remote checks execute inline in the active context.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Do not mark tasks `[x]` complete unless the user has confirmed completion. | Never infer completion from prose or commit history alone. |

---

## Usage

```text
/sdd-status
```

Or with an optional commit message:

```text
/sdd-status "feat(utils): implement network utilities"
```

---

## Step 1 — Analyze Current State

1. Run `git status --short` to identify uncommitted changes.
2. Read `specs/tasks.md` to determine which phase is active and count tasks derived solely
   from their checkbox characters (`[x]` complete, `[-]` in progress, `[ ]` pending). Note
   in-progress task IDs and the next pending task ID.
3. Read the last few lines of `CHANGELOG.md` to understand what the last logged entry was.

---

## Step 2 — Update Documentation

1. **`specs/tasks.md`** — Ensure in-progress tasks are marked `[-]` and completed tasks are
   marked `[x]`. Do not mark tasks complete unless the user has confirmed completion.

2. **`CHANGELOG.md`** (root) — Append an in-progress note if meaningful work has accumulated
   since the last log entry. Use the `### In Progress` subsection under the current phase heading.
   Keep entries brief (one line each).

3. **Consistency check** — Verify that any file listed as "Expected changes" for completed tasks
   in `specs/tasks.md` actually exists. Report discrepancies but do not block the commit.

---

## Step 3 — Git Operations

1. Stage all pending changes:
   ```bash
   git add .
   ```

2. Generate a commit message using conventional commit format if the user did not supply one:
   - Determine the primary scope from the task IDs completed (e.g. `feat(auth)`, `fix(search)`).
   - Use the task goal as the subject line, trimmed to 72 characters.
   - Example: `feat(jira): implement rate limiter token bucket`
   - For full scope and type guidance, see [`references/commit-patterns.md`](references/commit-patterns.md).

3. Commit:
   ```bash
   git commit -m "<message>"
   ```

4. Push:
   ```bash
   git push
   ```
   If working on a **feature branch** and the status commit should be visible for review, use
   `github-cli` to open a PR after pushing.

---

## Step 4 — Report Summary

Print:
```text
✅ Status committed

Branch:   <branch>
Commit:   <short sha> — <message>
Modified: <list of changed files>
Phase:    Phase XX — <N> tasks complete, <M> in progress, <P> remaining
```

---

## Conventional Commit Format

| Type | When to use |
|------|------------|
| `feat(<scope>)` | New capability or task delivered |
| `fix(<scope>)` | Bug fix |
| `docs(<scope>)` | Documentation only |
| `chore(<scope>)` | Build scripts, tooling, non-feature changes |
| `refactor(<scope>)` | Code change without feature or fix |
| `test(<scope>)` | Test-only changes |

The scope should be the primary module, package, or feature area touched.

For multi-scope commits and workstream-specific examples, see
[`references/commit-patterns.md`](references/commit-patterns.md).

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Synced `specs/tasks.md`, updated `CHANGELOG.md`, and committed status checkpoint |
| Next skill | task-implement, task-commit, or sdd-rotate-phase |
| Hand-off condition | Status commit pushed and task counts reported accurately |

---

## References

| Document | Contents |
|----------|----------|
| [`references/commit-patterns.md`](references/commit-patterns.md) | Conventional commit format, scope examples per SDD workstream, type guide, multi-scope guidance |
| [`references/status-commit-guide.md`](references/status-commit-guide.md) | Normative rules for status commit content and Git behavior |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Diagnostics and remediation for common `sdd-status` failures and edge cases |
