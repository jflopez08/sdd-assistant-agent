# Companion Skills — `sdd-plan-next-phase`

Reference catalogue of skills and personas that support plan-next-phase workflows.
Use this document to decide which skill or agent to invoke for Git and GitHub operations
that arise during or after drafting a new phase section.

---

## Contents

- [git-workflows](#git-workflows)
- [github-cli](#github-cli)

---

## git-workflows

**Type:** Skill  
**Skill name:** `git-workflows`

### When it is relevant

Invoke `git-workflows` whenever you need guidance on local Git operations during the
plan-next-phase workflow:

- Creating the feature branch before editing `specs/plan.md` (e.g. `feature/phase-N+1-plan`).
- Writing a conventional commit message for the `plan.md` phase addition.
- Rebasing the feature branch onto `main` before opening a PR.
- Resolving merge conflicts that arise in `specs/plan.md` or `specs/tasks.md`.

### Example invocation patterns

```
# Request a feature branch for a plan.md change
"Create a feature branch for adding the Phase 21 section to plan.md"

# Request a commit message for the new phase addition
"Write a conventional commit message for the Phase 21 section I just added to plan.md"

# Rebase guidance
"How do I rebase my phase-21-plan branch onto main?"
```

---

## github-cli

**Type:** Skill  
**Skill name:** `github-cli`

### When it is relevant

Invoke `github-cli` whenever you need to interact with GitHub remote operations during
or after the plan-next-phase workflow:

- Opening a pull request for the `plan.md` phase addition branch.
- Checking CI status on the feature branch before merging.
- Fetching open PR list to confirm no conflicting `plan.md` changes are in flight.
- Merging an approved phase-addition PR via the CLI.

### Example invocation patterns

```
# Open a PR after pushing the plan.md update
"Create a PR from feature/phase-21-plan into main with title 'plan: add Phase 21 section'"

# Check CI status on the branch
"What is the CI status for feature/phase-21-plan?"

# List open PRs that touch plan.md
"List open PRs on this repo so I can check for conflicting plan.md changes"
```

