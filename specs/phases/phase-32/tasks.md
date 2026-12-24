# Current Tasks — sdd-workflower-agent

**Phase:** 32 — 8-Skill SDD Lifecycle, Permanent `specs/phases/phase-##/` Layout, Spec Personas & Release 1.26.0

**Version:** 1.25.0 → 1.26.0

**Target Release:** `v1.26.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-32/tasks.md` and is never moved on phase rotation. At Phase 32 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-31/tasks.md`](../phase-31/tasks.md). Never modify frozen phase directories.

---

## Phase 32 — 8-Skill SDD Lifecycle, Permanent Phase Directories & Release 1.26.0

### Overview

Phase 32 replaces the legacy 6-skill SDD lifecycle (`sdd-docs`, `sdd-plan-next-phase`,
`sdd-populate-tasks`, `sdd-validate`, `sdd-status`, `sdd-rotate-phase`) with an 8-skill
architecture (5 core spec skills + `sdd-governance` + consolidated `sdd-status` + freeze-in-place
`sdd-rotate-phase`), adopts the permanent `specs/phases/phase-<NN>/` layout formatted after
`phase-file-examples/`, enforces the mandatory `<= 1000`-line cap on phase `plan.md` and
`tasks.md`, aligns the new SDD spec agent personas and downstream `task-*` skills, and publishes
`v1.26.0` (`1.25.0` → `1.26.0`, MINOR).

**Workstreams:**
- **A — Decisions, Risks & Spec Personas:** 2 tasks (`T32-01`–`T32-02`)
- **B — Five Core SDD Skills & Governance Skill:** 6 tasks (`T32-03`–`T32-08`)
- **C — `sdd-status`, `sdd-rotate-phase` & Legacy Skill Removal:** 3 tasks (`T32-09`–`T32-11`)
- **D — Downstream Task Skills, Mode, CI Tooling & Governance Sync:** 3 tasks (`T32-12`–`T32-14`)
- **E — Validation & Quality Gates:** 2 tasks (`T32-15`–`T32-16`)
- **F — Release `v1.26.0` & Freeze-in-Place Closeout:** 2 tasks (`T32-17`–`T32-18`)

### Task Index

Tasks are ordered strictly by dependency tier (Tier 0 first, ascending; ties sorted by task ID).
No task depends on a task appearing below it. Mark `[x]` only after implementation and the
task's Validation block pass (Rule C-12).

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T32-01 | Record `DEC-P32-01`–`DEC-P32-06`, `RSK-P32-*` risks, and `SPEC-169`–`SPEC-175` | A | — | [x] |
| T32-02 | Align SDD spec agent personas and validate all 16 personas | A | T32-01 | [x] |
| T32-03 | Create `skills/sdd-constitution/` | B | T32-01 | [x] |
| T32-04 | Create `skills/sdd-requirements/` | B | T32-01 | [x] |
| T32-05 | Create `skills/sdd-plan/` (absorbs `sdd-plan-next-phase`, ≤ 1,000-line rule) | B | T32-01 | [x] |
| T32-08 | Create `skills/sdd-governance/` (`decisions`, `risk-register`, `spec-index`) | B | T32-01 | [x] |
| T32-06 | Create `skills/sdd-tasks/` (absorbs `sdd-populate-tasks`, ≤ 1,000-line rule) | B | T32-05 | [x] |
| T32-07 | Create `skills/sdd-validation/` (`phase-file-examples/validation.md` schema) | B | T32-05, T32-06 | [x] |
| T32-09 | Consolidate `sdd-validate` into `skills/sdd-status/` (cross-doc + progress audit) | C | T32-03, T32-04, T32-05, T32-06, T32-07, T32-08 | [x] |
| T32-12 | Update `task-implement`, `task-verify`, `task-commit`, `task-merge` with 3-step phase resolution | D | T32-06, T32-07 | [x] |
| T32-10 | Refactor `skills/sdd-rotate-phase/` for freeze-in-place rotation and 7-section `notes.md` | C | T32-05, T32-06, T32-07, T32-09 | [x] |
| T32-11 | Deprecate and remove 4 legacy SDD skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) | C | T32-09, T32-10 | [x] |
| T32-13 | Update `modes/sdd-workflower.yaml` and verify `install.sh` / `install.ps1` `--clean` behavior | D | T32-02, T32-09, T32-10, T32-11, T32-12 | [x] |
| T32-14 | Add CI ≤ 1,000-line phase-spec check, verify root `tasks.md`/`validation.md` absent, sync constitution & docs | D | T32-11, T32-12, T32-13 | [x] |
| T32-15 | Run full CI validation, installer dry runs, line-count & frozen-history audit | E | T32-14 | [x] |
| T32-16 | Record pre-tag gates `V32-01`–`V32-14` in `specs/phases/phase-32/validation.md` | E | T32-15 | [x] |
| T32-17 | Bump `VERSION` to `1.26.0`, sync 22 skills, draft `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | T32-16 | [x] |
| T32-18 | Merge release PR, tag & publish `v1.26.0`, close `V32-15`–`V32-17`, freeze Phase 32 & write `notes.md` | F | T32-17 | [x] |

**Parallel opportunities:** `T32-02`, `T32-03`, `T32-04`, `T32-05`, and `T32-08` can run in parallel after `T32-01`; `T32-09` and `T32-12` can run in parallel once `T32-03`–`T32-08` pass.

**Conventions for every task:**
- Branch per task: `feature/<task-id-lowercase>` (e.g. `feature/t32-01`). Baseline commit: `98d71a4`.
- Activate `skill-creator` (`specs/constitution.md` §7.5) before creating/editing any skill under `skills/`; activate `subagent-creator` (§7.6) before editing any file under `agent_personas/`.
- Keep every `SKILL.md` ≤ 500 lines and subagent-free (`DEC-P31-01`); keep `specs/phases/phase-32/plan.md` and `tasks.md` ≤ 1,000 lines (§2.6).
- Run `date +%Y-%m-%d` before writing any dated content (Rule C-05); use throwaway venv for `pyyaml` (§3.3).
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Decisions, Risks & Spec Personas

### T32-01 — Record `DEC-P32-01`–`DEC-P32-06`, `RSK-P32-*` risks, and `SPEC-169`–`SPEC-175`

- [x] **Complete**

**Objective:** Lock all Phase 32 architectural decisions, risks, and capability spec entries in the repo-wide governance registers before authoring begins.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P32-01` through `DEC-P32-06`)
- `specs/risk-register.md` (modified — add `RSK-P32-01` through `RSK-P32-06`)
- `specs/spec-index.md` (modified — add `SPEC-169` through `SPEC-175` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and append `DEC-P32-01` (8-skill SDD lifecycle & deprecation of 4 legacy skills), `DEC-P32-02` (permanent `specs/phases/phase-<NN>/` freeze-in-place layout & 3-step resolution), `DEC-P32-03` (`phase-file-examples/` formatting standard), `DEC-P32-04` (mandatory ≤ 1,000-line ceiling on `specs/phases/phase-<NN>/{plan,tasks}.md` for Phase 32+), `DEC-P32-05` (SDD spec subagent persona architecture), and `DEC-P32-06` (`MINOR` bump to `v1.26.0`) to `specs/decisions.md` without modifying prior entries.
2. Add `RSK-P32-01`–`RSK-P32-06` (stale skill installs on upgrade, legacy root `specs/tasks.md` repos, multi-active-phase ambiguity, line-limit breach, mode/persona drift, eval fixture staleness) to `specs/risk-register.md` linked to Phase 32 tasks and gates.
3. Append `SPEC-169`–`SPEC-175` (`Planned`) to `specs/spec-index.md` covering the 8-skill lifecycle, permanent phase layout, 1,000-line rule, and new spec personas.

**Validation:**
```bash
grep -c "^## DEC-P32-" specs/decisions.md
# Expected: 6
grep -c "^| RSK-P32-" specs/risk-register.md
# Expected: 6
grep -c "^| SPEC-17[0-5] \|^| SPEC-169 " specs/spec-index.md
# Expected: 7
```

**Gate:** All 6 decisions, 6 risks, and 7 spec-index entries exist with zero deletions to prior historical records (`EC-32-A1`).

**Task record:** 2026-12-23 — `grep -c "^## DEC-P32-" specs/decisions.md` = `6`, `grep -c "^| RSK-P32-" specs/risk-register.md` = `6`, `grep -cE "^\| SPEC-(169|17[0-5]) " specs/spec-index.md` = `7`; zero historical deletions.

---

### T32-02 — Align SDD spec agent personas and validate all 16 personas

- [x] **Complete**

**Objective:** Verify the 3 newly created SDD spec personas and update `sdd-status-analyzer.md` and `sdd-snapshot-agent.md` to support permanent `specs/phases/phase-<NN>/` resolution and freeze-in-place semantics.

**Expected changes:**
- `agent_personas/sdd-spec-author.md` (reviewed/refined as needed)
- `agent_personas/sdd-phase-planner.md` (reviewed/refined as needed)
- `agent_personas/sdd-spec-validator.md` (reviewed/refined as needed)
- `agent_personas/sdd-status-analyzer.md` (modified — add 3-step `specs/phases/phase-<NN>/tasks.md` resolution)
- `agent_personas/sdd-snapshot-agent.md` (modified — align with freeze-in-place `Status: 🔒 Frozen` + `notes.md`)
- `agent_personas/AGENTS.md` (verified consistent with all 16 personas)

**Dependencies:** `T32-01`

**Implementation Steps:**
1. Activate `subagent-creator` (`specs/constitution.md` §7.6).
2. Review `sdd-spec-author.md`, `sdd-phase-planner.md`, and `sdd-spec-validator.md` against `DEC-P32-01`–`DEC-P32-05` and verify every `use_skill(...)` call matches the target 8-skill names.
3. Update `agent_personas/sdd-status-analyzer.md` to support resolving `specs/phases/phase-<NN>/tasks.md` (with legacy `specs/tasks.md` fallback) and `agent_personas/sdd-snapshot-agent.md` to freeze artifacts in place rather than copying from root.
4. Run `./scripts/ci-validate-personas.sh` and confirm 16/16 pass with zero errors or deprecation warnings.

**Validation:**
```bash
./scripts/ci-validate-personas.sh
# Expected: exit 0, Parity PASS, Schema 16/16, Skill-group 16/16
```

**Gate:** All 16 personas pass `scripts/ci-validate-personas.sh` and `agent_personas/AGENTS.md` matches the directory inventory (`EC-32-A2`).

**Task record:** 2026-12-23 — `./scripts/ci-validate-personas.sh` exit 0 (Parity PASS, Schema 16/16, Skill-group 16/16, 0 warnings); `agent_personas/AGENTS.md` 1:1 match (16/16).

---

## Workstream B — Five Core SDD Skills & Governance Skill

### T32-03 — Create `skills/sdd-constitution/`

- [x] **Complete**

**Objective:** Create the self-contained `sdd-constitution` skill owning creation, updates, and structural validation of `specs/constitution.md`.

**Expected changes:**
- `skills/sdd-constitution/SKILL.md` (new file, ≤ 500 lines)
- `skills/sdd-constitution/README.md` (new file)
- `skills/sdd-constitution/references/{schema-and-validation.md,troubleshooting.md}` (new files, with `## Contents`)
- `skills/sdd-constitution/templates/constitution.md.template` (new file, ported and updated from `sdd-docs` with §2.6 permanent layout & ≤ 1,000-line rule)
- `skills/sdd-constitution/evals/evals.json` (new file)

**Dependencies:** `T32-01`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and scaffold `skills/sdd-constitution/` from `templates/skills/SKILL.core.md` (subagent-free per `DEC-P31-01`).
2. Author Create, Update (version history + §7/§8 approval guard), and Validate workflows for `specs/constitution.md`, including §2.6 rules.
3. Port and refine `constitution.md.template`, add `references/` with `## Contents` TOCs, `README.md`, and `evals/evals.json`.
4. Validate with `./scripts/validate-skill.sh skills/sdd-constitution`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-constitution
# Expected: exit 0 (Checks 1–10 PASS)
```

**Gate:** `skills/sdd-constitution/` passes `scripts/validate-skill.sh` Checks 1–10 (`EC-32-B1`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-constitution` exit 0 (`PASS: sdd-constitution`, Checks 1–10, `SKILL.md` 193L, 5 eval cases, TOC anchors & links OK).

---

### T32-04 — Create `skills/sdd-requirements/`

- [x] **Complete**

**Objective:** Create the self-contained `sdd-requirements` skill owning creation, updates, and structural validation of `specs/requirements.md`.

**Expected changes:**
- `skills/sdd-requirements/SKILL.md` (new file, ≤ 500 lines)
- `skills/sdd-requirements/README.md` (new file)
- `skills/sdd-requirements/references/{schema-and-validation.md,troubleshooting.md}` (new files, with `## Contents`)
- `skills/sdd-requirements/templates/requirements.md.template` (new file)
- `skills/sdd-requirements/evals/evals.json` (new file)

**Dependencies:** `T32-01`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and scaffold `skills/sdd-requirements/` from `templates/skills/SKILL.core.md`.
2. Author Create, Update, and Validate workflows covering Problem Statement, Users/Personas, Measurable Goals, Non-Goals, Constraints, and Success Criteria (absorbing `VR-REQ-*` rules).
3. Add `templates/requirements.md.template`, `references/` with `## Contents`, `README.md`, and `evals/evals.json`; hand off to `sdd-plan`.
4. Validate with `./scripts/validate-skill.sh skills/sdd-requirements`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-requirements
# Expected: exit 0 (Checks 1–10 PASS)
```

**Gate:** `skills/sdd-requirements/` passes `scripts/validate-skill.sh` Checks 1–10 (`EC-32-B1`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-requirements` exit 0 (`PASS: sdd-requirements`, Checks 1–10, `SKILL.md` 209L, 5 eval cases, TOC anchors & links OK).

---

### T32-05 — Create `skills/sdd-plan/` (absorbs `sdd-plan-next-phase`, ≤ 1,000-line rule)

- [x] **Complete**

**Objective:** Create `skills/sdd-plan/` owning both the living repo-wide roadmap (`specs/plan.md`) and phase-scoped `specs/phases/phase-<NN>/plan.md` in `phase-file-examples/plan.md` format with a hard ≤ 1,000-line ceiling.

**Expected changes:**
- `skills/sdd-plan/SKILL.md` (new file, ≤ 500 lines)
- `skills/sdd-plan/README.md` (new file)
- `skills/sdd-plan/references/{phase-plan-format.md,schema-and-validation.md,troubleshooting.md}` (new files, with `## Contents`)
- `skills/sdd-plan/templates/{roadmap-plan.md.template,phase-plan.md.template}` (new files)
- `skills/sdd-plan/evals/evals.json` (new file)

**Dependencies:** `T32-01`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and scaffold `skills/sdd-plan/` from `templates/skills/SKILL.core.md`.
2. Merge roadmap creation (`sdd-docs`) and next-phase drafting (`sdd-plan-next-phase`) into Create, Plan-Next-Phase, Update, and Validate workflows.
3. Require phase detail files to be created directly at `specs/phases/phase-<NN>/plan.md` with `Status: 🔵 Active`, following `phase-file-examples/plan.md` (Objectives, Deliverables table, Workstreams, Non-Goals, Specs Update Tracker, Dependencies, `EC-<NN>-*` Exit Criteria, Maintainer Decisions), and enforce `wc -l <= 1000` (halt or split phase if exceeded).
4. Validate with `./scripts/validate-skill.sh skills/sdd-plan`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-plan && grep -q "1,000\|1000" skills/sdd-plan/SKILL.md && echo OK
# Expected: Checks 1–10 PASS and OK
```

**Gate:** `skills/sdd-plan/` passes `scripts/validate-skill.sh`, enforces permanent phase paths, `phase-file-examples/plan.md` structure, and `<= 1000` lines (`EC-32-B2`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-plan` PASS + `1,000` grep OK (`SKILL.md` 251L, 6 eval cases, TOC anchors & links OK).

---

### T32-06 — Create `skills/sdd-tasks/` (absorbs `sdd-populate-tasks`, ≤ 1,000-line rule)

- [x] **Complete**

**Objective:** Create `skills/sdd-tasks/` owning creation, plan-to-task derivation, topological ordering, status updates, and validation of `specs/phases/phase-<NN>/tasks.md` in `phase-file-examples/tasks.md` format with a hard ≤ 1,000-line ceiling.

**Expected changes:**
- `skills/sdd-tasks/SKILL.md` (new file, ≤ 500 lines)
- `skills/sdd-tasks/README.md` (new file)
- `skills/sdd-tasks/references/{task-ordering-guide.md,schema-and-validation.md,troubleshooting.md}` (new files, with `## Contents`)
- `skills/sdd-tasks/templates/{phase-tasks.md.template,task-block.md}` (new files)
- `skills/sdd-tasks/evals/evals.json` (new file)

**Dependencies:** `T32-05`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and scaffold `skills/sdd-tasks/` from `templates/skills/SKILL.core.md`.
2. Absorb `sdd-populate-tasks` decomposition and leveled-BFS topological ordering + cycle detection (`references/task-ordering-guide.md`).
3. Target `specs/phases/phase-<NN>/tasks.md` using `phase-file-examples/tasks.md` format (Header, Lifecycle notice, Overview, Workstreams, dependency-tiered Task Index, Conventions, Workstream-grouped task blocks with `- [ ] **Complete**` and `**Task record:**`) and enforce `wc -l <= 1000`.
4. Validate with `./scripts/validate-skill.sh skills/sdd-tasks`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-tasks && grep -q "1,000\|1000" skills/sdd-tasks/SKILL.md && echo OK
# Expected: Checks 1–10 PASS and OK
```

**Gate:** `skills/sdd-tasks/` passes `scripts/validate-skill.sh`, enforces topological ordering, `phase-file-examples/tasks.md` format, and `<= 1000` lines (`EC-32-B2`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-tasks` PASS + `1,000` grep OK (`SKILL.md` 241L, 6 eval cases, 32 TOC/relative links OK).

---

### T32-07 — Create `skills/sdd-validation/` (`phase-file-examples/validation.md` schema)

- [x] **Complete**

**Objective:** Create `skills/sdd-validation/` owning creation, gate-to-task/EC mapping, evidence recording, and validation of `specs/phases/phase-<NN>/validation.md`.

**Expected changes:**
- `skills/sdd-validation/SKILL.md` (new file, ≤ 500 lines)
- `skills/sdd-validation/README.md` (new file)
- `skills/sdd-validation/references/{gate-schema-and-evidence.md,troubleshooting.md}` (new files, with `## Contents`)
- `skills/sdd-validation/templates/phase-validation.md.template` (new file)
- `skills/sdd-validation/evals/evals.json` (new file)

**Dependencies:** `T32-05`, `T32-06`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and scaffold `skills/sdd-validation/` from `templates/skills/SKILL.core.md`.
2. Author Create (deriving `V<NN>-*` gates from `EC-<NN>-*` in `phase-<NN>/plan.md` and task IDs in `phase-<NN>/tasks.md`), Update (recording `re-run` / `cited` evidence for Pre-tag vs. Release marking points), and Validate workflows following `phase-file-examples/validation.md`.
3. Include bracket-form evidence conventions (`"✅ PAS[S]"`), Gate Coverage Summary table, and hand-off to `sdd-status`.
4. Validate with `./scripts/validate-skill.sh skills/sdd-validation`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-validation
# Expected: exit 0 (Checks 1–10 PASS)
```

**Gate:** `skills/sdd-validation/` passes `scripts/validate-skill.sh` Checks 1–10 (`EC-32-B3`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-validation` exit 0 (`PASS: sdd-validation`, Checks 1–10, `SKILL.md` 243L, 6 eval cases, 16 TOC/relative links OK).

---

### T32-08 — Create `skills/sdd-governance/` (`decisions`, `risk-register`, `spec-index`)

- [x] **Complete**

**Objective:** Create `skills/sdd-governance/` owning creation, append/update, and validation of the three optional repo-wide governance documents (`specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`).

**Expected changes:**
- `skills/sdd-governance/SKILL.md` (new file, ≤ 500 lines)
- `skills/sdd-governance/README.md` (new file)
- `skills/sdd-governance/references/{governance-schemas.md,troubleshooting.md}` (new files, with `## Contents`)
- `skills/sdd-governance/templates/{decisions.md.template,risk-register.md.template,spec-index.md.template}` (new files)
- `skills/sdd-governance/evals/evals.json` (new file)

**Dependencies:** `T32-01`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and scaffold `skills/sdd-governance/` from `templates/skills/SKILL.core.md`.
2. Port and modernize templates for `decisions.md` (append-only ADRs), `risk-register.md` (status emoji + mitigating tasks + gates), and `spec-index.md` (capability map).
3. Define per-document Create, Update (append-only enforcement for `decisions.md`), and Validate checks (unique IDs, valid statuses, cross-references).
4. Validate with `./scripts/validate-skill.sh skills/sdd-governance`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-governance
# Expected: exit 0 (Checks 1–10 PASS)
```

**Gate:** `skills/sdd-governance/` passes `scripts/validate-skill.sh` Checks 1–10 (`EC-32-B3`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-governance` exit 0 (`PASS: sdd-governance`, Checks 1–10, `SKILL.md` 230L, 6 eval cases, TOC anchors & links OK).

---

## Workstream C — `sdd-status`, `sdd-rotate-phase` & Legacy Skill Removal

### T32-09 — Consolidate `sdd-validate` into `skills/sdd-status/` (cross-doc + progress audit)

- [x] **Complete**

**Objective:** Refactor `skills/sdd-status/` to absorb `sdd-validate` as a read-only-by-default cross-document integrity auditor and phase-progress reporter across all 5 core specs and governance docs, with optional gated checkpointing.

**Expected changes:**
- `skills/sdd-status/SKILL.md` (modified, ≤ 500 lines)
- `skills/sdd-status/README.md` (modified)
- `skills/sdd-status/references/{cross-doc-validation.md,commit-patterns.md,status-commit-guide.md,troubleshooting.md}` (added/modified, all with `## Contents`)
- `skills/sdd-status/templates/status-validation-report.md` (new file)
- `skills/sdd-status/evals/evals.json` (refreshed — remove pre-Phase-31 subagent assertions)

**Dependencies:** `T32-03`, `T32-04`, `T32-05`, `T32-06`, `T32-07`, `T32-08`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5).
2. Make default execution strictly read-only: resolve target phase via 3-step priority, verify presence & placement of all 5 core docs, check cross-doc traceability (`plan.md` ↔ `tasks.md` ↔ `validation.md` ↔ `requirements.md` under `constitution.md`), enforce `wc -l <= 1000` on `specs/phases/phase-<NN>/{plan,tasks}.md`, and compute task/gate progress counts.
3. Preserve mid-phase sync/checkpoint (`CHANGELOG.md` + optional commit) as an explicit opt-in gated mode (`--sync` / user request) gated via `ask_followup_question`.
4. Refresh `skills/sdd-status/evals/evals.json` to assert inline subagent-free execution and validate with `./scripts/validate-skill.sh skills/sdd-status`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-status && grep -q "1,000\|1000" skills/sdd-status/SKILL.md && echo OK
# Expected: Checks 1–10 PASS and OK
```

**Gate:** `skills/sdd-status/` consolidates `sdd-validate`, enforces cross-doc integrity and the ≤ 1,000-line rule, refreshes evals, and passes `validate-skill.sh` (`EC-32-C1`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-status` PASS + `1,000` grep OK (`SKILL.md` 277L, 7 eval cases, 74 TOC/relative links OK).

---

### T32-10 — Refactor `skills/sdd-rotate-phase/` for freeze-in-place rotation and 7-section `notes.md`

- [x] **Complete**

**Objective:** Refactor `skills/sdd-rotate-phase/` to freeze `specs/phases/phase-<NN>/` artifacts in place via status metadata (no file moves or root trimming), generate 7-section `notes.md`, and optionally scaffold `phase-<NN+1>/`.

**Expected changes:**
- `skills/sdd-rotate-phase/SKILL.md` (modified, ≤ 500 lines)
- `skills/sdd-rotate-phase/README.md` (modified)
- `skills/sdd-rotate-phase/references/{phase-rotation-patterns.md,rotation-checklist.md,troubleshooting.md}` (modified, remove obsolete `plan-md-trimming-guide.md`)
- `skills/sdd-rotate-phase/templates/phase-notes.md` (added/updated to 7-section `phase-file-examples/notes.md` format)
- `skills/sdd-rotate-phase/evals/evals.json` (refreshed — remove pre-Phase-31 subagent assertions)

**Dependencies:** `T32-05`, `T32-06`, `T32-07`, `T32-09`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5).
2. Replace copy-and-wipe + root `plan.md` trimming procedures with freeze-in-place steps: run `sdd-status` readiness check → flip `Status: 🔵 Active` to `Status: 🔒 Frozen` in `specs/phases/phase-<NN>/{plan,tasks,validation}.md` → write 7-section `specs/phases/phase-<NN>/notes.md` → update root `specs/plan.md` roadmap row, `specs/phases/README.md`, and `CHANGELOG.md` → optionally scaffold `specs/phases/phase-<NN+1>/`.
3. Remove obsolete `references/plan-md-trimming-guide.md`, refresh `evals/evals.json`, and validate with `./scripts/validate-skill.sh skills/sdd-rotate-phase`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-rotate-phase && test ! -f skills/sdd-rotate-phase/references/plan-md-trimming-guide.md && echo OK
# Expected: Checks 1–10 PASS and OK
```

**Gate:** `skills/sdd-rotate-phase/` implements freeze-in-place rotation + 7-section `notes.md` and passes `validate-skill.sh` (`EC-32-C2`).

**Task record:** 2026-12-23 — `./scripts/validate-skill.sh skills/sdd-rotate-phase` PASS; `plan-md-trimming-guide.md` deleted; `SKILL.md` 282L, 7-section `phase-notes.md`, 7 evals, 11 markdown files link-OK.

---

### T32-11 — Deprecate and remove 4 legacy SDD skills

- [x] **Complete**

**Objective:** Remove the 4 superseded skill directories (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) once all replacement skills pass validation.

**Expected changes:**
- `skills/sdd-docs/` (deleted)
- `skills/sdd-plan-next-phase/` (deleted)
- `skills/sdd-populate-tasks/` (deleted)
- `skills/sdd-validate/` (deleted)

**Dependencies:** `T32-09`, `T32-10`

**Implementation Steps:**
1. Confirm `sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `sdd-status`, and `sdd-rotate-phase` all pass `scripts/validate-skill.sh`.
2. Delete `skills/sdd-docs/`, `skills/sdd-plan-next-phase/`, `skills/sdd-populate-tasks/`, and `skills/sdd-validate/`.
3. Verify total skill directory count under `skills/` is exactly 22 and run `./scripts/ci-validate.sh`.

**Validation:**
```bash
find skills -maxdepth 2 -name SKILL.md | wc -l
# Expected: 22
./scripts/ci-validate.sh
# Expected: exit 0 (22/22 PASS)
```

**Gate:** The 4 legacy directories are removed and all 22 remaining skills pass `scripts/ci-validate.sh` (`EC-32-C3`).

**Task record:** 2026-12-23 — Deleted `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate` (63 files); `find skills -maxdepth 2 -name SKILL.md | wc -l` = `22`; `./scripts/ci-validate.sh` exit 0 (22/22 YAML & Structure PASS).

---

## Workstream D — Downstream Task Skills, Mode, CI Tooling & Governance Sync

### T32-12 — Update `task-implement`, `task-verify`, `task-commit`, `task-merge` with 3-step phase resolution

- [x] **Complete**

**Objective:** Update the 4 task-execution skills to locate active tasks in `specs/phases/phase-<NN>/tasks.md` via the 3-step resolution rule (task-ID prefix → active header scan → legacy root fallback) and refresh `task-verify/evals/evals.json`.

**Expected changes:**
- `skills/task-implement/SKILL.md` and `references/` (modified)
- `skills/task-verify/SKILL.md`, `references/`, and `evals/evals.json` (modified)
- `skills/task-commit/SKILL.md` and `references/` (modified)
- `skills/task-merge/SKILL.md` and `references/` (modified)

**Dependencies:** `T32-06`, `T32-07`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) before modifying each managed task skill.
2. Replace hardcoded `specs/tasks.md` assumptions with deterministic 3-step phase resolution (`T<N>-XX` → `specs/phases/phase-<NN>/tasks.md`, active header scan, legacy fallback) and remove stale references to deprecated `sdd-populate-tasks`/`sdd-docs`.
3. Refresh pre-Phase-31 subagent assertions in `skills/task-verify/evals/evals.json` and run `scripts/validate-skill.sh` on all 4 skills.

**Validation:**
```bash
for s in task-implement task-verify task-commit task-merge; do ./scripts/validate-skill.sh "skills/$s"; done
# Expected: 4/4 PASS
```

**Gate:** All 4 `task-*` skills resolve `specs/phases/phase-<NN>/tasks.md` cleanly and pass `scripts/validate-skill.sh` (`EC-32-D1`).

**Task record:** 2026-12-23 — `validate-skill.sh` 4/4 PASS (`task-implement` 127L, `task-verify` 128L, `task-commit` 163L, `task-merge` 254L); `evals.json` refreshed (4×6 valid cases, subagent assertions removed).

---

### T32-13 — Update `modes/sdd-workflower.yaml` and verify `install.sh` / `install.ps1` `--clean`

- [x] **Complete**

**Objective:** Update `modes/sdd-workflower.yaml` to orchestrate the 8-skill SDD lifecycle, permanent phase paths, and 16 personas, and ensure `install.sh` / `install.ps1` `--clean` flags warn or clean up the 4 deprecated skills.

**Expected changes:**
- `modes/sdd-workflower.yaml` (modified)
- `install.sh` and `install.ps1` (modified if `--clean` needs explicit retired-skill list)

**Dependencies:** `T32-02`, `T32-09`, `T32-10`, `T32-11`, `T32-12`

**Implementation Steps:**
1. Update `modes/sdd-workflower.yaml`: replace legacy SDD skill inventory and workflow examples with the 8-skill bootstrap (`sdd-constitution` → `sdd-requirements` → `sdd-plan` → `sdd-tasks` → `sdd-validation` → `sdd-status`), register `sdd-spec-author`, `sdd-phase-planner`, and `sdd-spec-validator`, and update phase paths to `specs/phases/phase-<NN>/`.
2. Validate `modes/sdd-workflower.yaml` YAML syntax using a throwaway `pyyaml` venv (§3.3).
3. Inspect `install.sh` and `install.ps1` `--clean` logic to ensure upgrades from `v1.25.0` flag/clean the 4 deprecated skill directories; run `bash -n install.sh`.

**Validation:**
```bash
VENV_DIR=$(mktemp -d) && python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml && "$VENV_DIR/bin/python3" -c 'import yaml; d=yaml.safe_load(open("modes/sdd-workflower.yaml")); assert len(d["customModes"])==1; print("OK")' && rm -rf "$VENV_DIR"
# Expected: OK
grep -cE "sdd-docs|sdd-plan-next-phase|sdd-populate-tasks|sdd-validate" modes/sdd-workflower.yaml
# Expected: 0
```

**Gate:** `modes/sdd-workflower.yaml` parses cleanly with zero stale deprecated-skill references and installers support clean upgrades (`EC-32-D2`).

**Task record:** 2026-12-23 — Venv PyYAML OK (1 mode, 10 groups, 8/8 skills, 16/16 personas); deprecated skill grep = `0`; `bash -n install.sh` exit 0; `--clean --dry-run` verified on synthetic stale dir.

---

### T32-14 — Add CI ≤ 1,000-line phase-spec check, verify root stubs absent & sync governance docs

- [x] **Complete**

**Objective:** Enforce the ≤ 1,000-line phase-spec limit in CI scripts, verify legacy root `specs/tasks.md` and `specs/validation.md` remain absent, and synchronize all governance/architecture documentation.

**Expected changes:**
- `scripts/ci-lint.sh` (modified — enforce `wc -l <= 1000` for `specs/phases/phase-32+/{plan,tasks}.md`)
- `specs/constitution.md` (modified — §2.2, §7.5 updated to 22 managed skills; Version 1.17)
- `AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `specs/spec-index.md` (modified)

**Dependencies:** `T32-11`, `T32-12`, `T32-13`

**Implementation Steps:**
1. Add a check in `scripts/ci-lint.sh` verifying that for every `specs/phases/phase-<NN>/` with `NN >= 32`, `plan.md` and `tasks.md` (when present) do not exceed 1,000 lines (`wc -l <= 1000`), exiting non-zero on violation.
2. Confirm legacy root `specs/tasks.md` and `specs/validation.md` remain absent (`test ! -f`).
3. Update `specs/constitution.md` (§2.2 dependency diagram, §7.5 22-skill list, §9.2 Version 1.17), `AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md` (§2.4), and promote `SPEC-169`–`SPEC-175` in `specs/spec-index.md`.

**Validation:**
```bash
./scripts/ci-lint.sh && test ! -f specs/tasks.md && test ! -f specs/validation.md && echo OK
# Expected: exit 0 and OK
```

**Gate:** CI enforces ≤ 1,000 lines on Phase 32+ `plan.md`/`tasks.md`, root stubs are retired, and all governance/architecture docs match 22 skills & 16 personas (`EC-32-D3`).

**Task record:** 2026-12-23 — `./scripts/ci-lint.sh` exit 0 (22/22 skills; Pass 3: `plan.md` 162/1000, `tasks.md` 656/1000; synthetic 1001-line FAIL verified); root stubs absent; constitution v1.17 + docs synced.

---

## Workstream E — Validation & Quality Gates

### T32-15 — Run full CI validation, installer dry runs, line-count & frozen-history audit

- [x] **Complete**

**Objective:** Execute all automated CI suites, installer dry runs, line-count audits, and frozen-history checks before signing off pre-tag gates.

**Expected changes:**
- Task record only (no repository file changes expected)

**Dependencies:** `T32-14`

**Implementation Steps:**
1. Run `./scripts/ci-test.sh all` and `./scripts/ci-lint.sh`.
2. Run `HOME=$(mktemp -d) bash install.sh --dry-run` (and remove temp dir) verifying 22 skills and 16 personas; test `--clean --dry-run` against a synthetic stale skill dir.
3. Verify `wc -l specs/phases/phase-32/plan.md specs/phases/phase-32/tasks.md` are both `<= 1000` and confirm `git diff --name-status 98d71a4 -- specs/phases/phase-01 specs/phases/phase-31 phase-file-examples` is empty.

**Validation:**
```bash
./scripts/ci-test.sh all && ./scripts/ci-lint.sh
wc -l specs/phases/phase-32/plan.md specs/phases/phase-32/tasks.md
# Expected: exit 0; both line counts <= 1000
```

**Gate:** All CI suites, installer dry runs (22 skills / 16 personas), ≤ 1,000-line checks, and frozen-history checks pass (`EC-32-E1`, `EC-32-E2`, `EC-32-E3`).

**Task record:** 2026-12-23 — `ci-test.sh all` exit 0 (22/22 skills, 16/16 personas, 21/21 unit tests, 11/11 syntax); `ci-lint.sh` exit 0; `install.sh --dry-run` (22 skills, 16 personas) & `--clean --dry-run` OK; `plan.md` 162L, `tasks.md` 658L; frozen history diff empty.

---

### T32-16 — Record pre-tag gates `V32-01`–`V32-14` in `specs/phases/phase-32/validation.md`

- [x] **Complete**

**Objective:** Record cited and re-run evidence for all 14 pre-tag gates in `specs/phases/phase-32/validation.md` and confirm zero open `🔴` risks before release preparation.

**Expected changes:**
- `specs/phases/phase-32/validation.md` (modified — mark `V32-01`–`V32-14` `✅ PASS` with dated evidence)
- `specs/risk-register.md` (modified — mark `RSK-P32-*` mitigated)

**Dependencies:** `T32-15`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and update `specs/phases/phase-32/validation.md` rows `V32-01`–`V32-14` with `✅ PASS (<date>)` and populate each corresponding Evidence Section entry (`re-run` or `cited`).
2. Update `specs/risk-register.md` `RSK-P32-*` rows to `🟢 Mitigated` with gate links.
3. Verify zero pre-tag gates remain pending.

**Validation:**
```bash
grep -E "^\| V32-(0[1-9]|1[0-4]) " specs/phases/phase-32/validation.md | grep -vc "✅ PAS[S]"
# Expected: 0
```

**Gate:** All 14 pre-tag gates (`V32-01`–`V32-14`) are `✅ PASS` with recorded evidence and zero open `🔴` risks (`EC-32-E3`).

**Task record:** 2026-12-23 — `V32-01`–`V32-14` all `✅ PASS` (`0` pending); `RSK-P32-01`–`RSK-P32-06` marked `🟢 Mitigated`; `0` open `🔴` risks.

---

## Workstream F — Release `v1.26.0` & Freeze-in-Place Closeout

### T32-17 — Bump `VERSION` to `1.26.0`, sync 22 skills, draft release notes & dry-run release

- [x] **Complete**

**Objective:** Prepare release `v1.26.0` by bumping `VERSION`, syncing all 22 `SKILL.md` files, updating `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, and rehearsing `scripts/release.sh --dry-run`.

**Expected changes:**
- `VERSION` (modified: `1.25.0` → `1.26.0`)
- `skills/*/SKILL.md` (22 files — `metadata.version: "1.26.0"`)
- `CHANGELOG.md` (modified — `[1.26.0]` entry with current date)
- `release-notes/RELEASE_NOTES.md` (new/updated — includes `--clean` upgrade note for the 4 retired skills)

**Dependencies:** `T32-16`

**Implementation Steps:**
1. Run `date +%Y-%m-%d`, update `VERSION` to `1.26.0`, and run `./scripts/sync-skill-versions.sh --dry-run` followed by `./scripts/sync-skill-versions.sh`.
2. Prepend `## [1.26.0] - <date>` in `CHANGELOG.md` and draft `release-notes/RELEASE_NOTES.md` documenting the 8-skill SDD lifecycle, permanent `specs/phases/phase-<NN>/` layout, ≤ 1,000-line ceiling, 3 new spec personas, and `install.sh --clean` upgrade guidance for the 4 removed skills.
3. Run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`, `./scripts/ci-validate.sh`, and `./scripts/release.sh --dry-run`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.26.0" && ./scripts/ci-validate.sh && ./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
# Expected: exit 0; 22/22 skills at "1.26.0"
```

**Gate:** `VERSION` is `1.26.0`, all 22 skills match `"1.26.0"`, changelog/release notes validate cleanly, and `release.sh --dry-run` exits 0 (`EC-32-F1`, `EC-32-F2`).

**Task record:** 2026-12-23 — `VERSION` = `1.26.0`; 22/22 `SKILL.md` synced; `validate-changelog.sh` PASS (`[v1.26.0]`); `ci-validate.sh` & `ci-lint.sh` exit 0; `DRY_RUN=true ./scripts/release.sh 1.26.0` exit 0.

---

### T32-18 — Merge release PR, publish `v1.26.0`, freeze Phase 32 in place & write `notes.md`

- [x] **Complete**

**Objective:** Complete the `v1.26.0` release publication, close release gates `V32-15`–`V32-17`, freeze Phase 32 artifacts in place, and write the 7-section retrospective `specs/phases/phase-32/notes.md`.

**Expected changes:**
- `specs/phases/phase-32/{plan.md,tasks.md,validation.md}` (modified — `Status: 🔒 Frozen`; `V32-15`–`V32-17` marked `✅ PASS`)
- `specs/phases/phase-32/notes.md` (new file — 7-section format matching `phase-file-examples/notes.md`)
- `specs/plan.md` and `specs/phases/README.md` (modified — Phase 32 marked `✅ Complete`)

**Dependencies:** `T32-17`

**Implementation Steps:**
1. Obtain explicit user confirmation at all mandatory gates (C-15..C-19), open and rebase-merge the release PR, create and push annotated tag `v1.26.0`, and verify the GitHub release is published and non-draft.
2. Mark release gates `V32-15`–`V32-17` `✅ PASS` in `specs/phases/phase-32/validation.md` with re-run evidence.
3. Freeze `specs/phases/phase-32/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-32/notes.md` (date from `date +%Y-%m-%d`), and mark Phase 32 `✅ Complete` in `specs/plan.md` and `specs/phases/README.md`.

**Validation:**
```bash
git tag -l v1.26.0 && grep -E "^\| V32-" specs/phases/phase-32/validation.md | grep -vc "✅ PAS[S]" && test -s specs/phases/phase-32/notes.md
# Expected: v1.26.0, 0 pending gates, non-empty notes.md
```

**Gate:** Tag `v1.26.0` and release are published, all 17 gates (`V32-01`–`V32-17`) are `✅ PASS`, Phase 32 artifacts are frozen in place with `notes.md`, and `specs/plan.md` shows `✅ Complete` (`EC-32-F3`).

**Task record:** 2026-12-23 — PR #18 rebase-merged; annotated tag `v1.26.0` & non-draft GitHub release published; `V32-15`–`V32-17` `✅ PASS` (17/17); Phase 32 frozen in place with 7-section `notes.md`; `specs/plan.md` & `specs/phases/README.md` updated.
