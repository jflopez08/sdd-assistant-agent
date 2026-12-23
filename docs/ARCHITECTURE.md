# Architecture Overview — SDD Workflow Skills

This document describes the full repository structure, skill inventory, agent persona inventory,
workflow diagrams, and governance references for the **SDD Workflow Skills** project
(`sdd-workflower-agent`).

---

## Overview

**SDD Workflow Skills** is a curated collection of Bob skills that implement the complete
spec-driven development (SDD) lifecycle — from project initialization and phase management,
through structured task execution, quality assurance, and automated release publishing.

The repository ships **20 skills** and **13 agent personas**. Skills provide natural-language
instructions that Bob follows when a user triggers them. Agent personas are headless subagents
that skills delegate to via `spawn_subagent` for parallel, isolated workloads (e.g., running
QA checks concurrently, snapshotting phase artifacts).

### Key design principles

- **Spec-driven**: All project work is governed by documents in `specs/` (`plan.md`, `tasks.md`,
  `validation.md`, `requirements.md`, `constitution.md`). Work is never started outside the
  task list.
- **Phase cadence**: Work is organized into numbered phases. Each phase ends with a snapshot
  into `specs/phases/phase-XX/` before root documents are rotated.
- **Skill-per-command**: Each Bob skill owns one well-bounded workflow (e.g., `task-implement`,
  `release-publish`). Skills compose by calling each other sequentially; they do not share state.
- **Persona delegation**: Long-running or parallel subtasks are delegated to agent personas via
  `spawn_subagent`. Personas are read-only or write-only by contract and return structured JSON.
- **Conventional commits + PR-per-task**: Every completed task lands on a feature branch,
  opens a PR, and is merged via rebase. Branch name convention: `feature/<task-id-lowercase>`.
- **Template conformance**: All skills align with `templates/skills/` (adapted to the flat
  `skills/<name>/` layout), including `## ⚠️ Mandatory Rules` (`ask_followup_question` plus bold
  mandatory `spawn_subagent` offload when `uses_subagents: true`), `## Subagent Delegation` when
  delegating, and `## Contents` TOCs in `references/*.md` — enforced by `scripts/validate-skill.sh`
  (Checks 1–13).

---

## Directory Layout

```text
sdd-workflower-agent/
├── README.md                        # Human overview and quick-reference skill table
├── CONTRIBUTING.md                  # Version policy and release checklist
├── VERSION                          # Single source of truth for the current version (e.g. "1.24.0")
├── CHANGELOG.md                     # Keep a Changelog format; updated on every release
│
├── modes/                           # Custom Bob mode definitions
│   └── sdd-workflower.yaml          # SDD Workflower orchestrator mode
│
├── rules/                           # Reusable rule files (installed to ~/.bob/rules-sdd-workflower/)
│   ├── 01-critical.md               # Mandatory constraints (C-00 … C-19) — loaded first
│   ├── 02-code-style.md             # Coding conventions (S-01 … S-33)
│   ├── 03-testing.md                # Testing standards (T-01 … T-15)
│   └── 04-documentation.md          # Documentation standards (D-01 … D-26) — loaded last
│
├── skills/                          # All 20 Bob skill directories
│   ├── sdd-docs/
│   ├── sdd-plan-next-phase/
│   ├── sdd-populate-tasks/
│   ├── sdd-rotate-phase/
│   ├── sdd-status/
│   ├── sdd-validate/
│   ├── task-implement/
│   ├── task-verify/
│   ├── task-commit/
│   ├── task-merge/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── git-workflows/
│   ├── github-cli/
│   ├── go-qa/
│   ├── python-qa/
│   ├── rust-qa/
│   ├── quick-commit/
│   ├── subagent-creator/
│   └── skill-creator/
│
├── templates/                       # Canonical authoring templates
│   ├── skills/                      # Skill templates (SKILL.core.md, SKILL.specialized.md, SKILL.md, references/)
│   └── modes/                       # Mode definition templates
│
├── agent_personas/                  # 13 headless subagent persona Markdown files
│   ├── gh-workflows-runner.md
│   ├── git-workflows-runner.md
│   ├── qa-runner-go.md
│   ├── qa-runner-python.md
│   ├── qa-runner-rust.md
│   ├── quick-commit-agent.md
│   ├── release-changelog-validator.md
│   ├── release-preflight-clean-tree.md
│   ├── release-preflight-tag-check.md
│   ├── release-preflight-test-suite.md
│   ├── release-qa-reviewer.md
│   ├── sdd-snapshot-agent.md
│   └── sdd-status-analyzer.md
│
├── docs/                            # User-facing reference documentation
│   ├── INSTALL.md
│   └── ARCHITECTURE.md              # This file
│
├── specs/                           # SDD specification documents (normative)
│   ├── requirements.md
│   ├── plan.md
│   ├── tasks.md
│   ├── validation.md
│   ├── constitution.md
│   ├── decisions.md
│   ├── risk-register.md
│   ├── spec-index.md
│   └── phases/                      # Phase snapshots (phase-01/ … phase-29/)
│
├── scripts/                         # Release automation and CI helpers
│   ├── release.sh
│   ├── ci-lint.sh
│   ├── ci-release.sh
│   ├── ci-test.sh
│   ├── ci-validate.sh
│   ├── ci-validate-openers.sh       # Canonical subagent opener validation (T28-09)
│   ├── ci-validate-personas.sh      # Agent persona parity, Bob schema & skill-group validation (T30-10)
│   ├── cleanup.sh
│   ├── sync-skill-versions.sh
│   ├── test-sync-skill-versions.sh
│   ├── validate-changelog.sh
│   ├── validate-skill.sh
│   ├── grade-skill-evals.py
│   ├── validate_agent.py            # Official Bob custom-agent schema validator (parity with subagent-creator)
│   ├── eval-viewer/                 # Shared eval result viewer
│   └── tests/                       # Script unit tests (incl. test_validate_agent.py) and fixtures
│
├── install.sh                       # End-user installer (macOS / Linux)
├── install.ps1                      # End-user installer (Windows)
└── .github/
    └── workflows/                   # CI/CD pipelines (lint, validate, release)
        ├── agent-persona-lint.yml   # Agent persona parity, Bob schema & unit test CI (T30-11)
        ├── release.yml
        ├── skill-eval.yml
        └── skill-lint.yml
```

### Installer Destinations

When you run `install.sh` (macOS/Linux) or `install.ps1` (Windows), assets are copied to:

| Type   | Default path                              |
|--------|-------------------------------------------|
| Skills | `~/.bob/skills/`                          |
| Agents | `~/.bob/agents/`                          |
| Rules  | `~/.bob/rules-sdd-workflower/`            |
| Mode   | `~/.bob/settings/custom_modes.yaml`       |

The mode entry is merged into `custom_modes.yaml` (existing entry replaced; backup created
before modification). See [`docs/INSTALL.md`](INSTALL.md) for flags and override variables.

---

## Skill Inventory

All 20 skills follow the schema defined in [`specs/constitution.md §1.1`](../specs/constitution.md)
and the canonical authoring templates in `templates/skills/` (adapted to the flat
`skills/<name>/` layout): each `SKILL.md` stays ≤ 500 lines and includes `## ⚠️ Mandatory Rules`
(`ask_followup_question` and, when `uses_subagents: true`, bold `spawn_subagent` offload plus
`## Subagent Delegation`), while every `references/*.md` file carries a `## Contents` TOC.
Each skill lives under `skills/<dir-name>/SKILL.md`.

### Core SDD Cycle — Documentation & Phase Management

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `sdd-docs` | SDD Docs | "set up SDD docs", "create plan.md", "initialize spec-driven workspace" | Bootstrap `specs/` with all five core documents (requirements, plan, tasks, validation, constitution) and optional governance docs. |
| `sdd-plan-next-phase` | SDD Plan Next Phase | "plan the next phase", "draft phase N+1 in plan.md", "next phase planning" | Guided workflow for drafting the next phase section in `specs/plan.md` based on current phase exit status. |
| `sdd-populate-tasks` | SDD Populate Tasks | "populate tasks from plan", "generate tasks.md from plan", "break down phase into tasks" | Translates a completed `plan.md` phase section into a fully populated `specs/tasks.md` with dependency chains and verification blocks. |
| `sdd-rotate-phase` | Rotate Phase (SDD) | "/sdd-rotate-phase", "rotate phase", "snapshot phase and start next phase" | Completes the current phase, snapshots `specs/` artifacts into `specs/phases/phase-XX/`, and prepares the workspace for the next phase. |
| `sdd-status` | Status (SDD) | "/sdd-status", "commit my SDD progress", "checkpoint the current work" | Updates project status, syncs SDD documentation, and commits progress in a spec-driven development project. |
| `sdd-validate` | SDD Validate | "sdd-validate", "validate my SDD docs", "check specs/ folder structure", "spec compliance check" | Validates all SDD documents in `specs/` against `constitution.md` and reports gaps, missing sections, and policy violations. |

### Core SDD Cycle — Task Execution

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `task-implement` | Task Implement | "implement T-01", "work on this task from tasks.md", "start the next task" | Implements a task from `tasks.md` by reading its definition, checking dependencies, and executing steps methodically. |
| `task-verify` | Task Verify | "verify T-01", "run tests for task", "validate my implementation" | Runs the task's Verification block and the full test suite to confirm correctness and no regressions. |
| `task-commit` | Task Commit | "commit the task", "push and open a PR", "create a pull request for T-01" | Stages, commits, pushes, and opens a PR for a completed and verified task. |
| `task-merge` | Task Merge | "merge the PR", "review and merge", "approve and merge T-01" | Reviews a feature branch PR across five quality dimensions and merges it into `main` via rebase. |

> **Note:** For the full end-to-end task pipeline (implement → verify → confirm → commit + PR), use the `sdd-workflower` mode (`modes/sdd-workflower.yaml`). See DEC-043.

### Core SDD Cycle — Release

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `release-prepare` | Release Prepare | "prepare a release", "draft release notes", "what should the next version be" | Analyzes git history since the last tag, proposes the next version bump, and drafts `release-notes/RELEASE_NOTES.md`. |
| `release-publish` | Release Publish | "/release-publish v1.9.0", "cut the release", "tag and publish" | Executes the full release pipeline: git tag, build, package, GitHub release, and changelog update. |

> **Note:** For the full end-to-end release pipeline (prepare → review pause → publish), use the `sdd-workflower` mode (`modes/sdd-workflower.yaml`). See DEC-043.

### Complementary — Version Control

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `git-workflows` | Git Workflows | "create a branch", "rebase", "resolve merge conflict", "squash commits" | Guides Git operations with safe defaults, covering branching, commits, rebasing, and conflict resolution. |
| `github-cli` | GitHub CLI | "list GitHub issues", "create a PR", "trigger workflow" | GitHub CLI (`gh`) reference for repositories, PRs, issues, Actions, and releases. |
| `quick-commit` | Quick Commit | "/quick-commit", "quick commit these changes", "commit and push without a PR" | Stages miscellaneous changes, writes a conventional commit message, and pushes on any branch. |

### Complementary — Language QA

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `go-qa` | Go QA | "write a Go test", "set up golangci-lint", "Go coverage" | Comprehensive Go QA: `go test`, `golangci-lint`, `gofmt`, table-driven tests, and benchmarks. |
| `python-qa` | Python QA | "write a pytest test", "set up ruff", "configure mypy", "Python coverage" | Comprehensive Python QA: `pytest`, `ruff`, `mypy`/`pyright`, parametrized fixtures, and coverage. |
| `rust-qa` | Rust QA | "write a Rust test", "run clippy", "add criterion benchmarks", "Rust coverage" | Comprehensive Rust QA: `cargo test`, `clippy`, `rustfmt`, `criterion` benchmarks, and unsafe detection. |

### Complementary — Authoring

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `subagent-creator` | Subagent Creator | "create an agent persona", "design a persona" | Guided workflow for designing and deploying Bob agent personas (`~/.bob/agents/`). |
| `skill-creator` | Skill Creator | "create a skill", "run evals on my skill" | Create, modify, evaluate, and optimize Bob skills. |

---

## Agent Persona Inventory

Agent personas are headless custom-agent Markdown files (`.md`) located in `agent_personas/`.
Each is spawned via `spawn_subagent` by its owning skill. Personas are contract-bound: they
either read or write, never both, and always return a structured JSON result.

Each persona conforms to the official IBM Bob custom-agent Markdown schema (replacing legacy
`tools:` frontmatter):

- **Frontmatter fields (all optional):** `name`, `description`, `groups`, `modelTier`,
  `maxTurns`, `allowTools`, and `denyTools`.
- **`groups:` (10 valid tool groups):** `read`, `edit`, `execute`, `mcp`, `skill`, `workflow`,
  `todo`, `subtask`, `subagent`, and `mode`.
- **List formatting:** `groups`, `allowTools`, and `denyTools` must use multi-line YAML block
  lists (one `- item` per line); inline YAML arrays (e.g. `groups: [read]`) are rejected because
  Bob ignores them at runtime.
- **Skill access contract:** Personas that invoke skills must declare `skill` in `groups:` and
  include explicit `use_skill(...)` guidance in the prompt body.
- **Prompt ending (`DEC-P30-01`):** Each persona ends with `## Output Constraints` as its final
  section heading (preserving the structured output contract in Bob's `Settings → Agents` editor).

Schema compliance, `scripts/validate_agent.py` ↔ `skills/subagent-creator/scripts/validate_agent.py`
parity, and `use_skill()` ↔ `skill` group consistency are enforced by
`scripts/ci-validate-personas.sh` (unit-tested in `scripts/tests/test_validate_agent.py`) and
`.github/workflows/agent-persona-lint.yml`.

| Persona File (without extension) | Display Name | Owning Skill | Delegation Role |
|---|---|---|---|
| `gh-workflows-runner` | gh-workflows-runner | `git-workflows` | Queries a GitHub repository via `gh` CLI and returns a structured report on open PRs, failing workflows, issue backlog health, and release readiness. |
| `git-workflows-runner` | git-workflows-runner | `git-workflows` | Runs local Git checks and lint scripts against a local repository and returns a structured report. |
| `qa-runner-go` | qa-runner-go | `go-qa` | Runs Go unit tests, linting, and formatting checks against a target module and returns a structured QA report. |
| `qa-runner-python` | qa-runner-python | `python-qa` | Runs Python unit tests, ruff linting, mypy type checks, and format checks against a target project and returns a structured QA report. |
| `qa-runner-rust` | qa-runner-rust | `rust-qa` | Runs Rust unit tests, clippy, rustfmt, and unsafe detection against a target workspace and returns a structured QA report. |
| `quick-commit-agent` | quick-commit-agent | `quick-commit` | Generates a conventional commit message, validates it with `validate_commit.py`, then commits and pushes to the target branch. |
| `release-changelog-validator` | release-changelog-validator | `release-prepare` | Reads `RELEASE_NOTES.md` against `references/changelog-format.md` and returns a structured pass/fail report with line-level errors. |
| `release-preflight-clean-tree` | release-preflight-clean-tree | `release-prepare` | Pre-release preflight: runs `git status --short` and reports whether the working tree is clean before tagging. |
| `release-preflight-tag-check` | release-preflight-tag-check | `release-prepare` | Pre-release preflight: checks whether the target git tag already exists before tagging. |
| `release-preflight-test-suite` | release-preflight-test-suite | `release-prepare` | Pre-release preflight: runs `scripts/ci-test.sh` (or `go test ./...` as fallback) and reports pass/fail before tagging. |
| `release-qa-reviewer` | release-qa-reviewer | `release-prepare` | Post-publish QA specialist: verifies git tag reachability, GitHub release visibility, CHANGELOG head entry, and install script version references. |
| `sdd-snapshot-agent` | sdd-snapshot-agent | `sdd-rotate-phase` | Write-only: creates `specs/phases/phase-XX/` and writes frozen snapshot files (plan, tasks, validation, notes) from content passed inline. |
| `sdd-status-analyzer` | sdd-status-analyzer | `sdd-status` | Read-only: reads `specs/tasks.md`, analyzes task checkboxes by workstream, and returns structured status summaries with task counts and next steps. |

---

## Workflow Diagrams

### Task Execution Pipeline

The `sdd-workflower` mode orchestrates the full task execution pipeline end-to-end.

```
User: "run task T25-34"
         │
         ▼
  ┌─────────────────┐
  │  Phase 0        │  git checkout main → git pull
  │  Create Branch  │  git checkout -b feature/t25-34
  └────────┬────────┘
           │
           ▼
  ┌─────────────────┐
  │  Phase 1        │  Read tasks.md → check dependencies
  │  Implement      │  Execute task steps
  │                 │  Run task verification commands
  │                 │  Mark task [x] in tasks.md
  └────────┬────────┘
           │
           ▼
  ┌─────────────────┐
  │  Phase 2        │  Confirm expected files exist
  │  Verify         │  Re-run verification block
  │                 │  Run full test suite
  │                 │  (parallel subagents if independent suites)
  └────────┬────────┘
           │
           ▼
  ┌─────────────────┐
  │  ⏸ Pause        │  Present diff summary + proposed commit message
  │  Confirmation   │  Wait for explicit user approval
  └────────┬────────┘
           │
           ▼
  ┌─────────────────┐
  │  Phase 3        │  git add → git commit → git push
  │  Commit + PR    │  gh pr create (or gh CLI command)
  └─────────────────┘
```

### Release Pipeline (orchestrated by `sdd-workflower` mode)

```
User: "do the full release" (via `sdd-workflower` mode)
         │
         ▼
  ┌──────────────────────────────────────────────┐
  │  Pre-release preflight (parallel subagents)  │
  │                                              │
  │  ┌──────────────────────────┐                │
  │  │  release-preflight-      │ git status     │
  │  │  clean-tree              │ → clean? yes   │
  │  └──────────────────────────┘                │
  │                                              │
  │  ┌──────────────────────────┐                │
  │  │  release-preflight-      │ git tag list   │
  │  │  tag-check               │ → tag free?    │
  │  └──────────────────────────┘                │
  │                                              │
  │  ┌──────────────────────────┐                │
  │  │  release-preflight-      │ ci-test.sh     │
  │  │  test-suite              │ → tests pass?  │
  │  └──────────────────────────┘                │
  └─────────────────┬────────────────────────────┘
                    │  All three must pass
                    ▼
  ┌─────────────────────┐
  │  release-prepare    │  git log since last tag
  │                     │  Propose version bump (semver)
  │                     │  Draft RELEASE_NOTES.md
  │                     │  Spawn: release-changelog-validator (parallel)
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  ⏸ Review Pause     │  Present release notes to user
  │                     │  Wait for explicit approval
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  release-publish    │  git tag vX.Y.Z → git push --tags
  │                     │  gh release create
  │                     │  Update CHANGELOG.md
  │                     │  Spawn: release-qa-reviewer (parallel)
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  Post-publish QA    │  Verify: tag reachable, release visible,
  │  (release-qa-       │  CHANGELOG head entry, install scripts updated
  │   reviewer)         │
  └─────────────────────┘
```

### SDD Phase Rotation Pipeline (`sdd-rotate-phase`)

```
User: "/sdd-rotate-phase"
         │
         ▼
  ┌─────────────────────┐
  │  Validate current   │  sdd-validate: check specs/ against constitution.md
  │  phase exit         │  All validation gates must pass
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  Snapshot phase     │  Spawn: sdd-snapshot-agent
  │                     │  Creates specs/phases/phase-XX/
  │                     │  Writes: plan.md, tasks.md, validation.md, notes.md
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  Rotate root docs   │  Clear tasks.md completed entries
  │                     │  Update plan.md phase status → ✅ Complete
  │                     │  Increment phase counter
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  Commit snapshot    │  git add → git commit (conventional)
  │                     │  git push → open PR
  └─────────────────────┘
```

### QA Check Pipeline (Language Skills: `go-qa`, `python-qa`, `rust-qa`)

```
User: "run all Go checks"
         │
         ▼
  ┌───────────────────────────────────────┐
  │  Spawn parallel subagents             │
  │                                       │
  │  ┌─────────────────┐                  │
  │  │  qa-runner-go   │ scope: unit      │
  │  │  (subagent A)   │ → go test ./...  │
  │  └─────────────────┘                  │
  │                                       │
  │  ┌─────────────────┐                  │
  │  │  qa-runner-go   │ scope: lint      │
  │  │  (subagent B)   │ → golangci-lint  │
  │  └─────────────────┘                  │
  └───────────────┬───────────────────────┘
                  │  Collect all results
                  ▼
  ┌─────────────────────┐
  │  Synthesize report  │  Merge structured JSON from each subagent
  │                     │  Fail-fast if any subagent exits non-zero
  │                     │  Return unified QA report to user
  └─────────────────────┘
```

---

## Skill Interactions

The following summarizes how skills call each other and delegate to personas:

| Orchestrating Skill / Mode | Calls / Delegates To | When |
|---|---|---|
| `sdd-workflower` mode | `task-implement`, `task-verify`, `task-commit` | Full task pipeline (Phase 1, 2, 3) |
| `sdd-workflower` mode | `release-prepare`, `release-publish` | Full release pipeline |
| `release-prepare` | `release-preflight-clean-tree`, `release-preflight-tag-check`, `release-preflight-test-suite` (personas, parallel) | Pre-release preflight checks before drafting notes |
| `release-prepare` | `release-changelog-validator` (persona) | Validate RELEASE_NOTES.md format |
| `release-publish` | `release-qa-reviewer` (persona) | Post-publish QA check |
| `sdd-rotate-phase` | `sdd-validate`, `sdd-snapshot-agent` (persona) | Phase exit validation + snapshot |
| `sdd-status` | `sdd-status-analyzer` (persona) | Parse tasks.md for progress summary |
| `go-qa` | `qa-runner-go` (persona) | Parallel unit/lint subagents |
| `python-qa` | `qa-runner-python` (persona) | Parallel unit/lint/types subagents |
| `rust-qa` | `qa-runner-rust` (persona) | Parallel unit/clippy subagents |
| `git-workflows` | `git-workflows-runner` (persona) | Local git-check delegate |
| `git-workflows` | `gh-workflows-runner` (persona) | Remote GitHub-operations delegate |
| `quick-commit` | `quick-commit-agent` (persona) | Commit-message generation + push |

---

## Governance References

The following normative documents govern the conventions enforced by these skills:

| Document | Location | What It Governs |
|---|---|---|
| Constitution | [`specs/constitution.md`](../specs/constitution.md) | Overarching project principles, managed directories, and policy constraints |
| Requirements | [`specs/requirements.md`](../specs/requirements.md) | Functional and non-functional requirements for the skill collection |
| Decision Register | [`specs/decisions.md`](../specs/decisions.md) | Architectural decisions (DEC-001 onwards) with rationale and alternatives |
| Risk Register | [`specs/risk-register.md`](../specs/risk-register.md) | Known risks and mitigations |
| Validation | [`specs/validation.md`](../specs/validation.md) | Per-phase acceptance gates and verification commands |
| Roadmap | [`specs/plan.md`](../specs/plan.md) | Multi-phase roadmap with status, version ranges, and phase dependencies |

### Rule Files

Rule files live in `rules/` and are installed to `~/.bob/rules-sdd-workflower/` by the installer.
They use a zero-padded two-digit numeric prefix that determines load order: lower prefix = higher
precedence. Files are processed in ascending prefix order (`01` before `02`, and so on).
See [`specs/constitution.md §2.5`](../specs/constitution.md) for the full naming convention,
insertion procedure, and renumbering policy.

| Load Order | File | Rule Set | Rule IDs |
|---|---|---|---|
| 1 (first) | [`rules/01-critical.md`](../rules/01-critical.md) | Mandatory constraints | C-00 … C-19 |
| 2 | [`rules/02-code-style.md`](../rules/02-code-style.md) | Coding conventions | S-01 … S-33 |
| 3 | [`rules/03-testing.md`](../rules/03-testing.md) | Testing standards | T-01 … T-15 |
| 4 (last) | [`rules/04-documentation.md`](../rules/04-documentation.md) | Documentation standards | D-01 … D-26 |
