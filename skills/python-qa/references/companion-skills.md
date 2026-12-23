# Companion Skills — `python-qa`

Catalogue of skills that invoke or work alongside `python-qa` in common workflows. Each entry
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
at Step 4. `task-verify` invokes `python-qa` (or spawns its subagent persona) when the project
contains a `pyproject.toml`, `setup.py`, or `setup.cfg` file.

**When relevant to `python-qa` workflows:**
- `task-verify` triggers `python-qa` to run `pytest`, `ruff`, and `mypy` as part of Step 4
  (broader test suite).
- Provides the orchestration context (parallel vs. sequential execution) that determines
  whether `python-qa` runs inline or as a parallel subagent alongside `go-qa` or `rust-qa`.

**Example invocation pattern:**
```
use_skill("task-verify")
# task-verify will detect pyproject.toml/setup.py and trigger python-qa at Step 4
```

---

## `task-implement`

**Purpose:** Implements tasks from `tasks.md`. Invokes `python-qa` in its own verification step
to confirm the implemented Python code passes tests, type checks, and lint before marking the
task complete.

**When relevant to `python-qa` workflows:**
- After writing or modifying `.py` files, `pyproject.toml`, or `requirements*.txt` during a
  `task-implement` run, `python-qa` provides the commands to validate the changes.
- Used in Phase 1 (task verification) of `task-implement` to run the project's Python quality
  gate before proceeding.

**Example invocation pattern:**
```
use_skill("python-qa")
pytest --tb=short -q
mypy src/
ruff check .
black --check .
```

---

## `task-commit`

**Purpose:** Commits verified task changes and opens a PR. `task-commit` references `python-qa`
as the Phase 2 (verify) companion for Python projects.

**When relevant to `python-qa` workflows:**
- Before a `task-commit` run, `python-qa` must pass to confirm the change is releasable.
- `task-commit`'s companion-skills catalogue lists `python-qa` as the Phase 2 verify skill
  for Python projects.

**Example invocation pattern:**
```
use_skill("python-qa")
# Confirm all checks pass before task-commit:
pytest && ruff check . && mypy src/
```

---

## `task-merge`

**Purpose:** Reviews and merges a PR produced by `task-commit`. For Python projects, `task-merge`
re-runs the test suite via `python-qa` at Phase 2 (code review — tests dimension) before
approving the merge.

**When relevant to `python-qa` workflows:**
- `task-merge` uses `python-qa` to re-confirm the test suite is green immediately before the
  merge gate, especially when new `.py` files were introduced in the diff.

**Example invocation pattern:**
```
use_skill("python-qa")
# Re-run to confirm tests are green before merging:
pytest
```

---

## Quick Reference

| Companion | When it invokes `python-qa` |
|-----------|----------------------------|
| `task-verify` | Step 4 (broader test suite) — when `pyproject.toml` / `setup.py` is present |
| `task-implement` | Phase 1 verification — after modifying `.py` files |
| `task-commit` | Phase 2 (verify) — before staging and committing |
| `task-merge` | Phase 2 (code review — tests) — before the merge gate |
