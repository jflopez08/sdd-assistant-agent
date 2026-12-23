# Troubleshooting task-verify Failures

Reference guide for diagnosing and resolving common failure patterns encountered during the
`task-verify` workflow. Each entry covers the observable symptom, the underlying root cause,
and concrete resolution steps.

---

## Contents

- [1. Missing Expected File](#1-missing-expected-file)
- [2. Test Command Not Found](#2-test-command-not-found)
- [3. Flaky Test](#3-flaky-test)
- [4. Partial Test Suite Failure](#4-partial-test-suite-failure)
- [5. Coverage Delta Reporting](#5-coverage-delta-reporting)
- [6. Lint/Vet Failure vs. Test Failure](#6-lintvet-failure-vs-test-failure)

---

## 1. Missing Expected File

**Symptom:**
A file listed under the task's Verification block (or `Expected changes` section) does not exist
when `task-verify` checks for it. The verify step reports something like:

```
❌ Expected file not found: src/foo/bar.go
```

**Root cause:**
The implementation step that should have created the file either did not run, wrote to the wrong
path, or the task definition uses a different path than what was actually produced (e.g., a renamed
directory, a different extension, or a typo in the task spec).

**Resolution:**

1. Locate the implementation step responsible for the missing file and re-run it.
2. If the file was created at a different path, verify whether the task spec path or the actual
   path is authoritative — fix whichever is wrong.
3. If the task spec contains a typo, correct it (and mark a spec-fix note in the commit message).
4. Re-run the full `task-verify` sequence after the file exists.

---

## 2. Test Command Not Found

**Symptom:**
The test runner binary is not on `PATH`, or the version required by the project is missing.
Typical error output:

```
command not found: go
bash: pytest: command not found
Error: Cannot find module 'jest'
```

**Root cause:**
The toolchain binary (`go`, `python`, `npm`, `cargo`, etc.) is either not installed, not on
`PATH` for the current shell session, or the project requires a version manager (e.g., `nvm`,
`pyenv`, `asdf`) that has not been activated.

**Resolution:**

1. Run `which <binary>` (e.g., `which go`) to confirm the binary is missing from `PATH`.
2. If the binary is absent, install the correct toolchain version as specified by the project
   (check `go.mod`, `.python-version`, `.nvmrc`, `.tool-versions`, or similar).
3. If a version manager is in use, activate the correct environment before retrying:
   ```bash
   nvm use          # Node.js via nvm
   pyenv local      # Python via pyenv
   asdf install     # all tools via asdf
   ```
4. For `npm`-based projects where `node_modules` is missing, run `npm ci` before re-running tests.
5. Re-run the failing verification command after the environment is corrected.

See [`toolchain-detection.md`](toolchain-detection.md) for per-toolchain setup requirements.

---

## 3. Flaky Test

**Symptom:**
A test passes on one run and fails on another without any code change. The failure may be
intermittent, timing-dependent, or environment-specific. Typical indicators:

- The same test ID alternates between `PASS` and `FAIL` across consecutive runs.
- Failures only appear under parallel execution (`-parallel N`) but not in serial mode.
- Output mentions race conditions, timeouts, or port-binding conflicts.

**Root cause:**
Flaky tests are usually caused by one or more of:
- Shared mutable state between tests (global variables, singleton caches, database rows).
- Timing assumptions — `time.Sleep` or polling loops that fail under CPU contention.
- Non-deterministic ordering when tests run in parallel.
- External dependencies (network calls, file system, random seeds) without deterministic stubs.

**Resolution:**

1. **Isolate the flaky test** — run it in a tight loop to reproduce reliably:
   ```bash
   # Go
   go test -run TestFoo -count=20 ./pkg/...

   # Python
   pytest tests/test_foo.py::test_bar -x --count=20   # requires pytest-repeat
   ```
2. **Check for parallelism** — re-run with `-parallel 1` (Go) or `-p 1` (pytest) to see if
   serial execution makes the test stable.
3. **Enable the race detector** (Go) for concurrency flakes:
   ```bash
   go test -race ./...
   ```
4. **Do not mark a flaky test as passing.** Instead:
   - Fix the root cause (e.g., stub external calls, reset shared state in `setUp`/`t.Cleanup`).
   - If the fix is non-trivial and blocking the task, skip the test with a dated `TODO` and open
     a follow-up task.
5. Report the flaky test ID and the count of failures in the verification report (Step 5 of
   `task-verify`) so the next engineer has context.

---

## 4. Partial Test Suite Failure

**Symptom:**
Some test targets pass and others fail. When multiple toolchains or test suites run in parallel,
one subagent returns exit code 0 while another returns a non-zero code. Example output:

```
✅ go test ./...        — PASS (47 tests)
❌ go vet ./...         — FAIL: 2 errors
✅ npm test             — PASS (83 tests)
```

**Root cause:**
Each test target is an independent process with its own exit code. A passing unit test suite
does not indicate that vet, lint, or integration tests also pass. Partial failures commonly occur
when:
- A new function is added but an `fmt.Stringer` or interface implementation is incomplete (vet).
- A lint rule is triggered by code that tests do not cover.
- An integration test depends on a service or seed data not present in the environment.

**Resolution:**

1. **Treat any non-zero exit code as a blocking failure.** Do not proceed to the commit phase
   while any target is red.
2. Address each failing target independently — failures in `go vet` are not the same as failures
   in `go test` and require different fixes.
3. For lint/vet failures, see [section 6](#6-lintvet-failure-vs-test-failure) below.
4. For integration test failures caused by missing services, confirm whether the service is
   expected to be running in the local environment or is a CI-only dependency. If CI-only, note
   this explicitly in the verification report and confirm with the user before marking the task
   verified.
5. Re-run all targets after fixes — do not assume that fixing one failure resolves others.

---

## 5. Coverage Delta Reporting

**Symptom:**
The test runner reports that overall code coverage has decreased compared to a baseline. This may
appear as a CI gate failure or as an informational warning in the test output:

```
coverage: 72.3% of statements   # was 75.1%
FAIL: coverage dropped below threshold (75%)
```

**Root cause:**
Coverage can decrease when:
- New code paths (functions, branches) were added without corresponding tests.
- Tests were removed or skipped.
- A coverage threshold is enforced by the CI configuration or a Makefile flag (`--cov-fail-under`
  for pytest, `-coverprofile` + a custom check for Go).

**Resolution:**

1. **Identify the uncovered lines** using the toolchain's coverage report:
   ```bash
   # Go — HTML report
   go test -coverprofile=coverage.out ./...
   go tool cover -html=coverage.out

   # Python — missing-lines report
   pytest --cov=src --cov-report=term-missing
   ```
2. **Decide whether coverage must be restored:**
   - If the task spec requires maintaining coverage (check the Verification block), add tests for
     the uncovered code paths before marking the task complete.
   - If the task spec does not mention coverage, report the delta in the verification report and
     ask the user whether to proceed or add tests.
3. **Do not delete coverage thresholds** to make the gate pass — that obscures future regressions.
4. When coverage is N/A (the test runner does not emit a coverage metric), write `Coverage: N/A`
   in the verification report rather than leaving the field blank.

---

## 6. Lint/Vet Failure vs. Test Failure

**Symptom:**
Two distinct categories of failure can look superficially similar but require different responses:

- **Lint/vet failure** — the code is syntactically and logically valid but violates style or
  static-analysis rules. Exit code is non-zero; tests may not even run.
- **Test failure** — a test assertion fails at runtime, indicating a logic error in the code
  under test.

Example lint failure output:
```
ruff check .
src/util.py:42:5: E501 Line too long (92 > 88 characters)
```

Example test failure output:
```
--- FAIL: TestCalculate (0.00s)
    calc_test.go:18: expected 42, got 40
```

**Root cause:**
These failures are produced by entirely different tools with entirely different fixes:
- Lint/vet failures are produced by static analysers (`ruff`, `go vet`, `eslint`, `clippy`) and
  are fixed by reformatting or refactoring code — no logic change is implied.
- Test failures are produced by the test runner (`pytest`, `go test`, `jest`) and indicate that
  the implementation does not match the expected behaviour.

**Resolution:**

1. **Do not conflate the two.** A lint fix must never be marked as a logic fix and vice versa.
2. **Fix lint/vet failures first** — they are usually mechanical and unblock the test runner.
   Many can be auto-fixed:
   ```bash
   ruff check --fix .          # Python
   gofmt -w .                  # Go formatting
   go vet ./...                # Go vet (manual fixes required)
   cargo fmt                   # Rust
   npx eslint --fix .          # JavaScript / TypeScript
   ```
3. **Fix test failures separately** — locate the assertion, understand the expected vs. actual
   delta, and fix the implementation (not the test, unless the test expectation itself is wrong).
4. In the verification report, list lint/vet failures and test failures under separate headings
   so reviewers can see the full picture at a glance.
5. Re-run both lint/vet and test commands after each fix cycle to confirm both are green before
   proceeding to the commit phase.
