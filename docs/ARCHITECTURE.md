# Architecture Overview — SDD Workflow Skills

This document describes the full repository structure, skill inventory, agent persona inventory,
workflow diagrams, and governance references for the **SDD Workflow Skills** project
(`sdd-workflower-agent`).

---

## Overview

**SDD Workflow Skills** is a curated collection of Bob skills that implement the complete
spec-driven development (SDD) lifecycle — from project initialization and phase management,
through structured task execution, quality assurance, and automated release publishing.

The repository ships **20 skills**, **15 agent personas**, and **1 consolidated rule file**
(`rules/sdd-rules.md`). Skills provide self-contained, subagent-free natural-language workflows
that Bob follows directly when triggered. Custom agents in `agent_personas/` remain independently
invocable (via `@agent:<name>` or modes) and can invoke skills via `use_skill` for focused,
isolated workloads (e.g., running QA checks or freezing phase artifacts).

### Key design principles

- **Spec-driven**: All project work is governed by living repo-wide documents in `specs/`
  (`constitution.md`, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`,
  `spec-index.md`) and permanent phase-scoped documents in `specs/phases/phase-<NN>/`
  (`plan.md`, `tasks.md`, `validation.md`, and `notes.md` at close). Work is never started
  outside the active phase task list.
- **Freeze-in-place phase cadence & ≤ 1,000-line cap**: Work is organized into numbered phases
  stored permanently under `specs/phases/phase-<NN>/`. Each phase ends by flipping status
  metadata (`Status: 🔵 Active` → `Status: 🔒 Frozen`) in place and writing a 7-section
  `notes.md` — no file moves or root trimming. For Phase 32+, `specs/phases/phase-<NN>/plan.md`
  and `tasks.md` must not exceed 1,000 lines (`wc -l <= 1000`), enforced by `scripts/ci-lint.sh`
  Pass 3.
- **Skill-per-command**: Each Bob skill owns one well-bounded workflow (e.g., `task-implement`,
  `release-publish`). Skills compose by calling each other sequentially; they do not share state.
- **Independently invocable custom agents**: Skills are subagent-free and execute inline.
  Custom agents in `agent_personas/` remain independently invocable via `@agent:<name>` or
  custom modes, and can invoke skills via `use_skill`. Personas are read-only or write-only by
  contract and return structured JSON.
- **Conventional commits — per-task PR or branch-per-phase**: Support both per-task branches
  (`feature/<task-id-lowercase>`) and branch-per-phase execution (`phase/<NN>-<slug>` or
  `feature/phase-<NN>`). Phase branches allow `--no-pr` intermediate task commits, configurable
  `--base <branch>`, `--strategy rebase|squash|merge` (`merge` or `squash` recommended for
  divergent multi-commit phase PRs), and Step 1.5 branch-name phase inference via
  `^(feature/)?phase[-/]?0*([0-9]+)`.
- **Six conflict-avoidance guardrails (`DEC-P33-03`)**: Concurrent phase branches prevent
  overlap via (1) disjoint file/module ownership planning, (2) pre-allocated phase numbers and
  phase-scoped IDs (`T<NN>-XX`, `V<NN>-XX`, `DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`), (3) deferral
  of shared root living-file edits (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`,
  `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until
  post-merge closeout, (4) two-stage `sdd-rotate-phase --stage phase-branch|post-merge`
  closeout, (5) periodic `<base-branch>` sync with `merge`/`squash` for divergent phase PRs,
  and (6) `git worktree` isolation for concurrent local phase checkouts.
- **Template conformance**: All skills align with `templates/skills/` (adapted to the flat
  `skills/<name>/` layout), including `## ⚠️ Mandatory Rules` (`ask_followup_question`),
  no delegation metadata or boilerplate companion files, and `## Contents` TOCs in
  `references/*.md` — enforced by `scripts/validate-skill.sh` (Checks 1–10).

---

## Directory Layout

```text
sdd-workflower-agent/
├── README.md                        # Human overview and quick-reference skill table
├── CONTRIBUTING.md                  # Version policy and release checklist
├── VERSION                          # Single source of truth for the current version (e.g. "1.25.0")
├── CHANGELOG.md                     # Keep a Changelog format; updated on every release
│
├── modes/                           # Custom Bob mode definitions
│   └── sdd-workflower.yaml          # SDD Workflower orchestrator mode
│
├── rules/                           # Consolidated rule file (installed to ~/.bob/rules-sdd-workflower/)
│   └── sdd-rules.md                 # Critical (C-00…C-19), Code Style (S-01…S-33), Testing (T-01…T-15), Docs/Process (D-01…D-23)
│
├── skills/                          # All 20 Bob skill directories
│   ├── sdd-constitution/
│   ├── sdd-requirements/
│   ├── sdd-plan/
│   ├── sdd-tasks/
│   ├── sdd-validation/
│   ├── sdd-governance/
│   ├── sdd-status/
│   ├── sdd-rotate-phase/
│   ├── task-implement/
│   ├── task-verify/
│   ├── task-merge/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── git-workflows/
│   ├── github-cli/
│   ├── qa-go/
│   ├── qa-python/
│   ├── qa-rust/
│   ├── subagent-creator/
│   └── skill-creator/
├── templates/                       # Canonical authoring templates
│   ├── skills/                      # Skill templates (SKILL.core.md, SKILL.specialized.md, SKILL.md, references/)
│   └── modes/                       # Mode definition templates
│
├── agent_personas/                  # 15 headless subagent persona Markdown files
│   ├── gh-workflows-runner.md
│   ├── git-workflows-runner.md
│   ├── qa-runner-go.md
│   ├── qa-runner-python.md
│   ├── qa-runner-rust.md
│   ├── release-changelog-validator.md
│   ├── release-preflight-clean-tree.md
│   ├── release-preflight-tag-check.md
│   ├── release-preflight-test-suite.md
│   ├── release-qa-reviewer.md
│   ├── sdd-phase-planner.md
│   ├── sdd-snapshot-agent.md
│   ├── sdd-spec-author.md
│   ├── sdd-spec-validator.md
│   └── sdd-status-analyzer.md
│
├── docs/                            # User-facing reference documentation
│   ├── INSTALL.md
│   └── ARCHITECTURE.md              # This file
│
├── specs/                           # SDD specification documents (normative)
│   ├── constitution.md              # living repo-wide policy
│   ├── requirements.md              # living repo-wide requirements
│   ├── plan.md                      # living roadmap overview & phase dependencies
│   ├── decisions.md                 # optional — append-only ADRs
│   ├── risk-register.md             # optional — risk tracking
│   ├── spec-index.md                # optional — capability traceability map
│   └── phases/                      # Permanent phase directories (phase-01/ … phase-32+/)
│       └── phase-<NN>/
│           ├── plan.md              # <= 1,000 lines for Phase 32+ (CI Pass 3)
│           ├── tasks.md             # <= 1,000 lines for Phase 32+ (CI Pass 3)
│           ├── validation.md
│           └── notes.md             # 7-section retrospective added at close
│
├── scripts/                         # Release automation and CI helpers
│   ├── release.sh
│   ├── ci-lint.sh                   # SKILL.md checks (Passes 1–2) + Phase 32+ <=1,000-line cap (Pass 3)
│   ├── ci-release.sh
│   ├── ci-test.sh
│   ├── ci-validate.sh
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
`skills/<name>/` layout): each `SKILL.md` is subagent-free, stays ≤ 500 lines, and includes
`## ⚠️ Mandatory Rules` (`ask_followup_question`), while every `references/*.md` file carries a
`## Contents` TOC. Each skill lives under `skills/<dir-name>/SKILL.md`.

### Core SDD Cycle — 8-Skill Lifecycle & Phase Management

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `sdd-constitution` | SDD Constitution | "create constitution.md", "amend the constitution", "validate constitution.md" | Create, update, and structurally validate `specs/constitution.md` with version history and §7/§8 approval guards. |
| `sdd-requirements` | SDD Requirements | "create specs/requirements.md", "validate requirements", "draft requirements.md" | Create, update, and validate `specs/requirements.md` (problem, users, measurable goals, non-goals, constraints, success criteria). |
| `sdd-plan` | SDD Plan | "plan the next phase", "create specs/plan.md", "draft phase N+1 plan" | Own the living `specs/plan.md` roadmap and permanent `specs/phases/phase-<NN>/plan.md` with a hard ≤ 1,000-line ceiling (absorbs `sdd-plan-next-phase`). |
| `sdd-tasks` | SDD Tasks | "populate tasks from plan", "update phase tasks", "reorder tasks by dependency" | Own permanent `specs/phases/phase-<NN>/tasks.md` with topological ordering, cycle detection, task records, and a hard ≤ 1,000-line ceiling (absorbs `sdd-populate-tasks`). |
| `sdd-validation` | SDD Validation | "create phase validation.md", "record gate evidence", "audit gate coverage" | Own permanent `specs/phases/phase-<NN>/validation.md` with EC/task gate mapping, pre-tag vs. release marking points, and evidence tracking. |
| `sdd-governance` | SDD Governance | "record an ADR", "add a risk", "register a spec", "validate governance docs" | Create, update, and validate `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`. |
| `sdd-status` | Status (SDD) | "/sdd-status", "audit the active phase specs", "check phase progress" | Read-only cross-document integrity auditor and progress reporter enforcing the ≤ 1,000-line cap (absorbs `sdd-validate`), plus opt-in gated `--sync` checkpoint mode. |
| `sdd-rotate-phase` | Rotate Phase (SDD) | "/sdd-rotate-phase", "freeze phase XX", "run post-merge closeout for phase 33" | Freeze completed `specs/phases/phase-<NN>/` artifacts in place (`Status: 🔒 Frozen`), write 7-section `notes.md`, update living records, and optionally scaffold `phase-<NN+1>/`. Supports Step 1.5 branch-name inference and `--stage phase-branch\|post-merge\|full`. |

### Core SDD Cycle — Task Execution

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `task-implement` | Task Implement | "implement T-01", "work on this task from tasks.md", "start the next task" | Implements a task from `specs/phases/phase-<NN>/tasks.md` by reading its definition, checking dependencies, and executing steps methodically. |
| `task-verify` | Task Verify | "verify T-01", "run tests for task", "validate my implementation" | Runs the task's Verification block and the full test suite to confirm correctness and no regressions. |
| `task-merge` | Task Merge | "merge the PR", "review and merge", "merge phase/33-consolidation with --strategy squash" | Reviews a task or phase PR across five quality dimensions (with phase-completion gate on phase branches) and merges into `<base-branch>` via `--strategy rebase\|squash\|merge`. |

> **Note:** Tracked task/phase commits and PRs (including `--no-pr` and `--base <branch>`) are handled by `git-workflows` (Workflow 1). For the full end-to-end task pipeline (implement → verify → confirm → commit + PR), use the `sdd-workflower` mode (`modes/sdd-workflower.yaml`). See DEC-043.

### Core SDD Cycle — Release

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `release-prepare` | Release Prepare | "prepare a release", "draft release notes", "what should the next version be" | Analyzes git history since the last tag, proposes the next version bump, and drafts `release-notes/RELEASE_NOTES.md`. |
| `release-publish` | Release Publish | "/release-publish v1.9.0", "cut the release", "tag and publish" | Executes the full release pipeline: git tag, build, package, GitHub release, and changelog update. |

> **Note:** For the full end-to-end release pipeline (prepare → review pause → publish), use the `sdd-workflower` mode (`modes/sdd-workflower.yaml`). See DEC-043.

### Complementary — Version Control

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `git-workflows` | Git Workflows | "commit and open a PR", "/quick-commit", "create a branch", "set up a git worktree", "rebase" | Unified Git workflow skill covering tracked task/phase commits & PRs (`--no-pr`, `--base`), ad-hoc `/quick-commit` pushes, branching, base sync, `git worktree`, and conflict resolution (absorbs former `task-commit` and `quick-commit`). |
| `github-cli` | GitHub CLI | "list GitHub issues", "create a PR", "trigger workflow" | GitHub CLI (`gh`) reference for repositories, PRs, issues, Actions, and releases. |

### Complementary — Language QA

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `qa-go` | Go QA | "write a Go test", "set up golangci-lint", "Go coverage" | Comprehensive Go QA: `go test`, `golangci-lint`, `gofmt`, table-driven tests, and benchmarks. |
| `qa-python` | Python QA | "write a pytest test", "set up ruff", "configure mypy", "Python coverage" | Comprehensive Python QA: `pytest`, `ruff`, `mypy`/`pyright`, parametrized fixtures, and coverage. |
| `qa-rust` | Rust QA | "write a Rust test", "run clippy", "add criterion benchmarks", "Rust coverage" | Comprehensive Rust QA: `cargo test`, `clippy`, `rustfmt`, `criterion` benchmarks, and unsafe detection. |

### Complementary — Authoring

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `subagent-creator` | Subagent Creator | "create an agent persona", "design a persona" | Guided workflow for designing and deploying Bob agent personas (`~/.bob/agents/`). |
| `skill-creator` | Skill Creator | "create a skill", "run evals on my skill" | Create, modify, evaluate, and optimize Bob skills. |

---

## Agent Persona Inventory

Agent personas are custom-agent Markdown files (`.md`) located in `agent_personas/`.
They remain independently invocable in Bob via `@agent:<name>` or custom modes (not delegated
from skills), and can invoke skills via `use_skill`. Personas are contract-bound: they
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

| Persona File (without extension) | Display Name | Related Skill | Role |
|---|---|---|---|
| `gh-workflows-runner` | gh-workflows-runner | `git-workflows` | Queries a GitHub repository via `gh` CLI and returns a structured report on open PRs, failing workflows, issue backlog health, and release readiness. |
| `git-workflows-runner` | git-workflows-runner | `git-workflows` | Runs local Git checks (`commit-lint`, `branch-audit` with phase-branch and `git worktree` awareness, `pre-merge`, hooks) and returns a structured JSON report. |
| `qa-runner-go` | qa-runner-go | `qa-go` | Runs Go unit tests, linting, and formatting checks against a target module and returns a structured QA report. |
| `qa-runner-python` | qa-runner-python | `qa-python` | Runs Python unit tests, ruff linting, mypy type checks, and format checks against a target project and returns a structured QA report. |
| `qa-runner-rust` | qa-runner-rust | `qa-rust` | Runs Rust unit tests, clippy, rustfmt, and unsafe detection against a target workspace and returns a structured QA report. |
| `release-changelog-validator` | release-changelog-validator | `release-prepare` | Reads `RELEASE_NOTES.md` against `references/changelog-format.md` and returns a structured pass/fail report with line-level errors. |
| `release-preflight-clean-tree` | release-preflight-clean-tree | `release-prepare` | Pre-release preflight: runs `git status --short` and reports whether the working tree is clean before tagging. |
| `release-preflight-tag-check` | release-preflight-tag-check | `release-prepare` | Pre-release preflight: checks whether the target git tag already exists before tagging. |
| `release-preflight-test-suite` | release-preflight-test-suite | `release-prepare` | Pre-release preflight: runs `scripts/ci-test.sh` (or `go test ./...` as fallback) and reports pass/fail before tagging. |
| `release-qa-reviewer` | release-qa-reviewer | `release-prepare` | Post-publish QA specialist: verifies git tag reachability, GitHub release visibility, CHANGELOG head entry, and install script version references. |
| `sdd-phase-planner` | sdd-phase-planner | `sdd-plan`, `sdd-tasks`, `sdd-validation` | Permanent `specs/phases/phase-NN/` artifact author creating/updating `plan.md`, `tasks.md`, and `validation.md` while enforcing the ≤ 1,000-line ceiling. |
| `sdd-snapshot-agent` | sdd-snapshot-agent | `sdd-rotate-phase` | Write-only: freezes `specs/phases/phase-NN/` artifacts in place (`Status: 🔒 Frozen`) and writes 7-section `notes.md`. |
| `sdd-spec-author` | sdd-spec-author | `sdd-constitution`, `sdd-requirements`, `sdd-governance`, `sdd-plan` | Repo-wide living SDD specification author managing `specs/*.md` documents. |
| `sdd-spec-validator` | sdd-spec-validator | `sdd-status`, `sdd-validation` | Strictly read-only SDD schema, cross-doc traceability, and ≤ 1,000-line validator. |
| `sdd-status-analyzer` | sdd-status-analyzer | `sdd-status` | Read-only: resolves `specs/phases/phase-<NN>/tasks.md` (with legacy `specs/tasks.md` fallback), analyzes task checkboxes by workstream, and returns structured status summaries. |

---

## Workflow Diagrams

### Task Execution Pipeline

The `sdd-workflower` mode orchestrates the full task execution pipeline end-to-end.

```
User: "run task T25-34"
         │
         ▼
  ┌─────────────────┐
  │  Phase 0        │  Per-task: git checkout -b feature/t33-04 <base>
  │  Create Branch  │  Branch-per-phase: git checkout -b phase/33-slug <base>
  │                 │  (or git worktree add ../repo-phase-33 origin/<base>)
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
  │                 │  (inline or via standalone agents)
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
  │  Phase 3        │  git-workflows (Workflow 1): add → commit → push
  │  Commit + PR    │  --no-pr on intermediate phase commits, or
  │                 │  gh pr create --base <base-branch>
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
  │                     │  Validate changelog format inline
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
  │                     │  Run post-publish QA checks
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

Supports single-branch `--stage full` (default) and two-stage branch-per-phase closeout
(`--stage phase-branch` pre-PR with zero shared root edits, followed by `--stage post-merge`
on `<base-branch>` after the phase PR lands). Phase resolution includes Step 1.5 branch-name
inference (`^(feature/)?phase[-/]?0*([0-9]+)`).

```
User: "/sdd-rotate-phase [--phase <NN>] [--stage full|phase-branch|post-merge]"
         │
         ▼
  ┌─────────────────────┐
  │  Resolve & Audit    │  Step 1 (--phase) → Step 1.5 (branch regex) → Step 2/3
  │  (full / phase-     │  sdd-status: cross-doc traceability & <= 1,000-line check
  │   branch only)      │  All validation gates must pass
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  Stage 1: Freeze    │  (--stage phase-branch or full)
  │  in place           │  In specs/phases/phase-<NN>/{plan,tasks,validation}.md:
  │  (no root edits)    │  flip Status: 🔵 Active → Status: 🔒 Frozen
  │                     │  Write 7-section specs/phases/phase-<NN>/notes.md
  └──────────┬──────────┘
             │  (In phase-branch: commit phase dir → open & merge phase PR first)
             ▼
  ┌─────────────────────┐
  │  Stage 2: Post-     │  (--stage post-merge on <base-branch>, or full)
  │  merge living docs  │  Update specs/plan.md roadmap row → ✅ Complete
  │  & scaffold next    │  Update specs/phases/README.md and CHANGELOG.md
  │                     │  Optionally scaffold specs/phases/phase-<NN+1>/
  └──────────┬──────────┘
             │
             ▼
  ┌─────────────────────┐
  │  Commit rotation    │  git add → git commit (conventional)
  │                     │  git push → open PR (or direct on approved branch)
  └─────────────────────┘
```

### QA Check Pipeline (Language Skills: `qa-go`, `qa-python`, `qa-rust`)

```
User: "run all Go checks"
         │
         ▼
  ┌───────────────────────────────────────┐
  │  Execute QA checks inline             │
  │                                       │
  │  ┌─────────────────┐                  │
  │  │  Unit tests     │ → go test ./...  │
  │  └─────────────────┘                  │
  │                                       │
  │  ┌─────────────────┐                  │
  │  │  Lint checks    │ → golangci-lint  │
  │  └─────────────────┘                  │
  └───────────────┬───────────────────────┘
                  │  Collect all results
                  ▼
  ┌─────────────────────┐
  │  Synthesize report  │  Merge test & lint results inline
  │                     │  Fail-fast if any check exits non-zero
  │                     │  Return unified QA report to user
  └─────────────────────┘
```

---

## Skill Interactions

The following summarizes how the `sdd-workflower` mode orchestrates skills and how skills
compose inline (skills do **not** delegate to subagents; standalone custom agents in
`agent_personas/` are invoked independently via `@agent:<name>` or modes and can invoke
skills via `use_skill`):

| Orchestrator / Skill | Calls / Uses | When |
|---|---|---|
| `sdd-workflower` mode | `task-implement`, `task-verify`, `git-workflows` | Full task pipeline (Phase 1, 2, 3) |
| `sdd-workflower` mode | `release-prepare`, `release-publish` | Full release pipeline |
| `sdd-workflower` mode | `agent_personas/*` (optional, standalone) | Mode-level orchestration of isolated checks/preflights |
| `sdd-rotate-phase` | `sdd-status` (skill) | Read-only phase readiness audit before freeze-in-place rotation |
| Custom agents (`agent_personas/*`) | `skills/*` via `use_skill` | Independently invoked persona leveraging a focused skill |

---

## Governance References

The following normative documents govern the conventions enforced by these skills:

| Document | Location | What It Governs |
|---|---|---|
| Constitution | [`specs/constitution.md`](../specs/constitution.md) | Overarching project principles, managed directories, and policy constraints |
| Requirements | [`specs/requirements.md`](../specs/requirements.md) | Functional and non-functional requirements for the skill collection |
| Decision Register | [`specs/decisions.md`](../specs/decisions.md) | Architectural decisions (DEC-001 onwards) with rationale and alternatives |
| Risk Register | [`specs/risk-register.md`](../specs/risk-register.md) | Known risks and mitigations |
| Validation & Phase Specs | [`specs/phases/`](../specs/phases/) | Permanent per-phase `plan.md`, `tasks.md` (≤ 1,000 lines for Phase 32+), `validation.md`, and `notes.md` |
| Roadmap | [`specs/plan.md`](../specs/plan.md) | Multi-phase roadmap with status, version ranges, and phase dependencies |

### Rule Files

Rule definitions live in the single consolidated file [`rules/sdd-rules.md`](../rules/sdd-rules.md)
(installed to `~/.bob/rules-sdd-workflower/sdd-rules.md` by the installer). Consolidated from the
former four numbered files in Phase 33 (`DEC-P33-04`), it organizes all rules into four ordered
sections with intra-file precedence — **Critical Rules** overrides all other sections on conflict
(`C-00`). See [`specs/constitution.md §2.5`](../specs/constitution.md) for the consolidation policy.

| Precedence | Section in `rules/sdd-rules.md` | Rule Set | Rule IDs |
|---|---|---|---|
| 1 (highest) | Critical Rules (Highest Precedence) | Mandatory constraints | C-00 … C-19 |
| 2 | Code Style Rules | Coding conventions | S-01 … S-33 |
| 3 | Testing Rules | Testing standards | T-01 … T-15 |
| 4 | Documentation & Process Rules | Documentation & process standards | D-01 … D-23 |
