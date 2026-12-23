# Subagent Guide — `sdd-status`

Full call patterns, input/output contracts, variable tables, and merge guidance for the `sdd-status-analyzer`, `git-workflows-runner`, `gh-workflows-runner`, and `quick-commit-agent` personas used by `sdd-status`.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`sdd-status-analyzer`](#sdd-status-analyzer)
- [`git-workflows-runner`](#git-workflows-runner)
- [`gh-workflows-runner`](#gh-workflows-runner)
- [`quick-commit-agent`](#quick-commit-agent)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `sdd-status-analyzer` | SDD progress analyst | Read-only | Summarize `specs/tasks.md` (> 30 tasks) into JSON counts and plain-text summary |
| `git-workflows-runner` | Local Git workflows runner | Execute and read | Run `commit-lint` or `pre-merge` audits before a status checkpoint commit |
| `gh-workflows-runner` | GitHub remote workflows runner | Execute and read | Poll PR checks and remote repository health after a status push |
| `quick-commit-agent` | Headless commit-and-push delegate | Execute-only | Stage, commit, and push multi-file status checkpoints when context isolation is required |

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
./scripts/validate-skill.sh skills/sdd-status
./scripts/ci-validate-openers.sh
```

---

## `sdd-status-analyzer`

Reads `specs/tasks.md` and returns a structured JSON task breakdown plus a plain-text summary block for status reports.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when `specs/tasks.md` has **> 30 tasks** and reading it inline would inflate the main context with task-list noise. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-status-analyzer agent persona.**

    Read specs/tasks.md and return a structured progress summary.

    For each task, extract:
    - Task ID (e.g. T5-01)
    - Short title
    - Status: [ ] pending | [-] in-progress | [x] complete | [!] blocked
    - Workstream

    Return a JSON array followed by a plain-text summary block:

    JSON array:
    [
      { "id": "T5-01", "title": "...", "status": "complete", "workstream": "A" },
      ...
    ]

    Plain-text summary:
      Phase X: N complete, M in-progress, P pending
      In-progress: T5-XX, T5-YY
      Next pending: T5-ZZ

    Constraints:
    - Read-only. Do NOT write or modify any file.
    - Derive all statuses exclusively from checkbox characters in the file.
    - Never infer status from surrounding prose.
  `
})
```

### Merging the Result

Use the subagent's JSON array to determine which tasks to mark `[-]` or `[x]` in `specs/tasks.md`. Use its plain-text summary as the `Phase:` line in the Step 4 report.

---

## `git-workflows-runner`

Delegates local Git operations (commit message linting, working tree audit) during a status
checkpoint so Git output does not pollute the main status context.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running local Git audits (`commit-lint` or `pre-merge`) during a status checkpoint. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Scope: ${scope}
    Commit message: "${commitMessage}"

    Scope definitions:
    - "commit-lint" — Verify the proposed commit message strictly adheres to Conventional Commits.
    - "pre-merge"   — Inspect the branch for conflict markers, unstaged artifacts, and untracked
                      changes before creating a status commit.

    Return a JSON object with:
    {
      "persona": "git-workflows-runner",
      "scope": "${scope}",
      "result": "PASS | FAIL",
      "issues": [],
      "summary": "<one-line outcome>"
    }

    Do NOT run git commit or git push. Linting and auditing only.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `scope` | One of: `"commit-lint"`, `"pre-merge"` |
| `commitMessage` | The proposed status commit message to lint |

### Expected Return

JSON object with `result` (`PASS` or `FAIL`), `issues` array, and `summary`.

---

## `gh-workflows-runner`

Delegates remote GitHub operations (PR status polling, repository health audit) after a status
push so the main context stays focused on report content.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when performing asynchronous PR monitoring or structured remote repository health reporting after a status push. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Repository: "${repository}"
    Scope: "${scope}"

    Scope definitions:
    - "pr-status"   — Poll open PR checks and report review/CI status.
    - "repo-health" — Check remote upstream health and release branch status.
    - "all"         — Run pr-status + repo-health.

    Return a JSON object with:
    {
      "persona": "gh-workflows-runner",
      "scope": "${scope}",
      "result": "PASS | FAIL | UNKNOWN",
      "pr_url": "<URL or null>",
      "checks": [],
      "summary": "<one-line outcome>"
    }
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repository` | `owner/repo` string for the target GitHub repository |
| `scope` | One of: `"pr-status"`, `"repo-health"`, `"all"` |

---

## `quick-commit-agent`

Delegates staging, committing, and pushing status checkpoint files when context isolation or
automated handling of multi-file status checkpoints is needed.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when executing multi-file status checkpoint commits requiring context isolation (per `DEC-031`, routine single-step status commits may execute inline when this condition does not apply). Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the quick-commit-agent agent persona.**

    Stage, commit, and push the following files:
    Files: ${files}
    Commit message: "${commitMessage}"
    Push: true

    Return the commit SHA and push confirmation. Stop on any error.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `files` | JSON array of file paths to stage (e.g. `["specs/tasks.md", "CHANGELOG.md"]`) |
| `commitMessage` | Full conventional commit message for the status checkpoint |
