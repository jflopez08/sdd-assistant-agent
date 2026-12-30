# SDD Assistant agent for Bob

The **SDD Assistant agent for Bob** (`sdd-assistant-agent`) is a coherent bundle of a custom mode, a self-contained skills collection, and independently invocable agent personas — delivering a complete spec-driven development (SDD) workflow from project initialization and phase management through task execution, quality assurance, and release automation.

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | 1.37.0 |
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

Scoped to a single project directory (populates `<workspace>/.bob/{skills,agents,rules-sdd-assistant,custom_modes.yaml}`, with `custom_modes.yaml` directly under `.bob/`):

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

See [`docs/INSTALL.md`](docs/INSTALL.md) for local clones, `--version`/`-Version`, `--clean`/`-Clean` v1.30.0 migration, surgical `--uninstall`/`-u` (`-Uninstall`/`-u` on PowerShell), workspace trust, `.gitignore` hygiene, custom install directories, and `GH_HOST` / `REPO` / `GH_TOKEN` overrides.

## Skill Inventory

### Core SDD Cycle — 8-Skill Lifecycle & Phase Management

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`sdd-constitution`](skills/sdd-constitution/SKILL.md) | "create constitution.md", "amend the constitution" | Create, update, and validate `specs/constitution.md` with version history and §7/§8 approval guards |
| [`sdd-requirements`](skills/sdd-requirements/SKILL.md) | "create specs/requirements.md", "validate requirements" | Create, update, and validate `specs/requirements.md` (problem, users, goals, non-goals, constraints, success criteria) |
| [`sdd-plan`](skills/sdd-plan/SKILL.md) | "plan the next phase", "create specs/plan.md" | Own living `specs/plan.md` roadmap and permanent `specs/phases/phase-<NN>/plan.md` (`D-24` line-budget formula, `(#<N>)` & `DEC-P<NN>-<XX>` links, hard ≤ 1,000-line cap; absorbs `sdd-plan-next-phase`) |
| [`sdd-tasks`](skills/sdd-tasks/SKILL.md) | "populate tasks from plan", "update phase tasks" | Own permanent `specs/phases/phase-<NN>/tasks.md` with topological ordering, Workflow 2b `Insert-Task`, `# Manual:` mapping, cycle detection, and ≤ 1,000-line cap (absorbs `sdd-populate-tasks`) |
| [`sdd-validation`](skills/sdd-validation/SKILL.md) | "create phase validation.md", "record gate evidence" | Own permanent `specs/phases/phase-<NN>/validation.md` with 6-col `VR-VAL-05` `#<N>`, `V<NN>-<max+1>`, EC/task gate mapping, marking points, and evidence tracking |
| [`sdd-governance`](skills/sdd-governance/SKILL.md) | "record an ADR", "add a risk", "register a spec" | Create, update, and validate `specs/decisions.md` (`DEC-P<NN>-<XX>` seeding), `specs/risk-register.md`, and `specs/spec-index.md` |
| [`sdd-status`](skills/sdd-status/SKILL.md) | `/sdd-status`, "audit the active phase specs" | Read-only cross-document integrity auditor and progress reporter aligned with `sdd-spec-validator` allow-listed OS-aware checks and `--with-issues` 3-class drift audit (absorbs `sdd-validate`); opt-in gated `--sync` checkpoint (zero `CHANGELOG.md` writes; Gate 1/5 handoff) |
| [`sdd-rotate-phase`](skills/sdd-rotate-phase/SKILL.md) | `/sdd-rotate-phase`, "freeze phase XX" | Freeze completed `specs/phases/phase-<NN>/` artifacts in place, closeout audit, `Resolved Issues`, `#149` pointer, write 7-section `notes.md`, optionally scaffold `phase-<NN+1>/` (zero `CHANGELOG.md` writes; Step 7.2 `parent-only`); supports `--stage phase-branch\|post-merge\|full` (`chore/phase-<NN>-closeout` per `S-25`/`C-01`) and Step 1.5 branch-name inference |

### Core SDD Cycle — Task Execution

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`task-implement`](skills/task-implement/SKILL.md) | "implement T-01", "work on this task" | Read task from `specs/phases/phase-<NN>/tasks.md`, execute step-by-step |
| [`task-verify`](skills/task-verify/SKILL.md) | "verify T-01", "run tests for task" | Run task `Validation block` + full test suite |
| [`task-review`](skills/task-review/SKILL.md) | "review the PR", "review without merging" | Strictly read-only unified 5-dimension PR/diff/files review (`--paths`/`--diff`), closing-keyword audit + `#149` pointer, lossless 4-row verdict table, dynamic protected branches, and phase-PR gate audit; hands off to `task-merge` |
| [`task-merge`](skills/task-merge/SKILL.md) | "merge the PR", "task-merge" | Merge-only PR integration with non-task `S-25` classification, accepted mapped verdicts, dynamic protected branches, confirmation-gated post-merge reconciliation, Gate 3/5 handoff, and canonical Gate 5/`C-02` policy (`references/merge-strategies.md`) via `--strategy rebase\|squash\|merge` targeting `--base <branch>` |

> Tracked task/phase commits and PRs (including `--no-pr` and `--base <branch>`) are handled by [`git-workflows`](skills/git-workflows/SKILL.md) (Workflow 1).

### Core SDD Cycle — Release

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`release-prepare`](skills/release-prepare/SKILL.md) | "prepare a release", "draft release notes" | Analyze git log, propose version bump, `D-25` Step 2 + closed-issue enrichment, sole `CHANGELOG.md` writer + `release-notes/RELEASE_NOTES.md`, optional `README.md` `Current Version` row when present, DRY Optional Scripts & Fallbacks table, `S-04` 3-part quoted semver |
| [`release-publish`](skills/release-publish/SKILL.md) | `/release-publish v1.9.0` | Verify-only OS-aware `VERSION & Clean-Tree Verification` (zero `git commit`/`--amend`), Gate 4/5 handoff, tag → build → package → GitHub release → mode-delegated post-publish QA (`release-qa-reviewer`) & OS-aware artifact cleanup (`rm -rf` / `Remove-Item`) |

### Complementary — Version Control

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`git-workflows`](skills/git-workflows/SKILL.md) | "commit and open a PR", "/quick-commit", "create branch", "worktree", "rebase" | Unified Git operations: all-5 `S-25` Workflow 1 tracked/non-task commits & PRs (`--no-pr`, `--base`), dynamic protected branches, Gate 1/5/2 handoff, ad-hoc `/quick-commit` pushes, branching (`Scope` column + `(resolved per D-22)` in `branching.md`), harmonized `## Related Issues` / `C-04` lookup ladder / Bash+PowerShell `--body-file`, `D-22` `pr-body.md`, base sync, `git worktree`, conflict resolution, and `set -euo pipefail` helper scripts (`clean_branches.sh` `D-22` fallback, `test_validate_commit.sh`, `test_clean_branches.sh` `14/14`) |
| [`gh-cli-workflows`](skills/gh-cli-workflows/SKILL.md) | "create a PR with gh", "triage GitHub issues", "inspect Actions run", "draft a GitHub release" | Structured 4-workflow GitHub CLI (`gh`) skill for PRs & reviews, unified `references/issues.md`, single/multi-issue & milestone reading, ambiguity triage, portable `templates/issue-remediation-plan.md` & `templates/pr-body.md`, `status:*`/`type:*` + legacy labels, `in-progress` → close-with-SHA lifecycle, Actions/CI inspection, and releases/`gh api` automation (with stdlib-only `scripts/issue_triage_summary.py` `907` lines via `python3`/`py -3` & `test_gh_scripts.sh` `21/21` offline tests, `evals/`, `eval-viewer/`, and `references/releases.md`) |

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

The bundle includes a custom Bob mode (`modes/sdd-assistant.yaml`) that activates SDD orchestration behaviours:

| Mode | File | Purpose |
|------|------|---------|
| **`sdd-assistant`** | [`modes/sdd-assistant.yaml`](modes/sdd-assistant.yaml) | Expert SDD orchestrator (**898 lines**) covering the entire lifecycle: DRY-consolidated `SUBAGENT DELEGATION` (`C-20`, bounded small-edit inline clause), `NORMATIVE RULES` (skipping redundant `read_file` if injected, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`), **Gate Pre-Approval Handoff** (Gates 1–5 exact payload + invalidation), **Runner Input Derivation** (explicit named inputs, JSON failure fields), **Headless Delegated Execution**, compact 5-row `STANDALONE OPERATIONS` quick-dispatch table + concise GitHub issue ops note, `"create a GitHub issue"` / `"label and assign issue"` `whenToUse` triggers, Knowledge Capture owners (incl. `D-21` & OS-aware portable `sdd-rules.md` sync), optional `phase` + active/frozen/no-`specs/` prerequisites & conflict-free release/rotation orderings, and authoritative `Abbreviated walkthroughs` banner + Examples 1/2/4; caller-supplied `date` across `9/9` `sdd-spec-author`/`sdd-snapshot-agent` spawns; OS-aware `D-06` concurrency pre-check in Task Planning; 5-input Code Review & lossless verdict translation; **GitHub Issue-to-Plan** workflow & triggers (Step 1 `milestone`, Step 3b `requirements.md` Mode 2 + opt-in `DEC-P<NN>-<XX>` via `sdd-spec-author` with `C-05`/`D-06`, Step 5b active-phase `Insert-Task` via `sdd-phase-planner` → `sdd-spec-validator`, Step 6 `status:*`/legacy fallback parent-only); Workflow 5 Stage 1 (`--with-issues` parallel pairing keeping `sdd-spec-validator` offline), Stage 2 (parent-side `gh-workflows-runner` closeout audit), & Completion (`#149` promotion pointer); Bootstrap (`audited by sdd-spec-validator`) & Release (`five-stage pipeline`) Purpose wording; inline 3-tier + meta `AVAILABLE SKILLS` tags across all 23 skills (`sdd-tasks` Stage 3 parent `[x]` `C-20` exception); simplified `sdd-spec-validator` spawns; Task Execution (`--no-pr`/`--base` Inputs, numeric `T03-01`, Stage 2 `run_full_suite: false` with `qa-runner-*` fallback, Stage 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL` Gate 1 block before Gate 1 → Gate 5 → conditional Gate 2 `--no-pr`, Stage 5 `diff_range`/deferred merge, split `task-verifier` (`overall_status`) vs. `qa-runner-*` (`blocking_issues` non-`null`) fail-fast criteria, & conditional Gate 5 `C-19` paired with Gate 3 `C-17` for `--strategy rebase`); Shared Stage 0 non-task branching (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`); repo-agnostic Two-Phase Release Pipeline (zero hardcoded `default: main`; sole Stage 1 `release-prepare` `CHANGELOG.md` writer; Stage 2 conditional Gate 5 `C-19` for `--strategy rebase`; Stage 4 verify-only `release-publish` + delegated `release-qa-reviewer`); **19 `allowedSubagents:` entries** (17 custom personas + built-in `explore` and `general`); `use_skill(skill_name: "<skill>")` prose-parameter contract; and DRY Linux/macOS + Windows/PowerShell parity across all 95 prefix-formatted rules (`155` lines; 4-row header lookup table; 50 always-on incl. `S-25`–`S-27`/`S-30` & `D-08` + 45 conditional across 3 `###` sub-headings in `Skills-Repository Rules (Conditional)` incl. `S-20`–`S-24`). |

The installer automatically merges this mode entry into `~/.bob/settings/custom_modes.yaml`
(macOS/Linux), `$HOME\.bob\settings\custom_modes.yaml` (Windows), or
`<workspace>/.bob/custom_modes.yaml` (with `--workspace` / `-Workspace`). See [`docs/INSTALL.md`](docs/INSTALL.md) for details.

## Agent Personas

The bundle includes **17** independently invocable custom agent personas (`agent_personas/`) — declarative Markdown persona specs registered alongside IBM Bob's 2 built-in agents (`explore`, `general`) in `modes/sdd-assistant.yaml` (`allowedSubagents:` — 19 entries total), resolved workspace-first from `.bob/agents/` with global fallback `~/.bob/agents/`, assigned across SDD workflows, and invocable via `@agent:<name>` or `spawn_subagent` (validated by `scripts/ci-validate-personas.sh` and `.github/workflows/agent-persona-lint.yml`):

| Persona | Purpose |
|---------|---------|
| [`gh-workflows-runner`](agent_personas/gh-workflows-runner.md) | GitHub CLI operations subagent (open PRs, failing workflows, issue backlog, optional `issue_numbers`/`milestone` with precedence, `updatedAt` staleness, `status:*`/`type:*` + legacy labels, full issue JSON body/comments, release readiness) |
| [`git-workflows-runner`](agent_personas/git-workflows-runner.md) | Unified local Git runner (commit-lint with optional `commit_message` input, dynamic `D-22` protected-branch check, `clean_branches.sh` script-level `D-22` fallback, branch/worktree audit, hooks, pre-merge checks) |
| [`qa-runner-bash`](agent_personas/qa-runner-bash.md) | Bash/POSIX shell `bash -n`, `shellcheck`, `shfmt`, and `bats` QA subagent |
| [`qa-runner-go`](agent_personas/qa-runner-go.md) | Go test, vet, and lint subagent |
| [`qa-runner-powershell`](agent_personas/qa-runner-powershell.md) | PowerShell AST syntax, `PSScriptAnalyzer`, and `Pester` v5 QA subagent |
| [`qa-runner-python`](agent_personas/qa-runner-python.md) | Python pytest, ruff, and type-check subagent |
| [`qa-runner-rust`](agent_personas/qa-runner-rust.md) | Rust cargo test, clippy, and fmt subagent |
| [`release-changelog-validator`](agent_personas/release-changelog-validator.md) | Dual-file `RELEASE_NOTES.md` and `CHANGELOG.md` format validation subagent (dual-OS lookup, explicit inline rules only) |
| [`release-preflight-checker`](agent_personas/release-preflight-checker.md) | Consolidated, language-agnostic pre-release preflight checker (`clean-tree` tolerating untracked `RELEASE_NOTES.md`, `tag-check`, dynamically discovered `test-suite`, canonical 5-step `D-22`) |
| [`release-qa-reviewer`](agent_personas/release-qa-reviewer.md) | Post-publish release QA review subagent (optional/self-discovered `project context`) |
| [`sdd-phase-planner`](agent_personas/sdd-phase-planner.md) | Permanent `specs/phases/phase-NN/` artifact author (`create \| update` for `plan.md`, `tasks.md`, `validation.md`; incremental `Insert-Task`, enforces universal ≤ 1,000-line ceiling per `D-24` & `D-06`) |
| [`sdd-snapshot-agent`](agent_personas/sdd-snapshot-agent.md) | Sole owner of freeze-in-place phase rotation (`full` / `phase-branch` / `post-merge` via `chore/phase-<NN>-closeout`, `D-25` Step 1.5 explicit `--phase <NN>` note) and 7-section `notes.md` creation (no `execute`; pre-write caller-supplied `date` halt; optional `scaffold_next` in `full`/`post-merge` only with no-overwrite guard; zero `CHANGELOG.md` refs) |
| [`sdd-spec-author`](agent_personas/sdd-spec-author.md) | Repo-wide living SDD specification author (`specs/*.md`; no `execute`; caller-supplied `date` halt & `defer_root_edits` guard) |
| [`sdd-spec-validator`](agent_personas/sdd-spec-validator.md) | Read-only (`groups: [read, execute, skill]`) SDD schema, cross-doc, and ≤ 1,000-line validator with OS-aware read-only allow-list (optional `line_counts` cross-check) + fast `status-only` progress analyst with Step 1.5 branch-name inference (explicit `--phase <NN>` note for `docs/phase-<NN>-plan` / `chore/phase-<NN>-closeout`) |
| [`task-implementer`](agent_personas/task-implementer.md) | Single-task implementation specialist (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`; `update_task_checkbox` unset in Stage 1; confirmation-gate safe) |
| [`task-reviewer`](agent_personas/task-reviewer.md) | Independent, strictly read-only 5-input (`task`/`phase`/`pr`/`diff`/`files`, `,body` + Dimension 1 closing-keyword audit) 5-dimension reviewer aligned with `task-review`, lossless verdict mapping, and canonical 5-step `D-22` |
| [`task-verifier`](agent_personas/task-verifier.md) | Headless, language-agnostic task verification and test-suite runner aligned with `task-verify` & numeric `T<NN>-<XX>` (`T03-01`; `sdd-tasks`-aligned `suggested_task_record`, no `"Verified "`) |

## Project Layout Conventions

The SDD Assistant agent enforces a canonical project layout. See `specs/` for full documentation.

```text
.
├── README.md                # Project overview (this file pattern)
├── CONTRIBUTING.md          # Version policy, licensing, and release checklist
├── LICENSE                  # Apache License 2.0 full text
├── VERSION                  # Single source of truth (e.g. "1.29.0")
├── CHANGELOG.md             # Keep a Changelog format
├── modes/                   # Custom Bob mode definitions
│   └── sdd-assistant.yaml   # SDD Assistant orchestrator mode (19 allowedSubagents + workspace-first resolution)
├── rules/                   # Consolidated rule file (installed to rules-sdd-assistant/)
│   └── sdd-rules.md         # 155 lines · 95 prefix-formatted rules (50 always-on + 45 conditional across 3 ### sub-headings)
├── specs/                   # SDD specification documents
│   ├── constitution.md      # living repo-wide policy
│   ├── requirements.md      # living repo-wide requirements
│   ├── plan.md              # living roadmap overview & phase dependencies
│   ├── decisions.md         # optional — append-only ADRs
│   ├── risk-register.md     # optional — risk tracking
│   ├── spec-index.md        # optional — capability traceability map
│   └── phases/              # permanent phase-NN/ directories (frozen in place at close)
│       └── phase-<NN>/
│           ├── plan.md      # hard limit: <= 1,000 lines (active/new phases; D-24)
│           ├── tasks.md     # hard limit: <= 1,000 lines (active/new phases; D-24)
│           ├── validation.md
│           └── notes.md     # 7-section retrospective added at close
├── docs/                    # User-facing reference docs
│   ├── INSTALL.md
│   └── ARCHITECTURE.md
├── skills/                  # Skills collection (Bob skill definitions — 23 skills)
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
│   ├── task-review/
│   ├── task-merge/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── git-workflows/
│   ├── gh-cli-workflows/
│   ├── qa-bash/
│   ├── qa-go/
│   ├── qa-powershell/
│   ├── qa-python/
│   ├── qa-rust/
│   ├── subagent-creator/
│   └── skill-creator/
├── templates/               # Canonical authoring templates
│   ├── skills/
│   └── modes/
├── agent_personas/          # Agent personas for subagents (17 files)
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
│   └── tests/               # Offline test suites (test_install_uninstall.sh, test_validate_agent.py)
├── install.sh               # End-user installer & surgical uninstaller (macOS/Linux; --uninstall / -u)
├── install.ps1              # End-user installer & surgical uninstaller (Windows; -Uninstall / -u)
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
| [`specs/risk-register.md`](specs/risk-register.md) | Known risks, mitigating tasks, and validation gates |
| [`specs/spec-index.md`](specs/spec-index.md) | Capability traceability index across phases |
| [`specs/phases/`](specs/phases/) | Permanent per-phase `plan.md`, `tasks.md` (≤ 1,000 lines for active/new phases per `D-24`), `validation.md`, and `notes.md` |
| [`specs/plan.md`](specs/plan.md) | Multi-phase roadmap with status and phase dependencies |

## Skill Metadata

All 23 skills conform to the canonical authoring templates in `templates/skills/` (adapted to the
flat `skills/<name>/` directory layout) and follow the subagent-free skill contract: skills are
self-contained procedural workflows without delegation metadata or boilerplate companion files,
carry a `## ⚠️ Mandatory Rules` table (enforcing `ask_followup_question`), stay ≤ 500 lines, and
include `## Contents` tables of contents in every `references/*.md` file. Installed runtime
assets and skill support files (`modes/`, `rules/`, `agent_personas/`, `skills/*/SKILL.md`,
and `README.md`/`references/*.md`/`templates/*.md`/`evals/*.json`) also satisfy the 3-class
post-install portability invariant with zero repo-only dead references incl. unguarded
`rules/sdd-rules.md` (`scripts/ci-lint.sh` Passes 1–5 across 227 files;
`scripts/validate-skill.sh` Checks 1–10).

## Version Policy

All skills in this workspace carry a `metadata.version` field. The initial version is `"1.0"`.
When a new git tag is created, `release-prepare` updates all skill metadata versions to match
the new MAJOR.MINOR before tagging. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the release checklist.

## License

This repository is licensed under the **Apache License, Version 2.0** — see [`LICENSE`](LICENSE) for the full text.

`skills/skill-creator/LICENSE.txt` is retained alongside root `LICENSE` for standalone packaging under Apache License 2.0 §4(a).

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.
