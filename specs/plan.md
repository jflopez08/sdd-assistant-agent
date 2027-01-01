# SDD Assistant — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | ✅ Complete | v1.3.0 → v1.4.0 |
| Phase 5 | New Skills, Subagent Personas & Workflow Completion | ✅ Complete | v1.4.0 → v1.5.0 |
| Phase 6 | Release Skill Enhancement & Script Templates | ✅ Complete | v1.5.0 → v1.6.0 |
| Phase 7 | CHANGELOG Format Enforcement & Release Skill Eval Infrastructure | ✅ Complete | v1.6.0 → v1.7.0 |
| Phase 8 | Subagent Personas for Release Skills & Deferred Skill Candidates | ✅ Complete | v1.7.0 → v1.8.0 |
| Phase 9 | `quick-commit` Skill Enhancement | ✅ Complete | v1.8.0 → v1.9.0 |
| Phase 10 | `go-qa` Skill Enhancement | ✅ Complete | v1.9.0 → v1.10.0 |
| Phase 11 | `rust-qa` Skill Enhancement | ✅ Complete | v1.10.0 → v1.11.0 |
| Phase 12 | `python-qa` Skill Enhancement | ✅ Complete | v1.11.0 → v1.12.0 |
| Phase 13 | `git-workflows` Skill Enhancement | ✅ Complete | v1.12.0 → v1.13.0 |
| Phase 14 | `task-run` Skill Enhancement | ✅ Complete | v1.13.0 → v1.14.0 |
| Phase 15 | `task-merge` Skill Enhancement | ✅ Complete | v1.14.0 → v1.15.0 |
| Phase 16 | `task-commit` Skill Enhancement | ✅ Complete | v1.15.0 → v1.16.0 |
| Phase 17 | `task-implement` Skill Enhancement | ✅ Complete | v1.16.0 → v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | ✅ Complete | v1.17.0 → v1.18.0 |
| Phase 19 | `sdd-docs` Skill Enhancement | ✅ Complete | v1.18.0 → v1.18.1 |
| Phase 20 | `sdd-plan-next-phase` Skill Enhancement | ✅ Complete | v1.18.1 → v1.18.2 |
| Phase 21 | `sdd-populate-tasks` Skill Enhancement | ✅ Complete | v1.18.2 → v1.18.3 |
| Phase 22 | `sdd-validate` Skill Enhancement | ✅ Complete | v1.18.3 → v1.18.4 |
| Phase 23 | `status-sdd` → `sdd-status` Rename & Enhancement | ✅ Complete | v1.18.4 → v1.18.5 |
| Phase 24 | `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement | ✅ Complete | v1.18.5 → v1.18.6 |
| Phase 25 | Repository Restructure, Architecture Documentation & `sdd-workflower` Mode | ✅ Complete | v1.18.6 → v1.19.0 |
| Phase 26 | `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction | ✅ Complete | v1.19.0 → v1.20.0 |
| Phase 27 | Agent Persona Markdown Migration and Skill Subagent Guidance Standardization | ✅ Complete | v1.20.0 → v1.21.0 |
| Phase 28 | Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding | ✅ Complete | v1.21.0 → v1.22.0 |
| Phase 29 | Skill Template Audit, Mandatory Rules Standardization & Template Alignment | ✅ Complete | v1.22.2 → v1.23.0 |
| Phase 30 | `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation | ✅ Complete | v1.23.0 → v1.24.0 |
| Phase 31 | Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills | ✅ Complete | v1.24.0 → v1.25.0 |
| Phase 32 | 8-Skill SDD Lifecycle, Permanent `specs/phases/phase-##/` Layout, Spec Personas & Release 1.26.0 ([phase-32/plan.md](phases/phase-32/plan.md)) | ✅ Complete | v1.25.0 → v1.26.0 |
| Phase 33 | Branch-per-Phase Workflow, Rules Consolidation (`sdd-rules.md`), Unified `git-workflows` & Release 1.27.0 ([phase-33/plan.md](phases/phase-33/plan.md), PR #21) | ✅ Complete | v1.26.0 → v1.27.0 |
| Phase 34 | Agent Persona Consolidation, Task Personas, `allowedSubagents` & Rule Consolidation ([phase-34/plan.md](phases/phase-34/plan.md), PR #25) | ✅ Complete | v1.27.0 → v1.28.0 |
| Phase 35 | `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment ([phase-35/plan.md](phases/phase-35/plan.md), PR #28) | ✅ Complete | v1.28.0 → v1.29.0 |
| Phase 36 | Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` → `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand ([phase-36/plan.md](phases/phase-36/plan.md), PR #32) | ✅ Complete | v1.29.0 → v1.30.0 |
| Phase 37 | `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall ([phase-37/plan.md](phases/phase-37/plan.md), PR #52) | ✅ Complete | v1.30.0 → v1.31.0 |
| Phase 38 | `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability ([phase-38/plan.md](phases/phase-38/plan.md), PR #72) | ✅ Complete | v1.31.0 → v1.32.0 |
| Phase 39 | `sdd-assistant` Issue Remediation (`#74`–`#82`), OS-Aware Command Parity, DRY Consolidation & Extended Portability ([phase-39/plan.md](phases/phase-39/plan.md), PR #84) | ✅ Complete | v1.32.0 → v1.33.0 |
| Phase 40 | `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment ([phase-40/plan.md](phases/phase-40/plan.md), PR #96) | ✅ Complete | v1.33.0 → v1.34.0 |
| Phase 41 | `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment ([phase-41/plan.md](phases/phase-41/plan.md), PR #112) | ✅ Complete | v1.34.0 → v1.35.0 |
| Phase 42 | `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment ([phase-42/plan.md](phases/phase-42/plan.md), PR #122) | ✅ Complete | v1.35.0 → v1.36.0 |
| Phase 43 | `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment ([phase-43/plan.md](phases/phase-43/plan.md), PR #144) | ✅ Complete | v1.36.0 → v1.37.0 |
| Phase 44 | End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`) ([phase-44/plan.md](phases/phase-44/plan.md), PR #154) | ✅ Complete | v1.37.0 → v1.38.0 |
| Phase 45 | `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars ([phase-45/plan.md](phases/phase-45/plan.md), PR #164) | ✅ Complete | v1.38.0 → v1.39.0 |

> **Post-Phase-28 patch releases:** v1.22.1 (installer and `sdd-populate-tasks` fixes, removal of `external-references/`) and v1.22.2 (corrected numbered rule filenames in `modes/sdd-workflower.yaml`). Neither introduced a new phase.

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 6 depends on Phase 5: new skills, agent personas and workflows must pass the eval infrastructure before enhancing the release skills.
- Phase 7 depends on Phase 6: release skill `references/` subdirectories must be complete
  before eval sets can be written and CI validation added.
- Phase 8 depends on Phase 7: Phase 7 eval results are the primary evidence for go/no-go
  decisions on agent personas and deferred skill candidates.
- Phase 9 depends on Phase 8: Phase 8 must be complete (v1.8.0 released) before Phase 9 work
  begins.
- Phase 10 depends on Phase 9: Phase 9 must be complete (v1.9.0 released) before Phase 10 work
  begins.
- Phase 11 depends on Phase 10: Phase 10 must be complete (v1.10.0 released) before Phase 11
  work begins.
- Phase 12 depends on Phase 11: Phase 11 must be complete (v1.11.0 released) before Phase 12
  work begins.
- Phase 13 depends on Phase 12: Phase 12 must be complete (v1.12.0 released) before Phase 13
  work begins.
- Phase 14 depends on Phase 13: Phase 13 must be complete (v1.13.0 released) before Phase 14
  work begins.
- Phase 15 depends on Phase 14: Phase 14 must be complete (v1.14.0 released) before Phase 15
  work begins.
- Phase 16 depends on Phase 15: Phase 15 must be complete (v1.15.0 released) before Phase 16
  work begins.
- Phase 17 depends on Phase 16: Phase 16 must be complete (v1.16.0 released) before Phase 17
  work begins.
- Phase 18 depends on Phase 17: Phase 17 must be complete (v1.17.0 released) before Phase 18
  work begins.
- Phase 19 depends on Phase 18: Phase 18 must be complete (v1.18.0 released) before Phase 19
  work begins.
- Phase 20 depends on Phase 19: Phase 19 must be complete (v1.18.1 released) before Phase 20
  work begins.
- Phase 21 depends on Phase 20: Phase 20 must be complete (v1.18.2 released) before Phase 21
  work begins.
- Phase 22 depends on Phase 21: Phase 21 must be complete (v1.18.3 released) before Phase 22
  work begins.
- Phase 23 depends on Phase 22: Phase 22 must be complete (v1.18.4 released) before Phase 23
  work begins.
- Phase 24 depends on Phase 23: Phase 23 must be complete (v1.18.5 released) before Phase 24
  work begins.
- Phase 25 depends on Phase 24: Phase 24 must be complete (v1.18.6 released) before Phase 25
  work begins. Within Phase 25, Goal 1 (repo rename) and Goal 2 (agent_personas rename) are
  independent of each other but must both complete before Goal 3 (skills consolidation), which
  must complete before Goal 4 (architecture documentation), which must complete before Goal 5
  (`sdd-workflower` mode creation), which must complete before Goal 6 (skill deprecation).
- Phase 26 depends on Phase 25: Phase 25 must be complete (v1.19.0 released) before Phase 26
  work begins. Within Phase 26, the initial repo identity alignment (Goal 1), scope generalization (Goal 2),
  and version reconciliation (Goal 3) are prerequisites for architecture reconciliation (Goal 4) and custom mode comparative analysis (Goal 5).
  These must complete before rule extraction (Goal 6) and tool-group addition (Goal 7), which must complete before the final repository consistency pass (Goal 8).
- Phase 27 depends on Phase 26: Phase 26 must be complete (v1.20.0 released) before Phase 27
  work begins. Within Phase 27, inventory workstreams A (archived validation) and B (persona
  file inventory) are independent entry points. B must complete before C (reference audit) can
  identify which paths to update. D (SKILL.md audit) and E-F-G (documentation normalization)
  share a prerequisite that canonical structures (E1, F2) are derived first. All of A–G must
  complete before H (integrated validation and release preparation) begins.
- Phase 28 depends on Phase 27: Phase 27 must be complete (v1.21.0 released) before Phase 28
  work begins. Within Phase 28, rule-file renaming (WS-A), companion-skills normalization
  (WS-C), missing README authoring (WS-F), agent-persona mode section (WS-G), and AGENT.md
  generation (WS-L) are independent entry points that can proceed in parallel. WS-D
  (`uses_subagents` flag) must complete before WS-E (CI opener enforcement), as the
  `validate-skill.sh` update covers both. WS-A must complete before WS-B (convention
  documentation) so canonical prefixed names are known. WS-H (mode opener docs) can proceed
  alongside WS-G. WS-I (installer redesign) is independent and the longest workstream.
  All of WS-A through WS-I and WS-K and WS-L must complete before WS-J (release rotation)
  begins.
- Phase 29 depends on Phase 28 (v1.22.0 released; post-Phase-28 patches v1.22.1–v1.22.2 and
  the `templates/skills/` and new-skill additions on `main`). Within Phase 29, WS-A (full
  skill-vs-template audit and gap matrix) is the mandatory entry point and confirmation gate:
  it must complete and confirm which skills benefit from template adoption before WS-B
  (mandatory rules & subagent delegation standardization), WS-C (`SKILL.md` structure,
  frontmatter, and line-budget alignment), and WS-D (`references/` and skill directory
  alignment) apply changes. WS-B, WS-C, and WS-D may proceed in coordinated waves per skill
  group once WS-A is confirmed. WS-E (validation & CI alignment) and WS-F (documentation &
  governance refresh) run after WS-B through WS-D complete. WS-G (release rotation for
  `1.23.0`) is terminal and begins only after all prior workstreams pass validation.
- Phase 30 depends on Phase 29 (v1.23.0 released). Within Phase 30, WS-A (`persona-creator` →
  `subagent-creator` rename and reference migration) and WS-B (`subagent-creator` enhancement
  and alignment with official Bob documentation) must complete first so the updated skill and
  its schema/validator are authoritative before WS-C (updating all 13 `agent_personas/*.md`
  files, adding `skill` to `groups`, and clarifying skill usage in each body) and WS-D
  (updating `scripts/` validators and adding the `.github/workflows/` persona validation
  workflow) execute. WS-E (documentation & governance refresh) runs once WS-A through WS-D
  stabilize. WS-F (PR creation, CI verification, merge, and `v1.24.0` tag release) is terminal
  and begins only after all prior workstreams pass validation.
- Phase 31 depends on Phase 30 (v1.24.0 released). Within Phase 31, WS-A (`templates/skills/`
  cleanup) and WS-C (`scripts/` & `.github/workflows/` validator updates) establish the new
  skill contract (no `uses_subagents`, no `## Subagent Delegation`, no `## Companion Skills
  and Agent Personas`, no `subagent-guide.md` or `companion-skills.md`, and zero
  `spawn_subagent` calls in skills) before or alongside WS-B (updating all 20 `skills/`
  directories and deleting all 14 `subagent-guide.md` and 20 `companion-skills.md` files).
  WS-D (`specs/`, governance, mode, and documentation refresh) runs once WS-A through WS-C
  stabilize. WS-E (PR creation, CI verification, merge, and `v1.25.0` tag release) is terminal
  and begins only after all prior workstreams pass validation.
- Phase 32 depends on Phase 31 (v1.25.0 released). Detailed Phase 32 plan, tasks, and
  validation live permanently at [`specs/phases/phase-32/`](phases/phase-32/) per
  `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (decisions, risks, spec personas) precedes WS-B (6 new skills: `sdd-constitution`,
  `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`), which
  precedes WS-C (consolidated `sdd-status`, freeze-in-place `sdd-rotate-phase`, and removal of
  4 deprecated skills) and WS-D (`task-*` phase resolution, `modes/sdd-workflower.yaml`, CI
  line-limit check, and doc sync); WS-E (validation & pre-tag gates) precedes WS-F (`v1.26.0`
  release and freeze-in-place closeout).
- Phase 33 depends on Phase 32 (v1.26.0 released). Detailed Phase 33 plan, tasks, and
  validation live permanently at [`specs/phases/phase-33/`](phases/phase-33/) per
  `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (governance decisions, `rules/sdd-rules.md` consolidation, constitution amendments) unlocks
  WS-B (unified `git-workflows`, deprecation of `quick-commit`/`task-commit`/`quick-commit-agent.md`,
  and `task-merge` enhancements), which unlocks WS-C (branch-name phase inference, conflict-avoidance
  guardrails, two-stage `sdd-rotate-phase`, `modes/sdd-workflower.yaml`, and installer `--clean`),
  WS-D (docs & `AGENTS.md` sync), WS-E (validation & pre-tag gates), and WS-F (`v1.27.0` release
  and freeze-in-place closeout).
- Phase 34 depends on Phase 33 (v1.27.0 released). Detailed Phase 34 plan, tasks, and
  validation live permanently at [`specs/phases/phase-34/`](phases/phase-34/) per
  `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (governance decisions & constitution §2.5/§7.6 amendments) unlocks parallel WS-B
  (`sdd-phase-planner` narrowing, `sdd-status-analyzer` → `sdd-spec-validator` consolidation +
  Step 1.5, and `release-preflight-checker` consolidation), WS-C (new `task-reviewer`,
  `task-verifier`, and `task-implementer` personas), and WS-D `T34-08` (consolidating
  non-critical mode rules into `rules/sdd-rules.md` with `- (Letter-##)` prefix format), which
  unlock `modes/sdd-workflower.yaml` (`allowedSubagents:`, mandatory per-workflow delegation,
  critical rules only), installer `--clean` for 4 retired personas, docs/`AGENTS.md` sync, WS-E
  (CI, installer & pre-tag gates), and WS-F (`v1.28.0` release and freeze-in-place closeout).
- Phase 35 depends on Phase 34 (v1.28.0 released). Detailed Phase 35 plan, tasks, and
  validation live permanently at [`specs/phases/phase-35/`](phases/phase-35/) per
  `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (governance decisions & constitution v1.20 amendments) unlocks parallel WS-B (`task-review`
  creation + `task-reviewer` alignment → merge-only `task-merge` with pre-merge guardrails),
  WS-C (`qa-bash` & `qa-powershell` skills → `qa-runner-bash` & `qa-runner-powershell` personas),
  and WS-D `T35-09` (`scripts/release.sh` `GH_HOST=github.com` + `--dry-run` and public GitHub
  `jflopez08/sdd-workflower-agent` defaults in `install.sh`/`install.ps1`), which unlock
  `modes/sdd-workflower.yaml` (`23` skills, `17/17` `allowedSubagents:`), promoted CI parity
  gates (`ci-lint.sh`, `ci-validate-personas.sh`, `ci-test.sh` & `.github/workflows/` `pwsh` AST
  check), scoped `AGENTS.md`/`docs/`/`README.md` sync, WS-E (CI & pre-tag gates), and WS-F
  (`v1.29.0` release and freeze-in-place closeout).
- Phase 36 depends on Phase 35 (v1.29.0 released). Detailed Phase 36 plan, tasks, and
  validation live permanently at [`specs/phases/phase-36/`](phases/phase-36/) per
  `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T36-01` governance decisions, `T36-02` Apache 2.0 root `LICENSE` retaining
  `skills/skill-creator/LICENSE.txt` only, `T36-03` constitution v1.21 & requirements) runs
  alongside WS-B `T36-04` (`github-cli` → `gh-cli-workflows` rename), which unlocks parallel
  `T36-05` (`git-workflows`-aligned enhancement), `T36-06` (`gh-workflows-runner` & active
  skills migration), and WS-C `T36-07` (`modes/sdd-assistant.yaml` slug `sdd-assistant` with
  workspace-first rule resolution & `rules/sdd-rules.md` rebrand). `T36-07` unlocks parallel
  WS-C `T36-08` (scripts, CI workflows, templates, active skills rebrand & `release.sh`
  `run_sync --dry-run` fix) and WS-D `T36-09`/`T36-10` (`install.sh` `--workspace` &
  `install.ps1` `-Workspace` + `--clean` migration), which converge in `T36-11` (living
  `specs/`, `docs/`, `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` sync), WS-E
  (`T36-12`–`T36-13` CI, temp-workspace integration & pre-tag gates), and WS-F
  (`T36-14`–`T36-15` `v1.30.0` release and freeze-in-place closeout).
- Phase 37 depends on Phase 36 (v1.30.0 released). Detailed Phase 37 plan, tasks, and
  validation live permanently at [`specs/phases/phase-37/`](phases/phase-37/) per
  `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T37-01` governance baseline & issue setup) unlocks parallel `T37-02` (constitution v1.22 &
  requirements), WS-B `T37-03` (`#38`, `#39` built-in `explore`/`general`, persona-named
  delegation & CI Check 4), and WS-D `T37-08`/`T37-09` (surgical `-u`/`--uninstall` &
  `-Uninstall`/`-u`). `T37-03` unlocks `T37-04` (`#40` `use_skill` contract), which unlocks
  WS-C `T37-05` (mode remediation for `#41`–`#44`, `#46`, `#47`, `#49`, `#50`); `T37-02`
  unlocks `T37-06` (`#42`, `#46` in `skills/task-review/` & `agent_personas/`) and, with
  `T37-03`, `T37-07` (`#42`, `#45`, `#46`, `#48`, `#50` in `rules/sdd-rules.md`). `T37-08` and
  `T37-09` unlock `T37-10` (`scripts/tests/test_install_uninstall.sh` wired into `ci-test.sh`).
  All prior tasks converge in WS-E (`T37-11` governance sync, `T37-12` full CI, `#38`–`#50`
  closure, line-limit & frozen-history audits) and WS-F (`T37-13`–`T37-14` `v1.31.0` release
  and freeze-in-place closeout).
- Phase 38 depends on Phase 37 (`v1.31.0` released; baseline `6c09798`). Detailed Phase 38
  plan, tasks, and validation live permanently at [`specs/phases/phase-38/`](phases/phase-38/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T38-01` governance baseline & `#55` residual ADR → `T38-02` constitution v1.23 &
  requirements) unlocks WS-B (`T38-03` `rules/sdd-rules.md` `C-14`, `S-25`/`D-23`, `D-24`,
  `D-25` Step 4 & Portability #2), which unlocks parallel WS-C (`T38-04` → `T38-05` → `T38-06`
  sequential DRY consolidation, task gates, Shared Stage 0 & Two-Phase Release Pipeline in
  `modes/sdd-assistant.yaml`) and WS-D (`T38-07` `agent_personas/` & `T38-08` `skills/` +
  Portability #3/#4). `T38-04`, `T38-07`, and `T38-08` unlock `T38-09` (`scripts/ci-lint.sh`
  Pass 5 portability guard & Pass 3 non-frozen line-cap enforcement); `T38-06` and `T38-09`
  converge in WS-E (`T38-10` all 6 `AGENTS.md`, docs & living specs sync; `T38-11` full CI,
  `#55`–`#70` closure, line-limit & frozen-history audits) and WS-F (`T38-12`–`T38-13` `v1.32.0`
  release and freeze-in-place closeout via `chore/phase-38-closeout`).
- Phase 39 depends on Phase 38 (`v1.32.0` released; baseline `da6a6af`). Detailed Phase 39
  plan, tasks, and validation live permanently at [`specs/phases/phase-39/`](phases/phase-39/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T39-01` governance baseline → `T39-02` constitution v1.24 & requirements) unlocks parallel
  WS-B `T39-03` (`rules/sdd-rules.md` `C-02`, 11-type `S-26`, source-repo Skills-Repo trigger,
  always-on `D-08`, OS-awareness) and `T39-04` (`install.sh`/`install.ps1` workspace+global
  rules fallback & uninstall isolation + tests). `T39-03` + `T39-04` unlock parallel `T39-05`
  (`modes/sdd-assistant.yaml` `#74`/`#75`/`#77`/`#79`/`#81` & DRY OS-awareness), WS-C
  (`T39-06` → `T39-07` `agent_personas/` `#77`/`#78`/`#79` & OS-awareness), and WS-D
  (`T39-08` → `T39-09` `skills/` `#75`/`#76`/`#77`/`#80`/`#82` & DRY OS-awareness `<= 500`
  lines); `T39-05`, `T39-07`, and `T39-09` unlock `T39-10` (extended `scripts/ci-lint.sh`
  Pass 5 across skill support files + `test_validate_commit.sh` in `scripts/ci-test.sh`),
  which converges in WS-E (`T39-11` all 6 `AGENTS.md`, docs & living specs sync; `T39-12` full
  CI, `#74`–`#82` closure, OS-awareness, line-limit & frozen-history audits) and WS-F
  (`T39-13`–`T39-14` `v1.33.0` release and freeze-in-place closeout via
  `chore/phase-39-closeout`).
- Phase 40 depends on Phase 39 (`v1.33.0` released; baseline `4060c17`). Detailed Phase 40
  plan, tasks, and validation live permanently at [`specs/phases/phase-40/`](phases/phase-40/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T40-01` governance baseline → `T40-02` constitution `v1.25` & requirements) unlocks
  `T40-03` (`rules/sdd-rules.md` 18-rule conditional relocation, `S-15` aggregator/PowerShell
  parity, canonical 5-step `D-22`), which unlocks parallel `T40-04` (`modes/sdd-assistant.yaml`
  Stage 3 `[x]` exception, simplified `sdd-spec-validator` spawns, Stage 1 release alignment),
  `T40-05` (`sdd-spec-validator` allow-listed OS-aware `execute` & `release-changelog-validator`
  dual-file scope), and `T40-06` (`task-implementer`, `task-reviewer`,
  `release-preflight-checker`). Those unlock parallel WS-D `T40-07`
  (`git-workflows`/`gh-cli-workflows`/`task-merge`/`task-review` `#86`/`#89`/`#92`/`#93`/`#94`),
  `T40-08` (`release-prepare`/`release-publish`/`scripts/cleanup.sh` `#87`/`#88`), and `T40-09`
  (`sdd-status`/`sdd-tasks`/`git-workflows/scripts/*.sh` `#90`/`#91`/`#93`), converging in
  `T40-10` (`ci-lint.sh` Pass 5 `rules/sdd-rules.md` guard & `test_clean_branches.sh` in
  `ci-test.sh`), WS-E (`T40-11` all 6 `AGENTS.md`, docs & living specs sync; `T40-12` full CI,
  `#86`–`#94` closure, DRY/portability/OS-awareness, line-limit & frozen-history audits), and
  WS-F (`T40-13`–`T40-14` `v1.34.0` release and freeze-in-place closeout via
  `chore/phase-40-closeout`).
- Phase 41 depends on Phase 40 (`v1.34.0` released; baseline `d20fb5b`). Detailed Phase 41
  plan, tasks, and validation live permanently at [`specs/phases/phase-41/`](phases/phase-41/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T41-01` governance baseline → `T41-02` constitution `v1.26` & requirements) unlocks
  `T41-03` (`rules/sdd-rules.md` `S-20`–`S-24` conditional relocation `50/45=95`, `T-10`
  `Validation` block, `D-03` `D-22`), which unlocks parallel `T41-04` (`modes/sdd-assistant.yaml`
  `#98`–`#108` + **GitHub Issue-to-Plan** workflow), `T41-05` (`sdd-spec-author`,
  `sdd-snapshot-agent`, `gh-workflows-runner`), and `T41-06` (`task-reviewer`, `task-verifier`,
  `git-workflows-runner`). Those unlock parallel WS-D `T41-07` (`gh-cli-workflows` single/multi-issue
  reading, ambiguity triage & `templates/issue-remediation-plan.md`), `T41-08`
  (`task-review`/`task-merge`/`git-workflows`), `T41-09` (`release-prepare`/`release-publish`),
  `T41-10` (`sdd-rotate-phase`/`sdd-status`/6 SDD authoring skills), and `T41-11`
  (`task-verify`/`task-implement`), converging in WS-E (`T41-12` all 6 `AGENTS.md`, docs & living
  specs sync; `T41-13` full CI, `#98`–`#110` 13/13 closure, DRY/portability/OS-awareness,
  line-limit & frozen-history audits) and WS-F (`T41-14`–`T41-15` `v1.35.0` release and
  freeze-in-place closeout via `chore/phase-41-closeout`).
- Phase 42 depends on Phase 41 (`v1.35.0` released; baseline `f150234`). Detailed Phase 42
  plan, tasks, and validation live permanently at [`specs/phases/phase-42/`](phases/phase-42/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T42-01` governance baseline → `T42-02` `modes/sdd-assistant.yaml` `#116`/`#119`) runs
  alongside WS-B (`T42-03` `sdd-snapshot-agent`, `release-qa-reviewer`, `git-workflows-runner`
  `#117`*/`#118`/`#120`) and WS-C `T42-05` (`sdd-rotate-phase`/`sdd-status` `#114` cleanup),
  with `T42-04` (`task-review`/`git-workflows`/`gh-cli-workflows` `#115`/`#117`) following
  `T42-03`. All converge in WS-D (`T42-06` required governance files sync; `T42-07` full CI,
  `#114`–`#120` 7/7 closure, DRY/portability/OS-awareness, line-limit & frozen-history audits)
  and WS-E (`T42-08`–`T42-09` `v1.36.0` release and freeze-in-place closeout via
  `chore/phase-42-closeout`).
- Phase 43 depends on Phase 42 (`v1.36.0` released; baseline `0c5428c`). Detailed Phase 43
  plan, tasks, and validation live permanently at [`specs/phases/phase-43/`](phases/phase-43/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T43-01` governance baseline → `T43-02` `rules/sdd-rules.md` `#124`*/`#125`*/`#126`*/`#136`)
  unlocks parallel WS-B `T43-03` (`modes/sdd-assistant.yaml` Task Execution & `C-20`
  `#124`/`#126`*/`#127`/`#132`/`#133`) and WS-C `T43-04` (`sdd-snapshot-agent`,
  `sdd-spec-validator`, `task-verifier` `#125`*/`#126`*), which unlock parallel WS-B `T43-05`
  (`modes/sdd-assistant.yaml` Release Pipeline, Purpose wording, Standalone Operations table,
  Knowledge Capture & Examples `#128`–`#131`/`#134`/`#135`), WS-D `T43-06`
  (`sdd-rotate-phase`/`sdd-plan` `#125`), and WS-D `T43-07` (6 skills canonical `T<NN>-<XX>`
  `#126`). All converge in WS-E (`T43-08` required governance files sync; `T43-09` full CI,
  `#124`–`#136` 13/13 closure, DRY/portability/OS-awareness, line-limit & frozen-history audits)
  and WS-F (`T43-10`–`T43-11` `v1.37.0` release and freeze-in-place closeout via
  `chore/phase-43-closeout`).
- Phase 44 depends on Phase 43 (`v1.37.0` released; baseline `164a32e`). Detailed Phase 44
  plan, tasks, and validation live permanently at [`specs/phases/phase-44/`](phases/phase-44/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T44-01` governance baseline) unlocks parallel WS-A `T44-02` (`gh-workflows-runner`,
  `sdd-phase-planner`, `task-reviewer`) and WS-B `T44-03` (stdlib Python
  `issue_triage_summary.py` & offline fixture tests `#147`*), which converge in WS-B `T44-04`
  (DRY `gh-cli-workflows` unification `#138`*–`#143`*, `#147`, `#148`*, `#149`*). `T44-04`
  unlocks parallel WS-C `T44-05` (`git-workflows` PR closing keywords `#141`), WS-C `T44-06`
  (`task-review` `#152` & `task-merge` `#148`), WS-D `T44-07` (`sdd-plan`/`sdd-tasks`/
  `sdd-validation`/`sdd-governance` `#138`*, `#139`, `#142`*, `#143`*), and WS-D `T44-08`
  (`sdd-status`/`sdd-rotate-phase`/`release-prepare` `#149`*, `#150`*, `#151`*), which unlock
  parallel WS-E `T44-09` (`modes/sdd-assistant.yaml` orchestration + `whenToUse` issue triggers)
  and `T44-10` (5-skill evals & `ci-test.sh` JSON validation `#146`). All converge in WS-E
  (`T44-11` required governance files sync; `T44-12` full CI, `13/13` issue closure,
  DRY/portability/OS-awareness, line-limit & frozen-history audits) and WS-F (`T44-13`–`T44-14`
  `v1.38.0` release and freeze-in-place closeout via `chore/phase-44-closeout`).
- Phase 45 depends on Phase 44 (`v1.38.0` released; baseline `61ce4e3`). Detailed Phase 45
  plan, tasks, and validation live permanently at [`specs/phases/phase-45/`](phases/phase-45/)
  per `specs/constitution.md` §2.6 (`plan.md` and `tasks.md` capped at ≤ 1,000 lines). WS-A
  (`T45-01` governance baseline → `T45-02` `specs/constitution.md` `v1.27` per `D-21` &
  `rules/sdd-rules.md` named gates `#162`*) unlocks parallel WS-B `T45-03`
  (`modes/sdd-assistant.yaml` `#157`, `#158`*, `#159`*, `#160`*, `#161`, `#162`* incl.
  `whenToUse: |-` & `customInstructions: |-`) and `T45-04` (`sdd-snapshot-agent.md` Option A
  `#158`* & `git-workflows-runner.md` `#162`*). `T45-02` and `T45-04` unlock WS-C `T45-05`
  (`5` skills / `11` files `#158`, `#162`*), converging with `T45-03` in `T45-06`
  (`test_install_uninstall.sh` multi-line round-trip tests `#159`/`#160` & `ci-lint.sh` Pass 5
  `\bgates?\s*[1-5]\b` guard `#162`*), WS-D (`T45-07` all required governance files sync `#162`;
  `T45-08` full CI, `6/6` issue closure, zero stale numbered gates, DRY/portability/OS-awareness
  & frozen-history audits), and WS-E (`T45-09`–`T45-10` `v1.39.0` release and freeze-in-place
  closeout via `chore/phase-45-closeout`).

---

## Architecture Overview

### System Components

**Current layout (Phase 44 — `sdd-assistant-agent`):**

```text
sdd-assistant-agent/
├── LICENSE                 # Canonical Apache License 2.0 full text
├── VERSION                 # Single source of version truth (no v prefix)
├── CHANGELOG.md            # Keep a Changelog format; updated per release (sole writer: release-prepare)
├── README.md               # Overview, skill inventory, workspace install, license
├── CONTRIBUTING.md         # Version policy, licensing, and release checklist
├── modes/
│   └── sdd-assistant.yaml  # SDD Assistant orchestrator mode (897L: literal |- scalars, named gates, DRY consolidation, Gate Pre-Approval Handoff, Runner Input Derivation incl. branch, Headless Delegated Execution, Standalone Operations table, Issue-to-Plan, Workflow 5 --with-issues/closeout audit, 23 inline-tagged skills, 19 allowedSubagents)
├── rules/
│   └── sdd-rules.md        # 155L · 95 consolidated portable prefix-formatted rules (header lookup table; 50 always-on + 45 conditional across 3 ### sub-headings)
├── skills/                 # 23 self-contained, subagent-free Bob skills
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
│   ├── gh-cli-workflows/   # references/ (incl. issues.md, releases.md), templates/ (incl. issue-remediation-plan.md, pr-body.md), scripts/ (issue_triage_summary.py 907L + test_gh_scripts.sh 21/21), evals/, eval-viewer/
│   ├── qa-bash/
│   ├── qa-go/
│   ├── qa-powershell/
│   ├── qa-python/
│   ├── qa-rust/
│   ├── subagent-creator/
│   └── skill-creator/      # retains LICENSE.txt for Apache 2.0 §4(a) standalone packaging
├── agent_personas/         # 17 custom-agent Markdown persona files (paired with explore/general in allowedSubagents)
├── templates/              # Canonical authoring templates (templates/skills/, templates/modes/)
├── scripts/                # Release automation and CI validation scripts (incl. tests/test_install_uninstall.sh)
├── install.sh              # macOS/Linux installer & surgical uninstaller (global, --workspace/-w, --clean, --uninstall/-u)
├── install.ps1             # Windows installer & surgical uninstaller (global, -Workspace, -Clean, -Uninstall/-u)
├── docs/
│   ├── INSTALL.md          # Global & workspace-scoped installation and migration guide
│   └── ARCHITECTURE.md     # Complete architecture and workflow documentation
├── .github/workflows/      # CI/CD pipelines (skill-lint, agent-persona-lint, skill-eval, release)
└── specs/                  # SDD specification documents (living root specs + permanent phases/)
```

### Component Responsibilities

| Component | Responsibility |
|-----------|----------------|
| `LICENSE` | Canonical Apache License 2.0 full text covering the repository (`skills/skill-creator/LICENSE.txt` retained for §4(a) standalone packaging) |
| `SKILL.md` frontmatter | Declares skill identity, metadata, and trigger patterns |
| `VERSION` file | Single version source of truth for the repository |
| `sync-skill-versions.sh` | Reads `VERSION`, patches `metadata.version` in every `SKILL.md` |
| `ci-lint.sh` | Validates `SKILL.md` metadata/YAML (Pass 1), skill structure/subagent-free checks (Pass 2), universal ≤ 1,000-line cap on `NN >= 32` & non-frozen phase specs (Pass 3), `rules/sdd-rules.md` prefix format / 95 rules / zero stray files (Pass 4), and 3-class post-install portability incl. unguarded `rules/sdd-rules.md` & `\bgates?\s*[1-5]\b` guard across **227 files** (Pass 5: 42 primary runtime + 185 skill support, incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`) |
| `ci-validate-personas.sh` | Validates validator parity, Bob schema, `skill` group consistency, and `modes/sdd-assistant.yaml` `allowedSubagents:` parity incl. allow-listed built-ins `explore` and `general` (Checks 1–4) |
| `ci-test.sh` | Runs `validate` (incl. `37`-file `skills/*/evals/*.json` JSON/schema validation, `gh-cli-workflows` + `test_gh_scripts.sh` `21/21`, `git-workflows/scripts/test_validate_commit.sh` `24/24`, `git-workflows/scripts/test_clean_branches.sh` `14/14`, and `test_install_uninstall.sh` `76/76` incl. multi-line round-trip tests), `personas`, and `syntax` (incl. `install.sh`, `test_install_uninstall.sh`, `skills/{gh-cli-workflows,git-workflows}/scripts/*.sh`, `python3 -m py_compile` on `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, + conditional `pwsh` AST check on `install.ps1`) |
| `release.sh` | End-to-end release pipeline (supports `--dry-run` with `run_sync --dry-run` propagation; defaults to `GH_HOST=github.com`) |
| `ci-release.sh` | CI-side release validation pipeline |
| `install.sh` / `install.ps1` | Installs or surgically uninstalls (`--uninstall`/`-u`, `-Uninstall`/`-u`) skills, agents, `rules-sdd-assistant/`, and `sdd-assistant` mode globally (`~/.bob/...`) or workspace-scoped (`--workspace`/`-Workspace` → `<ws>/.bob/{skills,agents,rules-sdd-assistant,custom_modes.yaml}` plus global fallback `sdd-rules.md` unless `RULES_DIR` overrides; uninstall removes workspace copy only so sibling workspaces stay intact) with `--clean`/`-Clean` migration |
| `skills/gh-cli-workflows` | 4-workflow GitHub CLI (`gh`) skill with unified `references/issues.md`, single/multi-issue & milestone reading, ambiguity triage, portable `templates/issue-remediation-plan.md` & `templates/pr-body.md`, `status:*`/`type:*` + legacy labels, `in-progress` → close-with-SHA lifecycle, `5` `example_prompts`, headless `gh-workflows-runner` note, stdlib-only `scripts/issue_triage_summary.py` (`907` lines, `python3`/`py -3`) + `test_gh_scripts.sh` (`21/21` offline tests), `evals/`, `eval-viewer/`, and TOC-compliant `references/` |
| `skills/release-prepare` | Analyzes git log, proposes version bump, `D-25` Step 2 + closed-issue enrichment, sole `CHANGELOG.md` writer + `release-notes/RELEASE_NOTES.md`, optional `README.md` `Current Version` row when present (DRY Optional Scripts & Fallbacks table, `S-04` 3-part quoted semver) |
| `skills/release-publish` | Verify-only OS-aware `VERSION & Clean-Tree Verification` (zero `git commit`/`--amend`), `GATE-RELEASE`/`GATE-PUSH` handoff, tag/build/publish, mode-delegated post-publish QA (`release-qa-reviewer`), and OS-aware artifact cleanup (`rm -rf` / `Remove-Item`) |
| `modes/sdd-assistant.yaml` | Custom Bob mode (`slug: sdd-assistant`, **897 lines**, literal `|-` YAML block scalars for `whenToUse`/`customInstructions`) orchestrating the end-to-end SDD lifecycle with DRY-consolidated `SUBAGENT DELEGATION` (`C-20` incl. bounded small-edit clause; portable delegation-precedence note in `description:`), `NORMATIVE RULES` (context-injection guard + actionable install commands), **Gate Pre-Approval Handoff** (named gates `GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE` exact payload + invalidation), **Runner Input Derivation** (explicit named inputs incl. `branch` for headless Step 1.5 inference, `scope: "pre-merge"`/`"all"`, `run_full_suite: true`, JSON failure fields), **Headless Delegated Execution**, compact 5-row `STANDALONE OPERATIONS` quick-dispatch table + concise GitHub issue ops note, `"create a GitHub issue"` / `"label and assign issue"` `whenToUse` triggers, Knowledge Capture owners (incl. `D-21` & OS-aware portable `sdd-rules.md` sync), optional `phase` + active/frozen/no-`specs/` prerequisites & conflict-free release/rotation orderings, authoritative `Abbreviated walkthroughs` banner + Examples 1/2/4, caller-supplied `date` across `9/9` `sdd-spec-author`/`sdd-snapshot-agent` spawns, OS-aware `D-06` concurrency pre-check in Task Planning, 5-input Code Review (`blocking_findings`/`non_blocking_findings`) & lossless verdict translation, **GitHub Issue-to-Plan** workflow/option & triggers (Step 1 `milestone`, Step 3b `requirements.md` Mode 2 + opt-in `DEC-P<NN>-<XX>` via `sdd-spec-author` with `C-05`/`D-06`, Step 5b active-phase `Insert-Task` via `sdd-phase-planner` → `sdd-spec-validator`, Step 6 `status:*`/legacy fallback parent-only), Workflow 5 Stage 1 (`--with-issues` parallel pairing keeping `sdd-spec-validator` offline), Stage 2 (parent-side `gh-workflows-runner` closeout audit), & Completion (`#149` promotion pointer), Bootstrap (`audited by sdd-spec-validator`) & Release (`five-stage pipeline`) Purpose wording, inline 3-tier + meta `AVAILABLE SKILLS` (23 skills; `sdd-plan` multi-persona `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]`; `sdd-tasks` Stage 3 parent `[x]` `C-20` exception), simplified `sdd-spec-validator` spawns, Task Execution (`--no-pr`/`--base` Inputs, numeric `T03-01`, Stage 2 `run_full_suite: false` with `qa-runner-*` fallback, Stage 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL` `GATE-COMMIT` block before `GATE-COMMIT` → `GATE-PUSH` → conditional `GATE-PR` `--no-pr`, Stage 5 `diff_range`/deferred merge, split `task-verifier` (`overall_status`) vs. `qa-runner-*` (`blocking_issues` non-`null`) fail-fast criteria, & conditional `GATE-PUSH` `C-19` paired with `GATE-MERGE` `C-17` for `--strategy rebase`), Shared Stage 0 + 1-line workflow pointers, repo-agnostic Two-Phase Release Pipeline (zero hardcoded `default: main`; sole Stage 1 `CHANGELOG.md` writer; Stage 2 conditional `GATE-PUSH` `C-19` for `--strategy rebase`; Stage 4 verify-only + delegated `release-qa-reviewer`/cleanup), **19 `allowedSubagents:` entries** (17 custom personas + built-in `explore`/`general`), `use_skill(skill_name: "<skill>")` prose-parameter contract, and DRY Linux/macOS + Windows/PowerShell parity |
| `rules/sdd-rules.md` | Single consolidated portable rule file (**155 lines**, 95 unchanged rule IDs with Pass-4-safe 4-row header lookup table: **50 always-on** across 4 general SDD sections incl. `S-25`–`S-27`/`S-30` & `D-08` + **45 conditional** across 3 `###` sub-headings in `Skills-Repository Rules (Conditional)` incl. `S-20`–`S-24` with advisory `S-22`, excluding `.bob/`, `~/.bob/`, `$HOME\.bob\`, OS-aware `D-08`/`D-09` vs. `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary; bounded `C-20` small-edit clause, `C-02` `--force-with-lease` behind `GATE-PUSH` (`C-19`), `C-14` (`GATE-PR` `C-16`), named confirmation gates `GATE-COMMIT`/`GATE-PUSH`/`GATE-PR`/`GATE-MERGE`/`GATE-RELEASE`, 11-type `S-26`, `S-25`/`D-23` non-task branches, canonical 5-step `D-22`, `D-03` `(resolved per D-22)` / `T02-01`, canonical numeric `T<NN>-<XX>`, `T-10` `Validation block`, `S-15` aggregator exception + PowerShell strict mode, universal `D-24`, `D-25` Step 1.5 explicit `--phase <NN>` note & 4-state Step 4, hardened `T-05`/`T-06`, OS-awareness parity) loaded workspace-first from `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` |
| `agent_personas/` directory | Holds 17 portable custom-agent persona Markdown files (`.md`) governed by `specs/constitution.md` §7.6 (`v1.27`; `sdd-spec-author` caller-supplied `date` halt & `defer_root_edits` without `execute`, `sdd-snapshot-agent` Option A caller-supplied `phase` or Step 1.5 `branch` for `phase-branch`/`phase/*` inference, `groups: [read, edit, skill]` without `execute`, pre-write `date` & Mode A JSON halt, optional `scaffold_next` in `full`/`post-merge` only & zero `CHANGELOG.md` refs, `sdd-phase-planner` incremental `Insert-Task` & `D-24`/`D-06`, `release-qa-reviewer` optional/self-discovered `project context`, `gh-workflows-runner` optional `issue_numbers`/`milestone` with precedence, `updatedAt`, `status:*`/`type:*` + legacy labels & full issue JSON body/comments, `task-reviewer` 5-input `task`/`phase`/`pr`/`diff`/`files` with `,body` + Dimension 1 closing-keyword audit, full-file/no-`specs/` fallback & lossless verdict mapping, `task-verifier` numeric `T<NN>-<XX>` / `T03-01` & `sdd-tasks`-aligned `suggested_task_record` without `"Verified "`, `git-workflows-runner` dynamic `D-22` protected-branch check, `clean_branches.sh` script-level `D-22` fallback, optional `commit_message` before `GATE-COMMIT` (`C-15`) & `C-02` behind `GATE-PUSH` (`C-19`), `sdd-spec-validator` `groups: [read, execute, skill]` with OS-aware read-only allow-list, `D-25` Step 1.5 explicit `--phase <NN>` note & optional `line_counts`, dual-file `release-changelog-validator`, `task-implementer` Stage 1 `update_task_checkbox` unset, `release-preflight-checker` DRY 5-step `D-22`, unified 5-runner `qa-runner-*` `run_checks.sh` discovery) |

> **Note:** `skills/task-run` and `skills/release-run` were deprecated and removed in Phase 25 (DEC-043); their orchestrations are superseded by the `sdd-assistant` mode (`modes/sdd-assistant.yaml`).

### Data Flow

```
git tag vX.Y.Z
     │
     ▼
release-publish / ci-release.sh runs sync-skill-versions.sh
     │
     ▼
VERSION file read  →  version string extracted
     │
     ▼
Each SKILL.md  →  metadata.version: "X.Y.Z"  (patch-in-place)
     │
     ▼
git commit "chore: sync skill versions to vX.Y.Z"
     │
     ▼
GitHub Actions release.yml uploads GitHub Release (tag-triggered)

━━━━ Install flow ━━━━

User: curl -fsSL .../install.sh | bash
     │
     ▼
Script fetches latest GitHub release tag (or uses $VERSION env var)
     │
     ▼
Clones repository at that tag (or downloads source tarball)
     │
     ▼
Copies skill dirs  →  ~/.bob/skills/<skill-name>/
Copies agent_personas/  →  ~/.bob/agents/
     │
     ▼
Prints confirmation + list of installed skills
```

---

## Data Model

### Entities

#### SKILL.md Frontmatter (required fields)

```yaml
---
name: <kebab-case>               # Unique skill identifier
description: >-                  # One+ sentence; trigger phrases included
  ...
metadata:
  author: <string>               # e.g. "Product Excellence Office"
  version: "<semver>"            # e.g. "1.0.0" — synced by release script
  display_name: <string>         # Human-readable title
  short_description: <string>    # One sentence shown in skill list UI
  iconName: <string>             # Icon identifier (e.g. "notebook", "tools")
  example_prompts:               # 3-5 example invocations
    - "..."
---
```

Optional metadata fields (allowed, not required):
- `argument-hint`: Short hint shown in command palette (e.g. `"[version, e.g. v1.9.0]"`)
- `user-invocable`: Boolean (default true)
- `disable-model-invocation`: Boolean (default false)

#### VERSION File

Plain text, single line, no `v` prefix. Example: `1.0.0`

### Invariants

- `metadata.version` in every SKILL.md must always equal the content of the `VERSION` file
  after a release commit.
- The `---` YAML frontmatter delimiters must always appear on their own lines (no trailing
  content on the same line as `---`).
- `name` must be kebab-case and match the containing directory name.

### Data Lifecycle

1. **Initial authoring**: `metadata.version` is set to `"1.0"` (placeholder) by the author.
2. **First release commit**: `sync-skill-versions.sh` overwrites placeholder with
   authoritative version from VERSION file.
3. **Subsequent releases**: Script applies in-place patch; only the version value changes.

---

## Interfaces & API Contracts

### `scripts/sync-skill-versions.sh` Interface

```bash
# Usage
./scripts/sync-skill-versions.sh [--dry-run]

# Exit codes
0   All SKILL.md files updated (or already up-to-date)
1   VERSION file not found
2   At least one SKILL.md produced invalid YAML after patching

# Dry-run output format
[DRY RUN] Would update: git-workflows/SKILL.md  1.0 -> 1.1.0
```

### SKILL.md Metadata Audit Output

The Phase 1 metadata audit (agent-assisted) produces findings in this format for each file:

```
FILE: <skill-dir>/SKILL.md
  MISSING: metadata.iconName
  MISSING: metadata.example_prompts
  MALFORMED: description (too short, no trigger phrases)
  OK: name, author, version, display_name, short_description
```

### Error Responses

| Condition | Script Behavior |
|-----------|-----------------|
| VERSION file missing | Print error, exit 1 |
| SKILL.md has no frontmatter | Print warning, skip file, continue |
| Post-patch YAML invalid | Print error with file path, exit 2 |
| version: line not found | Print warning, append version line after last metadata field |

---

## Failure Modes & Resilience

### Script Idempotency

The `sync-skill-versions.sh` script must be safe to run multiple times. If the version in
SKILL.md already matches VERSION, the file is not written (no git diff). This is verified
by comparing the `version:` value before and after substitution.

### Partial Failure Handling

If patching fails for one SKILL.md (e.g. invalid YAML produced), the script prints an error
and exits with code 2. It does not roll back already-written files — the caller (release
pipeline) is responsible for running `git checkout -- .` if the release should be aborted.

### Dry-Run Safety

The `--dry-run` flag makes the script completely read-only. It prints what would change but
writes nothing. This allows safe preview before a release commit.

---

## Security & Privacy

### Sensitive Data Handling

- No credentials, tokens, or API keys appear in any SKILL.md file or in the version-sync script.
- The VERSION file contains only a semver string.

### Logging Rules

- The script prints one line per modified file to stdout.
- Errors print to stderr.
- No file contents are printed to stdout (only file paths and version values).

---

## Observability

### Script Logging

```
Syncing skill versions to 1.1.0...
  Updated: git-workflows/SKILL.md
  Skipped (already 1.1.0): sdd-docs/SKILL.md
Done. 11 updated, 1 skipped.
```

### Validation

After every release commit, the CI/CD pipeline (Phase 2) or the release engineer manually
verifies that all SKILL.md files have the correct `metadata.version` using:

```bash
grep -r 'version:' */SKILL.md | grep -v '1.1.0'
# Should produce no output
```

> **pyyaml / virtual environment requirement:** `pyyaml` is not installed by default on
> macOS or many Linux distributions. All YAML validation commands that import `yaml` must
> use a virtual environment:
> ```bash
> VENV_DIR=$(mktemp -d)
> python3 -m venv "$VENV_DIR"
> "$VENV_DIR/bin/pip" install --quiet pyyaml
> # Use "$VENV_DIR/bin/python3" for any "import yaml" commands.
> rm -rf "$VENV_DIR"
> ```
> The `sync-skill-versions.sh` script itself does not import `yaml` — it uses pure regex
> patching — so it does **not** require this virtual environment.

---

## Risks & Tradeoffs

### Technical Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-01 | `sed` behavior differs between macOS and GNU | M | M | Use `sed -i ''` (macOS) with fallback `sed -i` (Linux); or use `python3` for in-place edit |
| R-02 | SKILL.md body accidentally truncated by script | H | L | Script only modifies the `version:` line inside `---` delimiters; validate post-patch with `python3 yaml.safe_load` |
| R-03 | New skills added after Phase 1 audit miss metadata fields | M | M | Add lint check in Phase 2 CI gate |
| R-04 | `version:` appears in SKILL.md body (not just frontmatter) | L | L | Script only operates within first `---...---` block |

### Operational Risks

| ID | Risk | Mitigation |
|----|------|------------|
| R-05 | Release engineer forgets to run sync script | Integrate sync call into `release-publish` skill (Phase 1 exit criteria) |
| R-06 | VERSION file diverges from latest git tag | `release-publish` writes VERSION before tagging; enforced by script |
