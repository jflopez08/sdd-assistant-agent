# Subagent Guide — `quick-commit`

Full call patterns, input/output contracts, result handling, and delegation boundaries for the `quick-commit-agent` persona used by `quick-commit` workflows.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`quick-commit-agent`](#quick-commit-agent)
- [Companion personas (E1 / E2)](#companion-personas-e1--e2)
- [Boundary rule](#boundary-rule)
- [Delegation decision table](#delegation-decision-table)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `quick-commit-agent` | Headless commit-and-push delegate | Execute-only | Validate commit message with `validate_commit.py`, run `git commit` and `git push`, return structured JSON |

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
./scripts/validate-skill.sh skills/quick-commit
./scripts/ci-validate-openers.sh
```

---

## `quick-commit-agent`

Headless delegate that accepts inputs describing a pending commit, generates a conventional commit message, validates it, and executes `git commit` + `git push`. It always returns a structured JSON result — parent skills must inspect this result before reporting success to the user.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when validating a commit message, running `git commit`, or running `git push` from `quick-commit` (per `DEC-P29-01`). Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

Feature-branch commit and push:

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the quick-commit-agent agent persona.**

    branch: "feature/my-branch"
    staged_files: ["quick-commit/SKILL.md", "quick-commit/scripts/validate_commit.py"]
    change_summary: "add validate_commit.py and document usage in SKILL.md"
  `
})
```

Protected-branch push where the user has already confirmed:

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the quick-commit-agent agent persona.**

    branch: "main"
    staged_files: ["."]
    change_summary: "bump version to 1.9.0 in SKILL.md"
    confirmed_main_push: true
  `
})
```

### Required Inputs

| Field | Type | Required | Description |
|---|---|---|---|
| `branch` | string | yes | Branch to push to. Use `git branch --show-current` output if not already known. |
| `staged_files` | list of strings | yes | Files to stage. Pass `["."]` to stage all changes. |
| `change_summary` | string | yes | Plain-language description of what changed. Used to generate the commit subject. |
| `confirmed_main_push` | boolean | conditional | Must be `true` when `branch` is `main`, `master`, or `develop`. Omit on feature branches. |

### Output Schema

The agent always returns a JSON block with exactly these four fields:

```json
{
  "commit_sha":    "<40-char SHA | null>",
  "pushed_branch": "<branch name | null>",
  "push_outcome":  "success | failed",
  "error":         "<error message | null>"
}
```

| Field | Meaning |
|---|---|
| `commit_sha` | Full SHA of the committed revision, or `null` if the commit step did not run. |
| `pushed_branch` | Name of the branch that was pushed, or `null` if push did not run. |
| `push_outcome` | `"success"` when the push completed; `"failed"` for any error (validation, protection, non-fast-forward, git error). |
| `error` | Human-readable error description when `push_outcome` is `"failed"`, or `null` on success. |

### Handling the Result

After the agent returns, the parent skill must:

1. Parse the JSON block from the agent's output.
2. Check `push_outcome`:
   - `"success"` — report commit SHA and branch to the user; the task is done.
   - `"failed"` — surface the `error` field to the user with context-appropriate remediation.

#### Common failure cases and remediation

| `error` substring | Cause | Suggested action for the parent skill |
|---|---|---|
| `requires confirmed_main_push: true` | Attempted push to a protected branch without confirmation | Re-invoke with `confirmed_main_push: true` only after the user has acknowledged the advisory warning. |
| `non-fast-forward` | Remote has commits the local branch lacks | Tell the user to pull and resolve divergence manually; do not retry automatically. |
| `not a valid conventional commit type` | Generated commit message failed validation | Revise `change_summary` to be more descriptive; re-invoke the agent. |
| `cannot read file` | `validate_commit.py` is missing (exit 2) | The agent proceeds with a warning; no action needed unless validation is mandatory. |
| Any other git error | Unexpected git failure | Surface the full `error` field and ask the user to resolve before retrying. |

### Interaction with `validate_commit.py`

The agent calls `python3 quick-commit/scripts/validate_commit.py "<subject>"` to validate the
generated commit subject before committing. Exit code behaviour:

| Exit code | Meaning | Agent action |
|---|---|---|
| 0 | Valid (advisory warnings may appear on stderr) | Proceed to commit. |
| 1 | Invalid type or description too long | Revise subject and retry; do not commit until valid. |
| 2 | Script not found or unreadable | Proceed with a WARNING in the `error` field; commit still runs. |

The validator script is at `quick-commit/scripts/validate_commit.py` relative to the workspace
root. It requires only Python 3 stdlib — no installation needed.

### Protected-Branch Guard

The agent enforces the same advisory guard as the interactive `quick-commit` skill:

- Branches named `main`, `master`, or `develop` require `confirmed_main_push: true` in the
  input. If absent, the agent returns immediately with `push_outcome: "failed"`.
- The parent skill is responsible for surfacing the advisory warning to the user and collecting
  confirmation before re-invoking with the flag set.

### Never Do

- Do **not** pass `confirmed_main_push: true` automatically without first showing the user the
  advisory warning and receiving an explicit "yes".
- Do **not** retry a failed push with `--force`; surface the error and wait for user resolution.
- Do **not** ignore a `push_outcome: "failed"` result and report success to the user.

---

## Companion personas (E1 / E2)

Parent skills that need to extend beyond what `quick-commit` covers can delegate to two
dedicated companion personas (not spawned by `quick-commit` itself). Understanding their
boundaries prevents incorrect tool usage. Personas are referenced **by name only**.

### E1 — `git-workflows-runner`

Handles **local Git operations only**: commit-message linting, branch hygiene audits, and
pre-merge readiness checks. It never invokes `gh` or any GitHub remote commands.

**Scope values:**

| Scope | What it runs |
|---|---|
| `commit-lint` | Validates the last commit message via `validate_commit.sh` |
| `branch-audit` | Dry-runs `clean_branches.sh` to identify merged/stale branches |
| `pre-merge` | Runs `commit-lint` + `branch-audit` + checks for the commit-msg hook |
| `all` | All of the above |

**Required inputs:**

| Field | Type | Description |
|---|---|---|
| `repository_path` | string | Absolute or relative path to the local git repository |
| `scope` | string | One of the scope values above |

### E2 — `gh-workflows-runner`

Handles **post-push GitHub operations** only: pull request status, CI workflow run results,
issue backlog health, and release readiness. It never invokes raw `git` commands.

**Scope values:**

| Scope | What it checks |
|---|---|
| `pr-status` | Lists open PRs with CI status and review state |
| `workflow-run` | Reports the latest run per workflow file; flags failures |
| `issue-audit` | Summarises open issue backlog health |
| `release-check` | Reports the latest release tag and unreleased commits |
| `all` | All of the above |

**Required inputs:**

| Field | Type | Description |
|---|---|---|
| `repository` | string | GitHub repository in `owner/repo` format |
| `scope` | string | One of the scope values above |

---

## Boundary rule

> **`quick-commit` is a local-Git-only skill — it must never invoke `gh` commands.**

When a caller needs both a local commit and a subsequent GitHub action, it sequences the two
operations in order:

1. Run `quick-commit` (or E1) to stage, commit, and push the branch.
2. Only after a successful push, invoke E2 to open a PR or check CI status.

Never merge these two steps into a single agent call.

---

## Delegation decision table

Use this table to decide which component handles a given user intent:

| User intent | Delegate to | Scope |
|---|---|---|
| Stage + commit + push on a feature branch | `quick-commit` skill or E1 (`git-workflows-runner`) | `pre-merge` |
| Validate commit message only | `git-workflows/scripts/validate_commit.sh` (D2) or `validate_commit.py` | — |
| Check branch hygiene before committing | E1 (`git-workflows-runner`) | `branch-audit` |
| Open a PR after push | E2 (`gh-workflows-runner`) | `pr-status` |
| Check CI status after push | E2 (`gh-workflows-runner`) | `workflow-run` |
