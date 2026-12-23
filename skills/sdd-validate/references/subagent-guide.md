# Subagent Guide — `sdd-validate`

Full call patterns, output schemas, and handoff rules for the `git-workflows-runner` and `gh-workflows-runner` personas used in post-validation remediation workflows.

> **Note:** `sdd-validate` itself reads files and produces a validation report inline. Subagent delegation applies in the follow-up commit, push, and PR steps after doc fixes have been applied. Do not spawn either runner if no files were changed by the remediation step.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`git-workflows-runner`](#git-workflows-runner)
- [`gh-workflows-runner`](#gh-workflows-runner)
- [Handoff sequence](#handoff-sequence)
- [Failure modes](#failure-modes)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `git-workflows-runner` | Local Git workflows runner | Execute and read | Stage, validate, and commit applied `specs/` doc fixes locally |
| `gh-workflows-runner` | GitHub remote workflows runner | Execute and read | Push the doc-fix branch and open a PR against `main` via `gh` CLI |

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
./scripts/validate-skill.sh skills/sdd-validate
./scripts/ci-validate-openers.sh
```

---

## `git-workflows-runner`

Commits the SDD doc fixes that were applied to the `specs/` directory to the local working tree.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when committing applied doc fixes to the `specs/` directory after `sdd-validate` remediation. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Commit the SDD doc fixes that were just applied to the working tree.

    Files to stage: ${filesToStage}
    Commit message: ${commitMessage}

    Steps:
    1. git add ${filesToStage}
    2. Validate that the commit message conforms to Conventional Commits:
       - Type: docs
       - Scope: specs
       - Subject ≤ 72 chars
    3. git commit -m "${commitMessage}"
    4. Report the commit SHA.

    Return a JSON object:
    {
      "commit_sha":   "<40-char SHA | null>",
      "push_outcome": "not_attempted",
      "error":        "<error message | null>"
    }

    Constraints:
    - Stage ONLY the files listed above — do not stage unrelated changes.
    - Do NOT push. Do NOT run gh commands.
    - If the commit message does not conform, report the violation and do not commit.
  `
})
```

### Variables to Populate

| Variable | Source |
|----------|--------|
| `filesToStage` | Space-separated list of fixed spec paths (e.g. `specs/requirements.md specs/validation.md`) |
| `commitMessage` | Conventional commit message (e.g. `docs(specs): add missing Goals section to requirements.md`) |

---

## `gh-workflows-runner`

Pushes the doc-fix branch and opens a pull request against `main` after `git-workflows-runner` returns a non-null `commit_sha`.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when pushing the doc-fix branch and opening a PR against `main` after `git-workflows-runner` confirms a non-null `commit_sha`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Push the doc-fix branch and open a pull request.

    Branch: ${branch}
    PR title: ${prTitle}
    PR body: ${prBody}

    Steps:
    1. git push origin ${branch} (or --set-upstream if no upstream)
    2. gh pr create --base main --head ${branch} --title "${prTitle}" --body "${prBody}"
    3. Report the PR URL.

    Return a JSON object:
    {
      "pr_url":       "<PR URL | null>",
      "push_outcome": "success | failed",
      "error":        "<error message | null>"
    }

    Constraints:
    - Do NOT modify any files.
    - Do NOT force-push. If push fails with non-fast-forward, report the error and stop.
  `
})
```

### Variables to Populate

| Variable | Source |
|----------|--------|
| `branch` | Current feature branch name |
| `prTitle` | PR title (e.g. `docs(specs): fix validation failures from sdd-validate`) |
| `prBody` | PR body — include task ID, list of fixed files, and validation status |

---

## Handoff sequence

```text
sdd-validate → apply doc fixes inline → git-workflows-runner → gh-workflows-runner
```

Do not invoke `gh-workflows-runner` until `git-workflows-runner` returns a non-null `commit_sha`.

---

## Failure modes

| Failure | Recovery |
|---------|----------|
| `git-workflows-runner` reports commit-lint violation | Fix the commit message; re-invoke |
| `git-workflows-runner` returns `commit_sha: null` | Check `error` field; fix and re-invoke before pushing |
| `gh-workflows-runner` reports non-fast-forward | Pull remote changes and resolve divergence manually |
| `gh-workflows-runner` reports `pr_url: null` | Run `gh pr create` manually with the reported command |
