# Companion Skills

> **Purpose:** This document catalogues the skills that the `task-commit` pipeline may invoke,
> when to invoke each, which pipeline step it serves, and example invocation patterns.
> Companion skills are never mandatory — invoke them when the pipeline step explicitly needs
> their specialised knowledge or when the user requests it.

---

## Contents

- [Overview](#overview)
- [`git-workflows`](#git-workflows)
- [`github-cli`](#github-cli)
- [`qa-go` / `go-qa`](#qa-go--go-qa)
- [`qa-rust` / `rust-qa`](#qa-rust--rust-qa)
- [`qa-python` / `python-qa`](#qa-python--python-qa)
- [`release-prepare`](#release-prepare)
- [`release-publish`](#release-publish)
- [See Also](#see-also)

---

## Overview

| Skill | Pipeline Step | Invoke When |
|---|---|---|
| `git-workflows` | Phase 0 (branch), Phase 3 (commit/push) | Git branch, commit, rebase, or push operations need guidance |
| `github-cli` | Phase 3 (PR creation) | Opening a PR via `gh` CLI or using advanced PR options |
| `qa-go` / `go-qa` | Phase 2 (verify) | Project is Go — running `go test`, `go vet`, or `golangci-lint` |
| `qa-rust` / `rust-qa` | Phase 2 (verify) | Project is Rust — running `cargo test`, `clippy`, or `rustfmt` |
| `qa-python` / `python-qa` | Phase 2 (verify) | Project is Python — running `pytest`, `ruff`, or `mypy` |
| `release-prepare` | Post-commit | Task completes a workstream and a version bump is warranted |
| `release-publish` | Post-commit | Release notes exist and the version tag is ready to be cut |

---

## `git-workflows`

**Skill name:** `git-workflows`
**Upstream file:** [`git-workflows/SKILL.md`](../../git-workflows/SKILL.md)

**When to invoke:**
- Phase 0: Creating or checking out the feature branch, especially when divergence from `main`
  is detected or a rebase is required before branching.
- Phase 3: Resolving a non-fast-forward push rejection, performing an interactive rebase to
  clean commit history, or recovering from a detached HEAD state.
- Any time the pipeline encounters an unexpected Git error (merge conflict, lost stash,
  diverged history).

**Pipeline step served:** Phase 0 (branch creation), Phase 3 (commit, push, cleanup)

**Example invocation patterns:**
```
# Creating and checking out a feature branch
"Create and checkout feature/t16-03 from main"

# Rebasing before push
"Rebase feature/t16-03 onto origin/main"

# Resolving a push rejection
"Push was rejected as non-fast-forward — how do I resolve this safely?"
```

**Reference files:** [`reference/branching.md`](../../git-workflows/reference/branching.md),
[`reference/commits.md`](../../git-workflows/reference/commits.md),
[`reference/troubleshooting.md`](../../git-workflows/reference/troubleshooting.md)

---

## `github-cli`

**Skill name:** `github-cli`
**Upstream file:** available as a global Bob skill (`~/.bob/skills/github-cli/SKILL.md`)

**When to invoke:**
- Phase 3: When `create_pull_request` (Bob tool) is unavailable and the PR must be opened
  via the `gh` CLI.
- Phase 3: When additional PR options are required — requesting reviewers, adding labels,
  setting a milestone, converting to draft, or targeting a non-default base branch.
- Any time a GitHub repository operation (issue management, release, workflow trigger) is
  needed beyond what the built-in Bob tools support.

**Pipeline step served:** Phase 3 (PR creation, advanced PR options)

**Example invocation patterns:**
```bash
# Open a PR using gh when create_pull_request is unavailable
gh pr create \
  --head feature/t16-03 \
  --base main \
  --title "docs(task-commit): add companion-skills reference" \
  --body "$(cat pr-body.md)"

# Add a reviewer after the PR is created
gh pr edit <PR-NUMBER> --add-reviewer octocat

# Convert to draft
gh pr ready <PR-NUMBER> --undo
```

> **See also:** [`pr-creation-guide.md`](./pr-creation-guide.md) for the primary `create_pull_request`
> path and the `gh pr create` fallback template.

---

## `qa-go` / `go-qa`

**Skill name:** `go-qa` (also referenced as `qa-go` in task specs)
**Upstream file:** [`go-qa/SKILL.md`](../../go-qa/SKILL.md)

**When to invoke:**
- Phase 2: The project under test is written in Go and the task's Verification block includes
  `go test`, `go vet`, `golangci-lint`, or `gofmt` commands.
- Phase 2: Writing or reviewing table-driven tests, adding benchmarks, or configuring
  `golangci-lint` as part of the task's acceptance criteria.
- Any time a Go quality gate (coverage threshold, race detection, linting) must be interpreted
  or set up.

**Pipeline step served:** Phase 2 (verify — run test suite)

**Example invocation patterns:**
```bash
# Run the full Go test suite with race detection
go test -race ./...

# Run vet
go vet ./...

# Run golangci-lint
golangci-lint run ./...

# Check formatting
gofmt -l .
```

**Reference files:** [`go-qa/references/testing-patterns.md`](../../go-qa/references/testing-patterns.md),
[`go-qa/references/linting-config.md`](../../go-qa/references/linting-config.md)

---

## `qa-rust` / `rust-qa`

**Skill name:** `rust-qa` (also referenced as `qa-rust` in task specs)
**Upstream file:** [`rust-qa/SKILL.md`](../../rust-qa/SKILL.md)

**When to invoke:**
- Phase 2: The project under test is written in Rust and the task's Verification block includes
  `cargo test`, `cargo clippy`, or `rustfmt` commands.
- Phase 2: Adding criterion benchmarks, property-based tests (proptest), or interpreting
  clippy warnings as part of acceptance criteria.
- Any time a Rust quality gate (unsafe code review, coverage, lint deny list) must be
  interpreted or configured.

**Pipeline step served:** Phase 2 (verify — run test suite)

**Example invocation patterns:**
```bash
# Run the full Rust test suite
cargo test

# Run clippy with strict settings
cargo clippy -- -D warnings

# Check formatting
cargo fmt --check

# Run benchmarks
cargo bench
```

**Reference files:** [`rust-qa/references/testing-patterns.md`](../../rust-qa/references/testing-patterns.md),
[`rust-qa/references/linting-config.md`](../../rust-qa/references/linting-config.md)

---

## `qa-python` / `python-qa`

**Skill name:** `python-qa` (also referenced as `qa-python` in task specs)
**Upstream file:** [`python-qa/SKILL.md`](../../python-qa/SKILL.md)

**When to invoke:**
- Phase 2: The project under test is written in Python and the task's Verification block
  includes `pytest`, `ruff`, `mypy`, or `pyright` commands.
- Phase 2: Writing parametrized tests, adding fixtures, or interpreting type-checking errors
  as part of acceptance criteria.
- Any time a Python quality gate (coverage threshold, type errors, lint violations) must be
  interpreted or set up.

**Pipeline step served:** Phase 2 (verify — run test suite)

**Example invocation patterns:**
```bash
# Run the full Python test suite with coverage
pytest --cov=src --cov-report=term-missing

# Run ruff linting
ruff check .

# Run mypy type checking
mypy src/

# Run all checks in one pass
ruff check . && mypy src/ && pytest
```

**Reference files:** [`python-qa/references/testing-patterns.md`](../../python-qa/references/testing-patterns.md),
[`python-qa/references/linting-config.md`](../../python-qa/references/linting-config.md)

---

## `release-prepare`

**Skill name:** `release-prepare`
**Upstream file:** [`release-prepare/SKILL.md`](../../release-prepare/SKILL.md)

**When to invoke:**
- Post-commit: The committed task completes the final workstream of a phase and a version bump
  is required before cutting a tag.
- Post-commit: The user says "prepare a release", "what should the next version be?", or "draft
  release notes" immediately after a `task-commit` run.
- Any time the changelog (`CHANGELOG.md`) needs to be updated with accumulated work since the
  last tag.

**Pipeline step served:** Post-Phase 3 (after commit and PR are complete)

**Example invocation patterns:**
```
"Prepare a release — we just finished Phase 16"
"What should the next version be after these task-commit changes?"
"Draft release notes for everything since v1.15.0"
```

> **Dependency:** `release-prepare` must run before `release-publish`. It produces
> `release-notes/RELEASE_NOTES.md` which `release-publish` consumes.

---

## `release-publish`

**Skill name:** `release-publish`
**Upstream file:** [`release-publish/SKILL.md`](../../release-publish/SKILL.md)

**When to invoke:**
- Post-commit: `release-notes/RELEASE_NOTES.md` already exists (produced by `release-prepare`)
  and the user wants to cut the version tag, build binaries, and publish the GitHub release.
- Post-commit: The user says "cut the release", "tag and publish", or "run the release
  pipeline for vX.Y.Z".

**Pipeline step served:** Post-Phase 3 (after commit, PR, and `release-prepare` are complete)

**Example invocation patterns:**
```
"/release-publish v1.16.0"
"Cut the release for v1.16.0"
"Tag and publish — release notes are ready"
```

> **Prerequisite:** `release-notes/RELEASE_NOTES.md` must exist. If it does not, invoke
> `release-prepare` first.

---

## See Also

- [`commit-message-guide.md`](./commit-message-guide.md) — commit format rules used in Phase 3
- [`pr-creation-guide.md`](./pr-creation-guide.md) — PR body structure and `gh pr create` fallback
- [`task-commit/SKILL.md`](../SKILL.md) — full `task-commit` pipeline reference
