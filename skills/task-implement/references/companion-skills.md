# Companion Skills

Reference for the `task-implement` skill. Catalogues the seven companion skills that may be
invoked during a task run — what each one does, when to call it, which pipeline phase it
serves, and a concrete invocation pattern.

---

## Contents

- [Overview](#overview)
- [1. `git-workflows`](#1-git-workflows)
- [2. `github-cli`](#2-github-cli)
- [3. `qa-go`](#3-qa-go)
- [4. `qa-rust`](#4-qa-rust)
- [5. `qa-python`](#5-qa-python)
- [6. `release-prepare`](#6-release-prepare)
- [7. `release-publish`](#7-release-publish)
- [Selecting the Right Companion](#selecting-the-right-companion)

---

## Overview

| Skill | Phase | Primary purpose |
|---|---|---|
| `git-workflows` | Phase 0 / Phase 3 | Branch management, rebasing, merge-conflict resolution |
| `github-cli` | Phase 3 | PR creation, issue linking, repo operations via `gh` |
| `qa-go` | Phase 2 | Go project test suite, vet, and lint |
| `qa-rust` | Phase 2 | Rust project test suite, clippy, and fmt check |
| `qa-python` | Phase 2 | Python project test suite, type-check, and lint |
| `release-prepare` | Post-task | Changelog and version bump preparation |
| `release-publish` | Post-task | Tagging, publishing, and distributing a release |

---

## 1. `git-workflows`

**When to invoke**

- Phase 0, when the working tree has uncommitted changes that need stashing before branching.
- Phase 0, when the feature branch already exists and needs rebasing onto the latest `main`.
- Phase 3, if a push fails due to a non-fast-forward condition and a rebase is needed.
- Any phase, when a merge conflict must be resolved before implementation can continue.

**Pipeline step served:** Phase 0 (branch creation) and Phase 3 (commit / push).

**What it provides**

Step-by-step guidance for common Git operations: stash/unstash, interactive rebase, conflict
resolution, and force-push safety checks. It enforces the no-force-push rule and surfaces the
correct recovery path for each scenario.

**Example invocation pattern**

```
use_skill("git-workflows")
# Then follow the rebase guidance:
git fetch origin
git rebase origin/main
# Resolve any conflicts, then continue:
git rebase --continue
```

---

## 2. `github-cli`

**When to invoke**

- Phase 3, when opening a PR with the `gh` CLI because the `create_pull_request` tool is
  unavailable in the current mode.
- Phase 3, when linking a PR to a Jira or GitHub issue via a PR body reference.
- Any phase, when you need to query open PRs, check CI status, or add a label from the
  command line.

**Pipeline step served:** Phase 3 (commit + PR).

**What it provides**

Full reference for `gh pr`, `gh issue`, `gh repo`, and `gh run` subcommands. Covers PR
creation flags (`--title`, `--body`, `--base`, `--head`, `--draft`), output formats, and
common workflows like draft-to-ready promotion.

**Example invocation pattern**

```
use_skill("github-cli")
# Create a PR against main with task metadata in the body:
gh pr create \
  --head feature/t17-03 \
  --base main \
  --title "feat(references): add companion-skills reference" \
  --body "Closes #42 | Task T17-03"
```

---

## 3. `qa-go`

**When to invoke**

- Phase 2, whenever the project's primary language is Go and the task modifies `.go` files or
  any file that could affect compiled output.
- Phase 2, before marking verification complete — run even if only non-Go files changed, to
  guard against pre-existing failures being introduced into the PR.

**Pipeline step served:** Phase 2 (verify).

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
golangci-lint run ./...
```

---

## 4. `qa-rust`

**When to invoke**

- Phase 2, whenever the project's primary language is Rust and the task modifies `.rs` files,
  `Cargo.toml`, or `Cargo.lock`.
- Phase 2, to confirm no clippy warnings were introduced before marking verification complete.

**Pipeline step served:** Phase 2 (verify).

**What it provides**

Commands and flags for `cargo test`, `cargo clippy`, `cargo fmt --check`, and `cargo audit`.
Includes guidance on feature-flag selection, workspace-level vs crate-level test runs, and
interpreting clippy lint levels (`warn` vs `deny`).

**Example invocation pattern**

```
use_skill("qa-rust")
# Run the full Rust verification suite:
cargo test --all-features
cargo clippy --all-targets --all-features -- -D warnings
cargo fmt --all -- --check
```

---

## 5. `qa-python`

**When to invoke**

- Phase 2, whenever the project's primary language is Python and the task modifies `.py` files,
  `pyproject.toml`, `setup.cfg`, or `requirements*.txt`.
- Phase 2, to confirm no type errors or lint violations were introduced before marking
  verification complete.

**Pipeline step served:** Phase 2 (verify).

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
black --check .
```

---

## 6. `release-prepare`

**When to invoke**

- After the final task in a workstream is complete and a release needs to be prepared.
- When the user asks to determine the next semantic version, draft a changelog, or update
  version references in `pyproject.toml`, `Cargo.toml`, `package.json`, etc.

**Pipeline step served:** Post-task (after the last task in a release milestone).

**What it provides**

A step-by-step workflow for deciding the next version (major / minor / patch), generating a
`CHANGELOG.md` entry from conventional commits since the last tag, and bumping version strings
across the project's manifest files.

**Example invocation pattern**

```
use_skill("release-prepare")
# After confirming all tasks complete, prepare the next release:
# 1. Inspect commits since last tag to decide version bump
git log v1.8.0..HEAD --oneline
# 2. Follow release-prepare to draft CHANGELOG.md and bump version files
```

---

## 7. `release-publish`

**When to invoke**

- After `release-prepare` is done and the version bump and changelog are committed.
- When the user explicitly requests to cut a tag, push it, and trigger the release pipeline.

**Pipeline step served:** Post-task (after `release-prepare` completes).

**What it provides**

Guidance for creating and pushing an annotated Git tag, triggering CI/CD release workflows,
publishing to package registries (PyPI, crates.io, npm), and verifying that artefacts are
correctly attached to the GitHub release.

**Example invocation pattern**

```
use_skill("release-publish")
# Tag and push the prepared release:
git tag -a v1.9.0 -m "Release v1.9.0"
git push origin v1.9.0
# Then follow release-publish to upload artefacts and publish to registries
```

---

## Selecting the Right Companion

Use this decision tree to pick the correct skill for a given situation:

1. **Need to manage branches or resolve Git conflicts?** → `git-workflows`
2. **Need to open a PR or interact with GitHub from the CLI?** → `github-cli`
3. **Running tests / lint on a Go project?** → `qa-go`
4. **Running tests / lint on a Rust project?** → `qa-rust`
5. **Running tests / lint on a Python project?** → `qa-python`
6. **Preparing a changelog and version bump for a new release?** → `release-prepare`
7. **Publishing a tagged release to a registry or GitHub Releases?** → `release-publish`

When in doubt, check the project's `Makefile`, `package.json`, or `pyproject.toml` to identify
the primary toolchain, then select the matching `qa-*` skill.
