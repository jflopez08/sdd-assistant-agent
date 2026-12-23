# Cross-Skill Map — `sdd-docs`

All companion skills in the SDD workflow suite, with brief descriptions and guidance on when
to invoke each relative to the SDD lifecycle.

---

## Contents

- [Core SDD Companion Skills](#core-sdd-companion-skills)
- [Task Lifecycle Skills](#task-lifecycle-skills)
- [Release Skills](#release-skills)
- [Utility Skills](#utility-skills)
- [SDD Lifecycle → Skill Matrix](#sdd-lifecycle--skill-matrix)
- [Skill Selection Quick Reference](#skill-selection-quick-reference)

---

## Core SDD Companion Skills

| Skill | Trigger phrase(s) | When to invoke |
|-------|-------------------|---------------|
| [`sdd-docs`](../../sdd-docs/SKILL.md) | "set up SDD docs", "create plan.md", "initialize spec-driven workspace" | Project start — create the `specs/` layout and core documents |
| [`sdd-rotate-phase`](../../sdd-rotate-phase/SKILL.md) | "rotate phase", "close phase", "snapshot and rotate" | At phase close — freeze artifacts into `specs/phases/phase-XX/`, clear root files, update CHANGELOG |
| [`sdd-status`](../../sdd-status/SKILL.md) | "status commit", "mid-phase commit", "checkpoint" | Mid-phase — commit in-progress state without full task completion |

---

## Task Lifecycle Skills

| Skill | Trigger phrase(s) | When to invoke |
|-------|-------------------|---------------|
| [`task-implement`](../../task-implement/SKILL.md) | "implement T-XX", "work on this task", "start task" | Implement a single task from `specs/tasks.md` step-by-step |
| [`task-verify`](../../task-verify/SKILL.md) | "verify T-XX", "run tests for this task", "validate task" | Run the task's Verification block after implementation |
| [`task-commit`](../../task-commit/SKILL.md) | "commit the task", "stage and commit" | Stage and commit a completed task with a conventional commit message |
| [`task-merge`](../../task-merge/SKILL.md) | "merge the PR", "review and merge" | Review and merge a task PR back into `main` |

> **Note:** For the full end-to-end task pipeline (implement → verify → confirm → commit + PR), use the `sdd-workflower` mode (supersedes the deprecated `task-run` skill).

---

## Release Skills

| Skill | Trigger phrase(s) | When to invoke |
|-------|-------------------|---------------|
| [`release-prepare`](../../release-prepare/SKILL.md) | "prepare release", "what's changed since the last tag", "draft release notes" | Before tagging — decide the next version and draft `RELEASE_NOTES.md` |
| [`release-publish`](../../release-publish/SKILL.md) | "cut the release", "tag and publish", "run the release pipeline" | Tag a commit, push the version tag, and publish the release |

> **Note:** For the full end-to-end release pipeline (prepare → review pause → publish), use the `sdd-workflower` mode (supersedes the deprecated `release-run` skill).

---

## Utility Skills

| Skill | Trigger phrase(s) | When to invoke |
|-------|-------------------|---------------|
| [`quick-commit`](../../quick-commit/SKILL.md) | "/quick-commit" | Commit miscellaneous doc or config changes directly to `main` (no PR) |
| [`git-workflows`](../../git-workflows/SKILL.md) | "branch strategy", "how should I branch", "git workflow" | Branch strategy decisions at phase boundaries or during active development |
| [`github-cli`](../../github-cli/SKILL.md) | "open PR", "gh cli", "create GitHub release" | Open PRs after a phase commit, push version tags, or manage GitHub releases |

---

## SDD Lifecycle → Skill Matrix

```
Project start
  └─► sdd-docs                     create specs/ layout and core documents

Active phase
  ├─► sdd-workflower (mode)         implement + verify + commit a task end-to-end
  │     or
  ├─► task-implement                implement only
  ├─► task-verify                   verify only
  ├─► task-commit                   commit only
  ├─► task-merge                    merge PR
  └─► sdd-status                   mid-phase status checkpoint commit

Phase close
  └─► sdd-rotate-phase             snapshot + rotate + optional release
        ├─► release-prepare         decide next version
        ├─► release-publish         tag + publish
        └─► sdd-workflower (mode)   full release pipeline end-to-end

Miscellaneous
  ├─► quick-commit                  one-off doc/config changes to main
  ├─► git-workflows                 branch strategy questions
  └─► github-cli                   direct GitHub operations
```

---

## Skill Selection Quick Reference

| Situation | Use this skill |
|-----------|---------------|
| Starting a new SDD project from scratch | `sdd-docs` |
| Working on a specific task | `sdd-workflower` mode (full pipeline) or `task-implement` (code only) |
| Just want to run tests after coding | `task-verify` |
| Committing without running tests first | `task-commit` |
| Merging a feature branch | `task-merge` |
| Saving mid-phase progress without closing the phase | `sdd-status` |
| Closing a phase and starting the next | `sdd-rotate-phase` |
| Tagging and publishing a version | `release-publish` (step only) or `sdd-workflower` mode (full pipeline) |
| Ad-hoc doc fix, no PR needed | `quick-commit` |
