# Phase 35 Plan — `task-review`/`task-merge` Split, Bash & PowerShell QA, CI Parity Gates & Public GitHub Alignment (v1.29.0)

**Project:** `sdd-workflower-agent`  
**Phase:** 35 — `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.29.0` (`1.28.0` → `1.29.0`, MINOR)  
**Planned On:** 2026-12-24  
**Baseline:** `VERSION` `1.28.0`; planning baseline commit `069f7e707141d686294ea9f8652ba5fd60341431` (`069f7e7`); prior frozen phase `specs/phases/phase-34/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-35/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 35 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 35 — `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment

### Objectives

1. **Goal 1 — Decouple Read-Only PR Review from Mutating PR Merging (`task-review` + `task-merge`):**
   - Extract the read-only 5-dimension code/diff review rubric, `references/review-checklist.md`, `templates/review-report.md`, and phase-PR completion gate audit out of `skills/task-merge/` into a dedicated **`skills/task-review/`** skill (aligned 1:1 with `agent_personas/task-reviewer.md`).
   - Update `agent_personas/task-reviewer.md` to invoke `use_skill("task-review")` instead of `use_skill("task-merge")`.
   - Narrow **`skills/task-merge/`** strictly to PR sync & merge execution (local rebase/merge sync, `--force-with-lease` / push, `gh pr merge --<strategy> --delete-branch`, local fast-forward, branch cleanup) while preserving lightweight pre-merge guardrails: verifying review approval / phase-PR completion gates (`tasks.md` `[x]`, `validation.md` pre-tag `✅ PASS`) and enforcing Confirmation Gates `C-17` and `C-19` in parent orchestrator mode (no new mutating merge persona).

2. **Goal 2 — Add Bash & PowerShell QA Skills and Companion Runner Personas:**
   - Create **`skills/qa-bash/`** following the canonical `qa-go` / `qa-python` / `qa-rust` pattern (`SKILL.md` <= 500 lines, `README.md`, `references/*.md` with `## Contents` TOCs, `templates/`, `scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}`, and `evals/`) covering `shellcheck`, `shfmt`, `bash -n` syntax checks, strict mode (`set -euo pipefail`), and `bats` (`bats-core`) testing.
   - Create **`skills/qa-powershell/`** following the same canonical `qa-*` pattern covering `PSScriptAnalyzer`, PowerShell AST syntax parsing (`[System.Management.Automation.Language.Parser]::ParseFile`), `Pester` v5 unit testing, and cross-platform `pwsh` / Windows PowerShell 5.1+ compatibility.
   - Create **`agent_personas/qa-runner-bash.md`** and **`agent_personas/qa-runner-powershell.md`** following `qa-runner-{go,python,rust}.md` (`groups: [read, execute, skill]`, calling `use_skill("qa-bash")` / `use_skill("qa-powershell")`, invoking `run_checks.sh`, strictly read-only, with final `## Output Constraints` JSON schema).
   - Net repository totals increase cleanly to **23 skills** (`20 + 3`), **17 agent personas** (`15 + 2`), and **1 rule file** (`95` normative rules).

3. **Goal 3 — Close Phase 34 Carryover Items 1–3 & Align Repository Defaults to `github.com/jflopez08/sdd-workflower-agent`:**
   - **Carryover 1 (`scripts/release.sh`):** Switch `GH_HOST` default from `github.ibm.com` to `github.com` and add a `--dry-run` CLI flag alias (and `--help`) alongside `DRY_RUN=true`.
   - **Carryover 2 (`install.ps1` `pwsh` AST syntax check):** Add PowerShell AST syntax verification (`[System.Management.Automation.Language.Parser]::ParseFile`) for `install.ps1` in `scripts/ci-test.sh` (running when `pwsh` is installed, with an explicit informational skip note when absent locally) and in GitHub Actions (`.github/workflows/skill-lint.yml`, running `pwsh` on CI runners).
   - **Carryover 3 (CI parity gates):** Promote Phase 34's `rules/sdd-rules.md` `- (Letter-##)` prefix-format check (zero trailing suffix IDs) into `scripts/ci-lint.sh`, and promote `modes/sdd-workflower.yaml` `allowedSubagents:` exact parity (`17/17`) + `customInstructions` coverage check into `scripts/ci-validate-personas.sh` (updating workflow `paths:` triggers accordingly).
   - **Public GitHub remote alignment:** Update default `GH_HOST` (`github.com`) and `REPO` (`jflopez08/sdd-workflower-agent`) in `install.sh`, `install.ps1`, `docs/INSTALL.md`, and `README.md` (with `raw.githubusercontent.com/jflopez08/sdd-workflower-agent/main/...` quick-start commands and optional `GH_TOKEN` for public GitHub while preserving `GH_HOST`/`REPO`/`GH_TOKEN` env overrides for GHE/private forks).

4. **Goal 4 — Synchronize Mode, Constitution, Scoped `AGENTS.md` & Docs, then Publish `v1.29.0`:**
   - Amend `specs/constitution.md` (v1.19 → v1.20) for the 23-skill roster, 17-persona roster, and promoted CI parity gates.
   - Update `modes/sdd-workflower.yaml` (`**SDD LIFECYCLE SKILLS (23):**`, `whenToUse` triggers, `allowedSubagents:` `17/17`, Code & Configuration Review + Task Execution Pipeline Stage 2 Bash/PowerShell QA wiring per `D-22`, and Stage 5 `task-review` / `task-merge` separation).
   - Synchronize `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md`, run full CI validation, and release **`v1.29.0`**.

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| `DEC-P35-01`–`DEC-P35-06`, `RSK-P35-01`–`RSK-P35-06`, `SPEC-188`–`SPEC-194` recorded | A | T35-01 | governance |
| `specs/constitution.md` amended (v1.19 → v1.20: §1.3/§2.2/§7.5 23 skills, §7.6 17 personas & `allowedSubagents:` CI gate, §2.5 prefix CI gate) | A | T35-02 | governance |
| `skills/task-review/` created (5-dimension PR/diff review & phase-PR gate); `agent_personas/task-reviewer.md` updated to `use_skill("task-review")` | B | T35-03 | authoring |
| `skills/task-merge/` refactored to merge-only execution with lightweight pre-merge guardrails (`C-17`/`C-19`, review & phase-gate verification) | B | T35-04 | refactor |
| `skills/qa-bash/` created following `qa-*` pattern (`shellcheck`, `shfmt`, `bash -n`, `bats`) | C | T35-05 | authoring |
| `skills/qa-powershell/` created following `qa-*` pattern (`PSScriptAnalyzer`, AST parser, `Pester` v5, `pwsh`/PS 5.1+) | C | T35-06 | authoring |
| `agent_personas/qa-runner-bash.md` created following `qa-runner-*` pattern (`use_skill("qa-bash")`) | C | T35-07 | authoring |
| `agent_personas/qa-runner-powershell.md` created following `qa-runner-*` pattern (`use_skill("qa-powershell")`) | C | T35-08 | authoring |
| `scripts/release.sh` (`GH_HOST=github.com`, `--dry-run` flag) and `install.sh`/`install.ps1` (`github.com` + `jflopez08/sdd-workflower-agent`, optional `GH_TOKEN`) updated | D | T35-09 | refactor |
| `modes/sdd-workflower.yaml` updated (23 skills, 17 `allowedSubagents:`, Stage 2 Bash/PS QA, Stage 5 `task-review`/`task-merge`) | D | T35-10 | authoring |
| CI parity gates promoted (`ci-lint.sh` rules prefix check, `ci-validate-personas.sh` `allowedSubagents:` parity, `ci-test.sh` & `.github/workflows/` `pwsh` AST check + path triggers) | D | T35-11 | tooling |
| `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, `specs/spec-index.md` synchronized | D | T35-12 | governance |
| Full CI suite (`23/23` skills, `17/17` personas, mode & rules parity), `install.sh --dry-run`, `release.sh --dry-run`, line-count & frozen-history audit | E | T35-13 | validation |
| Pre-tag gates `V35-01`–`V35-13` recorded in `specs/phases/phase-35/validation.md`; `RSK-P35-*` mitigated | E | T35-14 | validation |
| `VERSION` → `1.29.0`, 23 skills synced, `README.md`/`CHANGELOG.md` (`[v1.29.0]`) & `RELEASE_NOTES.md` validated, `./scripts/release.sh --dry-run 1.29.0` | F | T35-15 | release |
| Release PR merged (all CI checks incl. `pwsh` green), tag `v1.29.0` & GitHub release published, `V35-14`–`V35-16` closed, Phase 35 frozen in place + 7-section `notes.md` | F | T35-16 | release |

---

### Workstreams

#### Workstream A — Governance Decisions & Constitution (`T35-01`–`T35-02`)
- Record `DEC-P35-01` (`task-merge` → `task-review` + `task-merge` split with pre-merge guardrails and no new merge persona), `DEC-P35-02` (`qa-bash` & `qa-powershell` skill naming/structure), `DEC-P35-03` (`qa-runner-bash` & `qa-runner-powershell` persona contracts), `DEC-P35-04` (`scripts/release.sh` `GH_HOST=github.com` & `--dry-run` CLI flag + public GitHub `jflopez08/sdd-workflower-agent` installer defaults), `DEC-P35-05` (CI promotion of `allowedSubagents:` parity, `rules/sdd-rules.md` prefix format, and `pwsh` AST check for `install.ps1`), and `DEC-P35-06` (`MINOR` release `v1.29.0`).
- Record risks `RSK-P35-01`–`RSK-P35-06` in `specs/risk-register.md` and register `SPEC-188`–`SPEC-194` in `specs/spec-index.md`.
- Amend `specs/constitution.md` (v1.19 → v1.20): §1.3/§2.2/§7.5 managed skills list (**23 skills**), §7.6 active personas list (**17 personas**) & `allowedSubagents:` CI parity enforcement, §2.5 CI prefix-format gate.

#### Workstream B — `task-merge` Split into `task-review` & `task-merge` (`T35-03`–`T35-04`)
- Consult `skill-creator` (§7.5) before creating/editing skills and `subagent-creator` (§7.6) before editing `agent_personas/task-reviewer.md`.
- Create `skills/task-review/` owning read-only 5-dimension PR/diff review (`Correctness & Code Quality`, `Tests`, `Naming & Style`, `Security`, `Architecture & Alignment`) and the phase-PR completion gate (`specs/phases/phase-<NN>/tasks.md` all `[x]`, `validation.md` pre-tag gates `✅ PASS`, zero frozen-phase mutations). Include `SKILL.md` (`<= 500` lines, subagent-free per `DEC-P31-01`), `README.md`, `references/review-checklist.md` (with `## Contents` TOC), `references/troubleshooting.md`, `templates/review-report.md`, `scripts/validate_skill.py`, and `evals/`.
- Update `agent_personas/task-reviewer.md` to call `use_skill("task-review")` (removing its awkward `use_skill("task-merge")` coupling).
- Refactor `skills/task-merge/` to own PR sync & merge execution only (branch/base/PR resolution, strategy selection `rebase|squash|merge`, lightweight pre-merge guardrails verifying review approval and phase-PR completion gate status without duplicating the 5-dimension diff review, Confirmation Gates `C-17`/`C-19`, local rebase/merge sync, `--force-with-lease`/push, `gh pr merge --<strategy> --delete-branch`, local fast-forward, branch cleanup, final report). Remove duplicated review rubric/templates now owned by `task-review`, cross-reference `task-review` cleanly, and keep merge execution in parent orchestrator mode (zero new personas; `git-workflows-runner` remains strictly read-only local git).

#### Workstream C — New Bash & PowerShell QA Skills & Personas (`T35-05`–`T35-08`)
- Consult `skill-creator` (§7.5) for `skills/qa-bash/` and `skills/qa-powershell/`, mirroring the structure and quality standards of `qa-go`, `qa-python`, and `qa-rust` (subagent-free `SKILL.md` `<= 500` lines, `## ⚠️ Mandatory Rules`, `## Operating Assumptions`, `## Use When` / `## Do Not Use When` / `## Routed From`, `README.md`, `references/*.md` with `## Contents` TOCs, `templates/`, `scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}`, `evals/`):
  - `skills/qa-bash/`: `shellcheck`, `shfmt`, `bash -n`, `bats` (`bats-core`), strict-mode (`set -euo pipefail`) and POSIX/Bash portability guidance; `run_checks.sh` supporting `--project-dir <path>` and `--scope syntax|lint|format|unit|all`.
  - `skills/qa-powershell/`: `PSScriptAnalyzer`, PowerShell AST parser (`[System.Management.Automation.Language.Parser]::ParseFile`), `Pester` v5, strict mode (`Set-StrictMode -Version Latest`, `#Requires -Version 5.1`), cross-platform `pwsh` / Windows PowerShell 5.1+ compatibility; `run_checks.sh` (cross-platform bash wrapper invoking `pwsh`) supporting `--project-dir <path>` and `--scope syntax|lint|unit|all`.
- Consult `subagent-creator` (§7.6) for `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md`:
  - Both use `groups: [read, execute, skill]`, single-line inline `description`, strictly read-only behavior rules (no source edits, no package installs, no `git` commands), load `use_skill("qa-bash")` / `use_skill("qa-powershell")`, execute `run_checks.sh`, and finish with `## Output Constraints` returning structured JSON.

#### Workstream D — Tooling, Mode, CI Parity Gates & Docs Sync (`T35-09`–`T35-12`)
- **Release & installer defaults (`T35-09`):**
  - `scripts/release.sh`: change `GH_HOST` default from `github.ibm.com` to `github.com`; support `--dry-run` CLI flag alias (before or after `<version>`) alongside `DRY_RUN=true` and `--help`.
  - `install.sh` & `install.ps1`: change default `GH_HOST` to `github.com` and default `REPO` to `jflopez08/sdd-workflower-agent`; clarify help text so `GH_TOKEN` is optional for public GitHub (required only for private repos/GHE or rate limits) while retaining `GH_HOST`/`REPO`/`GH_TOKEN` env overrides.
- **Mode alignment (`T35-10`):**
  - Update `modes/sdd-workflower.yaml`: update `**SDD LIFECYCLE SKILLS (23):**` (adding `task-review`, `qa-bash`, `qa-powershell`, refining `task-merge`), add triggers in `whenToUse`, expand `allowedSubagents:` to all **17** personas in flat block-list syntax (`+qa-runner-bash`, `+qa-runner-powershell`), wire `qa-runner-bash` and `qa-runner-powershell` into Code & Configuration Review and Task Execution Pipeline Stage 2 (under dynamic project discovery `D-22`), and update Stage 5 so `task-reviewer` uses `task-review` and parent mode uses trimmed `task-merge` behind Gate 3 (`C-17`).
- **CI parity gates & `pwsh` AST check (`T35-11`):**
  - `scripts/ci-lint.sh`: add Pass 4 validating `rules/sdd-rules.md` (`95`+ bullets matching `^- \([CSTD]-[0-9]{2}\) `, zero trailing suffix IDs ` \([CSTD]-[0-9]{2}\)$`, zero stray numbered `rules/[0-9]{2}-*.md` files).
  - `scripts/ci-validate-personas.sh`: add Check 4 validating `modes/sdd-workflower.yaml` with PyYAML (`allowedSubagents:` exact set equality with `agent_personas/*.md` excluding `AGENTS.md`, and every persona referenced inside `customInstructions`).
  - `scripts/ci-test.sh`: add `install.sh` to `bash -n` syntax check and add a `pwsh` AST syntax check for `install.ps1` (running when `pwsh` is on `PATH`, emitting a clear `WARN` skip when unavailable locally).
  - `.github/workflows/skill-lint.yml` & `agent-persona-lint.yml`: expand `paths:` triggers to include `rules/**`, `modes/sdd-workflower.yaml`, `install.sh`, and `install.ps1`; add a `pwsh` AST syntax validation step for `install.ps1` in `skill-lint.yml` (using `pwsh` pre-installed on `ubuntu-latest`).
- **Docs & scoped `AGENTS.md` sync (`T35-12`):**
  - Update `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md` (`23` skills, `17` personas, public `https://github.com/jflopez08/sdd-workflower-agent` clone and `raw.githubusercontent.com` quick-start commands, optional `GH_TOKEN`, GHE override notes, `release.sh --dry-run`, and CI parity gates).

#### Workstream E — Validation & Quality Gates (`T35-13`–`T35-14`)
- Run full CI validation (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`), verify `23/23` skills, `17/17` personas, `allowedSubagents:` parity, `rules/sdd-rules.md` prefix gate, `install.sh --dry-run` (`23/17/1`), `./scripts/release.sh --dry-run 1.29.0` (dry-run flag test), line limits (`phase-35/{plan,tasks}.md <= 1000`), and empty frozen diff (`phase-01`..`phase-34`).
- Record pre-tag gates `V35-01`–`V35-13` in `specs/phases/phase-35/validation.md` and mitigate `RSK-P35-01`–`RSK-P35-06`.

#### Workstream F — Release `v1.29.0` & Freeze-in-Place Closeout (`T35-15`–`T35-16`)
- Bump `VERSION` to `1.29.0`, sync all 23 skills via `scripts/sync-skill-versions.sh`, update `README.md` (`1.29.0`), `CHANGELOG.md` (`[v1.29.0]`), and `release-notes/RELEASE_NOTES.md`, validate via `scripts/validate-changelog.sh`, and rehearse `./scripts/release.sh --dry-run 1.29.0`.
- Merge release PR (confirming GitHub Actions `Skill Lint` including `pwsh` AST check, `Agent Persona Lint`, and `Skill Eval` pass), publish tag `v1.29.0` & GitHub release, close `V35-14`–`V35-16`, freeze `specs/phases/phase-35/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-35/notes.md`, and update `specs/plan.md` and `specs/phases/README.md`.

---

## Phase 35 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 35

- **No modification to historical frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-34/`) or `phase-file-examples/`.**
- **No mutating `task-merger` persona and no mutation permissions added to `git-workflows-runner.md` or `gh-workflows-runner.md`** — mutating commit, PR, merge, push, and release steps stay in parent orchestrator mode behind Confirmation Gates `C-15`–`C-19`.
- **No re-introduction of subagent delegation inside `SKILL.md` files** (`DEC-P31-01` remains enforced across all 23 skills).
- **No retirement or renaming of existing skills or personas** — Phase 35 is purely additive (`+3` skills, `+2` personas) plus refactoring `task-merge` and tooling.
- **No removal of `GH_HOST` / `REPO` / `GH_TOKEN` override support** — enterprise GHE users (`github.ibm.com`) and forks remain fully supported via environment variables.
- **No changes to `qa-go`, `qa-python`, `qa-rust`, or their runner personas** (beyond updating sibling cross-references only if needed).

### Specs and Phase-Notes Update Tracker

| Document | Phase 35 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §1.3/§2.2/§7.5 23 skills; §7.6 17 personas & `allowedSubagents:` CI gate; §2.5 prefix CI gate | T35-02 | Version 1.19 → 1.20 |
| `specs/plan.md` | Roadmap row Phase 35 `🔵 In Progress` → `✅ Complete` | planning, T35-16 | Root roadmap only |
| `specs/phases/phase-35/plan.md` | This file (`🔵 Active` → `🔒 Frozen` in place) | planning, T35-16 | `wc -l <= 1000` |
| `specs/phases/phase-35/tasks.md` | `T35-01`–`T35-16` (`🔵 Active` → `🔒 Frozen` in place) | planning, T35-16 | `wc -l <= 1000` |
| `specs/phases/phase-35/validation.md` | `V35-01`–`V35-16` (`🔵 Active` → `🔒 Frozen` in place) | planning, T35-14, T35-16 | Pre-tag vs. release |
| `specs/phases/phase-35/notes.md` | 7-section retrospective created at closeout | T35-16 | Matches `phase-file-examples/notes.md` |
| `specs/decisions.md` | `DEC-P35-01`–`DEC-P35-06` appended | T35-01 | Append-only |
| `specs/risk-register.md` | `RSK-P35-01`–`RSK-P35-06` added and mitigated | T35-01, T35-14 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-188`–`SPEC-194` added & marked Implemented | T35-01, T35-12 | |
| `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md` | Updated in same PR as structural changes (§9.3) | T35-12 | Mandatory §9.3 |
| `README.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `CHANGELOG.md` | Synced to 23 skills, 17 personas, `github.com/jflopez08/sdd-workflower-agent`, `[v1.29.0]` | T35-12, T35-15 | |

### Dependencies

- **Phase 34 complete (`v1.28.0`):** `task-reviewer.md`, `allowedSubagents:` flat list, prefix-formatted `rules/sdd-rules.md` (`95` rules), and `specs/phases/phase-34/` frozen baseline (`069f7e7`).
- **Inter-workstream ordering:** `T35-01` unlocks parallel `T35-02`, `T35-03`, `T35-05`, `T35-06`, `T35-09`; `T35-03` unlocks `T35-04`; `T35-05` unlocks `T35-07`; `T35-06` unlocks `T35-08`; `T35-04` + `T35-07` + `T35-08` unlock `T35-10`; `T35-09` + `T35-10` unlock `T35-11` (so the newly promoted `allowedSubagents:` CI parity gate validates against the updated `17/17` mode without blocking intermediate persona commits); `T35-02` + `T35-11` unlock `T35-12`; `T35-12` unlocks `T35-13`–`T35-16`.
- **Governance tools:** `skill-creator` (§7.5) mandatory for `skills/`; `subagent-creator` (§7.6) mandatory for `agent_personas/`; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` for dates (`C-05`).

### Exit Criteria

- [x] **EC-35-A1:** `DEC-P35-01`–`DEC-P35-06`, `RSK-P35-01`–`RSK-P35-06`, and `SPEC-188`–`SPEC-194` recorded in `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.
- [x] **EC-35-A2:** `specs/constitution.md` amended to v1.20 (§1.3/§2.2/§7.5 23 skills, §7.6 17 personas & `allowedSubagents:` CI gate, §2.5 prefix CI gate).
- [x] **EC-35-B1:** `skills/task-review/` created (read-only 5-dimension review & phase-PR completion gate, passes `validate-skill.sh`, `<= 500` lines) and `agent_personas/task-reviewer.md` updated to invoke `use_skill("task-review")`.
- [x] **EC-35-B2:** `skills/task-merge/` refactored strictly to merge execution with lightweight pre-merge guardrails (review approval & phase-PR gate verification + `C-17`/`C-19`), cross-referencing `task-review`, and passing `validate-skill.sh`.
- [x] **EC-35-C1:** `skills/qa-bash/` created following `qa-*` pattern (`shellcheck`, `shfmt`, `bash -n`, `bats`; `run_checks.sh`, `bootstrap_qa.sh`, `references/` TOCs, `templates/`, `evals/`) and passes `validate-skill.sh`.
- [x] **EC-35-C2:** `skills/qa-powershell/` created following `qa-*` pattern (`PSScriptAnalyzer`, AST parser, `Pester` v5, `pwsh`/PS 5.1+; `run_checks.sh`, `bootstrap_qa.sh`, `references/` TOCs, `templates/`, `evals/`) and passes `validate-skill.sh`.
- [x] **EC-35-C3:** `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md` created (`groups: [read, execute, skill]`, `use_skill("qa-bash")` / `use_skill("qa-powershell")`, final `## Output Constraints`) and pass `scripts/validate_agent.py`.
- [x] **EC-35-D1:** `scripts/release.sh` defaults to `GH_HOST=github.com` and supports `--dry-run` CLI flag alias; `install.sh` and `install.ps1` default to `github.com` and `jflopez08/sdd-workflower-agent` with optional `GH_TOKEN` (preserving `GH_HOST`/`REPO` env overrides).
- [x] **EC-35-D2:** `modes/sdd-workflower.yaml` lists all 23 skills, declares `allowedSubagents:` with all 17 active personas in flat block-list syntax, wires `qa-runner-bash`/`qa-runner-powershell` in Review & Stage 2 and `task-review`/`task-merge` in Stage 5, and parses cleanly with PyYAML.
- [x] **EC-35-D3:** CI parity gates promoted into `scripts/ci-lint.sh` (`rules/sdd-rules.md` `- (Letter-##)` prefix check), `scripts/ci-validate-personas.sh` (`allowedSubagents:` `17/17` + `customInstructions` wiring), `scripts/ci-test.sh` (`install.sh` bash syntax + conditional `pwsh` AST check for `install.ps1`), and `.github/workflows/` (`pwsh` AST check on CI runner + updated `paths:` triggers).
- [x] **EC-35-D4:** `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md` synchronized (`23` skills, `17` personas, `https://github.com/jflopez08/sdd-workflower-agent` install instructions).
- [x] **EC-35-E1:** Full CI suite (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`) exits 0 (`23/23` skills, `17/17` personas, rules & mode parity PASS); `install.sh --dry-run` (`23/17/1`) and `./scripts/release.sh --dry-run 1.29.0` verified.
- [x] **EC-35-E2:** `specs/phases/phase-35/plan.md` and `tasks.md` are both `<= 1000` lines; `specs/phases/phase-01`–`phase-34` and `phase-file-examples/` unmodified; zero open `🔴` risks.
- [ ] **EC-35-F1:** `VERSION` is `1.29.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.29.0"`.
- [ ] **EC-35-F2:** `release-notes/RELEASE_NOTES.md` passes `scripts/validate-changelog.sh` and `CHANGELOG.md` contains `[v1.29.0]`.
- [ ] **EC-35-F3:** Release PR passes all GitHub Actions checks (including `pwsh` AST syntax check on `install.ps1`), tag `v1.29.0` and GitHub release published, and Phase 35 artifacts frozen in place with 7-section `specs/phases/phase-35/notes.md`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | `task-merge` split & persona boundary | Split into `skills/task-review/` (read-only 5-dimension review & phase-PR gate, paired 1:1 with `task-reviewer`) and trimmed `skills/task-merge/` (merge execution with lightweight pre-merge guardrails). No new merge persona; `git-workflows-runner` stays strictly read-only local git; mutating merge stays in parent orchestrator mode behind Gate 3 (`C-17`). |
| D2 | Bash & PowerShell QA skill/persona naming | Use `skills/qa-bash/` + `skills/qa-powershell/` and `agent_personas/qa-runner-bash.md` + `agent_personas/qa-runner-powershell.md` to match existing `qa-{go,python,rust}` and `qa-runner-{go,python,rust}` conventions. |
| D3 | Public GitHub remote alignment & `release.sh` UX | Switch defaults in `install.sh`, `install.ps1`, `scripts/release.sh`, `docs/INSTALL.md`, and `README.md` to `GH_HOST=github.com` and `REPO=jflopez08/sdd-workflower-agent` (`GH_TOKEN` optional for public GitHub; retain `GH_HOST`/`REPO`/`GH_TOKEN` env overrides for GHE/private forks), and add `--dry-run` CLI flag alias to `scripts/release.sh`. |
| D4 | CI parity gates & `install.ps1` `pwsh` check | Promote `rules/sdd-rules.md` `- (Letter-##)` prefix check to `scripts/ci-lint.sh`, `modes/sdd-workflower.yaml` `allowedSubagents:` + `customInstructions` parity check to `scripts/ci-validate-personas.sh`, and `install.ps1` PowerShell AST check to `scripts/ci-test.sh` (conditional on local `pwsh`) and `.github/workflows/skill-lint.yml` (enforced on CI). |
| D5 | Target release version | `v1.29.0` (MINOR bump from `1.28.0` for 3 new skills and 2 new personas; net totals: `23` skills, `17` personas, `1` rule file). |
