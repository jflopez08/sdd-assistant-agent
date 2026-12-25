# SDD Assistant Agent for Bob — Requirements

## Problem Statement

The `sdd-assistant-agent` (`jflopez08/sdd-assistant-agent`) repository ships the **SDD Assistant agent for Bob** — a coherent
bundle consisting of a custom mode (`sdd-assistant`), a curated collection of 23 Bob skills,
17 headless subagent personas, a consolidated rule file (`rules/sdd-rules.md`, 95 rules), and canonical authoring templates
(`templates/skills/`, `templates/modes/`) — providing end-to-end guidance for
spec-driven development (SDD) workflows, licensed under the **Apache License 2.0** (canonical root `LICENSE`; retaining `skills/skill-creator/LICENSE.txt` only).

Over successive development phases (Phases 1 through 38, targeting `v1.32.0`), the repository has evolved from an
ad-hoc skill collection into a mature, rigorously tested, and fully automated agent bundle.

### Core Problems Addressed & Current Status

1. **Complete SDD Lifecycle & Authoring Guidance** — Teams need structured, verifiable workflows for spec-driven
   development (project bootstrapping, multi-phase roadmap planning, task breakdown with dependency
   ordering, step-by-step implementation, isolated verification, conventional commits with PRs, code
   review, GitHub CLI operations, skill/persona authoring, and release automation). ✅ **Resolved** across 23 skills in `skills/` and the `sdd-assistant` mode.

2. **Mode-Level Orchestration & Tool Access** — Complex SDD workflows require custom mode orchestration
   with full tool permissions, clear behavioral rules, structured lifecycle workflows, and strict verification gates.
   ✅ **Resolved** via `modes/sdd-assistant.yaml` with 10 tool groups, `allowedSubagents:` parity (17 custom personas
   plus IBM Bob built-in `explore` and `general` agents — 19 entries total; `DEC-P37-01`), and custom workflow prompts.

3. **Custom Agents & Context Optimization** — Heavy, repetitive, or parallel workloads (e.g. running
   multiple QA tools, inspecting git status, validating changelog format, snapshotting phase artifacts) risk
   exhausting or polluting the main conversation context. ✅ **Resolved** via 17 independently invocable
   custom-agent personas in `agent_personas/` (invocable via `@agent:<name>` or modes; able to invoke
   skills via `use_skill`). Prior skill-level `uses_subagents` metadata and `spawn_subagent` delegation
   were retired in Phase 31 (`DEC-P31-01`).

4. **Rule File Ordering & Lexical Determinism** — Reusable behavioral rules must be loaded deterministically
   by Bob and agent toolchains without platform-dependent sort discrepancies. ✅ **Resolved** via consolidated `rules/sdd-rules.md`
   (95 rules in canonical `- (Letter-##)` prefix format, `DEC-P33-04`, `DEC-P34-06`), including a conditional 5th
   `Skills-Repository Rules` section active only when `SKILL.md` files exist per `D-22` (`DEC-P37-03`).

5. **Universal Cross-Platform & Workspace-Scoped Installation & Surgical Uninstall** — Users require a one-command installer supporting dynamic artifact
   discovery, safe YAML merging for `custom_modes.yaml`, mode-scoped rule installation into `rules-sdd-assistant/`
   (workspace-first `.bob/rules-sdd-assistant/sdd-rules.md`, global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`),
   persona installation into `agents/`, workspace-scoped installation via `--workspace <path>` / `-w <path>` (`install.sh`)
   and `-Workspace <path>` (`install.ps1`) targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}`,
   flags for custom versions, cleaning/migration (`--clean` / `-Clean`), dry runs, and surgical uninstall via
   `-u` / `--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`) across global and workspace scopes
   (preserving unrelated user skills, personas, and custom modes; supporting `--dry-run`/`-DryRun`, env-var overrides,
   offline/piped execution, backup & round-trip YAML validation for `custom_modes.yaml`, optional `--clean`/`-Clean`
   pairing, and idempotency; `DEC-P37-05`).
   ✅ **Updated in Phase 36 (`DEC-P36-01`, `DEC-P36-04`) and Phase 37 (`DEC-P37-05`)** via `install.sh` (macOS/Linux) and `install.ps1` (Windows PowerShell 5.1+).

6. **Continuous Quality & Schema Enforcement** — All skills, agent personas, rule files, and documentation
   must be guarded by strict CI linting and evaluation scripts before PR merges or version tagging.
   ✅ **Resolved** via `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/validate-skill.sh` (Checks 1–10),
   `scripts/validate_agent.py`, `scripts/ci-validate-personas.sh`, and GitHub Actions workflows
   (including `skill-lint.yml` and `agent-persona-lint.yml`). Legacy `scripts/ci-validate-openers.sh` was
   retired in Phase 31 (`DEC-P31-02`).

7. **Skill Template Conformance & Mandatory Rules** — Existing and newly added skills in `skills/`
   must conform to the canonical authoring templates in `templates/skills/` — specifically enforcing the
   `## ⚠️ Mandatory Rules` table (`ask_followup_question`), `## Contents` TOCs in `references/*.md`,
   full `README.md` coverage across all 20 skills, and the ≤ 500-line `SKILL.md` budget.
   ✅ **Resolved in Phase 29 (v1.23.0)**; refined in Phase 31 (`v1.25.0`, `DEC-P31-01`) by retiring
   `uses_subagents`, `## Subagent Delegation`, `spawn_subagent` offload, and boilerplate `subagent-guide.md` /
   `companion-skills.md` files from all skills while preserving universal structural invariants.

8. **Official Bob Custom Agent Alignment & Persona CI Validation** — `skills/subagent-creator/` (renamed
   from `persona-creator` in `T30-01`) and all 13 `agent_personas/*.md` files now conform to the documented
   IBM Bob custom-agent schema (`groups:` across all 10 tool groups including `skill`, optional fields
   `name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`, strict multi-line YAML
   block lists, explicit `use_skill(...)` body guidance where skills are leveraged, and `## Output Constraints`
   per `DEC-P30-01`), validated by `scripts/validate_agent.py` (parity-checked with
   `skills/subagent-creator/scripts/validate_agent.py`), `scripts/tests/test_validate_agent.py`,
   `scripts/ci-validate-personas.sh`, and `.github/workflows/agent-persona-lint.yml`.
   ✅ **Resolved in Phase 30 (v1.24.0)**.

9. **Subagent-Free Skills Architecture** — Official IBM Bob documentation defines skills as self-contained
   workflows and custom agents (`agent_personas/*.md`) as independently invocable agents that can invoke skills
   via `use_skill`. ✅ **Resolved in Phase 31 (v1.25.0)** — removed `metadata.uses_subagents`,
   `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `spawn_subagent` calls, all 14
   `references/subagent-guide.md` files, and all 20 `references/companion-skills.md` files from all 20 skills
   and `templates/skills/`, retired `scripts/ci-validate-openers.sh`, enforced the zero-exemption
   subagent-free skill contract in `scripts/validate-skill.sh` (Checks 1–10), and refreshed governance/docs
   while keeping `agent_personas/*.md` and `scripts/ci-validate-personas.sh` intact (`DEC-P31-01`–`DEC-P31-04`).

10. **Post-Install Portability, DRY Mode/Rules Consolidation & Standardized Non-Task Workflows** — Installed
    runtime assets (`modes/`, `rules/`, `agent_personas/`, `skills/`) must stay self-contained in any consumer
    repository with zero dead repo-only citations, single canonical policy definitions, deterministic branching
    for non-task workflows and closeouts, universal active-phase line-count limits, and a repo-agnostic release
    pipeline. Targeted in Phase 38 (`v1.32.0`, `DEC-P38-01`–`DEC-P38-05`): `scripts/ci-lint.sh` Pass 5
    portability enforcement, DRY `SUBAGENT DELEGATION` / `NORMATIVE RULES` / 4-state `D-25` Step 4 / inline
    3-tier + meta `AVAILABLE SKILLS` tagging (23 skills), canonical `S-25` non-task branches (`docs/<slug>`,
    `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), universal active/new-phase `<= 1,000`-line cap (`D-24`,
    pre-existing frozen phases exempt), and a repo-agnostic two-phase release pipeline.

---

## Users & Personas

### Primary Users

1. **SDD Practitioners & Bob Users** — Software engineers using Bob to author specs, implement backlog tasks,
   run multi-language quality checks, and manage project release tags. They interact with the `sdd-assistant` custom
   mode or invoke skills directly.
2. **Skill & Persona Maintainers** — Authors who create, modify, or extend skills in `skills/`, agent personas in
   `agent_personas/`, or rules in `rules/`. They rely on `constitution.md`, linting scripts, and evaluation suites
   to prevent regressions.
3. **Automated CI/CD & Release Tooling** — GitHub Actions workflows and release scripts (`scripts/ci-release.sh`,
   `scripts/release.sh`, `scripts/sync-skill-versions.sh`) that enforce pull request validity and automate tag cuts.

---

## Goals

### Functional Goals

1. **Comprehensive SDD Cycle Support** — Provide dedicated, modular skills for every phase of the SDD lifecycle:
   - *Spec & Phase Management*: `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`.
   - *Task Execution*: `task-implement`, `task-verify`, `task-commit`, `task-merge`.
   - *Release Management*: `release-prepare`, `release-publish`.
   - *Version Control, GitHub & QA*: `git-workflows`, `gh-cli-workflows`, `qa-bash`, `qa-go`, `qa-powershell`, `qa-python`, `qa-rust`.
   - *Skill & Persona Authoring*: `skill-creator`, `subagent-creator` (backed by canonical templates in `templates/skills/` and `templates/modes/`).

2. **Custom Mode Orchestration** — Provide `modes/sdd-assistant.yaml` configuring role definition, custom instructions,
   single canonical `SUBAGENT DELEGATION — MANDATORY (C-20)` and `NORMATIVE RULES — MANDATORY LOADING (C-00)` blocks
   (with workspace-first `rules-sdd-assistant/` loading, context-injection guard, and actionable install instructions),
   inline 3-tier + meta `AVAILABLE SKILLS` tagging across all 23 skills (`DEC-P38-02`), `allowedSubagents:` parity (17 custom personas plus
   IBM Bob built-in `explore` and `general` agents for ad-hoc/exploration delegation — 19 entries total; `DEC-P37-01`),
   compact Shared Stage 0 non-task branching (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`),
   repo-agnostic two-phase release pipeline (`DEC-P38-03`), 1-line `D-25 Step 4` pointer to the canonical 4-state
   missing-`specs/` fallback (`DEC-P37-04`, `DEC-P38-01`), and 10 tool groups.

3. **Custom Agent Persona Architecture** — Ship 17 Markdown-based custom-agent personas in `agent_personas/`
   conforming to the official IBM Bob custom-agent schema (`groups:`, minimal tool scopes, `## Output Constraints`,
   and JSON-formatted response summaries), independently invocable via `@agent:<name>` or modes and able to invoke
   skills via `use_skill`. Reserved built-in names `explore` and `general` remain forbidden as custom persona filenames
   under `agent_personas/` while enabled in `allowedSubagents:` for ad-hoc/exploration delegation (`DEC-P37-01`).

4. **Deterministic Rule Hierarchy** — Deliver consolidated `rules/sdd-rules.md` (95 rules preserved) covering critical invariants,
   coding styles, testing standards, documentation guidelines, and a conditional 5th `Skills-Repository Rules` section active only
   when `SKILL.md` files exist per `D-22` (`DEC-P37-03`).

5. **Cross-Platform & Workspace-Scoped Installation & Surgical Uninstall** — Provide `install.sh` and `install.ps1` that dynamically discover and install
   all skills (`skills/<name>/`), personas (`agents/`), mode-scoped rules (`rules-sdd-assistant/`), and merge
   the `sdd-assistant` custom mode entry into `custom_modes.yaml` — either globally under `~/.bob/` (`~/.bob/settings/custom_modes.yaml`)
   or workspace-scoped via `--workspace <path>` / `-w <path>` (`install.sh`) and `-Workspace <path>` (`install.ps1`)
   targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` (mode-scoped rules, not workspace-wide `.bob/rules/`),
   with `--clean` / `-Clean` migration retiring legacy pre-v1.30.0 artifacts and surgical `-u` / `--uninstall` (`install.sh`)
   / `-Uninstall` / `-u` (`install.ps1`) removal across global and workspace scopes with `--dry-run`/`-DryRun`, env-var overrides,
   offline/piped execution, backup & round-trip YAML validation removing only `slug: sdd-assistant` from `custom_modes.yaml`,
   optional `--clean`/`-Clean` pairing, and idempotency (`DEC-P37-05`).

6. **Apache License 2.0 Unification** — Ship the repository under the Apache License 2.0 via canonical root `LICENSE`,
   retaining `skills/skill-creator/LICENSE.txt` only (for Apache 2.0 §4(a) standalone packaging) and removing duplicate
   `skills/subagent-creator/LICENSE.txt` (`DEC-P36-02`).

7. **Automated Version Synchronization & Release Pipeline** — Provide automated scripts to synchronize `metadata.version`
   across all 23 `SKILL.md` files from `VERSION` and run preflight checks during release operations.

8. **CI Quality Gates & Template Alignment** — Enforce metadata completeness, YAML frontmatter syntax,
   the subagent-free skill contract (no `uses_subagents`, no `subagent-guide.md`, no `companion-skills.md`,
   no `spawn_subagent` in `SKILL.md`), `templates/skills/` mandatory rules (`ask_followup_question`),
   `references/` `## Contents` TOCs, changelog formatting, Bob custom-agent schema compliance, and evaluation
   suites on every PR and commit.

9. **Scoped Repository Scaffolding** — Provide contextual `AGENTS.md` files at repository root and throughout subdirectories
   (`specs/`, `rules/`, `agent_personas/`, `skills/`, `scripts/`) to orient agents working in those scopes.

### Non-Functional Goals

1. **Idempotency & Non-Destructive Operations** — Installers, version sync tools, and phase rotation scripts must be
   safe to re-run multiple times without data corruption or duplicate entries.
2. **Minimal Surface Area & Modularity** — Skills remain bounded (≤ 500 lines for core `SKILL.md`), delegating detailed
   procedures to `references/` or `templates/`.
3. **Cross-Platform Compatibility** — Scripts and installers run seamlessly across macOS (zsh/bash), Linux (bash),
   and Windows (PowerShell 5.1+).
4. **Context Conservation** — Independently invocable custom agents in `agent_personas/` remain available
   for token-heavy analysis and validation workloads invoked from modes or directly by users (`@agent:<name>`),
   keeping the primary conversation clean while skills stay self-contained and subagent-free.

---

## Non-Goals

1. **Independent Semantic Per-Skill Versioning** — All 20 skills share the monolithic release version defined in `VERSION`.
2. **Binary Distribution** — The bundle distributes pure Markdown, YAML, and Shell/PowerShell scripts; no compiled binaries.
3. **External Registry Hosting** — Distribution relies directly on Git repository cloning and raw URL installer scripts rather
   than third-party package managers.
4. **General-Purpose Application Framework** — The agent is tailored specifically to spec-driven development on the Bob platform.

---

## Primary User Flows

### Flow 1: Complete Task Lifecycle (Implement → Verify → Commit → Merge)

1. **Implement**: User requests task execution; Bob invokes `task-implement` to read `specs/tasks.md`, execute steps, and track progress via `update_todo_list`.
2. **Verify**: Bob runs `task-verify` to execute task verification commands, run unit/integration suites, and produce a verification report.
3. **Commit**: Bob runs `task-commit` to stage changed files, format a conventional commit message, create a feature branch (`feature/<task-id>`), and open a PR.
4. **Merge**: Bob runs `task-merge` to review the diff across 5 quality dimensions, rebase onto `main`, delete the feature branch, and update `specs/tasks.md`.

### Flow 2: Phase Snapshot and Rotation (`sdd-rotate-phase`)

1. User or orchestrator invokes `/sdd-rotate-phase` at phase completion.
2. Skill validates phase exit criteria and archives `specs/plan.md`, `specs/tasks.md`, and `specs/validation.md` into `specs/phases/phase-XX/` inline (standalone `sdd-snapshot-agent` remains available via `@agent:sdd-snapshot-agent` or mode-level orchestration).
3. `specs/phases/README.md` is updated with phase metadata.
4. Root `specs/tasks.md` and `specs/validation.md` are reset and prepared for Phase N+1.
5. All changes are committed with a standardized rotation commit message.

### Flow 3: One-Command & Workspace-Scoped Installation / Upgrade

1. User executes the installer one-liner (globally or with `--workspace <path>` / `-w <path>` on macOS/Linux, `-Workspace <path>` on Windows):
   ```bash
   curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh | bash
   ```
   *(or PowerShell equivalent `irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1 | iex` on Windows)*.
2. Installer clones `jflopez08/sdd-assistant-agent`, discovers all skills, personas, and rules dynamically.
3. Copies skills to `skills/`, personas to `agents/`, and rules to mode-scoped `rules-sdd-assistant/` — under `~/.bob/` globally, or under `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` for workspace-scoped installs (with workspace-first rule resolution and `--clean` / `-Clean` migration retiring legacy artifacts).
4. Merges `modes/sdd-assistant.yaml` safely into `~/.bob/settings/custom_modes.yaml` (or `<ws>/.bob/custom_modes.yaml`).
5. Prints summary report of installed artifacts.
6. To uninstall cleanly without touching unrelated user skills, personas, or modes, users run `install.sh --uninstall` (`-u`) or `install.ps1 -Uninstall` (`-u`), optionally combined with `--workspace`/`-w` (`-Workspace`), `--dry-run`/`-DryRun`, or `--clean`/`-Clean`; uninstall runs offline/piped and is idempotent (`DEC-P37-05`).

### Flow 4: Independently Invocable Custom Agents & Parallel Checks

1. Skills (`release-publish`, `task-verify`, `qa-go`, `qa-python`, `qa-rust`, etc.) execute their checks cleanly inline without skill-level `spawn_subagent` calls.
2. When a user or custom mode (`modes/sdd-assistant.yaml`) wants isolated execution, it invokes a standalone custom agent from `agent_personas/` (e.g. `@agent:release-preflight-checker`).
3. The custom agent executes in an isolated context (invoking skills via `use_skill` when declared in `groups:`) and returns a compact structured summary.

### Flow 5: Automated Release Pipeline

1. Maintainer runs `./scripts/ci-release.sh <version>`.
2. Preflight checks verify a clean working tree and test suite health.
3. `sync-skill-versions.sh` updates `metadata.version` across all 20 `SKILL.md` files to match `<version>`.
4. Git commit and annotated tag `v<version>` are created and pushed.
5. GitHub release is created with release notes.

---

## Constraints & Governance

### Skill & Agent Modification Constraints

- **Skill Authoring Standard:** Any modifications to files in `skills/` must conform to `specs/constitution.md` (§1.1) and the canonical templates in `templates/skills/` (retaining the flat `skills/<name>/` directory layout), include all mandatory frontmatter fields (without `uses_subagents`), include `## ⚠️ Mandatory Rules` (`ask_followup_question`), omit `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, and `references/companion-skills.md`, contain zero `spawn_subagent` mentions in `SKILL.md`, maintain `SKILL.md` line bounds (≤ 500 lines), include `## Contents` TOCs in `references/*.md`, and include a `README.md`.
- **Agent Persona Standard:** Any persona added to `agent_personas/` must be a custom-agent `.md` file conforming to the official IBM Bob schema (`groups:` with multi-line YAML lists, optional `name`/`description`/`modelTier`/`maxTurns`/`allowTools`/`denyTools`, `skill` group + `use_skill(...)` guidance when invoking skills, and `## Output Constraints` per `DEC-P30-01`) with a focused system prompt and structured output schema (`specs/constitution.md` §1.3).
- **Rule File Standard:** Normative rules live in the single consolidated `rules/sdd-rules.md` (95 rules preserved) using the canonical leading-prefix format `- (Letter-##) <Rule-definition>` with zero trailing suffix IDs, organized into four core sections plus the conditional 5th `Skills-Repository Rules` section active only when `SKILL.md` files exist per `D-22` (`specs/constitution.md` §2.5, `DEC-P37-03`).
- **Post-Install Portability Standard:** All four installed runtime asset classes (`modes/`, `rules/`, `agent_personas/`, and `skills/`) must be self-contained in consumer repositories and `~/.bob/` with zero citations to repo-only files (`specs/root-files-conventions.md`, `phase-file-examples/`, `docs/INSTALL.md`, hard-coded `scripts/release.sh`), `DEC-P*` / repo-specific `DEC-0*` IDs, or `specs/constitution.md §*` section numbers (enforced by `scripts/ci-lint.sh` Pass 5, `DEC-P38-05`).
- **Missing-`specs/` Fallback Standard (4-State Model):** When deterministic phase resolution (`D-25` Step 4) runs, repositories classify into four states — (1) uninitialized → stop, report missing paths, offer SDD Setup & Bootstrap; (2) constitution-only → allow Planning / root spec edits, halt execution/rotation; (3) phase-only → halt compliance/governance audits, offer `sdd-constitution` only; (4) both present → proceed via Steps 1 → 1.5 → 2 → 3 — with 4 standalone/read-only exceptions (`DEC-P37-04`, `DEC-P38-01`).
- **Non-Task Branching, Closeout & Universal Phase Line-Count Standard:** Canonical non-task branches (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`) live in `S-25`/`D-23`; `--stage post-merge` runs on short-lived `chore/phase-<NN>-closeout` cut from `<base-branch>` (direct `<base-branch>` commit only with explicit `C-01` approval; `DEC-P38-03`). Active and new `specs/phases/phase-<NN>/{plan,tasks}.md` files obey a universal `<= 1,000`-line cap (`D-24`), with pre-existing `Status: 🔒 Frozen` phases grandfathered/exempt (`DEC-P38-04`).
- **Repo-Agnostic Two-Phase Release Pipeline Standard:** Release orchestration runs baseline clean-tree preflight on `<base-branch>`, performs prep on `release/v<X.Y.Z>`, lands the prep PR via Gates 1/5/2/3 (or explicit `C-01` approval), re-runs final preflight with Gate 4 + Gate 5 tag push, and publishes with post-publish QA — tolerating untracked `release-notes/RELEASE_NOTES.md` during drafting and avoiding hard-coded repo-only scripts (`DEC-P38-03`).
- **Licensing Standard:** The repository is distributed under the Apache License 2.0 via canonical root `LICENSE`; only `skills/skill-creator/LICENSE.txt` is retained alongside root `LICENSE` (`DEC-P36-02`).

### Platform & Environment Constraints

- **Cross-Platform Compatibility:** Shell scripts target POSIX / bash 3.2+ (macOS/Linux). Windows scripts target PowerShell 5.1+.
- **Dependencies:** Relies on standard tooling (`git`, `sed`, `awk`, `grep`, `python3`). Python scripts use the standard library only (no external pip dependencies).

---

## Current Status & Success Criteria

### Operational Status (`v1.32.0` target)

| Area | Current Status | Verification Gate |
|------|----------------|-------------------|
| **Skills Collection** | 23 validated, subagent-free, template-aligned skills in `skills/` (incl. `gh-cli-workflows`, `subagent-creator`, `task-review`, `qa-bash`, `qa-powershell`; no `uses_subagents`, no `subagent-guide.md`, no `companion-skills.md`) | Validated by `scripts/validate-skill.sh` (Checks 1–10) and `ci-lint.sh` (incl. Pass 5 portability) |
| **Authoring Templates** | Canonical subagent-free templates in `templates/skills/` and `templates/modes/`; flat `skills/<name>/` layout with zero per-skill exemptions (`DEC-P29-02`, `DEC-P29-03`, `DEC-P31-01`) | Validated by `scripts/validate-skill.sh` (Checks 1–10) |
| **Agent Personas** | 17 independently invocable custom-agent `.md` files in `agent_personas/` aligned to official Bob `groups:` schema, `skill` + `use_skill(...)` guidance where applicable, and `## Output Constraints` (`DEC-P30-01`); `explore`/`general` reserved as built-in names | Validated by `scripts/ci-validate-personas.sh` (parity, Bob schema, `use_skill()` check, mode `allowedSubagents:` Check 4) and `ci-lint.sh` Pass 5 |
| **Custom Mode** | `modes/sdd-assistant.yaml` with 10 tool groups, DRY single `SUBAGENT DELEGATION` & `NORMATIVE RULES` definitions, inline 3-tier + meta `AVAILABLE SKILLS` tagging (23 skills), Shared Stage 0 non-task branching, repo-agnostic two-phase release pipeline, `allowedSubagents:` parity (17 custom personas + 2 built-in Bob agents `explore`/`general` = 19 entries; `DEC-P37-01`), and 1-line `D-25 Step 4` pointer | Validated by custom mode schema tests, `ci-validate-personas.sh` Check 4, `ci-lint.sh` Pass 5, and installer merge checks |
| **Rule Files** | Consolidated `rules/sdd-rules.md` (95 rules preserved, `- (Letter-##)` prefix format, conditional 5th `Skills-Repository Rules` section per `D-22`/`DEC-P37-03`, updated `C-14`, `S-25`/`D-23`, universal `D-24`, 4-state `D-25` Step 4); `modes/sdd-assistant.yaml` loads workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` | Verified by `ci-lint.sh` Pass 4 & Pass 5 |
| **Installers** | `install.sh` and `install.ps1` with global and workspace-scoped modes (`--workspace`/`-w`, `-Workspace`), `--version`, `--clean`/`-Clean` migration, `--dry-run`/`-DryRun`, and surgical `-u`/`--uninstall` & `-Uninstall`/`-u` uninstall (`DEC-P37-05`) | Validated across global, workspace, migration, and uninstall test matrices |
| **Licensing** | Apache License 2.0 unified via canonical root `LICENSE`; `skills/skill-creator/LICENSE.txt` retained only (`DEC-P36-02`) | Verified by root/tree license audit |
| **CI Automation** | Full GitHub Actions workflows (`skill-lint.yml`, `agent-persona-lint.yml`, `skill-eval.yml`, `release.yml`); `ci-validate-openers.sh` retired (`DEC-P31-02`); `ci-lint.sh` Pass 3 (active/non-frozen line cap) & Pass 5 (portability) targeted in Phase 38 | Verified via `ci-validate.sh` and `ci-test.sh` |
| **Documentation & Scaffolding** | Complete `docs/`, `specs/` (`constitution.md` v1.23), and scoped `AGENTS.md` files targeted for `v1.32.0` | Synchronized in Phase 38 (`T38-02`, `T38-10`) |

---

## Resolved Questions & Architectural Decisions

- ✅ **ADR DEC-001 / DEC-002**: Three-part semver (`1.x.y`) used across all skills; synchronized automatically via `scripts/sync-skill-versions.sh`.
- ✅ **ADR DEC-041 / DEC-042 / DEC-044**: Historical rename to `sdd-workflower-agent` / `sdd-workflower` (subsequently rebranded to `sdd-assistant-agent` / `sdd-assistant` in `DEC-P36-04`); personas unified in `agent_personas/`.
- ✅ **ADR DEC-043**: Deprecated monolithic skills `task-run` and `release-run` in favor of orchestrator workflows in `modes/sdd-assistant.yaml` (formerly `sdd-workflower`).
- ✅ **ADR DEC-P28-01**: Created `release-preflight-*` persona definitions in `agent_personas/` and enforced canonical subagent openers in CI via `scripts/ci-validate-openers.sh`.
- ✅ **ADR DEC-P29-01**: Kept `uses_subagents: true` in `quick-commit`, added mandatory `spawn_subagent` delegation to `quick-commit-agent`, and removed 6 `agent_personas/` path leaks from `skills/quick-commit/references/subagent-guide.md`.
- ✅ **ADR DEC-P29-02**: Adopted universal `templates/skills/` invariants across all 20 skills (zero per-skill exemptions in `scripts/validate-skill.sh`), assigned core/specialized/base variants, scoped `references/file-output.md` to 4 artifact-writing skills, and deferred cleanup of singular `skills/git-workflows/reference/`.
- ✅ **ADR DEC-P29-03**: Preserved the flat `skills/<name>/` directory layout (no `skills/core/` or `skills/specialized/` paths), left `templates/skills/` unmodified in Phase 29, and codified the adaptation rule in `specs/constitution.md` and `skills/AGENT.md`.
- ✅ **ADR DEC-P31-01**: Adopted the subagent-free skill architecture across all 20 skills — removed `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, 14 `references/subagent-guide.md`, and 20 `references/companion-skills.md` files, keeping `agent_personas/*.md` and `skills/subagent-creator/` intact as independently invocable Bob custom agents (superseding `DEC-017` and `DEC-P29-01`, and partially superseding `DEC-P29-02`).
- ✅ **ADR DEC-P31-02**: Retired and deleted `scripts/ci-validate-openers.sh` after all 14 `references/subagent-guide.md` files were removed; removed its invocations from `.github/workflows/skill-lint.yml` and `scripts/AGENTS.md`.
- ✅ **ADR DEC-P31-03**: Enforced the `spawn_subagent` prohibition uniformly across all 20 `SKILL.md` files with zero exemptions by isolating IBM Bob's built-in tool-catalogue listing (including `spawn_subagent`) in `skills/subagent-creator/references/tooling-and-evals.md`.
- ✅ **ADR DEC-P31-04**: Removed the obsolete `uses_subagents` metadata inspection clause from the custom mode (`modes/sdd-assistant.yaml`, formerly `sdd-workflower`) while preserving mode-level awareness of `agent_personas/` and `~/.bob/agents`.
- ✅ **ADR DEC-P36-01**: Workspace-scoped installation (`--workspace`/`-w` in `install.sh`, `-Workspace` in `install.ps1`) targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with mode-scoped rules (not workspace-wide `.bob/rules/`), workspace-first rule/agent resolution, and backup/trust guidance.
- ✅ **ADR DEC-P36-02**: Repository-wide Apache License 2.0 unification via canonical root `LICENSE`, retaining `skills/skill-creator/LICENSE.txt` only and removing duplicate `skills/subagent-creator/LICENSE.txt`.
- ✅ **ADR DEC-P36-03**: Renamed the GitHub CLI skill to `skills/gh-cli-workflows/` and enhanced it following `skills/git-workflows/`.
- ✅ **ADR DEC-P36-04**: Rebranded to `SDD Assistant` / `sdd-assistant-agent` (`jflopez08/sdd-assistant-agent`) / mode slug `sdd-assistant` (`modes/sdd-assistant.yaml`, `rules-sdd-assistant/`), with `--clean`/`-Clean` retirement of legacy artifacts.
- ✅ **ADR DEC-P37-01**: Added IBM Bob built-in agents `explore` and `general` to `modes/sdd-assistant.yaml` `allowedSubagents` (19 entries total: 17 custom personas + 2 built-ins) for ad-hoc/exploration delegation, switched named workflow stages and `C-20`/`T-07` to `name: "<persona>"`, and updated `scripts/ci-validate-personas.sh` Check 4 while keeping `explore`/`general` reserved/forbidden as custom persona filenames under `agent_personas/`.
- ✅ **ADR DEC-P37-03**: Retained single consolidated `rules/sdd-rules.md` (`95` unchanged rule IDs) with a conditional 5th `Skills-Repository Rules` section active only when `SKILL.md` files exist per `D-22`, generalizing undefined local references.
- ✅ **ADR DEC-P37-04**: Standardized 3-step `<base-branch>` resolution (`D-22`), explicit `none (<reason>)` reporting (`D-15`), and Step 4 missing-`specs/` fallback (`D-25`, stop, report missing paths, and offer Setup & Bootstrap).
- ✅ **ADR DEC-P37-05**: Added surgical `-u`/`--uninstall` (`install.sh`) and `[Alias("u")] [switch] $Uninstall` (`install.ps1`) removing only `sdd-assistant-agent`-owned items across global and workspace scopes with `--dry-run`/`-DryRun`, env-var overrides, offline/piped execution, backup & round-trip YAML validation for `custom_modes.yaml`, optional `--clean`/`-Clean` pairing, and idempotency.
- ✅ **ADR DEC-P38-01**: DRY single-definition consolidation for `SUBAGENT DELEGATION` (`#55`, `#66`), `NORMATIVE RULES` (`#56`, `#65`), and canonical 4-state `D-25` Step 4 preconditions + 4 standalone/read-only exceptions (`#58`); documented `#55` residual external Bob platform-prompt acceptance strictly in `specs/decisions.md`.
- ✅ **ADR DEC-P38-02**: Inline 3-tier + meta execution-tier tagging of all 23 skills in `AVAILABLE SKILLS` (`#70`), count-free `D-25` phase-resolution references (`#57`), and `C-14` update dropping `create_pull_request` (`#64`).
- ✅ **ADR DEC-P38-03**: Canonical non-task branches in `S-25`/`D-23` (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), compact Shared Stage 0 + 1-line landing pointers (`#60`), `chore/phase-<NN>-closeout` post-merge closeout (`#59`), Task Execution pre-commit lint (`commit_message`) + Gate 1 → Gate 5 → conditional Gate 2 (`--no-pr`) (`#62`, `#67`, `#69`), and repo-agnostic two-phase release pipeline (`#61`).
- ✅ **ADR DEC-P38-04**: Universal `<= 1,000`-line ceiling on all active/new phases (`D-24`, `#63` Option 1) with pre-existing `Status: 🔒 Frozen` phases grandfathered/exempt; `scripts/ci-lint.sh` Pass 3 extended to `NN >= 32` and non-`🔒 Frozen` phases.
- ✅ **ADR DEC-P38-05**: Post-install portability invariant across all four installed asset classes (`modes/`, `rules/`, `agent_personas/`, `skills/`), prohibiting repo-only file/section/`DEC-P*` citations and enforced by `scripts/ci-lint.sh` Pass 5.

---

## Version History

- **Phase 1 baseline**: Initial requirements for metadata completeness and version synchronization.
- **Phase 2 baseline**: Added installer scripts, CI PR lint gates, and automated release pipeline.
- **Phase 25 baseline**: Repository restructure, skills consolidation under `skills/`, `agent_personas/` rename, and `modes/sdd-workflower.yaml` creation.
- **Phase 26 baseline**: Generalization of mode scope, extraction of reusable rules into `rules/`, and 10 tool-group permissions.
- **Phase 27 baseline**: Migration of agent personas to Markdown and standardization of subagent invocation guidance.
- **Phase 28 baseline**: Numeric rule file ordering (`01-`…`04-`), `uses_subagents` boolean metadata across all 17 skills, CI canonical opener enforcement, full skill `README.md` coverage, installer redesign with dynamic discovery and flags, and scoped `AGENT.md` scaffolding (v1.22.0).
- **Post-Phase-28 patches**: v1.22.1 (installer and `sdd-populate-tasks` fixes, `external-references/` removed); v1.22.2 (`modes/sdd-workflower.yaml` rule file paths corrected to `01-critical.md` … `04-documentation.md`); post-v1.22.2 `main` additions (`templates/skills/`, `templates/modes/`, `gh-cli-workflows` [originally named for GitHub CLI], `persona-creator`, `skill-creator`).
- **Phase 29 (v1.23.0)**: Audited and aligned all 20 skills in `skills/` against `templates/skills/`, standardized `## ⚠️ Mandatory Rules` (`ask_followup_question` and bold mandatory `spawn_subagent` offload) and `## Subagent Delegation`, extracted prose so all 20 `SKILL.md` files are ≤ 456 lines, completed `references/` (`subagent-guide.md`, `companion-skills.md`, `troubleshooting.md`, `file-output.md`, `## Contents` TOCs across 135/135 reference files) and missing skill `README.md`s, extended `scripts/validate-skill.sh` to Checks 1–13, and refreshed governance/architecture documentation for `v1.23.0`.
- **Phase 30 (v1.24.0)**: Renamed `skills/persona-creator/` to `skills/subagent-creator/` and migrated active repository references; aligned `subagent-creator` and all 13 `agent_personas/*.md` files to the official IBM Bob custom-agent schema (`groups:` across 10 valid tool groups, 7 optional fields, multi-line YAML lists, `skill` group + `use_skill(...)` guidance, and `## Output Constraints` per `DEC-P30-01`); updated and parity-checked `scripts/validate_agent.py` with `scripts/tests/test_validate_agent.py` (21/21 pass), added `scripts/ci-validate-personas.sh` and `.github/workflows/agent-persona-lint.yml`, and refreshed governance/architecture documentation for `v1.24.0`.
- **Phase 31 (v1.25.0)**: Adopted the subagent-free skill architecture (`DEC-P31-01`–`DEC-P31-04`): cleaned `templates/skills/` and all 20 skills (removing `metadata.uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `spawn_subagent` calls, 14 `references/subagent-guide.md`, and 20 `references/companion-skills.md` files; all `SKILL.md` ≤ 428 lines; 101 `references/*.md` files), retired `scripts/ci-validate-openers.sh`, updated `scripts/validate-skill.sh` to Checks 1–10 with zero per-skill exemptions, aligned `modes/sdd-workflower.yaml`, `specs/constitution.md` (v1.15), scoped `AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md`, and kept `agent_personas/*.md` and `scripts/ci-validate-personas.sh` intact.
- **Phase 36 (v1.30.0)**: Rebranded bundle to `SDD Assistant` / `sdd-assistant-agent` (`jflopez08/sdd-assistant-agent`, mode `sdd-assistant`, `rules-sdd-assistant/`), renamed and enhanced `skills/gh-cli-workflows/`, codified workspace-scoped installation (`--workspace`/`-w` in `install.sh`, `-Workspace` in `install.ps1`) and `--clean`/`-Clean` migration, and unified repository licensing under Apache License 2.0 (canonical root `LICENSE`, retaining `skills/skill-creator/LICENSE.txt` only).
- **Phase 37 (v1.31.0)**: Remediated issues `#38`–`#50`; added IBM Bob built-in `explore` and `general` agents to `allowedSubagents` (19 entries total) alongside 17 custom personas (`DEC-P37-01`); added conditional 5th `Skills-Repository Rules` section in `rules/sdd-rules.md` preserving all 95 rule IDs (`DEC-P37-03`); codified Step 4 missing-`specs/` fallback (`D-25`, `DEC-P37-04`); added surgical `-u`/`--uninstall` (`install.sh`) and `-Uninstall`/`-u` (`install.ps1`) across global and workspace scopes with dry-run, env-var overrides, offline/piped execution, backup & YAML round-trip validation, optional `--clean`/`-Clean`, and idempotency (`DEC-P37-05`); updated `specs/constitution.md` to v1.22.
- **Phase 38 (v1.32.0 target)**: Amended `specs/constitution.md` to v1.23 and updated living requirements for issues `#55`–`#70`: post-install portability invariant across all 4 installed asset classes (`ci-lint.sh` Pass 5, `DEC-P38-05`), DRY mode/rules consolidation (`SUBAGENT DELEGATION`, `NORMATIVE RULES`, 4-state `D-25` Step 4, inline 3-tier + meta `AVAILABLE SKILLS` tagging, count-free `D-25`, `C-14` update; `DEC-P38-01`, `DEC-P38-02`), canonical non-task branching (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), Task Execution gate reordering, repo-agnostic two-phase release pipeline (`DEC-P38-03`), and universal active/new-phase `<= 1,000`-line ceiling with frozen-phase exemption (`DEC-P38-04`).
