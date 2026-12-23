# Companion Skills — `sdd-status`

A catalogue of companion skills used by or interacting with `sdd-status` workflows. Each entry details when the skill is relevant and provides concrete invocation patterns.

---

## Contents

- [`git-workflows`](#git-workflows)
- [`github-cli`](#github-cli)
- [Quick Reference Summary](#quick-reference-summary)

---

## `git-workflows`

**Type:** Skill (Activated)  
**Skill name:** `git-workflows`

### When Relevant to `sdd-status` Workflows

Activate `git-workflows` whenever you need reference guidance on Git standards and branching conventions during a status update:

- **Branch validation:** Confirming current branch conventions (e.g. `feature/<task-id>`, `fix/<issue-id>`) before committing checkpoint progress.
- **Commit message conventions:** Authoring structured conventional commits (e.g. `feat(<scope>): <summary>`, `docs(<scope>): <summary>`) with task trailers (`Refs TXX-YY`).
- **Clean staging practices:** Reviewing best practices for staging SDD-specific files while avoiding unrelated working tree artifacts.

### Invocation Pattern

```markdown
# Ask for commit message formatting guidance:
"git-workflows: what is the conventional commit structure for an in-progress SDD checkpoint?"

# Guidance on staging hygiene:
"git-workflows: how should I stage only phase-related documentation changes on a dirty branch?"
```

---

## `github-cli`

**Type:** Skill (Activated)  
**Skill name:** `github-cli`

### When Relevant to `sdd-status` Workflows

Activate `github-cli` for interactive or direct remote GitHub operations associated with a status checkpoint:

- **Opening Pull Requests:** Creating a draft or review PR from the feature branch to `main` after pushing a status commit.
- **Checking PR & CI Status:** Querying whether existing PRs or CI workflows are green before or after a status push.
- **Issue & Milestone Linking:** Associating remote branches, PRs, or commits with milestones and tracking issues.

### Invocation Pattern

```bash
# Open a pull request for the active feature branch after pushing status:
gh pr create --title "feat(status): checkpoint progress on Phase 23" --body "Status checkpoint for Phase 23 tasks. Refs #123"

# Check the status of the current branch's PR:
gh pr status

# Check recent GitHub Actions runs:
gh run list --limit 5
```

---

## Quick Reference Summary

| Companion | Mode | Primary Role in `sdd-status` |
|---|---|---|
| `git-workflows` | Skill | Conventional commit conventions, branch standards, staging advice |
| `github-cli` | Skill | Interactive `gh` commands for PR creation, CI status, and issue queries |
