# Subagent Guide — `go-qa`

Full call pattern, scope table, output schema, and failure modes for the `go-qa-runner` persona. Orchestrating skills (such as `task-verify`) and `go-qa` spawn this persona to run Go quality checks headlessly in parallel with other toolchain runners.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`go-qa-runner`](#go-qa-runner)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `go-qa-runner` | Headless Go QA runner | Execute-only (read-only on source) | Run `go test`, `go vet`, and `golangci-lint` checks and return a structured JSON report |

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
./scripts/validate-skill.sh skills/go-qa
./scripts/ci-validate-openers.sh
```

---

## `go-qa-runner`

Runs Go unit tests, `go vet`, and optional `golangci-lint` checks headlessly against a Go module and returns a structured JSON QA report without modifying source files.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Go test, vet, lint, or format checks for a repository containing `go.mod` (including Step 4 of `task-verify` or any orchestrating skill's QA step). Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the go-qa-runner agent persona.**

    Run Go quality checks in the repository at: ${repositoryPath}
    Scope: ${scope}

    Scope definitions:
    - "unit"  — Run: go test ./... -race -count=1
    - "lint"  — Run: go vet ./...; then golangci-lint run if available
    - "all"   — Run unit + lint in sequence

    For each command:
    1. Report the exact command executed.
    2. Report the exit code.
    3. On failure, include the first 30 lines of stderr/stdout.
    4. On success, report the number of packages tested.

    Return a JSON object exactly matching this schema:
    {
      "persona":         "go-qa-runner",
      "scope":           "${scope}",
      "test_result":     "PASS | FAIL | NOT_RUN",
      "lint_result":     "PASS | FAIL | NOT_RUN",
      "coverage":        "<coverage percentage or null>",
      "blocking_issues": [],
      "summary":         "<one-line summary>"
    }

    Constraints:
    - Do NOT modify any source file.
    - Do NOT run git commands.
    - If golangci-lint is not installed, set lint_result to "NOT_RUN" and add a note in blocking_issues.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |
| `scope` | One of: `"unit"`, `"lint"`, `"all"` |

### Expected Output Schema

| Field | Meaning |
|-------|---------|
| `persona` | Always `"go-qa-runner"` |
| `scope` | The scope value passed in |
| `test_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `lint_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `coverage` | Coverage percentage string (e.g. `"82.4%"`) or `null` if not reported |
| `blocking_issues` | Array of strings describing anything that prevented a check from running |
| `summary` | Human-readable one-line outcome (e.g. `"All packages passed; golangci-lint not installed"`) |

### Failure Modes

| Failure | Recovery |
|---------|----------|
| `test_result: "FAIL"` | Fix reported test failures; re-spawn with scope `"unit"` to confirm |
| `lint_result: "FAIL"` | Fix reported lint issues; re-spawn with scope `"lint"` to confirm |
| `lint_result: "NOT_RUN"` | Install golangci-lint or accept `go vet` output only |
| Non-zero exit on any command | Check `blocking_issues`; do not proceed to commit |
