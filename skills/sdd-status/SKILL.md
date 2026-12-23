---
name: sdd-status
description: >-
  Update project status, commit progress, and sync documentation in a spec-driven development
  project. Use this skill whenever you need to commit in-progress SDD work, sync tasks.md
  status, update CHANGELOG.md, or push a progress snapshot without completing a full phase.
  Also trigger for "/sdd-status", "update the project status and commit progress", "sync SDD
  docs and push a status commit", "commit my SDD progress", or "checkpoint the current work".
metadata:
  author: "Product Excellence Office"
  version: "1.23.0"
  display_name: Status (SDD)
  short_description: Updates project status, syncs SDD documentation, and commits progress in a spec-driven development project.
  iconName: status
  example_prompts:
    - "/sdd-status"
    - "Update the project status and commit progress"
    - "Sync the SDD docs and push a status commit"
    - "/sdd-status \"feat(utils): implement network utilities\""
    - "Commit my SDD progress with a status update"
  uses_subagents: true
  user-invocable: true
  disable-model-invocation: false
---

# Status Update (SDD)

Sync the current state of the SDD project, update documentation, and commit progress.

For commit message conventions and scope guidance, see
[`references/commit-patterns.md`](references/commit-patterns.md).

For subagent delegation with large task lists, see
[`references/subagent-guide.md`](references/subagent-guide.md).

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
- Large task-list analysis (> 30 tasks), commits, and remote checks are delegated via `spawn_subagent`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE LARGE TASK-LIST ANALYSIS, MULTI-FILE CHECKPOINT COMMITS, LOCAL GIT AUDITS, AND REMOTE PR/CI MONITORING TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `sdd-status-analyzer`, `quick-commit-agent`, `git-workflows-runner`, and `gh-workflows-runner` agent personas, as a NON-NEGOTIABLE requirement.** | **NEVER do the large task-list analysis (> 30 tasks), multi-file checkpoint commits, local git audits, or remote PR/CI monitoring inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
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
2. Read `specs/tasks.md` to determine which phase is active and which tasks are in progress or
   complete. If the task list has **> 30 tasks**, spawn `sdd-status-analyzer` — see
   [Subagent Usage](#subagent-usage) below.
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

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE LARGE TASK-LIST ANALYSIS, MULTI-FILE CHECKPOINT
COMMITS, LOCAL GIT AUDITS, AND REMOTE PR/CI MONITORING TO SUBAGENTS THROUGH THE
`spawn_subagent` TOOL.** Run one persona run per work unit using the `sdd-status-analyzer`,
`quick-commit-agent`, `git-workflows-runner`, or `gh-workflows-runner` agent persona. The call
pattern, variables, and failure handling are in
[`references/subagent-guide.md`](references/subagent-guide.md).

Doing the large task-list analysis (> 30 tasks), multi-file checkpoint commits, local git
audits, or remote PR/CI monitoring inline on the parent thread is strictly prohibited when
the input is valid and the persona is available. The parent thread only inspects state,
updates `specs/tasks.md` and `CHANGELOG.md`, asks questions with `ask_followup_question`,
spawns subagents, verifies results, and reports the summary.

```text
spawn_subagent(name: "general", description:
  Act as the sdd-status-analyzer agent persona.
  Read specs/tasks.md (read-only) and return a JSON array of task statuses
  derived solely from checkbox characters, followed by the plain-text Phase summary
  showing complete, in-progress, pending counts, in-progress IDs, and next pending ID.)
```

Check that `sdd-status-analyzer.md`, `quick-commit-agent.md`, `git-workflows-runner.md`, or
`gh-workflows-runner.md` exists in `~/.bob/agents/` before the spawn. Verify each returned
result against the output contract in `references/subagent-guide.md` before using it. On a
failed check, re-delegate once with the specific corrections. The only permitted inline
execution is the failure fallback. It applies when the persona is not installed, or when a
subagent failed or returned a malformed result twice. In that case, do the delegated work
inline with the same rules and checks, and tell the user that delegation did not complete,
with the reason. Never make a third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `sdd-status` throughout the status-commit workflow. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) and [`references/subagent-guide.md`](references/subagent-guide.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| sdd-docs | Understand or set up the full SDD document layout |
| sdd-rotate-phase | Snapshot + rotate at phase close (not just a status commit) |
| task-implement | Implement a single task from `tasks.md` step-by-step |
| task-commit | Preferred alternative when a task is **fully complete** rather than in progress |
| quick-commit | Commit miscellaneous changes directly to `main` without a PR |
| git-workflows | Branch strategy decisions during active development |
| github-cli | Open a PR after a status commit when working on a feature branch |

> **sdd-status vs task-commit:** Use `sdd-status` for in-progress checkpoints. Switch to
> `task-commit` once the task passes all verification gates and is ready for review.
> `github-cli` is the right follow-up when the commit lands on a feature branch and needs a PR.

### Delegatable Agent Personas

Two agent personas can be spawned via `spawn_subagent` to offload work and conserve main context: `sdd-status-analyzer` (large task-list analysis) and `git-workflows-runner` (local Git inspection, commit-message linting, and pre-merge checks). For remote PR and CI monitoring after a status push, spawn `gh-workflows-runner`.

For detailed call patterns, output schemas, and merge guidance, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

For invocation examples covering large task-list analysis, local git automation, and remote CI monitoring, see [`references/subagent-guide.md`](references/subagent-guide.md) and [`references/companion-skills.md`](references/companion-skills.md).

---

## References

| Document | Contents |
|----------|----------|
| [`references/commit-patterns.md`](references/commit-patterns.md) | Conventional commit format, scope examples per SDD workstream, type guide, multi-scope guidance |
| [`references/subagent-guide.md`](references/subagent-guide.md) | When to spawn `sdd-status-analyzer`, input/output contract, merge guidance |
| [`references/companion-skills.md`](references/companion-skills.md) | Catalogue of companion skills and delegatable personas used by `sdd-status` |
| [`references/status-commit-guide.md`](references/status-commit-guide.md) | Normative rules for status commit content and Git behavior |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Diagnostics and remediation for common `sdd-status` failures and edge cases |
