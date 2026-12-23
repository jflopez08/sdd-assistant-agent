# Subagent Guide — `sdd-populate-tasks`

Detailed call patterns, delegation rules, and failure modes for the `git-workflows-runner` and `gh-workflows-runner` personas used in `sdd-populate-tasks` Step 5.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`git-workflows-runner`](#git-workflows-runner)
- [`gh-workflows-runner`](#gh-workflows-runner)
- [Failure modes](#failure-modes)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `git-workflows-runner` | Local Git workflows runner | Execute and read | Run pre-commit `commit-lint` and branch hygiene checks before committing `specs/tasks.md` |
| `gh-workflows-runner` | GitHub remote workflows runner | Execute and read | Monitor PR existence and CI status via `gh` CLI after pushing `specs/tasks.md` |

---

## Required opener format

The first non-blank line of every `spawn_subagent` `description` block must be exactly one of:

```text
**Act as the <persona-name> agent persona.**
Act as the <persona-name> agent persona.
```

- `<persona-name>` is lowercase letters, digits, and hyphens, starting with a letter
  (regex fragment: `[a-z][a-z0-9-]+`).
- The sentence ends with a period; nothing else may share the line.
- The named persona must exist as a persona definition file in the `agent_personas` directory.

---

## Validation

Two scripts enforce the opener rules. Run both before committing changes to this guide.

| Script | What it checks |
|--------|----------------|
| `scripts/validate-skill.sh` (check 10) | Every `description` block in the skill's `references/subagent-guide.md` starts with the canonical opener and names an existing persona |
| `scripts/ci-validate-openers.sh` | The same opener rule, swept across every `subagent-guide.md` under `skills/` (used in CI) |

A guide whose body is only the line `Not applicable` is skipped by both scripts.

```bash
./scripts/validate-skill.sh skills/sdd-populate-tasks
./scripts/ci-validate-openers.sh
```

---

## `git-workflows-runner`

Runs `commit-lint` and checks branch hygiene before committing `specs/tasks.md`.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running pre-commit Git validation (`git diff --stat`, branch-naming check, and Conventional Commits check) at Step 5 of `sdd-populate-tasks`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Run the following local Git checks:
    1. git diff --stat to list changed files.
    2. Confirm the branch name follows the project convention (feature/<task-id>).
    3. Check that the commit message (provided below) conforms to Conventional Commits format:
       - Subject ≤ 72 chars
       - Type is one of: feat, fix, docs, chore, refactor, test
       - Scope is present
    Proposed commit message: ${commitMessage}
    Report any issues. Do not commit or modify any files.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `commitMessage` | Proposed Conventional Commits message for committing `specs/tasks.md` |

---

## `gh-workflows-runner`

Monitors PR existence and CI health after pushing `specs/tasks.md`.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when checking PR existence and remote CI status after pushing `specs/tasks.md` at Step 5 of `sdd-populate-tasks`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Perform the following remote checks:
    1. Check if a PR exists for branch ${branchName} against main.
    2. If a PR exists, report its CI status (passing/failing/pending).
    3. List any failing CI checks with their names and error summaries.
    Scope: pr-status
    Repository: ${repoName}
    Report findings. Do not merge or modify any PR.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `branchName` | Feature branch name being checked against `main` |
| `repoName` | GitHub repository in `owner/repo` format |

---

## Failure modes

| Failure | Recovery |
|---------|----------|
| `git-workflows-runner` reports commit-lint failures | Fix the commit message before committing |
| `gh-workflows-runner` reports no PR found | Create the PR manually with `gh pr create` |
| CI checks failing | Fix reported issues before merging |
