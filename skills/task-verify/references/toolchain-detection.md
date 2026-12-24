# Toolchain Detection

Reference guide for identifying a project's test toolchain during the task-verify phase.
Bob uses these heuristics to decide which test commands to run automatically before prompting
the user to intervene.

---

## Contents

- [Detection Heuristics](#detection-heuristics)
- [Fallback Order When Multiple Toolchains Are Present](#fallback-order-when-multiple-toolchains-are-present)
- [Ambiguity Reporting](#ambiguity-reporting)
- [Quick-Reference Checklist](#quick-reference-checklist)

---

## Detection Heuristics

### Go

**Primary signals (check in order):**

1. `go.mod` exists at the repository root → project is a Go module.
2. `Makefile` contains a `test` target that invokes `go test` → use that target instead of bare
   `go test ./...` to respect project-specific flags and build tags.

**Commands to run when detected:**

```bash
go test ./...
go vet ./...
```

If a `Makefile` `test` target is present:

```bash
make test
```

---

### Rust

**Primary signals (check in order):**

1. `Cargo.toml` exists at the repository root → project is a Cargo workspace or crate.
2. `Makefile` contains a target invoking `cargo test` or `cargo clippy` → use that target.

**Commands to run when detected:**

```bash
cargo test
cargo clippy -- -D warnings
```

If a `Makefile` target is present:

```bash
make test        # or make clippy — whichever is defined
```

---

### Python

**Primary signals (check in order):**

1. `pyproject.toml` exists **and** contains a `[tool.pytest]` or `[tool.pytest.ini_options]`
   section → use `pytest`.
2. `pyproject.toml` exists **and** contains a `[tool.ruff]` section → add `ruff check .` to the
   suite alongside `pytest`.
3. `setup.cfg` exists with a `[tool:pytest]` section → use `pytest`.
4. `tox.ini` exists → run `tox` to let the project's own matrix handle execution.

**Commands to run when detected:**

```bash
pytest
ruff check .      # only when [tool.ruff] is present
```

If `tox.ini` is present, prefer:

```bash
tox
```

---

### Node.js

**Primary signals (check in order):**

1. `package.json` exists at the repository root → project is a Node.js package.
2. `package.json` contains a `"test"` script in the `"scripts"` block → use `npm test`.
3. Additional scripts such as `"lint"` or `"typecheck"` may be run in parallel alongside `test`.

**Commands to run when detected:**

```bash
npm test
npm run lint       # only when "lint" script is defined
npm run typecheck  # only when "typecheck" script is defined
```

---

## Fallback Order When Multiple Toolchains Are Present

Some repositories mix toolchains (e.g., a Go backend with a Node.js frontend). Apply all
detected toolchains independently — do not skip one because another was found. Suggested
execution order:

| Priority | Toolchain  | Rationale                                          |
|----------|------------|----------------------------------------------------|
| 1        | Go         | Compiled tests give fast, definitive signal        |
| 2        | Rust       | Cargo build + test is self-contained               |
| 3        | Python     | pytest / tox is typically fast to invoke           |
| 4        | Node.js    | npm install side-effects may pollute the workspace |

When multiple toolchains are detected, run each toolchain's test commands independently and
report per-suite outcomes (see [`parallel-verification.md`](parallel-verification.md)). Avoid
overlapping runs when a shared resource (database, port, file) would cause contention.

---

## Ambiguity Reporting

Auto-detection is inconclusive when:

- None of the primary signal files (`go.mod`, `Cargo.toml`, `pyproject.toml`, `package.json`)
  are present at the repository root.
- A signal file exists but contains no recognisable test configuration (e.g., a bare
  `package.json` with no `"scripts"` block, or a `pyproject.toml` with neither `[tool.pytest]`
  nor `[tool.ruff]`).
- A `Makefile` exists with a `test` target, but the command it invokes is not one of the known
  toolchain commands above.

**How to surface ambiguity to the user:**

1. List the signal files that were found and explain why detection was inconclusive.
2. Show the raw `Makefile` target or script content (if any) that triggered uncertainty.
3. Ask the user to confirm the correct test command before running anything:

```
⚠️ Could not auto-detect the test toolchain.

Found: Makefile with a `test` target invoking an unrecognised command.

Contents:
  test:
      ./run-tests.sh

Please confirm the command(s) to run for verification, or type `skip` to proceed without running tests.
```

Never guess and run an unrecognised command. Prefer asking once over silently skipping tests.

---

## Quick-Reference Checklist

| File present           | Section present                          | Toolchain | Command            |
|------------------------|------------------------------------------|-----------|--------------------|
| `go.mod`               | —                                        | Go        | `go test ./...`    |
| `Cargo.toml`           | —                                        | Rust      | `cargo test`       |
| `pyproject.toml`       | `[tool.pytest]` or `[tool.pytest.ini_options]` | Python | `pytest`     |
| `pyproject.toml`       | `[tool.ruff]`                            | Python    | `ruff check .`     |
| `setup.cfg`            | `[tool:pytest]`                          | Python    | `pytest`           |
| `tox.ini`              | —                                        | Python    | `tox`              |
| `package.json`         | `"scripts": { "test": … }`               | Node.js   | `npm test`         |
