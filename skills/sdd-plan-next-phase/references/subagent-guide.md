# Subagent Guide — `sdd-plan-next-phase`

Detailed call patterns, delegation rules, and failure modes for the `git-workflows-runner` and `gh-workflows-runner` personas used in `sdd-plan-next-phase` Step 7.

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
| `git-workflows-runner` | Local Git workflows runner | Execute and read | Create a feature branch, stage and commit `specs/plan.md`, and verify the commit |
| `gh-workflows-runner` | GitHub remote workflows runner | Execute and read | Push the feature branch and open a PR against `main` via `gh` CLI |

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
./scripts/validate-skill.sh skills/sdd-plan-next-phase
./scripts/ci-validate-openers.sh
```

---

## `git-workflows-runner`

Handles local branch creation, staging, committing, and pre-merge checks after the user accepts the Phase N+1 section.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when performing local Git operations (branch creation, staging, and committing `specs/plan.md`) at Step 7 of `sdd-plan-next-phase`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Perform the following local Git operations:
    1. Confirm the working tree is clean: git status --short (expect empty output).
    2. Create and checkout a feature branch: git checkout -b feature/plan-phase-${NEXT_PHASE}.
    3. Stage the updated plan: git add specs/plan.md.
    4. Commit: git commit -m "docs(plan): add Phase ${NEXT_PHASE} section".
    5. Verify the commit was created: git log --oneline -1.
    Report each step's result. Do not push.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `NEXT_PHASE` | Zero-padded or numeric identifier for the newly planned phase |

---

## `gh-workflows-runner`

Handles pushing the feature branch and opening a pull request against `main` after `git-workflows-runner` completes the local commit.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when pushing the plan branch and opening a PR against `main` at Step 7 of `sdd-plan-next-phase`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Perform the following remote operations:
    1. Push the current branch: git push --set-upstream origin feature/plan-phase-${NEXT_PHASE}.
    2. Open a PR against main: gh pr create --title "docs(plan): add Phase ${NEXT_PHASE} section" --body "Adds the Phase ${NEXT_PHASE} plan section to specs/plan.md." --base main.
    3. Report the PR URL.
    Repository: ${repoName}
    Report findings.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `NEXT_PHASE` | Zero-padded or numeric identifier for the newly planned phase |
| `repoName` | GitHub repository in `owner/repo` format |

---

## Failure modes

| Failure | Recovery |
|---------|----------|
| Branch already exists | Checkout the existing branch and amend the commit |
| Push rejected (non-fast-forward) | Do not force-push; report to user and ask how to proceed |
| PR creation fails | Output the equivalent `gh pr create` command for the user to run manually |
