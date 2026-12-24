# sdd-workflower agent for Bob

The **sdd-workflower agent for Bob** is a coherent bundle of a custom mode, a self-contained skills collection, and independently invocable agent personas — delivering a complete spec-driven development (SDD) workflow from project initialization and phase management through task execution, quality assurance, and release automation.

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | 1.25.0 |
| **Status** | Stable |
| **Skills** | 20 |
| **Agent Personas** | 13 |

## Skill Inventory

### Core SDD Cycle — Documentation & Phase Management

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`sdd-docs`](skills/sdd-docs/SKILL.md) | "set up SDD docs", "create plan.md" | Bootstrap the `specs/` folder with all 5 core documents and optional governance docs |
| [`sdd-plan-next-phase`](skills/sdd-plan-next-phase/SKILL.md) | "plan the next phase", "draft phase N+1 in plan.md" | Guided workflow for drafting the next phase section in `specs/plan.md` |
| [`sdd-populate-tasks`](skills/sdd-populate-tasks/SKILL.md) | "populate tasks from plan", "generate tasks.md from plan" | Translates a completed `plan.md` phase section into a fully populated `specs/tasks.md` |
| [`sdd-rotate-phase`](skills/sdd-rotate-phase/SKILL.md) | `/sdd-rotate-phase` | Complete a phase, snapshot to `specs/phases/`, clear for next phase |
| [`sdd-status`](skills/sdd-status/SKILL.md) | `/sdd-status` | Sync `specs/tasks.md`, update `CHANGELOG.md`, commit progress |
| [`sdd-validate`](skills/sdd-validate/SKILL.md) | "sdd-validate", "validate my SDD docs" | Validate all SDD documents in `specs/` against `constitution.md` |

### Core SDD Cycle — Task Execution

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`task-implement`](skills/task-implement/SKILL.md) | "implement T-01", "work on this task" | Read task from `specs/tasks.md`, execute step-by-step |
| [`task-verify`](skills/task-verify/SKILL.md) | "verify T-01", "run tests for task" | Run task verification block + full test suite |
| [`task-commit`](skills/task-commit/SKILL.md) | "commit the task", "push and open PR" | Stage, conventional commit, push, open PR |
| [`task-merge`](skills/task-merge/SKILL.md) | "merge the PR", "review and merge" | Code review across 5 dimensions, rebase merge |

### Core SDD Cycle — Release

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`release-prepare`](skills/release-prepare/SKILL.md) | "prepare a release", "draft release notes" | Analyze git log, propose version bump, write `release-notes/RELEASE_NOTES.md` |
| [`release-publish`](skills/release-publish/SKILL.md) | `/release-publish v1.9.0` | Run `build-release.sh` or manual pipeline: tag → build → package → GitHub release → cleanup |

### Complementary — Version Control

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`git-workflows`](skills/git-workflows/SKILL.md) | "create branch", "rebase", "resolve conflict" | Git operations with safe defaults |
| [`github-cli`](skills/github-cli/SKILL.md) | "list GitHub issues", "create a PR", "trigger workflow" | GitHub CLI (`gh`) reference for repositories, PRs, issues, Actions, and releases |
| [`quick-commit`](skills/quick-commit/SKILL.md) | "/quick-commit", "quick commit these changes" | Stages miscellaneous changes, writes a conventional commit message, and pushes on any branch |

### Complementary — Language QA

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`qa-go`](skills/qa-go/SKILL.md) | "write Go tests", "set up golangci-lint" | Go: `go test`, `golangci-lint`, `gofmt`, benchmarks |
| [`qa-python`](skills/qa-python/SKILL.md) | "write pytest tests", "set up ruff" | Python: `pytest`, `ruff`, `mypy`/`pyright`, fixtures |
| [`qa-rust`](skills/qa-rust/SKILL.md) | "write Rust tests", "run clippy" | Rust: `cargo test`, `clippy`, `rustfmt`, `criterion` |

### Complementary — Authoring

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`subagent-creator`](skills/subagent-creator/SKILL.md) | "create an agent persona", "design a persona" | Guided workflow for designing and deploying Bob agent personas (`~/.bob/agents/`) |
| [`skill-creator`](skills/skill-creator/SKILL.md) | "create a skill", "run evals on my skill" | Create, modify, evaluate, and optimize Bob skills |

## Custom Mode

The bundle includes a custom Bob mode (`modes/sdd-workflower.yaml`) that activates SDD orchestration behaviours:

| Mode | File | Purpose |
|------|------|---------|
| **`sdd-workflower`** | [`modes/sdd-workflower.yaml`](modes/sdd-workflower.yaml) | Expert SDD orchestrator covering the entire lifecycle: specification setup, task execution pipelines, QA validation, phase rotation, and release automation with mandatory confirmation gates. |

The installer automatically merges this mode entry into `~/.bob/settings/custom_modes.yaml`
(macOS/Linux) or `$HOME\.bob\settings\custom_modes.yaml` (Windows). See [`docs/INSTALL.md`](docs/INSTALL.md) for details.

## Agent Personas

The bundle includes independently invocable custom agent personas (`agent_personas/`) — declarative Markdown persona specs invoked via `@agent:<name>` or custom modes that can invoke skills via `use_skill` (validated by `scripts/ci-validate-personas.sh` and `.github/workflows/agent-persona-lint.yml`):

| Persona | Purpose |
|---------|---------|
| [`gh-workflows-runner`](agent_personas/gh-workflows-runner.md) | GitHub CLI operations subagent |
| [`git-workflows-runner`](agent_personas/git-workflows-runner.md) | Git operations subagent |
| [`qa-runner-go`](agent_personas/qa-runner-go.md) | Go test, vet, and lint subagent |
| [`qa-runner-python`](agent_personas/qa-runner-python.md) | Python pytest, ruff, and type-check subagent |
| [`qa-runner-rust`](agent_personas/qa-runner-rust.md) | Rust cargo test, clippy, and fmt subagent |
| [`quick-commit-agent`](agent_personas/quick-commit-agent.md) | Miscellaneous quick-commit subagent |
| [`release-changelog-validator`](agent_personas/release-changelog-validator.md) | CHANGELOG format validation subagent |
| [`release-preflight-clean-tree`](agent_personas/release-preflight-clean-tree.md) | Pre-release clean working tree check subagent |
| [`release-preflight-tag-check`](agent_personas/release-preflight-tag-check.md) | Pre-release tag existence check subagent |
| [`release-preflight-test-suite`](agent_personas/release-preflight-test-suite.md) | Pre-release test suite run subagent |
| [`release-qa-reviewer`](agent_personas/release-qa-reviewer.md) | Release QA review subagent |
| [`sdd-snapshot-agent`](agent_personas/sdd-snapshot-agent.md) | Phase snapshot subagent |
| [`sdd-status-analyzer`](agent_personas/sdd-status-analyzer.md) | Project status analysis subagent |

## Project Layout Conventions

The sdd-workflower agent enforces a canonical project layout. See `specs/` for full documentation.

```text
.
├── README.md                # Project overview (this file pattern)
├── CONTRIBUTING.md          # Version policy and release checklist
├── VERSION                  # Single source of truth (e.g. "1.0.0")
├── CHANGELOG.md             # Keep a Changelog format
├── modes/                   # Custom Bob mode definitions
│   └── sdd-workflower.yaml  # SDD Workflower orchestrator mode
├── rules/                   # Reusable rule files (installed to ~/.bob/rules-sdd-workflower/)
│   ├── 01-critical.md
│   ├── 02-code-style.md
│   ├── 03-testing.md
│   └── 04-documentation.md
├── specs/                   # SDD specification documents
│   ├── requirements.md
│   ├── plan.md
│   ├── tasks.md
│   ├── validation.md
│   ├── constitution.md
│   ├── decisions.md         # optional
│   ├── risk-register.md     # optional
│   ├── spec-index.md        # optional
│   └── phases/
├── docs/                    # User-facing reference docs
│   ├── INSTALL.md
│   └── ARCHITECTURE.md
├── skills/                  # Skills collection (Bob skill definitions — 20 skills)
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
│   ├── qa-go/
│   ├── qa-python/
│   ├── qa-rust/
│   ├── quick-commit/
│   ├── subagent-creator/
│   └── skill-creator/
├── templates/               # Canonical authoring templates
│   ├── skills/
│   └── modes/
├── agent_personas/          # Agent personas for subagents (13 files)
├── scripts/                 # Release automation and CI helpers
│   ├── release.sh
│   ├── ci-lint.sh
│   ├── ci-release.sh
│   ├── ci-test.sh
│   ├── ci-validate.sh
│   ├── ci-validate-personas.sh
│   ├── cleanup.sh
│   ├── sync-skill-versions.sh
│   ├── test-sync-skill-versions.sh
│   ├── validate-changelog.sh
│   ├── validate-skill.sh
│   ├── grade-skill-evals.py
│   ├── validate_agent.py
│   ├── eval-viewer/
│   └── tests/
├── install.sh               # End-user installer (macOS/Linux)
├── install.ps1              # End-user installer (Windows)
└── .github/
    └── workflows/           # GitHub Actions CI/CD workflows
        ├── agent-persona-lint.yml
        ├── release.yml
        ├── skill-eval.yml
        └── skill-lint.yml
```

## Specifications

See [`specs/`](specs/) for the normative conventions these skills follow:

| Spec | What It Governs |
|------|----------------|
| [`specs/constitution.md`](specs/constitution.md) | Overarching project principles, managed directories, and policy constraints |
| [`specs/requirements.md`](specs/requirements.md) | Functional and non-functional requirements for the skill collection |
| [`specs/decisions.md`](specs/decisions.md) | Architectural decisions with rationale and alternatives |
| [`specs/validation.md`](specs/validation.md) | Per-phase acceptance gates and verification commands |
| [`specs/plan.md`](specs/plan.md) | Multi-phase roadmap with status and phase dependencies |

## Skill Metadata

All 20 skills conform to the canonical authoring templates in `templates/skills/` (adapted to the
flat `skills/<name>/` directory layout) and follow the subagent-free skill contract: skills are
self-contained procedural workflows without delegation metadata or boilerplate companion files,
carry a `## ⚠️ Mandatory Rules` table (enforcing `ask_followup_question`), stay ≤ 500 lines, and
include `## Contents` tables of contents in every `references/*.md` file. All of these invariants
are validated by `scripts/validate-skill.sh` (Checks 1–10).

## Version Policy

All skills in this workspace carry a `metadata.version` field. The initial version is `"1.0"`.
When a new git tag is created, `release-prepare` updates all skill metadata versions to match
the new MAJOR.MINOR before tagging. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the release checklist.

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.
