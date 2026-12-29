# Verification Report — Template

> **Template document** for the `task-verify` skill.

Annotated example of the Step 5 verification report produced at the end of each task
verification run. Fill in each section before marking a task verified.

---

## Per-Command Results

One row per Validation command listed in the task block. Record the exact command run and
the observed output; do not paraphrase.

| # | Status | Command | Observed output |
|---|--------|---------|-----------------|
| 1 | ✅ | `grep -i "suite result\|lint\|coverage\|readiness" task-verify/templates/verification-report.md` | Matched 4 lines |
| 2 | ❌ | `go test ./...` | `FAIL: TestFoo undefined: bar (1 failure)` |
| N | ✅ | `<command>` | `<output summary>` |

Use ✅ for a passing command and ❌ for a failing one. All commands from the task's
**Validation** section must appear here. If a command was fixed and re-run, show only the
final passing state and note the fix in the **Failure details** section.

---

## Full Suite Result

Record the outcome of the project's full test suite (e.g. `go test ./...`, `npm test`,
`pytest`, etc.).

```
Suite runner: go test ./...
Result:       PASS
Tests run:    42
Duration:     1.204s
```

If the project has no automated test suite, write `N/A`.

---

## Lint / Vet Result

Record the outcome of any static-analysis or lint step (e.g. `go vet ./...`, `eslint`,
`ruff`, `golangci-lint`).

```
Tool:    go vet ./...
Result:  PASS
```

If linting was not run (e.g. the task explicitly skips it), write `N/A — not applicable for
this task`.

---

## Coverage Delta

If the test runner emits coverage data, record the before and after values.

```
Before: 74.2%
After:  76.1%
Delta:  +1.9 pp
```

If the test runner does not report coverage, write `N/A`.

---

## Failure Details

For each ❌ command in the Per-Command Results table, add one entry below with the full
diagnostic information needed to reproduce and fix the failure.

```
Command: go test ./...
File:    pkg/foo/bar_test.go
Line:    42
Error:   undefined: baz
```

If there are no failures, write `None`.

---

## Readiness Conclusion

State the overall outcome and a one-sentence rationale.

```
PASS — all 2 verification commands passed, the full test suite is green (42/42), and lint
reports no issues.
```

or

```
FAIL — command 2 (`go test ./...`) failed with 1 error; see Failure Details above.
```

The conclusion must contain the word **PASS** or **FAIL** (uppercase). It must reference the
specific verification commands or suite result that determined the outcome.

---

## Field Rules

| Field | Rule |
|---|---|
| **Per-Command Results** | One row per command from the task's Validation block. Use ✅ / ❌ emoji in the Status column. Show the exact command string and a one-line output summary. |
| **Full Suite Result** | Identifies the suite runner, pass/fail, total tests, and duration. Write `N/A` if no suite exists. |
| **Lint / Vet Result** | Identifies the lint tool and pass/fail. Write `N/A` if not applicable. |
| **Coverage Delta** | Before/after/delta. Write `N/A` if the runner does not emit coverage. |
| **Failure Details** | File path, line number, and error message for every ❌ command. Write `None` if all commands passed. |
| **Readiness Conclusion** | Must contain PASS or FAIL (uppercase) and a one-sentence rationale. |

---

## Usage Notes

- This template documents the *contract* for the verification report — the exact text emitted
  at runtime is produced by the agent, not by copying this file verbatim.
- A report with any ❌ in Per-Command Results or `FAIL` in the Full Suite Result must set the
  Readiness Conclusion to `FAIL`.
- A report may only conclude `PASS` when every Validation command is ✅ and the full test
  suite passes.
- The report must be emitted even when the task-verify run was aborted early due to a blocking
  failure. In that case, complete all sections up to the point of failure and leave subsequent
  sections as `N/A — aborted`.
