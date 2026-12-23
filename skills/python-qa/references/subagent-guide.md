# Subagent Guide — `python-qa`

Full call pattern, scope table, output schema, and failure modes for the `python-qa-runner` persona. Orchestrating skills (such as `task-verify`) and `python-qa` spawn this persona to run Python quality checks headlessly in parallel with other toolchain runners.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`python-qa-runner`](#python-qa-runner)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `python-qa-runner` | Headless Python QA runner | Execute-only (read-only on source) | Run `pytest`, `ruff`/`flake8`, and `mypy` checks and return a structured JSON report |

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
./scripts/validate-skill.sh skills/python-qa
./scripts/ci-validate-openers.sh
```

---

## `python-qa-runner`

Runs Python unit tests, linting, and type checks headlessly against a Python project and returns a structured JSON QA report without modifying source files.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Python test, lint, type, or format checks for a repository containing `pyproject.toml`, `setup.py`, or `setup.cfg` (including Step 4 of `task-verify` or any orchestrating skill's QA step). Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the python-qa-runner agent persona.**

    Run Python quality checks in the repository at: ${repositoryPath}
    Scope: ${scope}

    Scope definitions:
    - "unit"  — Run: pytest --tb=short -q
    - "lint"  — Run: ruff check .; if unavailable, run flake8 .
    - "type"  — Run: mypy src/ (or the directory containing Python source)
    - "all"   — Run unit + lint + type in sequence

    For each command:
    1. Report the exact command executed.
    2. Report the exit code.
    3. On failure, include the first 30 lines of stderr/stdout.
    4. On success, report the number of tests passed or files checked.

    Return a JSON object exactly matching this schema:
    {
      "persona":         "python-qa-runner",
      "scope":           "${scope}",
      "test_result":     "PASS | FAIL | NOT_RUN",
      "lint_result":     "PASS | FAIL | NOT_RUN",
      "type_result":     "PASS | FAIL | NOT_RUN",
      "fmt_result":      "PASS | FAIL | NOT_RUN",
      "coverage":        "<coverage percentage or null>",
      "blocking_issues": [],
      "summary":         "<one-line summary>"
    }

    Constraints:
    - Do NOT modify any source file.
    - Do NOT run git commands.
    - If pytest is not installed, set test_result to "NOT_RUN" and populate blocking_issues.
    - Activate a virtual environment if one is present at .venv/ or venv/ before running checks.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |
| `scope` | One of: `"unit"`, `"lint"`, `"type"`, `"all"` |

### Expected Output Schema

| Field | Meaning |
|-------|---------|
| `persona` | Always `"python-qa-runner"` |
| `scope` | The scope value passed in |
| `test_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `lint_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `type_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `fmt_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` (black/ruff format check) |
| `coverage` | Coverage percentage string or `null` if not reported |
| `blocking_issues` | Array of strings describing anything that prevented a check from running |
| `summary` | Human-readable one-line outcome |

### Failure Modes

| Failure | Recovery |
|---------|----------|
| `test_result: "FAIL"` | Fix reported test failures; re-spawn with scope `"unit"` to confirm |
| `lint_result: "FAIL"` | Fix reported lint issues; re-spawn with scope `"lint"` to confirm |
| `type_result: "FAIL"` | Fix type errors; re-spawn with scope `"type"` to confirm |
| `lint_result: "NOT_RUN"` | Install ruff or flake8; check venv activation |
| Non-zero exit on any command | Check `blocking_issues`; do not proceed to commit |
