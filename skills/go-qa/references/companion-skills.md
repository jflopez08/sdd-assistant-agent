# Companion Skills — `go-qa`

Catalogue of skills that invoke or work alongside `go-qa` in common workflows. Each entry
describes when the companion is relevant and provides example invocation patterns.

---

## Contents

- [`task-verify`](#task-verify)
- [`task-implement`](#task-implement)
- [`task-commit`](#task-commit)
- [`task-merge`](#task-merge)
- [Quick Reference](#quick-reference)

---

## `task-verify`

**Purpose:** Orchestrates the full task verification pipeline, including running the test suite
at Step 4. `task-verify` invokes `go-qa` (or spawns its subagent persona) when the project
contains a `go.mod` file.

**When relevant to `go-qa` workflows:**
- `task-verify` triggers `go-qa` to run `go test ./...`, `go vet ./...`, and `golangci-lint`
  as part of Step 4 (broader test suite).
- Provides the orchestration context (parallel vs. sequential execution) that determines
  whether `go-qa` runs inline or as a parallel subagent alongside `rust-qa` or `python-qa`.

**Example invocation pattern:**
```
use_skill("task-verify")
# task-verify will detect go.mod and trigger go-qa at Step 4
```

---

## `task-implement`

**Purpose:** Implements tasks from `tasks.md`. Invokes `go-qa` in its own verification step
to confirm the implemented Go code passes tests and lint before marking the task complete.

**When relevant to `go-qa` workflows:**
- After writing or modifying `.go` files during a `task-implement` run, `go-qa` provides
  the commands to validate the changes.
- Used in Phase 1 (task verification) of `task-implement` to run the project's Go quality
  gate before proceeding.

**Example invocation pattern:**
```
use_skill("go-qa")
go test ./... -race -count=1
go vet ./...
golangci-lint run ./...
```

---

## `task-commit`

**Purpose:** Commits verified task changes and opens a PR. `task-commit` references `go-qa`
as the Phase 2 (verify) companion for Go projects.

**When relevant to `go-qa` workflows:**
- Before a `task-commit` run, `go-qa` must pass to confirm the change is releasable.
- `task-commit`'s companion-skills catalogue lists `go-qa` as the Phase 2 verify skill for
  Go projects.

**Example invocation pattern:**
```
use_skill("go-qa")
# Confirm all checks pass before task-commit:
go test ./... && go vet ./...
```

---

## `task-merge`

**Purpose:** Reviews and merges a PR produced by `task-commit`. For Go projects, `task-merge`
re-runs the test suite via `go-qa` at Phase 2 (code review — tests dimension) before approving
the merge.

**When relevant to `go-qa` workflows:**
- `task-merge` uses `go-qa` to re-confirm the test suite is green immediately before the
  merge gate, especially when new `.go` files were introduced in the diff.

**Example invocation pattern:**
```
use_skill("go-qa")
# Re-run to confirm tests are green before merging:
go test ./...
```

---

## Quick Reference

| Companion | When it invokes `go-qa` |
|-----------|------------------------|
| `task-verify` | Step 4 (broader test suite) — when `go.mod` is present |
| `task-implement` | Phase 1 verification — after modifying `.go` files |
| `task-commit` | Phase 2 (verify) — before staging and committing |
| `task-merge` | Phase 2 (code review — tests) — before the merge gate |
