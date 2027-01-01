# SDD Assistant agent for Bob

The **SDD Assistant agent for Bob** (`sdd-assistant-agent`) is a coherent bundle of a custom mode, a self-contained skills collection, and independently invocable agent personas — delivering a complete spec-driven development (SDD) workflow from project initialization and phase management through task execution, quality assurance, and release automation.

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | 1.38.0 |
| **Status** | Stable |
| **Skills** | 23 |
| **Agent Personas** | 17 |
| **License** | Apache License 2.0 |

## Installation Quick Start

Install the latest bundle from public GitHub ([`github.com/jflopez08/sdd-assistant-agent`](https://github.com/jflopez08/sdd-assistant-agent)) — `GH_TOKEN` is optional for public GitHub (required only for private repos, GHE, or avoiding API rate limits).

### Global Installation (`~/.bob/` or `$HOME\.bob\`)

Available across all projects on your machine:

```bash
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh | bash
```

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1 | iex
```

### Workspace Installation (`<project>/.bob/`)

Scoped to a single project directory (populates `<workspace>/.bob/` with `skills/`, `agents/`, `rules-sdd-assistant/`, and `custom_modes.yaml`):

```bash
# macOS / Linux (from raw URL — pass flags via `bash -s --`)
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh | bash -s -- --workspace /path/to/my-project

# macOS / Linux (from a local clone)
bash install.sh --workspace /path/to/my-project
```

```powershell
# Windows (PowerShell — from raw URL)
. ([scriptblock]::Create((irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1))) -Workspace C:\path\to\my-project

# Windows (PowerShell — from a local clone)
.\install.ps1 -Workspace C:\path\to\my-project
```

See [`docs/INSTALL.md`](docs/INSTALL.md) for local clones, version pinning (`--version` / `-Version`), migrations (`--clean` / `-Clean`), surgical uninstall (`--uninstall` / `-Uninstall`), workspace trust, `.gitignore` hygiene, custom install directories, and environment overrides (`GH_HOST`, `REPO`, `GH_TOKEN`).

## Skill Inventory

### Core SDD Cycle — 8-Skill Lifecycle & Phase Management

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`sdd-constitution`](skills/sdd-constitution/SKILL.md) | "create constitution.md", "amend the constitution" | Create, update, and validate `specs/constitution.md` with version history and amendment approval guards |
| [`sdd-requirements`](skills/sdd-requirements/SKILL.md) | "create specs/requirements.md", "validate requirements" | Create, update, and validate `specs/requirements.md` (problem, users, goals, non-goals, constraints, success criteria) |
| [`sdd-plan`](skills/sdd-plan/SKILL.md) | "plan the next phase", "create specs/plan.md" | Maintain the living `specs/plan.md` roadmap and per-phase `plan.md` files (with task/decision links and a 1,000-line cap) |
| [`sdd-tasks`](skills/sdd-tasks/SKILL.md) | "populate tasks from plan", "update phase tasks" | Generate and maintain per-phase `tasks.md` with dependency ordering, incremental task insertion, cycle detection, and a 1,000-line cap |
| [`sdd-validation`](skills/sdd-validation/SKILL.md) | "create phase validation.md", "record gate evidence" | Create and update per-phase `validation.md` with exit criteria, task gate mappings, and evidence tracking |
| [`sdd-governance`](skills/sdd-governance/SKILL.md) | "record an ADR", "add a risk", "register a spec" | Create, update, and validate `specs/decisions.md` (ADRs), `specs/risk-register.md`, and `specs/spec-index.md` |
| [`sdd-status`](skills/sdd-status/SKILL.md) | `/sdd-status`, "audit the active phase specs" | Read-only cross-document integrity auditor and progress reporter, with optional GitHub issue drift checks (`--with-issues`) and gated `--sync` checkpoints |
| [`sdd-rotate-phase`](skills/sdd-rotate-phase/SKILL.md) | `/sdd-rotate-phase`, "freeze phase XX" | Freeze completed `specs/phases/phase-<NN>/` artifacts in place, write a 7-section `notes.md` retrospective, and optionally scaffold the next phase (`--stage phase-branch\|post-merge\|full`) |

### Core SDD Cycle — Task Execution

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`task-implement`](skills/task-implement/SKILL.md) | "implement T-01", "work on this task" | Read task from `specs/phases/phase-<NN>/tasks.md`, execute step-by-step |
| [`task-verify`](skills/task-verify/SKILL.md) | "verify T-01", "run tests for task" | Run task `Validation block` + full test suite |
| [`task-review`](skills/task-review/SKILL.md) | "review the PR", "review without merging" | Read-only 5-dimension review of PRs, diffs, or file paths with issue-link checks and structured verdicts; hands off to `task-merge` |
| [`task-merge`](skills/task-merge/SKILL.md) | "merge the PR", "task-merge" | Merge-only PR integration with protected-branch checks, confirmation-gated post-merge reconciliation, and configurable `--strategy rebase\|squash\|merge` and `--base <branch>` |

> Tracked task/phase commits and PRs (including `--no-pr` and `--base <branch>`) are handled by [`git-workflows`](skills/git-workflows/SKILL.md) (Workflow 1).

### Core SDD Cycle — Release

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`release-prepare`](skills/release-prepare/SKILL.md) | "prepare a release", "draft release notes" | Analyze git history, propose the next semver bump, update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, and sync version metadata |
| [`release-publish`](skills/release-publish/SKILL.md) | `/release-publish v1.9.0` | Verify clean tree and `VERSION`, tag and package the release, publish to GitHub, trigger post-publish QA, and clean up build artifacts |

### Complementary — Version Control

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`git-workflows`](skills/git-workflows/SKILL.md) | "commit and open a PR", "/quick-commit", "create branch", "worktree", "rebase" | Unified Git operations: tracked/non-task commits and PRs (`--no-pr`, `--base`), `/quick-commit`, branch/worktree management, base sync, and conflict resolution |
| [`gh-cli-workflows`](skills/gh-cli-workflows/SKILL.md) | "create a PR with gh", "triage GitHub issues", "inspect Actions run", "draft a GitHub release" | Structured GitHub CLI (`gh`) workflows for PRs and reviews, issue triage and milestone tracking, Actions/CI inspection, and releases |

### Complementary — Language QA

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`qa-bash`](skills/qa-bash/SKILL.md) | "write bats tests", "set up shellcheck" | Bash/POSIX shell: `bash -n`, `shellcheck`, `shfmt`, `bats-core` |
| [`qa-go`](skills/qa-go/SKILL.md) | "write Go tests", "set up golangci-lint" | Go: `go test`, `golangci-lint`, `gofmt`, benchmarks |
| [`qa-powershell`](skills/qa-powershell/SKILL.md) | "write Pester tests", "run PSScriptAnalyzer" | PowerShell: AST syntax, `PSScriptAnalyzer`, `Pester` v5, `pwsh`/5.1 |
| [`qa-python`](skills/qa-python/SKILL.md) | "write pytest tests", "set up ruff" | Python: `pytest`, `ruff`, `mypy`/`pyright`, fixtures |
| [`qa-rust`](skills/qa-rust/SKILL.md) | "write Rust tests", "run clippy" | Rust: `cargo test`, `clippy`, `rustfmt`, `criterion` |

### Complementary — Authoring

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`subagent-creator`](skills/subagent-creator/SKILL.md) | "create an agent persona", "design a persona" | Guided workflow for designing and deploying Bob agent personas (`~/.bob/agents/`) |
| [`skill-creator`](skills/skill-creator/SKILL.md) | "create a skill", "run evals on my skill" | Create, modify, evaluate, and optimize Bob skills |

## Custom Mode

The bundle includes the **`sdd-assistant`** custom Bob mode ([`modes/sdd-assistant.yaml`](modes/sdd-assistant.yaml)), which orchestrates the end-to-end SDD workflow across all 23 skills, 17 custom personas, and 95 normative rules:

- **Full SDD lifecycle**: Coordinates project bootstrap, living specs, phase planning, task execution, code review, phase rotation, and knowledge capture.
- **GitHub Issue-to-Plan workflow**: Triages issues and milestones, updates requirements and ADRs, inserts tasks into active phases, and tracks issue status.
- **Two-phase release pipeline**: Separates release preparation (`release-prepare`, sole `CHANGELOG.md` writer) from verify-only publishing (`release-publish`) with delegated post-publish QA.
- **Confirmation gates & safe branching**: Enforces explicit approval gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) for commits, PRs, merges, publishes, and `--force-with-lease` pushes, plus canonical task and non-task branch conventions (`feature/<task>`, `phase/<NN>-<slug>`, `docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`).
- **Subagent delegation & workspace-first resolution**: Registers 19 subagents (17 custom personas plus Bob's built-in `explore` and `general`), resolving agents and rules from `<workspace>/.bob/` first with global `~/.bob/` fallback.
- **Cross-platform rulebook**: Loads `rules/sdd-rules.md` (50 always-on SDD rules + 45 conditional skills-repository rules) with Linux/macOS and Windows/PowerShell parity.

The installer automatically merges this mode entry into `~/.bob/settings/custom_modes.yaml`
(macOS/Linux), `$HOME\.bob\settings\custom_modes.yaml` (Windows), or
`<workspace>/.bob/custom_modes.yaml` (with `--workspace` / `-Workspace`). See [`docs/INSTALL.md`](docs/INSTALL.md) for installation details and [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for orchestration internals.

## Agent Personas

The bundle includes **17** independently invocable custom agent personas (`agent_personas/`), registered alongside Bob's 2 built-in agents (`explore` and `general`) in `modes/sdd-assistant.yaml`. Personas resolve workspace-first from `.bob/agents/` (falling back to `~/.bob/agents/`) and can be invoked via `@agent:<name>` or `spawn_subagent`:

| Persona | Purpose |
|---------|---------|
| [`gh-workflows-runner`](agent_personas/gh-workflows-runner.md) | GitHub CLI runner for PRs, failing workflows, issue and milestone triage, label management, and release readiness |
| [`git-workflows-runner`](agent_personas/git-workflows-runner.md) | Local Git runner for commit linting, protected-branch checks, branch/worktree audits, hooks, and pre-merge validation |
| [`qa-runner-bash`](agent_personas/qa-runner-bash.md) | Bash/POSIX shell QA (`bash -n`, `shellcheck`, `shfmt`, `bats`) |
| [`qa-runner-go`](agent_personas/qa-runner-go.md) | Go QA (`go test`, `go vet`, `golangci-lint`) |
| [`qa-runner-powershell`](agent_personas/qa-runner-powershell.md) | PowerShell QA (AST syntax, `PSScriptAnalyzer`, `Pester` v5) |
| [`qa-runner-python`](agent_personas/qa-runner-python.md) | Python QA (`pytest`, `ruff`, type checking) |
| [`qa-runner-rust`](agent_personas/qa-runner-rust.md) | Rust QA (`cargo test`, `clippy`, `rustfmt`) |
| [`release-changelog-validator`](agent_personas/release-changelog-validator.md) | Validates `RELEASE_NOTES.md` and `CHANGELOG.md` formatting before release |
| [`release-preflight-checker`](agent_personas/release-preflight-checker.md) | Language-agnostic pre-release checker for clean tree, tag availability, base branch, and test suites |
| [`release-qa-reviewer`](agent_personas/release-qa-reviewer.md) | Post-publish release QA reviewer |
| [`sdd-phase-planner`](agent_personas/sdd-phase-planner.md) | Creates and updates per-phase `plan.md`, `tasks.md`, and `validation.md` artifacts (enforcing the 1,000-line ceiling) |
| [`sdd-snapshot-agent`](agent_personas/sdd-snapshot-agent.md) | Freezes completed phase artifacts in place, writes the 7-section `notes.md` retrospective, and optionally scaffolds the next phase |
| [`sdd-spec-author`](agent_personas/sdd-spec-author.md) | Creates and updates repo-wide living specifications (`specs/*.md`) |
| [`sdd-spec-validator`](agent_personas/sdd-spec-validator.md) | Read-only SDD schema, cross-document, and line-cap validator plus fast phase progress reporter |
| [`task-implementer`](agent_personas/task-implementer.md) | Single-task implementation specialist with confirmation-gate safety |
| [`task-reviewer`](agent_personas/task-reviewer.md) | Independent, read-only 5-dimension reviewer for tasks, phases, PRs, diffs, and file paths |
| [`task-verifier`](agent_personas/task-verifier.md) | Headless, language-agnostic task verification and test-suite runner |

## Project Layout Conventions

The SDD Assistant agent enforces a canonical project layout. See `specs/` for full documentation.

```text
.
├── README.md                # Project overview
├── CONTRIBUTING.md          # Version policy, licensing, and release checklist
├── LICENSE                  # Apache License 2.0 full text
├── VERSION                  # Single source of truth (e.g. "1.38.0")
├── CHANGELOG.md             # Keep a Changelog format
├── modes/                   # Custom Bob mode definitions
│   └── sdd-assistant.yaml   # SDD Assistant orchestrator mode
├── rules/                   # Consolidated rule file (installed to rules-sdd-assistant/)
│   └── sdd-rules.md         # 95 prefix-formatted rules (50 always-on + 45 conditional)
├── specs/                   # SDD specification documents
│   ├── constitution.md      # living repo-wide policy
│   ├── requirements.md      # living repo-wide requirements
│   ├── plan.md              # living roadmap overview & phase dependencies
│   ├── decisions.md         # optional — append-only ADRs
│   ├── risk-register.md     # optional — risk tracking
│   ├── spec-index.md        # optional — capability traceability map
│   └── phases/              # permanent phase-NN/ directories (frozen in place at close)
│       └── phase-<NN>/
│           ├── plan.md      # hard limit: <= 1,000 lines (active/new phases)
│           ├── tasks.md     # hard limit: <= 1,000 lines (active/new phases)
│           ├── validation.md
│           └── notes.md     # 7-section retrospective added at close
├── docs/                    # User-facing reference docs (INSTALL.md, ARCHITECTURE.md)
├── skills/                  # 23 Bob skill directories (see Skill Inventory above)
├── templates/               # Canonical authoring templates (skills/, modes/)
├── agent_personas/          # 17 agent persona definitions (see Agent Personas above)
├── scripts/                 # Release automation, CI linters/validators, and offline test suites
├── install.sh               # End-user installer & surgical uninstaller (macOS/Linux)
├── install.ps1              # End-user installer & surgical uninstaller (Windows)
└── .github/workflows/       # GitHub Actions CI/CD workflows (lint, eval, persona-lint, release)
```

## Specifications

See [`specs/`](specs/) for the normative conventions these skills follow:

| Spec | What It Governs |
|------|----------------|
| [`specs/constitution.md`](specs/constitution.md) | Overarching project principles, managed directories, and policy constraints |
| [`specs/requirements.md`](specs/requirements.md) | Functional and non-functional requirements for the skill collection |
| [`specs/decisions.md`](specs/decisions.md) | Architectural decisions with rationale and alternatives |
| [`specs/risk-register.md`](specs/risk-register.md) | Known risks, mitigating tasks, and validation gates |
| [`specs/spec-index.md`](specs/spec-index.md) | Capability traceability index across phases |
| [`specs/phases/`](specs/phases/) | Permanent per-phase `plan.md`, `tasks.md` (≤ 1,000 lines for active/new phases per `D-24`), `validation.md`, and `notes.md` |
| [`specs/plan.md`](specs/plan.md) | Multi-phase roadmap with status and phase dependencies |

## Skill Metadata

All 23 skills follow the canonical templates in `templates/skills/` and satisfy automated CI validation (`scripts/ci-lint.sh` and `scripts/validate-skill.sh`):

- **Self-contained workflows**: Skills are procedural and subagent-free, without delegation metadata or boilerplate companion files.
- **Consistent structure**: Each `SKILL.md` stays ≤ 500 lines, includes a `## ⚠️ Mandatory Rules` table, and pairs every `references/*.md` file with a `## Contents` table of contents.
- **Post-install portability**: Installed runtime assets and skill support files are checked for zero broken repository-only references.

## Version Policy

All skills carry a `metadata.version` field matching the 3-part semver in [`VERSION`](VERSION) (e.g., `"1.38.0"`). When preparing a release, `release-prepare` (via `scripts/sync-skill-versions.sh`) updates all skill metadata versions to match before tagging. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the release checklist.

## License

This repository is licensed under the **Apache License, Version 2.0** — see [`LICENSE`](LICENSE) for the full text.

`skills/skill-creator/LICENSE.txt` is retained alongside root `LICENSE` for standalone packaging under Apache License 2.0 §4(a).

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.
