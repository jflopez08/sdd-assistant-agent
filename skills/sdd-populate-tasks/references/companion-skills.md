# Companion Skills — `sdd-populate-tasks`

A concise catalogue of companion skills and personas relevant to populate-tasks workflows. Each entry describes when the skill or persona is relevant when translating a `specs/plan.md` phase section into a fully populated `specs/tasks.md` file, along with example invocation patterns.

---

## Contents

- [`git-workflows`](#git-workflows)
- [`github-cli`](#github-cli)
- [Quick Reference](#quick-reference)

---

## `git-workflows`

**Type:** Skill  
**Skill name:** `git-workflows`

### When relevant to populate-tasks workflows

Invoke `git-workflows` whenever you need guidance on local Git operations and branching/commit conventions when updating or populating `specs/tasks.md`:

- Deciding the branching strategy before populating `specs/tasks.md` (e.g. creating `feature/<task-id>` or a dedicated branch for phase task generation).
- Writing well-formed conventional commit messages for `tasks.md` additions and updates (e.g. `docs(tasks): populate phase 21 tasks from plan`).
- Running pre-merge hygiene checks (conflict detection, staging hygiene) before merging task updates into `main`.

### Example invocation patterns

```
# Branching guidance for task population
"How should I branch before populating specs/tasks.md for Phase 21?"

# Commit message for task population
"Write a conventional commit message for populating specs/tasks.md with Phase 21 tasks"
```

---

## `github-cli`

**Type:** Skill  
**Skill name:** `github-cli`

### When relevant to populate-tasks workflows

Invoke `github-cli` whenever you need to perform GitHub remote operations during or after populating `specs/tasks.md`:

- Opening a pull request for the populated `specs/tasks.md` branch into `main`.
- Checking CI status on the feature branch to confirm validation checks pass.
- Managing PR reviews, labels, or milestone assignments for the task specification PR.

### Example invocation patterns

```
# Open a PR for populated tasks.md
"Create a PR from feature/populate-phase-21-tasks into main with title 'docs(tasks): populate Phase 21 tasks' and link to plan.md"

# Check CI status on the branch
"What is the CI status for feature/populate-phase-21-tasks?"
```

---

## Quick Reference

| Companion / Tool | Type | Domain | Populate-tasks lifecycle moment |
|---|---|---|---|
| `git-workflows` | Skill | Local Git strategy & conventions | Branching strategy & commit message authoring for `tasks.md` changes |
| `github-cli` | Skill | GitHub remote operations (interactive) | Opening PRs, checking CI, reviewing PR status for populated `tasks.md` |
