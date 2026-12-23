# Companion Skills — `github-cli`

A concise catalogue of the companion skills relevant to `github-cli` workflows. Each entry says
when the companion is relevant, what it hands back or receives, and how to invoke it.

---

## Contents

- [Companion linkage rules](#companion-linkage-rules)
- [Core companion skills](#core-companion-skills)
- [Specialized companion skills](#specialized-companion-skills)
- [Quick Reference](#quick-reference)

---

## Companion linkage rules

- Companion skills are referenced **by name only**. Never link to a path or a directory.
- No skill requires another skill to run. Every companion is optional; `github-cli` must
  complete its own workflow when no companion is available.
- Activate a companion only when the situation calls for it. Do not activate companions
  speculatively.
- A hand-off passes an **artifact** (a file, a report, or a structured summary) — never hidden
  state. Name the artifact in the table below so the user can see what moves between skills.
- When the user must choose between companions, present the choice with
  `ask_followup_question`; do not choose silently.

---

## Core companion skills

Core skills own a stage of the workflow. Use them before or after `github-cli`.

| Skill | Domain | Lifecycle moment | Hand-off artifact |
|-------|--------|------------------|-------------------|
| `task-commit` | Task-scoped local commit and PR hand-off | Before opening a PR for a completed `specs/tasks.md` task | Clean pushed branch and commit SHA |
| `task-merge` | Pull request review, rebase, and merge orchestration | After CI passes and a PR is ready for review and merge | Open PR number and CI status summary |
| `release-publish` | Release tagging, packaging, and publishing | When publishing a GitHub Release with validated release notes | Annotated tag and `release-notes/RELEASE_NOTES.md` |

### `task-commit`

**Purpose:** Stages and commits changes for a tracked SDD task with a Conventional Commits
message, then hands off PR creation to `github-cli` when native tooling is unavailable.

**When relevant to `github-cli` workflows:**
- A task branch has verified changes ready to commit and push before `gh pr create`.
- You need a Conventional Commits message tied to a task ID before opening a pull request.

**Trigger phrases:** `"commit this task"`, `"task-commit"`, `"stage and commit T29-10"`

**Example invocation:**

```text
Commit the verified changes for task T29-10 and prepare to open a pull request.
```

### `task-merge`

**Purpose:** Guides PR review, rebase checks, conflict detection, and safe merging into the
base branch after CI completes.

**When relevant to `github-cli` workflows:**
- An open PR retrieved via `gh pr view` or `gh pr checks` is ready to be reviewed and merged.
- Merging requires verifying task completion status alongside GitHub review and CI checks.

**Trigger phrases:** `"merge this PR"`, `"review and merge PR 123"`, `"task-merge"`

**Example invocation:**

```text
Review PR #123 and merge it into main once CI checks pass.
```

### `release-publish`

**Purpose:** Executes the full release pipeline (preflight checks, tag, build, package, GitHub
Release creation, and changelog update).

**When relevant to `github-cli` workflows:**
- Creating a formal versioned GitHub Release rather than an ad-hoc `gh release create`.
- Verifying release preflight gates and `CHANGELOG.md` cleanup after publishing.

**Trigger phrases:** `"cut the release"`, `"publish v1.9.0"`, `"/release-publish v1.9.0"`

**Example invocation:**

```text
Publish release v1.9.0 using release-notes/RELEASE_NOTES.md and run post-release cleanup.
```

---

## Specialized companion skills

Specialized skills cover a narrow scenario. Invoke one only when its trigger applies.

| Skill | Scenario trigger | Use when | Do not use when |
|-------|------------------|----------|-----------------|
| `git-workflows` | Local Git operation (branching, rebasing, stashing, conflict resolution) | Solving local Git state issues before running `gh` | Querying GitHub remote PRs, issues, or Actions runs |
| `quick-commit` | Ad-hoc out-of-band commit and push without a PR | Pushing a minor typo or config tweak directly | Changes belong to a tracked task or need PR review |
| `sdd-status` | Mid-phase checkpoint commit | Saving in-progress SDD work before opening a tracking PR | Routine remote issue or workflow queries |

---

## Quick Reference

| Skill | Tier | Lifecycle moment |
|-------|------|------------------|
| `task-commit` | Core | Before opening a PR for a tracked task |
| `task-merge` | Core | Reviewing and merging an open PR after CI passes |
| `release-publish` | Core | Executing the full release pipeline and GitHub Release |
| `git-workflows` | Specialized | Local branching, rebasing, and conflict resolution |
| `quick-commit` | Specialized | Direct push without a PR for miscellaneous changes |
| `sdd-status` | Specialized | Mid-phase progress checkpoint commits |
