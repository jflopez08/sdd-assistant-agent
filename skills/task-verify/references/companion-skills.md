# Companion Skills — `task-verify`

> **Reference document** for the `task-verify` skill.
> See also: [toolchain-detection.md](toolchain-detection.md) · [parallel-verification.md](parallel-verification.md) · [troubleshooting.md](troubleshooting.md)

---

## Contents

- [Overview](#overview)
- [1. `qa-go`](#1-qa-go)
- [2. `qa-rust`](#2-qa-rust)
- [3. `qa-python`](#3-qa-python)
- [4. `git-workflows`](#4-git-workflows)
- [5. `github-cli`](#5-github-cli)
- [6. `release-prepare`](#6-release-prepare)
- [7. `release-publish`](#7-release-publish)
- [Decision Table — Which Companion to Activate](#decision-table--which-companion-to-activate)

---

## Overview

`task-verify` delegates to seven companion skills rather than duplicating their logic inline.
Each companion covers a focused domain and is invoked at a specific step of the verification
pipeline.

| Companion | Domain | Pipeline Step |
|-----------|--------|---------------|
| `qa-go` | Go test runners, `go vet`, and lint | Step 4 (broader test suite) |
| `qa-rust` | Rust test runners and Clippy | Step 4 (broader test suite) |
| `qa-python` | Python test runners and linting | Step 4 (broader test suite) |
| `git-workflows` | Branch hygiene before committing after verification | Post Step 5 |
| `github-cli` | PR creation and CI status after passing verification | Post Step 5 |
| `release-prepare` | Next-version decision and release notes | Post Step 5 (release tasks) |
| `release-publish` | Tag creation and GitHub release publication | Post Step 5 (release tasks) |

---

## 1. `qa-go`

**Domain:** Go test runners, `go vet`, and lint

**When to invoke**

- **Step 4 (broader test suite):** when the project contains a `go.mod` file and verification
  requires running `go test ./...`, `go vet ./...`, or a Go linter.
- Spawn as a parallel subagent alongside `qa-rust` or `qa-python` when the project is polyglot
  and the suites do not share a common resource.

**Pipeline step served:** Step 4

**What it provides**

Commands and flags for `go test`, `go vet`, `staticcheck`, and `golangci-lint`. Includes
guidance on coverage thresholds, build-tag selection, race-detector usage, and interpreting
common failure messages.

**Example invocation pattern**

```
use_skill("qa-go")
# Run the full Go verification suite:
go test ./... -race -count=1
go vet ./...
```

---

## 2. `qa-rust`

**Domain:** Rust test runners and Clippy

**When to invoke**

- **Step 4 (broader test suite):** when the project contains a `Cargo.toml` file and
  verification requires running `cargo test`, `cargo clippy`, or `cargo fmt --check`.
- Spawn as a parallel subagent when Go or Python suites are also running.

**Pipeline step served:** Step 4

**What it provides**

Commands and flags for `cargo test`, `cargo clippy`, `cargo fmt --check`, and `cargo audit`.
Includes guidance on feature-flag selection, workspace-level vs. crate-level test runs, and
interpreting Clippy lint levels (`warn` vs. `deny`).

**Example invocation pattern**

```
use_skill("qa-rust")
# Run the full Rust verification suite:
cargo test --all-features
cargo clippy --all-targets --all-features -- -D warnings
cargo fmt --all -- --check
```

---

## 3. `qa-python`

**Domain:** Python test runners and linting

**When to invoke**

- **Step 4 (broader test suite):** when the project contains a `pyproject.toml`, `setup.py`,
  or `setup.cfg` file and verification requires running `pytest`, `ruff`, `flake8`, or `mypy`.
- Spawn as a parallel subagent when Go or Rust suites are also running.

**Pipeline step served:** Step 4

**What it provides**

Commands and configuration for `pytest`, `mypy`, `ruff`, and `black --check`. Includes guidance
on virtual environment activation, coverage collection, and common `mypy` configuration pitfalls
in projects that mix typed and untyped modules.

**Example invocation pattern**

```
use_skill("qa-python")
# Run the full Python verification suite:
pytest --tb=short -q
mypy src/
ruff check .
```

---

## 4. `git-workflows`

**Domain:** Branch hygiene and commit preparation after a passing verification run

**When to invoke**

- **Post Step 5:** when `task-verify` reports all checks passing and the next action is to
  commit the verified work — use `git-workflows` to confirm branch hygiene, stash state, and
  commit message format before running `task-commit`.
- Also invoke if the working tree becomes dirty during verification (e.g., a test runner
  generated or modified a file unexpectedly) and cleanup guidance is needed before committing.

**Pipeline step served:** Post Step 5

**What it provides**

Step-by-step guidance for common Git operations: stash/unstash, interactive rebase, conflict
resolution, and force-push safety checks. It enforces the no-force-push rule and surfaces the
correct recovery path for each scenario.

**Example invocation pattern**

```
use_skill("git-workflows")
# Confirm the branch is clean and ready to commit the verified changes:
git status --short
git diff --stat
```

---

## 5. `github-cli`

**Domain:** PR creation and CI status inspection after passing verification

**When to invoke**

- **Post Step 5:** when verification passes and the user wants to open a PR immediately rather
  than running `task-commit` separately — use `github-cli` when the `create_pull_request`
  built-in tool is unavailable.
- Also invoke to check CI status on an already-pushed branch or to add reviewers and labels
  to an open PR.

**Pipeline step served:** Post Step 5

**What it provides**

Full reference for `gh pr`, `gh issue`, `gh repo`, and `gh run` subcommands. Covers PR
creation flags (`--title`, `--body`, `--base`, `--head`, `--draft`), output formats, and
common workflows like draft-to-ready promotion.

**Example invocation pattern**

```
use_skill("github-cli")
# Open a PR for the verified branch when create_pull_request is unavailable:
gh pr create \
  --head feature/t18-03 \
  --base main \
  --title "feat(references): add companion-skills reference" \
  --body "Task T18-03 | All verification checks passed"
```

---

## 6. `release-prepare`

**Domain:** Next-version decision and release notes drafting

**When to invoke**

- **Post Step 5:** after the verified task is the last task in a release milestone — use
  `release-prepare` to determine the next semantic version and draft the `CHANGELOG.md` entry.
- Also invoke when the user asks "what version should this be?" after a set of tasks is
  verified and merged.

**Pipeline step served:** Post Step 5 (release tasks only)

**What it provides**

A step-by-step workflow for deciding the next version (major / minor / patch), generating a
`CHANGELOG.md` entry from conventional commits since the last tag, and bumping version strings
across the project's manifest files.

**Example invocation pattern**

```
use_skill("release-prepare")
# After confirming all phase tasks verified, decide the next version:
git log v1.17.0..HEAD --oneline
# Follow release-prepare to draft CHANGELOG.md and bump version files
```

---

## 7. `release-publish`

**Domain:** Tag creation and GitHub release publication

**When to invoke**

- **Post Step 5:** after `release-prepare` has confirmed the version and the `CHANGELOG.md`
  entry has been approved — use `release-publish` to create the git tag and publish the
  GitHub release.
- Only invoke after `release-prepare` output has been reviewed and accepted.

**Pipeline step served:** Post Step 5 (release tasks only, after `release-prepare`)

**What it provides**

Guidance for creating and pushing an annotated Git tag, triggering CI/CD release workflows,
publishing to package registries (PyPI, crates.io, npm), and verifying that artefacts are
correctly attached to the GitHub release.

**Example invocation pattern**

```
use_skill("release-publish")
# Tag and push the prepared release:
git tag -a v1.18.0 -m "Release v1.18.0"
git push origin v1.18.0
# Then follow release-publish to upload artefacts and publish to registries
```

---

## Decision Table — Which Companion to Activate

| Situation | Activate |
|-----------|----------|
| Project has `go.mod` — need to run Go tests in Step 4 | `qa-go` |
| Project has `Cargo.toml` — need to run Rust tests in Step 4 | `qa-rust` |
| Project has `pyproject.toml` / `setup.py` — need Python tests in Step 4 | `qa-python` |
| Multi-language project — need parallel test runs in Step 4 | All applicable QA companions, spawned in parallel |
| Verification passed, ready to commit — branch hygiene needed | `git-workflows` |
| Verification passed, `create_pull_request` unavailable | `github-cli` |
| Verified task is the last in a release milestone — version bump due | `release-prepare` → `release-publish` |
