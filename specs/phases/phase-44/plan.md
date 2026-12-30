# Phase 44 Plan — End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`) (`v1.38.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 44 — End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`)  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.38.0` (`1.37.0` → `1.38.0`, MINOR)  
**Planned On:** 2026-12-29  
**Baseline:** `VERSION` `1.37.0`; planning baseline commit `164a32eb300988b278148b479ffab35f5b2c185d` (`164a32e`, `main`); prior frozen phase `specs/phases/phase-43/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-44/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 44 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 44 — End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`)

### Objectives

1. **Goal 1 — Standardize GitHub Issue Ingestion, Portable Triage Helper & Multi-Dimensional Taxonomy (`#138`, `#139`, `#140`, `#147`, `#149`):**
   - Add first-class `--milestone` filtering, `milestone`/`updatedAt` JSON fields, `issue_numbers`/`milestone` precedence, and `status:*`/`type:*` (+ legacy flat `in-progress`/`bug`/`enhancement`/`critical`) summarization in `agent_personas/gh-workflows-runner.md` while preserving its strict read-only boundary and 6-field JSON output contract (`#138`*, `#140`*, `#150`*).
   - Implement a stdlib-only, read-only, cross-platform Python helper `skills/gh-cli-workflows/scripts/issue_triage_summary.py` (`python3` on Linux/macOS, `py -3` on Windows PowerShell) with offline fixture tests in `test_gh_scripts.sh` (`#147`) to parse milestones, `status:*`/`type:*` + legacy labels, umbrella (`- [ ] #<N>`) vs. explicit blocker (`Blocked by #<N>`) DAGs with cycle detection, sanitized Issue Form fields/checklists, and projected `D-24` line budgets.
   - Consolidate canonical issue-ingestion, Issue Form sanitization (`#139`*), `status:*`/`type:*` taxonomy + idempotent `gh label create --force` bootstrap + legacy fallback (`#140`*), post-merge label cleanup (`#148`*), and reverse SDD-to-GitHub carryover/warning promotion (`#149`*) once in `skills/gh-cli-workflows/references/issues.md` and `templates/issue-remediation-plan.md` (DRY single source, Bash + PowerShell parity).

2. **Goal 2 — Close the PR Traceability, Pre-Merge Review & Post-Merge Reconciliation Loop (`#141`, `#148`, `#152`):**
   - Harmonize all 3 PR templates (`git-workflows/templates/{pr-body,pr-description}.md`, `gh-cli-workflows/templates/pr-body.md`) with a dedicated `## Related Issues` section, enforcing one keyword per line (`Fixes`/`Closes` vs. `Refs #<N>` for partial multi-task issues), default-branch auto-close caveats (`--base`), deterministic `C-04` task-to-issue lookup, and paired Bash/PowerShell `--body-file` PR creation (`#141`).
   - Extend read-only `task-review` / `task-reviewer` Dimension 1 to inspect PR `body` closing keywords (blocking premature `Closes`/`Fixes` on incomplete multi-task issues; warning on syntax, `D-03`, and non-default `--base`) (`#152`), and add confirmation-gated post-merge issue label cleanup / non-default `--base` closeout fallback to `task-merge` (`#148`).

3. **Goal 3 — Extend SDD Lifecycle Skills, Orchestrator Mode & Automated Evals/CI (`#138`, `#139`, `#142`, `#143`, `#146`, `#150`, `#151`):**
   - Add canonical pre-creation `D-24` line-budget estimation (`sdd-plan`, `#138`*), safe Issue Form → `**Validation:**` / 6-column `VR-VAL-05` traceability (`sdd-plan`/`sdd-tasks`/`sdd-validation`, `#139`), `[x]`-preserving incremental active-phase `Insert-Task` (`sdd-tasks` + `sdd-validation` `V<NN>-<max+1>` + `sdd-phase-planner`, `#142`), and `DEC-P<NN>-<XX>` / `specs/requirements.md` sync with `C-05` `date` and `D-06` deferral (`sdd-governance`/`sdd-plan`, `#143`).
   - Add opt-in read-only `--with-issues` parallel drift auditing (`sdd-status` + `gh-workflows-runner`, preserving offline `sdd-spec-validator`, `#150`), align `release-prepare` Step 2 with `D-25` phase paths and add parent-side issue/milestone closeout auditing to `sdd-rotate-phase` (`#151`), and wire all workflows plus `"create a GitHub issue"` / `"label and assign issue"` `whenToUse` triggers cleanly into `modes/sdd-assistant.yaml`.
   - Add targeted PII-free, Pass-5-portable eval scenarios across 5 `evals/evals.json` suites and automated `skills/*/evals/*.json` validation in `scripts/ci-test.sh` (`#146`).

4. **Goal 4 — Enforce Issue Lifecycle, DRY / Portability / OS-Awareness, Governance Sync & Release `v1.38.0`:**
   - Move every GitHub issue (`#138`–`#143`, `#146`–`#152` — `13` issues) to active (`in-progress` or `status:in-progress` + `@me`) before work starts, and close each issue once verified, committed, and pushed, removing active status labels and citing every resolving commit SHA.
   - Preserve strict DRYness, post-install portability (`ci-lint.sh` Pass 5, Pass 4 `95` rules), `SKILL.md <= 500` lines (`S-23`), `plan.md`/`tasks.md <= 1,000` lines (`D-24`), and Bash + Windows PowerShell OS-awareness throughout.
   - Synchronize all required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/`), pass full CI, and publish **`v1.38.0`** (`1.37.0` → `1.38.0`, MINOR).

---

### GitHub Issues Resolution Matrix (`#138`–`#143`, `#146`–`#152`)

Every issue follows the mandatory lifecycle: **open** → **active (`@me` + active status label)** when work begins → **closed (remove active label) citing every resolving commit SHA** once verified and pushed.

| Issue | Workstream | Task(s) | Primary Source Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|---|---|---|---|---|
| `#138` | A, B, D, E | T44-02, T44-04, T44-07, T44-09 | `agent_personas/gh-workflows-runner.md`, `skills/gh-cli-workflows/{references/issues.md,templates/issue-remediation-plan.md}`, `skills/sdd-plan/{SKILL.md,references/schema-and-validation.md}`, `modes/sdd-assistant.yaml` | First-class `--milestone` (+ optional `gh project` note), umbrella `- [ ] #<N>` vs. explicit blocker DAG direction, canonical pre-creation `D-24` line-budget formula & split halt |
| `#139` | B, D | T44-04, T44-07 | `skills/gh-cli-workflows/{references/issues.md,templates/issue-remediation-plan.md}`, `skills/sdd-plan/references/phase-plan-format.md`, `skills/sdd-tasks/{SKILL.md,references/schema-and-validation.md}`, `skills/sdd-validation/{SKILL.md,references/gate-schema-and-evidence.md}` | `##`/`###` Issue Form extraction disambiguated from `#138` sub-issues, untrusted-input sanitization, `**Validation:**` mapping, Pass-5-portable `#<N>` in 6-column `VR-VAL-05` `Description` |
| `#140` | A, B, E | T44-02, T44-04, T44-09 | `agent_personas/gh-workflows-runner.md`, `skills/gh-cli-workflows/{SKILL.md,references/issues.md,templates/issue-remediation-plan.md}`, `modes/sdd-assistant.yaml` | Canonical `status:*` + `type:*` taxonomy (no `phase:<NN>` bloat; use milestones), idempotent `gh label create --force`, legacy `in-progress`/`bug`/`enhancement` fallback, parent-only transitions + `whenToUse` issue triggers |
| `#141` | B, C | T44-04, T44-05 | `skills/gh-cli-workflows/{SKILL.md,templates/pr-body.md}`, `skills/git-workflows/{SKILL.md,references/pull-requests.md,templates/{pr-body,pr-description}.md}` | Harmonized `## Related Issues` across all 3 PR templates, one keyword per line (`Fixes`/`Closes` vs. `Refs` for partial multi-task PRs), `--base` default-branch caveat, `C-04` lookup ladder, Bash/PowerShell `--body-file` |
| `#142` | A, B, D, E | T44-02, T44-04, T44-07, T44-09 | `agent_personas/sdd-phase-planner.md`, `skills/gh-cli-workflows/references/issues.md`, `skills/sdd-tasks/{SKILL.md,references/schema-and-validation.md}`, `skills/sdd-validation/references/gate-schema-and-evidence.md`, `modes/sdd-assistant.yaml` | Atomic 3-file active-phase intake via `sdd-phase-planner`, `[x]` prefix freeze + pending-subgraph BFS `Insert-Task`, `T<NN>-<max+1>`, append-only `V<NN>-<max+1>` Pre-tag gate, `D-24` & `D-06` guards, parent-only labels |
| `#143` | B, D, E | T44-04, T44-07, T44-09 | `skills/gh-cli-workflows/{references/issues.md,templates/issue-remediation-plan.md}`, `skills/sdd-governance/SKILL.md`, `skills/sdd-plan/{references/phase-plan-format.md,templates/phase-plan.md.template}`, `modes/sdd-assistant.yaml` | Mode 2 scope-change pre-check (`specs/requirements.md`) + opt-in `DEC-P<NN>-<XX>` / `DEC-<NNN>` (Pass-5-safe placeholders) via `sdd-spec-author` with `C-05` caller `date` & `D-06` deferral |
| `#146` | E | T44-10 | `skills/{gh-cli-workflows,git-workflows,sdd-plan,sdd-tasks,sdd-governance}/evals/evals.json`, `scripts/ci-test.sh` | Targeted PII-free (`D-18`), Pass-5-portable eval scenarios for `#138`–`#143` + automated `skills/*/evals/*.json` JSON/schema validation in `ci-test.sh` |
| `#147` | B | T44-03, T44-04 | `skills/gh-cli-workflows/{scripts/issue_triage_summary.py,scripts/test_gh_scripts.sh,SKILL.md,references/issues.md}`, `scripts/ci-test.sh` | Stdlib-only read-only Python triage CLI (`python3` / `py -3`) for labels, DAG/cycles, safe form extraction, and `D-24` line budgets + offline fixture unit tests |
| `#148` | B, C | T44-04, T44-06 | `skills/task-merge/{SKILL.md,references/merge-strategies.md,templates/final-report.md}`, `skills/gh-cli-workflows/references/issues.md` | Confirmation-gated post-merge label cleanup for auto-closed issues + non-default `--base` manual close fallback (never closing `Refs #<N>`) |
| `#149` | B, C, D, E | T44-04, T44-06, T44-08, T44-09 | `skills/gh-cli-workflows/{SKILL.md,references/issues.md}`, `skills/sdd-rotate-phase/SKILL.md`, `skills/task-review/SKILL.md`, `modes/sdd-assistant.yaml` | Confirmation-gated reverse SDD-to-GitHub promotion for `notes.md` carryovers, split-phase deferrals & accepted `⚠️` warnings with dedup & Bash/PowerShell `--body-file` |
| `#150` | A, D, E | T44-02, T44-08, T44-09 | `agent_personas/gh-workflows-runner.md`, `skills/sdd-status/{SKILL.md,references/cross-doc-validation.md,templates/status-validation-report.md}`, `modes/sdd-assistant.yaml` | Opt-in `--with-issues` parallel pairing (`sdd-spec-validator` + `gh-workflows-runner`, `T-07`) auditing 3 drift classes while keeping default `/sdd-status` 100% local/offline |
| `#151` | D, E | T44-08, T44-09 | `skills/release-prepare/SKILL.md`, `skills/sdd-rotate-phase/{SKILL.md,references/rotation-checklist.md,templates/phase-notes.md}`, `modes/sdd-assistant.yaml` | Align `release-prepare` Step 2 with `D-25` phase paths + optional closed-issue enrichment; add offline-safe parent/`gh-workflows-runner` issue/milestone closeout audit to `sdd-rotate-phase` |
| `#152` | A, C | T44-02, T44-06 | `agent_personas/task-reviewer.md`, `skills/task-review/{SKILL.md,references/review-checklist.md,templates/review-report.md}` | Read-only PR `body` Dimension 1 audit: `❌ BLOCKED` on premature `Closes`/`Fixes` for incomplete multi-task issues; `⚠️` on syntax, `D-03`, and non-default `--base` |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|---|---|---|---|
| Phase 44 governance baseline (`DEC-P44-01`–`DEC-P44-06`, `RSK-P44-01`–`RSK-P44-05`, `SPEC-254`–`SPEC-260` `Planned`), `specs/plan.md` check & 13-issue open baseline | A | T44-01 | governance |
| Updated personas (`gh-workflows-runner.md`, `sdd-phase-planner.md`, `task-reviewer.md`) preserving read-only/JSON contracts (`#138`*, `#140`*, `#142`*, `#150`*, `#152`*) | A | T44-02 | authoring |
| Portable stdlib Python helper `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, offline fixture tests in `test_gh_scripts.sh` & `ci-test.sh` syntax (`#147`*) | B | T44-03 | authoring |
| Unified DRY `skills/gh-cli-workflows/{SKILL.md,references/issues.md,templates/{issue-remediation-plan,pr-body}.md}` (`#138`*–`#143`*, `#147`, `#148`*, `#149`*) | B | T44-04 | authoring |
| Harmonized `skills/git-workflows/{SKILL.md,references/pull-requests.md,templates/{pr-body,pr-description}.md}` closing-keyword & `--body-file` parity (`#141`) | C | T44-05 | authoring |
| Pre-merge PR closing-keyword audit in `skills/task-review/` (`#152`, `#149`*) & post-merge reconciliation in `skills/task-merge/` (`#148`) | C | T44-06 | authoring |
| Planning/governance skills updated: `sdd-plan`, `sdd-tasks` (`Insert-Task`), `sdd-validation` (`V<NN>-<max+1>`), `sdd-governance` (`#138`*, `#139`, `#142`*, `#143`*) | D | T44-07 | authoring |
| Status/rotation/release skills updated: `sdd-status` (`--with-issues`), `sdd-rotate-phase` (closeout audit), `release-prepare` (`D-25` Step 2) (`#149`*, `#150`*, `#151`*) | D | T44-08 | authoring |
| `modes/sdd-assistant.yaml` orchestration updated for `#138`, `#140` (+ `whenToUse` issue-create/label/assign triggers), `#142`, `#143`, `#149`, `#150`, `#151` | E | T44-09 | authoring |
| Eval scenarios added across 5 `evals/evals.json` suites + automated `skills/*/evals/*.json` validation in `scripts/ci-test.sh` (`#146`) | E | T44-10 | validation |
| All required governance files synchronized (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` `7/7 Implemented`) | E | T44-11 | governance |
| Full CI suite (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `13/13` issue closure, DRY/portability/OS-awareness & frozen-history audits | E | T44-12 | validation |
| Pre-tag gates `V44-01`–`V44-12` recorded, `RSK-P44-01`–`RSK-P44-05` mitigated, `VERSION` → `1.38.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.38.0` | F | T44-13 | release |
| Release PR merged (CI green), tag `v1.38.0` & GitHub Release published, `V44-13`–`V44-15` closed, Phase 44 frozen in place + 7-section `notes.md` via `chore/phase-44-closeout` | F | T44-14 | release |

---

### Workstreams

#### Workstream A — Governance Baseline & Agent Personas (`T44-01`–`T44-02`)
- Lock `DEC-P44-01`–`DEC-P44-06`, `RSK-P44-01`–`RSK-P44-05`, and `SPEC-254`–`SPEC-260`; update `gh-workflows-runner.md`, `sdd-phase-planner.md`, and `task-reviewer.md` via `subagent-creator` (`D-09`) while keeping all JSON output schemas backward compatible and strictly headless.

#### Workstream B — `gh-cli-workflows` Core, Templates & Portable Triage Helper (`T44-03`–`T44-04`)
- Author stdlib-only `issue_triage_summary.py` + offline unit tests (`T44-03`, parallel with `T44-02`), then unify all `gh-cli-workflows` references and templates in one DRY, Pass-5-clean pass (`T44-04`, via `skill-creator` `D-08`) so downstream skills reference a single source of truth.

#### Workstream C — Git PR Traceability, Pre-Merge Review & Post-Merge Reconciliation (`T44-05`–`T44-06`)
- Harmonize PR templates and closing-keyword/multi-task/`--base`/`--body-file` policy in `git-workflows` (`T44-05`) and wire read-only pre-merge audit (`task-review`) + confirmation-gated post-merge issue reconciliation (`task-merge`) (`T44-06`) in parallel (`D-08`).

#### Workstream D — SDD Lifecycle Skills (`T44-07`–`T44-08`)
- Update planning/governance skills (`sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance` in `T44-07`) and status/closeout/release skills (`sdd-status`, `sdd-rotate-phase`, `release-prepare` in `T44-08`) in parallel with Workstream C (`D-08`), preserving `SKILL.md <= 500` lines and `VR-*` contracts.

#### Workstream E — Mode Orchestration, Evals/CI, Governance Sync & Full Validation (`T44-09`–`T44-12`)
- Wire all workflows + `whenToUse` issue-create/label/assign triggers into `modes/sdd-assistant.yaml` (`T44-09`) in parallel with 5-skill eval scenarios + `ci-test.sh` JSON check (`T44-10`), then synchronize all required governance files (`T44-11`) and execute full CI, `13/13` issue lifecycle, DRY/portability/OS-awareness, and frozen-history audits (`T44-12`).

#### Workstream F — Release `v1.38.0` & Freeze-in-Place Closeout (`T44-13`–`T44-14`)
- Record `V44-01`–`V44-12`, mitigate risks, bump `VERSION` → `1.38.0`, sync 23 skills, validate changelog/dry-run (`T44-13`), merge release PR, publish `v1.38.0`, close `V44-13`–`V44-15`, and freeze Phase 44 in place with 7-section `notes.md` via `chore/phase-44-closeout` (`T44-14`).

---

## Phase 44 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 44

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-43/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No new skills, custom agent persona `.md` files, or `rules/sdd-rules.md` rule IDs** — net counts stay **23 skills**, **17 custom personas** (+ 2 built-in `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 custom mode** (`sdd-assistant`).
- **No `phase:<NN>` or `planned:phase-<NN>` GitHub labels** (use GitHub Milestones per `#138`) and **no `ADR-NNN` IDs** (use `sdd-governance`'s canonical `DEC-P<NN>-<XX>` / `DEC-<NNN>`).
- **No remote/network commands in `sdd-spec-validator`, `sdd-snapshot-agent`, `sdd-phase-planner`, `task-implementer`, or `task-reviewer`** — all remote GitHub mutations stay in parent mode behind `ask_followup_question` (`C-03`), and default `/sdd-status` stays 100% offline.
- **No third-party Python dependencies** in `issue_triage_summary.py` (stdlib only so no venv is required on Linux/macOS/Windows).

### Specs and Phase-Notes Update Tracker

| Document | Phase 44 Update | Task | Note |
|---|---|---|---|
| `specs/plan.md` | Roadmap row Phase 44 `🔵 In Progress` → `✅ Complete`; Phase 44 dependency bullet; `Architecture Overview` | planning, T44-11, T44-14 | Root roadmap |
| `specs/decisions.md` | Append `DEC-P44-01`–`DEC-P44-06` | T44-01 | Append-only |
| `specs/risk-register.md` | Add & mitigate `RSK-P44-01`–`RSK-P44-05` | T44-01, T44-13 | Living register |
| `specs/spec-index.md` | Register `SPEC-254`–`SPEC-260` (`Planned` → `Implemented`) | T44-01, T44-11 | Living index |
| `specs/phases/phase-44/{plan,tasks,validation}.md` | Phase 44 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T44-13, T44-14 | `plan`/`tasks <= 1000` lines |
| `specs/phases/phase-44/notes.md` | 7-section retrospective created at closeout | T44-14 | Freeze-in-place |
| `AGENTS.md` (root + scoped as affected), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md` | Sync post-Phase-44 repo state & `Current Version` (`1.38.0` at `T44-13`) | T44-11, T44-13 | Governance sync |

### Dependencies

- **Phase 43 complete (`v1.37.0`, baseline `164a32e`):** All 13 Phase 43 issues closed and `phase-43/` frozen in place.
- **Inter-workstream ordering:** `T44-01` unlocks parallel `T44-02` (personas) and `T44-03` (`issue_triage_summary.py`), which converge in `T44-04` (`gh-cli-workflows` DRY canonical source). `T44-04` unlocks parallel `T44-05` (`git-workflows`), `T44-06` (`task-review`/`task-merge`), `T44-07` (4 planning/governance skills), and `T44-08` (3 status/rotation/release skills), which unlock parallel `T44-09` (`modes/sdd-assistant.yaml`) and `T44-10` (evals & `ci-test.sh`). All converge in `T44-11` (governance sync) → `T44-12` (full CI & audits) → `T44-13` (pre-tag release prep) → `T44-14` (`v1.38.0` publish & freeze-in-place closeout).
- **Governance & portability tools:** Activate `skill-creator` (`D-08`) before editing `skills/` and `subagent-creator` (`D-09`) before editing `agent_personas/`; run `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd` (`C-05`); pass `ci-lint.sh` Passes 1–5 (`95` rules, `0` Pass 5 leaks) and `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`).

### Exit Criteria

- [x] **EC-44-A1:** `DEC-P44-01`–`DEC-P44-06`, `RSK-P44-01`–`RSK-P44-05`, and `SPEC-254`–`SPEC-260` recorded; `specs/plan.md`, label baseline & 13 open issues (`#138`–`#143`, `#146`–`#152`) verified (`V44-01`).
- [x] **EC-44-A2:** `gh-workflows-runner.md`, `sdd-phase-planner.md`, and `task-reviewer.md` updated preserving read-only/JSON contracts; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) (`V44-02`).
- [x] **EC-44-B1:** Stdlib-only `skills/gh-cli-workflows/scripts/issue_triage_summary.py` implemented and passes offline fixture tests in `test_gh_scripts.sh` + `ci-test.sh` syntax (`#147`*) (`V44-03`).
- [x] **EC-44-B2:** `skills/gh-cli-workflows/` references, `SKILL.md` (`<= 500L`), and templates updated DRYly for `#138`*–`#143`*, `#147`, `#148`*, `#149`* with Bash/PowerShell parity and `validate-skill.sh` PASS (`V44-04`).
- [x] **EC-44-C1:** `skills/git-workflows/` PR templates, closing-keyword/multi-task/`--base` rules, and Bash/PowerShell `--body-file` fallback harmonized (`#141`) with `validate-skill.sh` PASS (`V44-05`).
- [x] **EC-44-C2:** `skills/task-review/` closing-keyword/multi-task audit (`#152`, `#149`*) and `skills/task-merge/` post-merge reconciliation (`#148`) pass `validate-skill.sh` (`V44-06`).
- [x] **EC-44-D1:** `sdd-plan`, `sdd-tasks` (`Insert-Task`), `sdd-validation` (`V<NN>-<max+1>` + 6-col `VR-VAL-05`), and `sdd-governance` (`DEC-P<NN>-<XX>`) updated (`#138`*, `#139`, `#142`*, `#143`*) and pass `validate-skill.sh` (`V44-07`).
- [x] **EC-44-D2:** `sdd-status` (`--with-issues`), `sdd-rotate-phase` (closeout audit), and `release-prepare` (`D-25` Step 2) updated (`#149`*, `#150`*, `#151`*) and pass `validate-skill.sh` (`V44-08`).
- [x] **EC-44-E1:** `modes/sdd-assistant.yaml` updated for `#138`, `#140` (+ `whenToUse` issue-create/label/assign triggers), `#142`, `#143`, `#149`, `#150`, `#151` and passes `ci-validate-personas.sh` & `ci-lint.sh` Pass 5 (`V44-09`).
- [x] **EC-44-E2:** All 5 `evals/evals.json` files updated (`#146`) and `scripts/ci-test.sh` validates all `skills/*/evals/*.json` files (`V44-10`).
- [ ] **EC-44-E3:** All required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized; `SPEC-254`–`SPEC-260` `7/7 Implemented` (`V44-11`).
- [ ] **EC-44-E4:** Full CI (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) green; `13/13` issues closed citing SHAs (`0` active status/`in-progress` labels); `phase-44/{plan,tasks}.md <= 1,000L`, `23/23` `SKILL.md <= 500L`, frozen `phase-01`–`phase-43` unmodified vs `164a32e`, `0` open `🔴` risks (`V44-12`).
- [ ] **EC-44-F1:** `VERSION` is `1.38.0` and all `23` `skills/*/SKILL.md` `metadata.version` equal `"1.38.0"` (`V44-13`).
- [ ] **EC-44-F2:** `RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.38.0]`, and `release.sh --dry-run 1.38.0` exits `0` (`V44-14`).
- [ ] **EC-44-F3:** Release PR passes CI & merges; tag `v1.38.0` & GitHub Release published; Phase 44 frozen in place with 7-section `notes.md` via `chore/phase-44-closeout` (`V44-15`).

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|---|---|---|
| D1 | `#138` Milestone, hierarchy direction & line budget | First-class `--milestone` (Projects v2 optional note); umbrella `- [ ] #<N>` means parent depends on children (never inverted `Depends on: <parent>`); explicit `Blocked by`/`Depends on #<N>` sets task dependency; canonical pre-creation estimate `90 + 30*N_tasks` / `110 + 6*N_deliverables` in `sdd-plan/references/schema-and-validation.md`. |
| D2 | `#139` Issue Form extraction & safety | Match `##`/`###` Reproduction/Expected/Acceptance headers; disambiguate `- [ ] #<N>` (`#138`) vs. `- [ ] <criterion>` (`#139`); sanitize untrusted commands (`# Manual:` fallback for prose/unsafe snippets); preserve 6-column `VR-VAL-05` table with Pass-5-portable `#<N>` / dynamic URLs in `Description`. |
| D3 | `#140` Label taxonomy, legacy compatibility & `whenToUse` | Lock `status:{backlog,planned,in-progress,in-review,blocked}` + `type:{bug,feature,enhancement,refactor,spec,qa}` (no `phase:<NN>` labels; use milestones); detect existing repo labels with clean fallback to flat `in-progress`/`bug`/`enhancement`; parent-only mutations behind `ask_followup_question`; add `"create a GitHub issue"` / `"label and assign issue"` triggers in `modes/sdd-assistant.yaml` `whenToUse`. |
| D4 | `#141`, `#148`, `#152` PR closing keywords & lifecycle | Harmonize `## Related Issues` across all 3 PR templates (one keyword per line; `Refs #<N>` mandatory for partial multi-task PRs; default-branch auto-close caveat; Bash/PowerShell `--body-file`); `task-review` blocks premature `Closes`; `task-merge` reconciles post-merge labels & non-default `--base` closes behind confirmation. |
| D5 | `#142` Active-phase `Insert-Task` ownership & numbering | Orchestrate 3-file update atomically via `sdd-phase-planner` (`sdd-plan` Update → `sdd-tasks` Workflow 2b `Insert-Task` → `sdd-validation` Update) + `sdd-spec-validator` + parent label transition; freeze `[x]` prefix order & run leveled-BFS over pending subgraph; append `T<NN>-<max+1>` and `V<NN>-<max+1>` Pre-tag gate without renumbering Release gates. |
| D6 | `#143`, `#146`, `#147`, `#149`–`#151` Spec sync, helper & closeout | Use `DEC-P<NN>-<XX>` / `DEC-<NNN>` (Pass-5-safe placeholders, never `ADR-NNN`) via `sdd-spec-author` with `C-05` caller `date` & `D-06` deferral; stdlib-only `issue_triage_summary.py`; opt-in parallel `--with-issues` keeping `sdd-spec-validator` offline; `release-prepare` `D-25` alignment + parent-side `sdd-rotate-phase` closeout audit; confirmation-gated reverse carryover promotion; 5-skill evals + `ci-test.sh` JSON check. |
| D7 | Target release version | `v1.38.0` (`1.37.0` → `1.38.0`, MINOR); backward compatible, preserving `23` skills, `17` custom personas (`19` `allowedSubagents`), `95` rules, and `1` mode. |
