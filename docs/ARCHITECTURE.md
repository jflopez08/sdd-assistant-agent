# Architecture Overview — SDD Assistant

This document describes the full repository structure, skill inventory, agent persona inventory,
workflow diagrams, and governance references for **SDD Assistant**
(`sdd-assistant-agent`, `jflopez08/sdd-assistant-agent`).

---

## Overview

**SDD Assistant** is a curated bundle of a custom Bob mode, self-contained skills, and agent
personas that implement the complete spec-driven development (SDD) lifecycle — from project
initialization and phase management, through structured task execution, quality assurance, and
automated release publishing.

The repository ships **23 skills**, **17 agent personas**, and **1 consolidated rule file**
(`rules/sdd-rules.md`), licensed under Apache License 2.0 (root [`LICENSE`](../LICENSE);
`skills/skill-creator/LICENSE.txt` retained for Apache 2.0 §4(a) standalone packaging). Skills provide self-contained, subagent-free natural-language workflows
that Bob follows directly when triggered. Custom agents in `agent_personas/` remain independently
invocable (via `@agent:<name>` or modes) and can invoke skills via `use_skill` for focused,
isolated workloads (e.g., running QA checks or freezing phase artifacts).

### Key design principles

- **Spec-driven**: All project work is governed by living repo-wide documents in `specs/`
  (`constitution.md`, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`,
  `spec-index.md`) and permanent phase-scoped documents in `specs/phases/phase-<NN>/`
  (`plan.md`, `tasks.md`, `validation.md`, and `notes.md` at close). Work is never started
  outside the active phase task list.
- **Freeze-in-place phase cadence & universal ≤ 1,000-line cap (`D-24`)**: Work is organized
  into numbered phases stored permanently under `specs/phases/phase-<NN>/`. Each phase ends by
  flipping status metadata (`Status: 🔵 Active` → `Status: 🔒 Frozen`) in place and writing a
  7-section `notes.md` — no file moves or root trimming. All active and new
  `specs/phases/phase-<NN>/{plan,tasks}.md` files must not exceed 1,000 lines (`wc -l <= 1000`;
  pre-existing `Status: 🔒 Frozen` phases are exempt), enforced by `scripts/ci-lint.sh` Pass 3
  for `NN >= 32` and any non-frozen phase.
- **Skill-per-command**: Each Bob skill owns one well-bounded workflow (e.g., `task-implement`,
  `release-publish`). Skills compose by calling each other sequentially; they do not share state.
- **Independently invocable custom agents & `allowedSubagents:` orchestration**: Skills remain
  strictly subagent-free (`DEC-P31-01`) and execute inline. Custom agents in `agent_personas/`
  are independently invocable via `@agent:<name>` and are declared in `modes/sdd-assistant.yaml`
  under IBM Bob's native `allowedSubagents:` flat multi-line YAML block-list (**19 entries**:
  17 custom personas from `agent_personas/*.md` plus 2 IBM Bob built-in agents `explore` and
  `general` for ad-hoc/exploration delegation only; enforced by
  `scripts/ci-validate-personas.sh` Check 4).
  `modes/sdd-assistant.yaml` (**897 lines**, literal `|-` YAML block scalars for `whenToUse`/`customInstructions`) retains only critical orchestrator rules inline, DRYly consolidates
  `SUBAGENT DELEGATION` (`C-20`, with bounded small-edit inline clause), `NORMATIVE RULES` (skipping redundant `read_file` when
  already injected as a project rule, loading `.bob/rules-sdd-assistant/sdd-rules.md`
  workspace-first with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`, and stopping
  with GitHub URL + `install.sh` / `install.ps1` commands if absent from both context and
  disk), **Gate Pre-Approval Handoff** (named gates `GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE` exact payload + invalidation), **Runner
  Input Derivation** (explicit named inputs incl. `branch` via `git branch --show-current` for headless Step 1.5 inference, `scope: "pre-merge"`/`"all"`,
  `run_full_suite: true`, JSON failure fields), **Headless Delegated Execution**, compact
  5-row `STANDALONE OPERATIONS` quick-dispatch table + concise GitHub issue ops note, `"create a GitHub issue"` /
  `"label and assign issue"` `whenToUse` triggers, explicit Knowledge Capture owners (incl.
  `D-21` & OS-aware portable `sdd-rules.md` sync), optional `phase` input + active/frozen/no-`specs/`
  prerequisites & conflict-free release/rotation orderings, and authoritative `Abbreviated
  walkthroughs` banner + Examples 1/2/4, resolves
  agents workspace-first from `.bob/agents/` with global fallback `~/.bob/agents/`, invokes
  parent skills via `use_skill(skill_name: "<skill>")` with prose parameters, supplies caller
  `date` across `9/9` `sdd-spec-author`/`sdd-snapshot-agent` spawns, runs an OS-aware `D-06`
  concurrency pre-check in Task Planning, supports 5-input Code Review (`blocking_findings` / `non_blocking_findings`) & lossless verdict
  translation, includes the **GitHub Issue-to-Plan** workflow/option & triggers (Step 1
  `milestone`, Step 3b `requirements.md` Mode 2 + opt-in `DEC-P<NN>-<XX>` via `sdd-spec-author`
  with `C-05`/`D-06`, Step 5b active-phase `Insert-Task` via `sdd-phase-planner` →
  `sdd-spec-validator`, Step 6 `status:*`/legacy fallback parent-only), updates Workflow 5
  (Stage 1 `--with-issues` parallel pairing keeping `sdd-spec-validator` offline, Stage 2
  parent-side `gh-workflows-runner` closeout audit, Completion `#149` promotion pointer), updates
  Bootstrap (`audited by sdd-spec-validator`) & Release (`five-stage pipeline`) Purpose
  wording, tags all 23 **`AVAILABLE SKILLS`** inline across 3 execution tiers + meta tier (`[parent]`,
  `[dual: <persona> / parent]`, `[delegated: <persona>]`, `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]` for `sdd-plan`, `[task-implementer / ad-hoc parent]`,
  plus explicit `C-20` Stage 3 parent inline exception on `sdd-tasks`), simplifies all 6
  `sdd-spec-validator` spawns (no mandatory parent `wc -l`/`Measure-Object -Line`
  pre-computation), configures Task Execution (`--no-pr`/`--base` Inputs, numeric `T03-01`,
  Stage 2 `run_full_suite: false` with `qa-runner-*` `scope: "all"` / `run_full_suite: true`
  fallback, Stage 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL` `GATE-COMMIT` block, Stage 5
  `diff_range`/deferred merge), splits `task-verifier` (`overall_status`) vs. `qa-runner-*`
  (`blocking_issues` non-`null`) fail-fast criteria and pairs conditional `GATE-PUSH` (`C-19`) with
  `GATE-MERGE` (`C-17`) when `--strategy rebase` pushes `--force-with-lease`, pairs a compact
  Shared Stage 0 branch/landing rule with 1-line workflow
  pointers, marks optional workflow stages explicitly with workflow-scope precedence (zero
  hardcoded `default: main` in Release Pipeline; Stage 1 `release-prepare` is the sole
  `CHANGELOG.md` writer; Stage 2 pairs conditional `GATE-PUSH` `C-19` with `GATE-MERGE` `C-17` for
  `--strategy rebase`; Stage 4 `release-publish` is verify-only with delegated post-publish
  QA & OS-aware artifact cleanup), and enforces mandatory per-workflow subagent delegation
  (`C-20`) passing `name: "<persona>"` with precedence over generic inline defaults — while
  personas apply least-privilege `groups:` scoping (read-only or allow-listed OS-aware
  `execute`, write-only without `execute`, or scoped single-task execution without recursive
  orchestration or unconfirmed git/release mutations) and return structured JSON.
- **Post-install portability invariant (`ci-lint.sh` Pass 5)**: 3-class scanning across
  **227 files** — `42` primary runtime assets (`modes/sdd-assistant.yaml`, `rules/sdd-rules.md`,
  17 `agent_personas/*.md` excl. `AGENTS.md`, and 23 `skills/*/SKILL.md`) plus `185` skill
  support files (`README.md`, `references/*.md`, `templates/*.md` incl.
  `skills/gh-cli-workflows/templates/issue-remediation-plan.md`, `evals/*.json`) — must
  remain self-contained in consumer repos without dead repo-only references
  (`specs/root-files-conventions.md`, `phase-file-examples`, `DEC-P*`, `DEC-0*` [exempt only
  for illustrative ADR examples in `sdd-governance/SKILL.md`], `specs/constitution.md §*`, bare
  `§2.6`/`§7.[56]`, `"Phase 32+"`, unguarded `agent_personas/`, unguarded
  `rules/sdd-rules.md`, unguarded `"this repository('s)? root"`, and
  `docs/INSTALL.md`/`scripts/release.sh` in non-skill assets).
- **DRY cross-platform OS-awareness (`DEC-P39-04`)**: Linux/macOS and Windows/PowerShell
  command and path equivalents are maintained across `rules/`, `modes/`, `agent_personas/`,
  and `skills/` (keeping every `SKILL.md <= 500` lines), alongside unified `run_checks.sh`
  (`.ps1` where applicable) search order across all 5 `qa-runner-*` personas.
- **Conventional commits — task, phase & non-task branching (`S-25`, `D-23`)**: Supports
  per-task branches (`feature/<task-id-lowercase>`), branch-per-phase execution
  (`phase/<NN>-<slug>` or `feature/phase-<NN>` with `--no-pr` intermediate commits,
  configurable `--base <branch>`, `--strategy rebase|squash|merge`, and Step 1.5 branch-name
  inference via `^(feature/)?phase[-/]?0*([0-9]+)`), and canonical non-task branches:
  `docs/<slug>` (specs, docs, bootstrap, knowledge capture), `chore/phase-<NN>-closeout`
  (post-merge phase closeout), and `release/v<X.Y.Z>` (release preparation).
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
sdd-assistant-agent/
├── README.md                        # Human overview, quick-reference skill table, and license
├── CONTRIBUTING.md                  # Version policy, licensing, and release checklist
├── LICENSE                          # Canonical Apache License 2.0 full text
├── VERSION                          # Single source of truth for the current version (e.g. "1.29.0")
├── CHANGELOG.md                     # Keep a Changelog format; updated on every release
│
├── modes/                           # Custom Bob mode definitions
│   └── sdd-assistant.yaml           # SDD Assistant orchestrator mode (critical rules, 19 allowedSubagents, workspace-first resolution)
│
├── rules/                           # Consolidated rule file (installed to rules-sdd-assistant/)
│   └── sdd-rules.md                 # 95 prefix-formatted rules (50 always-on + 45 conditional Skills-Repository Rules)
│
├── skills/                          # All 23 Bob skill directories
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
│   ├── gh-cli-workflows/            # references/ (incl. issues.md, releases.md), templates/ (incl. issue-remediation-plan.md, pr-body.md), scripts/ (issue_triage_summary.py 907L + test_gh_scripts.sh 21/21), evals/, eval-viewer/
│   ├── qa-bash/
│   ├── qa-go/
│   ├── qa-powershell/
│   ├── qa-python/
│   ├── qa-rust/
│   ├── subagent-creator/
│   └── skill-creator/               # retains LICENSE.txt for Apache 2.0 §4(a) standalone packaging
├── templates/                       # Canonical authoring templates
│   ├── skills/                      # Skill templates (SKILL.core.md, SKILL.specialized.md, SKILL.md, references/)
│   └── modes/                       # Mode definition templates
│
├── agent_personas/                  # 17 custom-agent persona Markdown files (1:1 parity with allowedSubagents)
│   ├── gh-workflows-runner.md
│   ├── git-workflows-runner.md
│   ├── qa-runner-bash.md
│   ├── qa-runner-go.md
│   ├── qa-runner-powershell.md
│   ├── qa-runner-python.md
│   ├── qa-runner-rust.md
│   ├── release-changelog-validator.md
│   ├── release-preflight-checker.md
│   ├── release-qa-reviewer.md
│   ├── sdd-phase-planner.md
│   ├── sdd-snapshot-agent.md
│   ├── sdd-spec-author.md
│   ├── sdd-spec-validator.md
│   ├── task-implementer.md
│   ├── task-reviewer.md
│   └── task-verifier.md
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
│           ├── plan.md              # <= 1,000 lines for active/new phases (CI Pass 3)
│           ├── tasks.md             # <= 1,000 lines for active/new phases (CI Pass 3)
│           ├── validation.md
│           └── notes.md             # 7-section retrospective added at close
│
├── scripts/                         # Release automation and CI helpers
│   ├── release.sh                   # Release pipeline (--dry-run propagates to sync-skill-versions.sh; defaults to GH_HOST=github.com)
│   ├── ci-lint.sh                   # Passes 1–5: SKILL.md (1–2), non-frozen <=1,000L (3), sdd-rules.md (4), 3-class portability incl. unguarded rules/sdd-rules.md / 227 files (5)
│   ├── ci-release.sh
│   ├── ci-test.sh                   # validate (37 eval JSONs, test_gh_scripts.sh 21/21, test_validate_commit.sh, test_clean_branches.sh, test_install_uninstall.sh) / personas / syntax (+ py_compile issue_triage_summary.py + pwsh AST on install.ps1) / all
│   ├── ci-validate.sh
│   ├── ci-validate-personas.sh      # Validator parity, Bob schema, skill-group & allowedSubagents parity incl. explore/general allow-list (Checks 1–4)
│   ├── cleanup.sh                   # Idempotent post-release cleanup ([vX.Y.Z] skip)
│   ├── sync-skill-versions.sh
│   ├── test-sync-skill-versions.sh
│   ├── validate-changelog.sh
│   ├── validate-skill.sh
│   ├── grade-skill-evals.py
│   ├── validate_agent.py            # Official Bob custom-agent schema validator (parity with subagent-creator)
│   ├── eval-viewer/                 # Shared eval result viewer
│   └── tests/                       # Offline tests (test_validate_agent.py, test_install_uninstall.sh) and fixtures
│
├── install.sh                       # End-user installer & surgical uninstaller (macOS / Linux; --uninstall / -u)
├── install.ps1                      # End-user installer & surgical uninstaller (Windows; -Uninstall / -u)
└── .github/
    └── workflows/                   # CI/CD pipelines (lint, validate, release)
        ├── agent-persona-lint.yml   # Agent persona parity, Bob schema & unit test CI (T30-11)
        ├── release.yml
        ├── skill-eval.yml
        └── skill-lint.yml           # Runs ci-lint.sh (Passes 1–5) + pwsh AST syntax check on install.ps1
```

### Installer Destinations (Global vs. Workspace-Scoped)

When you run `install.sh` (macOS/Linux) or `install.ps1` (Windows), assets are copied to
either global user directories or a workspace-scoped `<workspace>/.bob/` layout
(`--workspace <path>` / `-w <path>` or `-Workspace <path>`):

| Type   | Global default path                 | Workspace-scoped path (`--workspace` / `-Workspace`) |
|--------|-------------------------------------|------------------------------------------------------|
| Skills | `~/.bob/skills/`                    | `<workspace>/.bob/skills/` |
| Agents | `~/.bob/agents/`                    | `<workspace>/.bob/agents/` |
| Rules  | `~/.bob/rules-sdd-assistant/`       | `<workspace>/.bob/rules-sdd-assistant/` *(mode-scoped; avoids `.bob/rules/` leakage)* |
| Mode   | `~/.bob/settings/custom_modes.yaml` | `<workspace>/.bob/custom_modes.yaml` *(directly under `.bob/`, no `settings/` subdir)* |

The mode entry is merged into `custom_modes.yaml` (existing entry replaced; timestamped
`.bak.*` backup created before modification). At runtime, `modes/sdd-assistant.yaml` resolves
rules and agents **workspace-first** with **global fallback** (`~/.bob/...`). See
[`docs/INSTALL.md`](INSTALL.md) for flags, workspace trust, `.gitignore` hygiene, `--clean`
migration, and override variables.

---

## Skill Inventory

All 23 skills follow the schema defined in [`specs/constitution.md §1.1`](../specs/constitution.md)
and the canonical authoring templates in `templates/skills/` (adapted to the flat
`skills/<name>/` layout): each `SKILL.md` is subagent-free, stays ≤ 500 lines, and includes
`## ⚠️ Mandatory Rules` (`ask_followup_question`), while every `references/*.md` file carries a
`## Contents` TOC. Each skill lives under `skills/<dir-name>/SKILL.md`.

### Core SDD Cycle — 8-Skill Lifecycle & Phase Management

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `sdd-constitution` | SDD Constitution | "create constitution.md", "amend the constitution", "validate constitution.md" | Create, update, and structurally validate `specs/constitution.md` with version history and §7/§8 approval guards. |
| `sdd-requirements` | SDD Requirements | "create specs/requirements.md", "validate requirements", "draft requirements.md" | Create, update, and validate `specs/requirements.md` (problem, users, measurable goals, non-goals, constraints, success criteria). |
| `sdd-plan` | SDD Plan | "plan the next phase", "create specs/plan.md", "draft phase N+1 plan" | Own the living `specs/plan.md` roadmap and permanent `specs/phases/phase-<NN>/plan.md` with `D-24` line-budget formula, `(#<N>)` & `DEC-P<NN>-<XX>` links, and a hard ≤ 1,000-line ceiling (`D-25` Step 1 explicit `--phase <NN>` note; absorbs `sdd-plan-next-phase`). |
| `sdd-tasks` | SDD Tasks | "populate tasks from plan", "update phase tasks", "reorder tasks by dependency" | Own permanent `specs/phases/phase-<NN>/tasks.md` with topological ordering, Workflow 2b `Insert-Task`, `# Manual:` mapping, cycle detection, task records, and a hard ≤ 1,000-line ceiling (absorbs `sdd-populate-tasks`). |
| `sdd-validation` | SDD Validation | "create phase validation.md", "record gate evidence", "audit gate coverage" | Own permanent `specs/phases/phase-<NN>/validation.md` with 6-col `VR-VAL-05` `#<N>`, `V<NN>-<max+1>`, EC/task gate mapping, pre-tag vs. release marking points, and evidence tracking. |
| `sdd-governance` | SDD Governance | "record an ADR", "add a risk", "register a spec", "validate governance docs" | Create, update, and validate `specs/decisions.md` (`DEC-P<NN>-<XX>` seeding), `specs/risk-register.md`, and `specs/spec-index.md`. |
| `sdd-status` | Status (SDD) | "/sdd-status", "audit the active phase specs", "check phase progress" | Read-only cross-document integrity auditor and progress reporter enforcing the ≤ 1,000-line cap and `--with-issues` 3-class drift audit (absorbs `sdd-validate`), plus opt-in gated `--sync` checkpoint mode (zero `CHANGELOG.md` writes; `GATE-COMMIT`/`GATE-PUSH` handoff). |
| `sdd-rotate-phase` | Rotate Phase (SDD) | "/sdd-rotate-phase", "freeze phase XX", "run post-merge closeout for phase 33" | Freeze completed `specs/phases/phase-<NN>/` artifacts in place (`Status: 🔒 Frozen`), closeout audit, `Resolved Issues`, `#149` pointer, write 7-section `notes.md`, update living records (zero `CHANGELOG.md` writes; Step 7.2 `parent-only`), and optionally scaffold `phase-<NN+1>/`. Supports Step 1 explicit `--phase <NN>` note, Step 1.5 branch-name inference, and `--stage phase-branch\|post-merge\|full`. |

### Core SDD Cycle — Task Execution

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `task-implement` | Task Implement | "implement T-01", "work on this task from tasks.md", "start the next task" | Implements a task from `specs/phases/phase-<NN>/tasks.md` by reading its definition, checking dependencies, and executing steps methodically. |
| `task-verify` | Task Verify | "verify T-01", "run tests for task", "validate my implementation" | Runs the task's `Validation block` and the full test suite to confirm correctness and no regressions. |
| `task-review` | Task Review | "review the PR", "review this PR without merging", "task-review" | Strictly read-only unified 5-dimension diff/PR/files review (`--paths`/`--diff`), closing-keyword audit + `#149` pointer, lossless 4-row verdict table, dynamic protected branches, and phase-PR gate audit against `specs/constitution.md` and `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`); hands off to `task-merge`. |
| `task-merge` | Task Merge | "merge the PR", "task-merge", "merge phase/33-consolidation with --strategy squash" | Merge-only PR integration with non-task `S-25` classification, accepted mapped verdicts, dynamic protected branches, confirmation-gated post-merge reconciliation, `GATE-MERGE`/`GATE-PUSH` handoff, and phase-PR completion checks targeting `<base-branch>` (resolved per `D-22`) via `--strategy rebase\|squash\|merge`. |

> **Note:** Tracked task/phase commits and PRs (including `--no-pr` and `--base <branch>`) are handled by `git-workflows` (Workflow 1). For the full end-to-end task pipeline (implement → verify → confirm → commit + PR), use the `sdd-assistant` mode (`modes/sdd-assistant.yaml`). See DEC-043.

### Core SDD Cycle — Release

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `release-prepare` | Release Prepare | "prepare a release", "draft release notes", "what should the next version be" | Analyzes git history since the last tag, proposes the next version bump, includes `D-25` Step 2 + closed-issue enrichment, is the sole `CHANGELOG.md` writer + `release-notes/RELEASE_NOTES.md`, updates optional `README.md` `Current Version` row when present (DRY Optional Scripts & Fallbacks table, `S-04` 3-part quoted semver). |
| `release-publish` | Release Publish | "/release-publish v1.9.0", "cut the release", "tag and publish" | Executes the publish-only release pipeline: verify-only OS-aware `VERSION & Clean-Tree Verification` (zero `git commit`/`--amend`), `GATE-RELEASE`/`GATE-PUSH` handoff, git tag, build, package, GitHub release, mode-delegated post-publish QA (`release-qa-reviewer`), and OS-aware artifact cleanup (`rm -rf` / `Remove-Item`). |

> **Note:** For the full end-to-end release pipeline (prepare → review pause → publish), use the `sdd-assistant` mode (`modes/sdd-assistant.yaml`). See DEC-043.

### Complementary — Version Control

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `git-workflows` | Git Workflows | "commit and open a PR", "/quick-commit", "create a branch", "set up a git worktree", "rebase" | Unified Git workflow skill covering all-5 `S-25` Workflow 1 tracked/non-task commits & PRs (`--no-pr`, `--base`), dynamic protected branches, `GATE-COMMIT`/`GATE-PUSH`/`GATE-PR` handoff, ad-hoc `/quick-commit` pushes, branching (`Scope` column + `(resolved per D-22)` in `branching.md`), harmonized `## Related Issues` / `C-04` lookup ladder / Bash+PowerShell `--body-file`, base sync, `git worktree`, and conflict resolution (absorbs former `task-commit` and `quick-commit`). |
| `gh-cli-workflows` | GitHub CLI Workflows | "create a PR with gh", "triage GitHub issues", "inspect Actions run", "draft a GitHub release" | Structured 4-workflow GitHub CLI (`gh`) skill for PRs & reviews, unified `references/issues.md`, single/multi-issue & milestone reading, ambiguity triage, portable `templates/issue-remediation-plan.md` & `templates/pr-body.md`, `status:*`/`type:*` + legacy labels, `in-progress` → close-with-SHA lifecycle, Actions/CI inspection, and releases/`gh api` automation — mirroring `git-workflows` with stdlib-only `scripts/issue_triage_summary.py` (`907` lines, `python3` / `py -3`), `test_gh_scripts.sh` (`21/21` offline tests), `evals/` (`9` new scenarios across `5` `evals/evals.json` suites, `#146`), `eval-viewer/`, and `references/releases.md` (`5` `example_prompts`, headless `gh-workflows-runner` note). |

### Complementary — Language QA

| Skill Directory | Display Name | Primary Trigger Phrases | Purpose |
|---|---|---|---|
| `qa-bash` | Bash QA | "write a bats test", "set up shellcheck", "format with shfmt" | Comprehensive Bash/POSIX shell QA: `bash -n`, `shellcheck`, `shfmt`, `bats-core`, strict mode, and portability. |
| `qa-go` | Go QA | "write a Go test", "set up golangci-lint", "Go coverage" | Comprehensive Go QA: `go test`, `golangci-lint`, `gofmt`, table-driven tests, and benchmarks. |
| `qa-powershell` | PowerShell QA | "write a Pester test", "run PSScriptAnalyzer", "AST syntax check" | Comprehensive PowerShell QA: AST syntax parsing, `PSScriptAnalyzer`, `Pester` v5, strict mode, and `pwsh`/5.1 compatibility. |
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
They remain independently invocable in Bob via `@agent:<name>` and are declared alongside
IBM Bob's 2 built-in agents (`explore` and `general`, for ad-hoc/exploration delegation only)
in `modes/sdd-assistant.yaml` under IBM Bob's native `allowedSubagents:` flat multi-line YAML
block-list (**19 entries total**; 17/17 custom-persona parity plus 2 built-ins; never delegated
from inside `skills/` per `DEC-P31-01`).
Within `modes/sdd-assistant.yaml`, every defined workflow explicitly assigns its required
subagent persona(s) under mandatory delegation (`C-20`), while mutating git/PR/merge/release
actions remain behind parent confirmation gates. Personas follow least-privilege `groups:`
scoping (e.g., `task-implementer` declares `read`, `edit`, `execute`, `mcp`, `skill`, `todo`
while excluding `mode`, `subagent`, `subtask`, `workflow`) and return structured JSON.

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
parity, `use_skill()` ↔ `skill` group consistency, and `modes/sdd-assistant.yaml`
`allowedSubagents:` parity & `customInstructions` wiring (Check 4) are enforced by
`scripts/ci-validate-personas.sh` (unit-tested in `scripts/tests/test_validate_agent.py`) and
`.github/workflows/agent-persona-lint.yml`.

| Persona File (without extension) | Display Name | Related Skill | Role |
|---|---|---|---|
| `gh-workflows-runner` | gh-workflows-runner | `git-workflows`, `gh-cli-workflows` | Queries a GitHub repository via `gh` CLI and returns a structured report on open PRs, failing workflows, issue backlog health (optional `issue_numbers`/`milestone` with `issue_numbers` precedence, `updatedAt` staleness, `status:*`/`type:*` + legacy labels, and full issue JSON body/comments when requested), and release readiness. |
| `git-workflows-runner` | git-workflows-runner | `git-workflows` | Runs local Git checks (`commit-lint` with optional `commit_message` input falling back to `git log -1`, dynamic `D-22` protected-branch check, `clean_branches.sh` script-level `D-22` fallback `origin/HEAD` → `origin/main` → `origin/master` → `main` → `master` exiting `1` if unresolved, `branch-audit` with phase-branch and `git worktree` awareness, `pre-merge`, hooks) and returns a structured JSON report. |
| `qa-runner-bash` | qa-runner-bash | `qa-bash` | Runs Bash/POSIX shell syntax (`bash -n`), `shellcheck`, `shfmt`, and `bats` checks against a target project and returns a structured QA report. |
| `qa-runner-go` | qa-runner-go | `qa-go` | Runs Go unit tests, linting, and formatting checks against a target module and returns a structured QA report. |
| `qa-runner-powershell` | qa-runner-powershell | `qa-powershell` | Runs PowerShell AST syntax, `PSScriptAnalyzer`, and `Pester` v5 checks against a target project and returns a structured QA report. |
| `qa-runner-python` | qa-runner-python | `qa-python` | Runs Python unit tests, ruff linting, mypy type checks, and format checks against a target project and returns a structured QA report. |
| `qa-runner-rust` | qa-runner-rust | `qa-rust` | Runs Rust unit tests, clippy, rustfmt, and unsafe detection against a target workspace and returns a structured QA report. |
| `release-changelog-validator` | release-changelog-validator | `release-prepare` | Validates both `RELEASE_NOTES.md` and `CHANGELOG.md` against `references/changelog-format.md` using dual-OS path lookup (explicit inline rules only — no `"training knowledge"` fallback) and returns a structured pass/fail report with line-level errors. |
| `release-preflight-checker` | release-preflight-checker | `release-prepare` | Consolidated, language-agnostic release preflight checker (`clean-tree` tolerating untracked `release-notes/RELEASE_NOTES.md`, `tag-check`, and dynamically discovered `test-suite` per `D-22`); points DRYly to canonical 5-step `D-22` `<base-branch>` ladder. |
| `release-qa-reviewer` | release-qa-reviewer | `release-prepare` | Post-publish QA specialist: verifies git tag reachability, GitHub release visibility, CHANGELOG head entry, and install script version references (optional/self-discovered `project context`: `PROJECT_TYPE`, script presence, install script presence). |
| `sdd-phase-planner` | sdd-phase-planner | `sdd-plan`, `sdd-tasks`, `sdd-validation` | Permanent `specs/phases/phase-NN/` artifact author strictly scoped to `create \| update` for `plan.md`, `tasks.md`, and `validation.md` (incremental `Insert-Task`) while enforcing the universal ≤ 1,000-line ceiling (`D-24` & `D-06`; phase freeze/closeout belongs exclusively to `sdd-snapshot-agent`). |
| `sdd-snapshot-agent` | sdd-snapshot-agent | `sdd-rotate-phase` | Sole owner of freeze-in-place phase rotation (`full` / `phase-branch` / `post-merge` via `chore/phase-<NN>-closeout` per `S-25`/`C-01`, `D-25` Step 1.5 Option A caller-supplied `phase` or `branch` for `phase-branch` / `phase/*` inference; explicit `phase` required for `post-merge` / non-phase branches), flipping `Status: 🔒 Frozen` and writing 7-section `notes.md` (`groups: [read, edit, skill]`, no `execute`; pre-write caller-supplied `date` & Mode A JSON halt; optional `scaffold_next` in `full`/`post-merge` only with no-overwrite guard, `files_written` reuse & no invented date; zero `CHANGELOG.md` refs). |
| `sdd-spec-author` | sdd-spec-author | `sdd-constitution`, `sdd-requirements`, `sdd-governance`, `sdd-plan` | Repo-wide living SDD specification author managing `specs/*.md` documents (no `execute`; caller-supplied `date` halt & `defer_root_edits` guard). |
| `sdd-spec-validator` | sdd-spec-validator | `sdd-status`, `sdd-validation` | Read-only (`groups: [read, execute, skill]`) SDD schema, cross-doc traceability, and ≤ 1,000-line validator with explicit OS-aware read-only allow-list (Unix: `wc -l`, `grep`, `find`, `date +%Y-%m-%d`, `git branch --show-current`, `git status --short`; PowerShell equivalents; optional `line_counts` cross-check) plus fast `scope: "status-only"` `tasks.md` progress analyst with Step 1.5 branch-name inference (explicit `--phase <NN>` note for `docs/phase-<NN>-plan` / `chore/phase-<NN>-closeout`). |
| `task-implementer` | task-implementer | `task-implement` | Full single-task implementation specialist (`groups:` `read`, `edit`, `execute`, `mcp`, `skill`, `todo`; excludes `mode`, `subagent`, `subtask`, `workflow`; leaves `update_task_checkbox` unset in Stage 1 — `true` standalone Mode B only) executing task steps and validation using `.bob/rules-sdd-assistant/sdd-rules.md`, `.bob/agents/` (`agent_personas/` per `D-09`), and `qa-*` skills while keeping commits, PRs, tags, and merges behind parent confirmation gates. |
| `task-reviewer` | task-reviewer | `task-review` | Independent, strictly read-only 5-input (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`, `review_type: "task \| phase \| pr \| diff \| files"`, `,body` PR fetch + Dimension 1 closing-keyword audit, full-file & no-`specs/` fallback) 5-dimension reviewer with lossless verdict mapping citing `review-checklist.md`, evaluating against `specs/constitution.md`, `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`), active `tasks.md`, and canonical 5-step `D-22`. |
| `task-verifier` | task-verifier | `task-verify` | Headless, language-agnostic task verification runner resolving active `tasks.md` (`D-25`), numeric zero-padded `T<NN>-<XX>` (`T03-01`), discovering project toolchains dynamically (`D-22`), executing `Validation block` + optional test suites, and returning dated JSON evidence with `sdd-tasks`-aligned `suggested_task_record` (no `"Verified "` prefix). |

> **Phase 34 retirement & migration (`DEC-P34-02`, `DEC-P34-03`):** Four retired personas were consolidated in `v1.28.0` and are detected/removed by `install.sh --clean` / `install.ps1 -Clean`: `sdd-status-analyzer.md` → `sdd-spec-validator.md`; `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md` → `release-preflight-checker.md`.

---

## Workflow Diagrams

> **Legend:** Blue = Parent mode / inline execution · Purple = Delegated subagent · Amber (`⏸`) = Human gate / mode branch · Red = Stop / fail-fast · Dashed arrows = Optional or retry/abort paths

### Task Execution Pipeline

The `sdd-assistant` mode orchestrates the full task execution pipeline end-to-end with
mandatory per-workflow subagent delegation (`allowedSubagents:` + `C-20`), keeping
confirmation gates and mutating commit/push/PR/merge actions in the parent thread.

```mermaid
---
config:
  themeVariables:
    fontFamily: "Arial, sans-serif"
  flowchart:
    htmlLabels: false
    padding: 20
---
flowchart TD
    Start(["User: 'run task T34-09'"]):::trigger --> S0

    S0["Stage 0 · Create Branch (Parent)<br/>Per-task, phase branch, or git worktree"]:::parent --> S1

    S1["Stage 1 · Implement (Subagent)<br/>task-implementer → task-implement<br/>No git commits, pushes, or PRs"]:::subagent --> S2

    subgraph S2["Stage 2 · Verify (Parallel Subagents)"]
        direction LR
        S2A["task-verifier<br/>Validation block + D-22 suite"]:::subagent
        S2B["qa-runner-*<br/>Applicable language QA checks"]:::subagent
    end

    S2 -- "pass · dated JSON evidence" --> S3
    S2 -. "fail · fix" .-> S1

    S3["Stage 3 · Task Sync & Pre-Commit Lint<br/>Mark [x] + dated Task record (C-12, D-14)<br/>git-workflows-runner (commit_message)"]:::subagent
    S3 -. "lint fail (C-13)" .-> S1
    S3 -- "lint pass" --> S4G1{{"Stage 4 · ⏸ GATE-COMMIT (C-15)<br/>git-workflows commit"}}:::gate
    S4G1 -- "approved" --> S4G5{{"⏸ GATE-PUSH (C-19)<br/>git-workflows push"}}:::gate
    S4G5 -- "approved" --> S4PR["Pre-PR Check (if not --no-pr)<br/>gh-workflows-runner"]:::subagent
    S4PR --> S4G2{{"⏸ GATE-PR (C-16 · omitted on --no-pr)<br/>git-workflows / gh pr create"}}:::gate
    S4G2 -- "approved" --> S5A

    S5A["Stage 5a · Review (Subagent)<br/>task-reviewer → task-review (read-only)"]:::subagent --> S5B
    S5B{{"⏸ GATE-MERGE Confirmation (C-17)"}}:::gate
    S5B -- "approved" --> S5C
    S5B -. "changes requested" .-> S5Stop(["Stop / Revise PR"]):::stop
    S5C["Stage 5b · Merge (Parent)<br/>task-merge → base-branch"]:::parent

    style S2 fill:none,stroke:#7c3aed,stroke-width:1.5px,stroke-dasharray:5 5

    classDef trigger fill:#f1f5f9,stroke:#475569,color:#0f172a
    classDef parent fill:#e8f1fb,stroke:#2563eb,color:#0f172a
    classDef subagent fill:#f3e8ff,stroke:#7c3aed,color:#1e1b4b
    classDef gate fill:#fef3c7,stroke:#d97706,color:#451a03
    classDef stop fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
```

- **Branching (Shared Stage 0):** `git checkout -b feature/<task-id> <base>`, `git checkout -b phase/<NN>-<slug> <base>`, or `git worktree add ../repo-phase-<NN> origin/<base>`.
- **Pre-Commit Lint & Gates (Stages 3–4):** Drafted `commit_message` is linted by `git-workflows-runner` (`scope: "commit-lint"`; `blocking_issues`/`FAIL` blocks `GATE-COMMIT`) **before** `GATE-COMMIT` (`C-15`) → `GATE-PUSH` (`C-19`) → `gh-workflows-runner` + conditional `GATE-PR` (`C-16`, omitted when `--no-pr`). Stage 2 runs `task-verifier` with `run_full_suite: false` (falling back to `qa-runner-*` `scope: "all"` / `run_full_suite: true` when no QA runner matches). Any failed check after a gate re-opens that gate before proceeding.
- **Merge (Stage 5b):** `task-merge --strategy rebase|squash|merge` targeting `<base-branch>` (conditional `GATE-PUSH` `C-19` paired with `GATE-MERGE` `C-17` when `--strategy rebase` pushes `--force-with-lease`; `--no-pr` uses `diff_range` review and defers merge).

### Two-Phase Release Pipeline (orchestrated by `sdd-assistant` mode)

Repo-agnostic two-phase release workflow ensuring preflight checks never fail on pipeline-generated files:

```mermaid
---
config:
  themeVariables:
    fontFamily: "Arial, sans-serif"
  flowchart:
    htmlLabels: false
    padding: 20
---
flowchart TD
    Start(["User: 'do the full release'"]):::trigger --> S0

    subgraph S0["Stage 0 · Baseline Preflight on clean base-branch (Subagents)"]
        direction LR
        P1["release-preflight-checker<br/>clean-tree, tag-check, D-22 tests"]:::subagent
        P3["gh-workflows-runner<br/>open PRs, CI + release readiness"]:::subagent
    end

    S0 -- "pass" --> S1["Stage 1 · Release Prep on release/vX.Y.Z<br/>release-prepare + release-changelog-validator"]:::parent
    S0 -. "fail" .-> Fail(["Fix blockers before release"]):::stop
    S1 --> S2["Stage 2 · Land Release Prep PR<br/>git-workflows + task-merge (GATE-COMMIT/PUSH/PR/MERGE + cond. GATE-PUSH or C-01)"]:::parent
    S2 --> S3["Stage 3 · Final Pre-Tag Preflight<br/>release-preflight-checker on base-branch"]:::subagent
    S3 --> G45{{"⏸ GATE-RELEASE (C-18) + GATE-PUSH (C-19 Tag Push)"}}:::gate
    G45 -- "approved" --> S4["Stage 4 · Publish (Parent)<br/>release-publish + release-qa-reviewer"]:::parent
    G45 -. "rejected" .-> Abort(["Abort release"]):::stop

    style S0 fill:none,stroke:#7c3aed,stroke-width:1.5px,stroke-dasharray:5 5

    classDef trigger fill:#f1f5f9,stroke:#475569,color:#0f172a
    classDef parent fill:#e8f1fb,stroke:#2563eb,color:#0f172a
    classDef subagent fill:#f3e8ff,stroke:#7c3aed,color:#1e1b4b
    classDef gate fill:#fef3c7,stroke:#d97706,color:#451a03
    classDef stop fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
```

### SDD Phase Rotation Pipeline (`sdd-rotate-phase`)

Supports single-branch `--stage full` (default) and two-stage branch-per-phase closeout
(`--stage phase-branch` pre-PR with zero shared root edits, followed by `--stage post-merge`
on `<base-branch>` after the phase PR lands). Phase resolution includes Step 1.5 branch-name
inference (`^(feature/)?phase[-/]?0*([0-9]+)`).

```mermaid
---
config:
  themeVariables:
    fontFamily: "Arial, sans-serif"
  flowchart:
    htmlLabels: false
    padding: 20
---
flowchart TD
    Start(["User: /sdd-rotate-phase"]):::trigger --> R1

    R1["Resolve and Audit (Subagent)<br/>--phase → branch regex → sdd-status (≤ 1,000 lines)"]:::subagent
    R1 -- "gates pass" --> R2
    R1 -. "audit fails" .-> RFail(["Fix spec / gate issues"]):::stop

    R2["Stage 1 · Freeze in Place (Subagent)<br/>Flip Status: 🔵 Active → 🔒 Frozen<br/>Write 7-section phase-NN/notes.md"]:::subagent --> Mode{"--stage"}:::gate

    Mode -- "full" --> R3
    Mode -- "phase-branch" --> PR["Commit frozen phase dir (Parent)<br/>Open + merge phase PR first"]:::parent
    PR -- "post-merge on base-branch" --> R3

    R3["Stage 2 · Post-Merge Living Docs (Parent)<br/>chore/phase-NN-closeout · specs/plan.md, specs/phases/README.md<br/>Optionally scaffold next phase"]:::parent --> R4

    R4["Commit Rotation (Parent)<br/>Conventional commit → push / open PR"]:::parent

    classDef trigger fill:#f1f5f9,stroke:#475569,color:#0f172a
    classDef parent fill:#e8f1fb,stroke:#2563eb,color:#0f172a
    classDef subagent fill:#f3e8ff,stroke:#7c3aed,color:#1e1b4b
    classDef gate fill:#fef3c7,stroke:#d97706,color:#451a03
    classDef stop fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
```

### QA Check Pipeline (Language Skills: `qa-bash`, `qa-go`, `qa-powershell`, `qa-python`, `qa-rust`)

```mermaid
---
config:
  themeVariables:
    fontFamily: "Arial, sans-serif"
  flowchart:
    htmlLabels: false
    padding: 20
---
flowchart TD
    Start(["User: 'run all Go checks'"]):::trigger --> QA

    subgraph QA["Execute QA Checks Inline"]
        direction LR
        Q1["Unit tests<br/>go test ./..."]:::parent
        Q2["Lint checks<br/>golangci-lint"]:::parent
    end

    QA -- "collect results" --> Synth["Synthesize Report (Parent)<br/>Merge test + lint results inline"]:::parent
    Synth -- "all pass" --> Pass(["Unified QA Report (Pass)"]):::parent
    Synth -. "non-zero exit" .-> Fail(["Fail-Fast QA Report"]):::stop

    style QA fill:none,stroke:#2563eb,stroke-width:1.5px,stroke-dasharray:5 5

    classDef trigger fill:#f1f5f9,stroke:#475569,color:#0f172a
    classDef parent fill:#e8f1fb,stroke:#2563eb,color:#0f172a
    classDef stop fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
```

---

## Skill Interactions

The following summarizes how `modes/sdd-assistant.yaml` orchestrates workflows using
`allowedSubagents:` (mandatory per-workflow delegation per `C-20`, with critical-only inline
rules pointing to `.bob/rules-sdd-assistant/sdd-rules.md` workspace-first or global fallback
`~/.bob/rules-sdd-assistant/sdd-rules.md`) and how skills compose inline (skills never
delegate to subagents per `DEC-P31-01`; personas invoke skills via `use_skill`):

### System Architecture

```mermaid
---
config:
  themeVariables:
    fontFamily: "Arial, sans-serif"
  flowchart:
    htmlLabels: false
    padding: 20
---
flowchart TD
    User(["User Prompt / Slash Command"]):::trigger --> Mode

    Mode["sdd-assistant Mode (Parent)<br/>modes/sdd-assistant.yaml<br/>Critical orchestrator rules inline"]:::parent

    Mode -- "loads 95 rules" --> Rules["Consolidated Rules<br/>sdd-rules.md (C-00..C-20, S, T, D)<br/>.bob/ workspace-first → ~/.bob/ fallback"]:::asset

    Mode -- "spawn_subagent (C-20)<br/>allowedSubagents (19: 17 + 2 built-ins)" --> Personas

    subgraph Personas["17 Custom Agent Personas (.bob/agents/ → ~/.bob/agents/)"]
        direction LR
        P1["SDD + Planning<br/>spec-author, phase-planner,<br/>spec-validator, snapshot"]:::subagent
        P2["Task + QA<br/>implementer, verifier,<br/>reviewer, qa-runner-*"]:::subagent
        P3["Git + Release<br/>git/gh-workflows-runner,<br/>preflight, changelog, qa"]:::subagent
    end

    Mode --> Gate{{"⏸ Human Confirmation Gates<br/>ask_followup_question"}}:::gate
    Gate -- "approved mutations" --> MutSkills["Mutating Skills (Parent)<br/>git-workflows, gh-cli-workflows,<br/>task-merge, release-prepare/publish"]:::parent

    Personas -- "use_skill (no recursive delegation)" --> Skills["23 Subagent-Free Skills<br/>DEC-P31-01 · .bob/skills/ → ~/.bob/skills/"]:::asset

    Skills <--> Specs[("specs/ Living Docs +<br/>specs/phases/phase-NN/")]:::storage
    MutSkills <--> Specs

    style Personas fill:none,stroke:#7c3aed,stroke-width:1.5px,stroke-dasharray:5 5

    classDef trigger fill:#f1f5f9,stroke:#475569,color:#0f172a
    classDef parent fill:#e8f1fb,stroke:#2563eb,color:#0f172a
    classDef subagent fill:#f3e8ff,stroke:#7c3aed,color:#1e1b4b
    classDef gate fill:#fef3c7,stroke:#d97706,color:#451a03
    classDef asset fill:#ecfdf5,stroke:#059669,color:#064e3b
    classDef storage fill:#f8fafc,stroke:#64748b,color:#0f172a
```

| Orchestrator / Skill | Calls / Uses | When |
|---|---|---|
| `sdd-assistant` mode | `allowedSubagents:` (19 entries: 17 custom personas + built-in `explore`/`general` via `spawn_subagent`) | Mandatory per-workflow delegation (`name: "<persona>"` + precedence over generic defaults) across Code Review, SDD Setup/Planning, Task Execution, Release Preflight/QA, and Phase Cadence/Rotation; built-in `explore`/`general` reserved for ad-hoc exploration/delegation only |
| `sdd-assistant` mode | `git-workflows`, `gh-cli-workflows`, `task-merge`, `release-prepare`, `release-publish`, `sdd-status --sync` | Parent-mode execution via `use_skill(skill_name: "<skill>")` (prose parameters) behind mandatory `ask_followup_question` confirmation gates; `release-prepare` drafts canonical `release-notes/RELEASE_NOTES.md` |
| `sdd-rotate-phase` | `sdd-status` (skill) | Read-only phase readiness audit before freeze-in-place rotation |
| Custom agents (`agent_personas/*`) | `skills/*` via `use_skill` | Delegated or independently invoked persona leveraging a focused skill |

### Promoted CI Parity Gates & Release Dry-Run

- **`scripts/ci-lint.sh` Passes 1–5:** Runs `SKILL.md` YAML/metadata (Pass 1), skill structure & subagent-free checks via `validate-skill.sh` (Pass 2), universal `<= 1,000`-line cap on `NN >= 32` and non-frozen `specs/phases/phase-<NN>/{plan,tasks}.md` (Pass 3), `rules/sdd-rules.md` prefix format / ≥ 95 rules / zero trailing suffixes / zero stray `rules/[0-9][0-9]-*.md` files (Pass 4), and **Pass 5** 3-class post-install portability scan across **227 files** (`42` primary runtime assets + `185` skill support files: `README.md`, `references/*.md`, `templates/*.md` incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`, `evals/*.json`, blocking `"Phase 32+"`, `specs/root-files-conventions.md`, unguarded `agent_personas/`, unguarded `rules/sdd-rules.md`, and unguarded `"this repository('s)? root"`).
- **`scripts/ci-validate-personas.sh` Check 4:** Enforces exact parity between `agent_personas/*.md` stems plus allow-listed IBM Bob built-in agents (`explore`, `general`) and `modes/sdd-assistant.yaml` `allowedSubagents:` (no duplicates), and confirms every custom persona stem appears in `customModes[0].customInstructions`.
- **`scripts/ci-test.sh` & `.github/workflows/skill-lint.yml`:** `ci-test.sh validate` runs `ci-validate.sh`, automated `37`-file `skills/*/evals/*.json` JSON/schema validation (supporting both list & dict `evals.json` and `trigger`/`should_trigger` `train.json`), `skills/gh-cli-workflows/scripts/test_gh_scripts.sh` (`21/21` offline unit tests), `skills/git-workflows/scripts/test_validate_commit.sh` (24/24 dual-validator unit tests for 11-type `S-26`), `skills/git-workflows/scripts/test_clean_branches.sh` (14/14 branch-cleanup unit tests), and `scripts/tests/test_install_uninstall.sh` (6 offline scenarios, 74 assertions verifying surgical `--uninstall`/`-u` and workspace+global fallback isolation); `ci-test.sh syntax` checks `scripts/*.sh`, `scripts/tests/test_install_uninstall.sh`, `skills/gh-cli-workflows/scripts/*.sh`, `skills/git-workflows/scripts/*.sh`, and `install.sh` with `bash -n`, `skills/gh-cli-workflows/scripts/issue_triage_summary.py` with `python3 -m py_compile`, plus a conditional `pwsh` AST syntax check on `install.ps1` (always executed in `.github/workflows/skill-lint.yml` on `ubuntu-latest`).
- **`scripts/release.sh --dry-run`:** Supports `--dry-run` (and `DRY_RUN=true`) to propagate `--dry-run` to `sync-skill-versions.sh` via `run_sync` and skip commit, tag, push, and GitHub release creation steps, defaulting to `GH_HOST=github.com`.

---

## Governance References

The following normative documents govern the conventions enforced by these skills:

| Document | Location | What It Governs |
|---|---|---|
| Constitution | [`specs/constitution.md`](../specs/constitution.md) | Overarching project principles, managed directories, and policy constraints |
| Requirements | [`specs/requirements.md`](../specs/requirements.md) | Functional and non-functional requirements for the skill collection |
| Decision Register | [`specs/decisions.md`](../specs/decisions.md) | Architectural decisions (DEC-001 onwards) with rationale and alternatives |
| Risk Register | [`specs/risk-register.md`](../specs/risk-register.md) | Known risks and mitigations |
| Validation & Phase Specs | [`specs/phases/`](../specs/phases/) | Permanent per-phase `plan.md`, `tasks.md` (≤ 1,000 lines for active/new phases per `D-24`), `validation.md`, and `notes.md` |
| Roadmap | [`specs/plan.md`](../specs/plan.md) | Multi-phase roadmap with status, version ranges, and phase dependencies |

### Rule Files

Rule definitions live in the single consolidated file [`rules/sdd-rules.md`](../rules/sdd-rules.md)
(installed to `<workspace>/.bob/rules-sdd-assistant/sdd-rules.md` for workspace installs or
`~/.bob/rules-sdd-assistant/sdd-rules.md` globally; resolved workspace-first with global
fallback, failing with an install instruction if neither exists). Consolidated from the former
four numbered files in Phase 33 (`DEC-P33-04`), expanded in Phase 34 (`DEC-P34-06`) by
consolidating non-critical orchestrator rules out of the custom mode YAML, and reorganized in
Phase 37 (`DEC-P37-03`, `#45`) into four general SDD sections plus a conditional 5th
**`Skills-Repository Rules`** section (active only when `SKILL.md` files exist per `D-22`),
it holds **95 unchanged rule IDs** formatted as leading-prefix bullets
(`- (<PREFIX>-<NN>) <Rule-definition>`, zero trailing suffix IDs). **Critical Rules**
overrides all other sections on conflict (`C-00`). Phase 37 added `D-15` `none (<reason>)`
reporting, `D-22` 3-step `<base-branch>` resolution (default `main`), and `D-25` Step 4
fallback; Phase 38 updated `C-14` (`git-workflows` / `gh pr create` after Gate 2), extended
`S-25`/`D-23` with non-task branches (`docs/<slug>`, `chore/phase-<NN>-closeout`,
`release/v<X.Y.Z>`), generalized `D-24` to a universal active/new-phase `<= 1,000`-line cap
(pre-existing `Status: 🔒 Frozen` phases exempt), expanded `D-25` Step 4 to the 4-state
missing-`specs/` precondition (with 4 standalone/read-only exceptions), and stripped repo-only
citations for post-install portability (`ci-lint.sh` Pass 5). Phase 39 amended `C-02`
(`--force`/`-f` forbidden; `--force-with-lease` on personal task/phase branches only after
explicit Gate 5 `C-19` approval naming the branch, never on `<base-branch>`), extended `S-26`
to all 11 standard Conventional Commits types, moved `D-08` next to `D-09` in always-on
`## Documentation & Process Rules` (95 rules preserved), scoped the single canonical
`Skills-Repository Rules (Conditional)` trigger to exclude `.bob/`, `~/.bob/`, and
`$HOME\.bob\`, added `-not -path './.bob/*'` to `T-05`/`T-06`, and added DRY Linux/macOS +
Windows/PowerShell equivalents. Phase 40 (`#89`, `#91`) relocated 18 source-repository rules
(`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) under
`## Skills-Repository Rules (Conditional)` (**55 always-on + 40 conditional = 95 rules**
preserved; `D-08` remains always-on), added the `set -uo pipefail` aggregator exception +
PowerShell strict mode to `S-15`, and defined the canonical **5-step `D-22` `<base-branch>`
resolution ladder**. Phase 41 (`#98`–`#110`) relocated `S-20`–`S-24` (keeping `S-22`
advisory) under `## Skills-Repository Rules (Conditional)` (**50 always-on + 45 conditional =
95 unchanged rule IDs**; `S-25`–`S-27`/`S-30` and `D-08` remain always-on), standardized
`T-10` on `Validation block`, and updated `D-03` to reference `(resolved per D-22)`. Phase 43
(`#124`*, `#125`*, `#126`*, `#136`; **155 lines**, 95 rules preserved) added a Pass-4-safe
4-row Markdown prefix lookup table to the header, added an OS-aware `D-08`/`D-09` vs.
`D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary sentence and 3 `###` sub-headings inside
`## Skills-Repository Rules (Conditional)`, added a bounded `C-20` small-edit inline clause,
required explicit `--phase <NN>` in `D-25` Step 1.5 for `chore/phase-<NN>-closeout` and
`docs/phase-<NN>-plan`, and unified task IDs to canonical zero-padded numeric `T<NN>-<XX>`
(incl. `D-03` `T02-01`). See
[`specs/constitution.md §2.5`](../specs/constitution.md) for the consolidation policy.

| Precedence | Section in `rules/sdd-rules.md` | Rule Set | Rule IDs | Count |
|---|---|---|---|---|
| 1 (highest) | Critical Rules (Highest Precedence) | Mandatory constraints | C-00 … C-20 | 21 |
| 2 | Code Style Rules | Coding conventions | S-25 … S-27, S-30 | 4 |
| 3 | Testing Rules | Testing standards | T-07 … T-10 | 4 |
| 4 | Documentation & Process Rules | Documentation & process standards | D-03, D-04, D-06 … D-18, D-21 … D-26 | 21 |
| 5 (conditional — excludes `.bob/`, `~/.bob/`, `$HOME\.bob\`; 3 `###` sub-headings) | Skills-Repository Rules (Conditional) | Skill metadata, script safety, sync & authoring rules | S-01 … S-24, S-28, S-29, S-31 … S-33, T-01 … T-06, T-11 … T-15, D-01, D-02, D-05, D-19, D-20 | 45 |
