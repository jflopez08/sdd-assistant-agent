# Companion Skills — `rust-qa`

Catalogue of skills that invoke or work alongside `rust-qa` in common workflows. Each entry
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
at Step 4. `task-verify` invokes `rust-qa` (or spawns its subagent persona) when the project
contains a `Cargo.toml` file.

**When relevant to `rust-qa` workflows:**
- `task-verify` triggers `rust-qa` to run `cargo test`, `cargo clippy`, and `cargo fmt --check`
  as part of Step 4 (broader test suite).
- Provides the orchestration context (parallel vs. sequential execution) that determines
  whether `rust-qa` runs inline or as a parallel subagent alongside `go-qa` or `python-qa`.

**Example invocation pattern:**
```
use_skill("task-verify")
# task-verify will detect Cargo.toml and trigger rust-qa at Step 4
```

---

## `task-implement`

**Purpose:** Implements tasks from `tasks.md`. Invokes `rust-qa` in its own verification step
to confirm the implemented Rust code passes tests, clippy, and format checks before marking
the task complete.

**When relevant to `rust-qa` workflows:**
- After writing or modifying `.rs` files or `Cargo.toml` during a `task-implement` run,
  `rust-qa` provides the commands to validate the changes.
- Used in Phase 1 (task verification) of `task-implement` to run the project's Rust quality
  gate before proceeding.

**Example invocation pattern:**
```
use_skill("rust-qa")
cargo test --all-features
cargo clippy --all-targets --all-features -- -D warnings
cargo fmt --all -- --check
```

---

## `task-commit`

**Purpose:** Commits verified task changes and opens a PR. `task-commit` references `rust-qa`
as the Phase 2 (verify) companion for Rust projects.

**When relevant to `rust-qa` workflows:**
- Before a `task-commit` run, `rust-qa` must pass to confirm the change is releasable.
- `task-commit`'s companion-skills catalogue lists `rust-qa` as the Phase 2 verify skill for
  Rust projects.

**Example invocation pattern:**
```
use_skill("rust-qa")
# Confirm all checks pass before task-commit:
cargo test && cargo clippy -- -D warnings
```

---

## `task-merge`

**Purpose:** Reviews and merges a PR produced by `task-commit`. For Rust projects, `task-merge`
re-runs the test suite via `rust-qa` at Phase 2 (code review — tests dimension) before approving
the merge.

**When relevant to `rust-qa` workflows:**
- `task-merge` uses `rust-qa` to re-confirm the test suite is green immediately before the
  merge gate, especially when new `.rs` files were introduced in the diff.

**Example invocation pattern:**
```
use_skill("rust-qa")
# Re-run to confirm tests are green before merging:
cargo test
```

---

## Quick Reference

| Companion | When it invokes `rust-qa` |
|-----------|--------------------------|
| `task-verify` | Step 4 (broader test suite) — when `Cargo.toml` is present |
| `task-implement` | Phase 1 verification — after modifying `.rs` files |
| `task-commit` | Phase 2 (verify) — before staging and committing |
| `task-merge` | Phase 2 (code review — tests) — before the merge gate |
