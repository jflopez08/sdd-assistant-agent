# Companion Skills — `sdd-docs`

A concise catalogue of companion skills and personas relevant to SDD docs workflows. Each entry
describes when the skill is relevant within the SDD lifecycle and provides an example invocation
pattern.

---

## Contents

- [`git-workflows`](#git-workflows)
- [`github-cli`](#github-cli)
- [Quick Reference](#quick-reference)

---

## `git-workflows`

**Purpose:** Branching strategy, commit conventions, and pre-merge hygiene for phase commits.

**When relevant to SDD docs workflows:**
- Deciding the branching model before starting a new phase (e.g., whether to use `feature/<task-id>`
  branches or commit directly to `main`).
- Writing well-formed conventional commit messages for task commits and phase-close commits.
- Running pre-merge hygiene checks (conflict detection, stale branch cleanup) before a
  phase rotation or release.

**Trigger phrases:** `"branch strategy"`, `"commit conventions"`, `"how should I branch"`,
`"pre-merge hygiene"`, `"git workflow"`

**Example invocation:**
```
How should I branch for task T19-02 — should I use a feature branch or commit to main?
```

---

## `github-cli`

**Purpose:** PR creation and CI status checks for phase-close releases.

**When relevant to SDD docs workflows:**
- Opening a pull request after a task commit or phase-close commit is pushed to its feature
  branch.
- Checking CI / Actions status to confirm the branch is green before merging or tagging.
- Managing GitHub releases when `release-publish` or the `sdd-workflower` mode release pipeline delegates remote operations.

**Trigger phrases:** `"open PR"`, `"create pull request"`, `"gh cli"`, `"check CI"`,
`"create GitHub release"`, `"merge via gh"`

**Example invocation:**
```
Open a PR for feature/t19-02 against main — use the task ID and goal as the PR title and body.
```

---

## Quick Reference

| Skill | Domain | SDD lifecycle moment |
|-------|--------|---------------------|
| `git-workflows` | Local Git strategy & hygiene | Before branching, committing, or merging at any phase boundary |
| `github-cli` | GitHub remote operations (interactive) | After pushing — open PRs, check CI, tag releases |
