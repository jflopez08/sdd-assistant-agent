# Phase 32 Plan — 8-Skill SDD Lifecycle, Permanent Phase Directories & Spec Personas (v1.26.0)

**Project:** `sdd-workflower-agent`  
**Phase:** 32 — 8-Skill SDD Lifecycle, Permanent `specs/phases/phase-##/` Layout, Spec Personas & Release 1.26.0  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.26.0` (`1.25.0` → `1.26.0`, MINOR)  
**Planned On:** 2026-12-23  
**Baseline:** `VERSION` `1.25.0`; planning baseline commit `98d71a426ba0949f4fc8baa5aa9d69b0689ecffa` (`98d71a4`); prior frozen phase `specs/phases/phase-31/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-32/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 32 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 32 — 8-Skill SDD Lifecycle, Permanent Phase Directories & Release 1.26.0

### Objectives

1. **Goal 1 — Refactor SDD Lifecycle into 8 Focused Skills (Deprecating 4 Legacy Skills):**
   Replace the monolithic `sdd-docs` and overlapping planning/validation skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) with a crisp 8-skill SDD lifecycle (net repository count: 20 − 4 + 6 = **22 skills**, all subagent-free per `DEC-P31-01` and passing `scripts/validate-skill.sh` Checks 1–10):
   - **5 Core Spec Skills (Create · Update · Validate):**
     1. `sdd-constitution` — owns `specs/constitution.md`.
     2. `sdd-requirements` — owns `specs/requirements.md`.
     3. `sdd-plan` — owns root `specs/plan.md` roadmap/architecture + `specs/phases/phase-<NN>/plan.md` (absorbs `sdd-plan-next-phase`).
     4. `sdd-tasks` — owns `specs/phases/phase-<NN>/tasks.md` derivation from `plan.md`, topological ordering, and schema (absorbs `sdd-populate-tasks`).
     5. `sdd-validation` — owns `specs/phases/phase-<NN>/validation.md` gate mapping (`V<NN>-*` ↔ `EC-<NN>-*` ↔ `T<N>-*`).
   - **1 Governance Skill:** `sdd-governance` — owns optional repo-wide `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.
   - **1 Cross-Document Auditor & Progress Skill:** `sdd-status` (consolidated with `sdd-validate`) — read-only-by-default cross-document consistency audit across the 5 core outputs + governance docs + phase progress report, with optional gated checkpointing.
   - **1 Freeze-in-Place Rotation Skill:** `sdd-rotate-phase` — validates phase completion, marks `specs/phases/phase-<NN>/{plan,tasks,validation}.md` as `🔒 Frozen` in place, writes 7-section `notes.md`, updates root `specs/plan.md` / `specs/phases/README.md` / `CHANGELOG.md`, and optionally scaffolds `phase-<NN+1>/`.

2. **Goal 2 — Adopt Permanent `specs/phases/phase-<NN>/` Layout & `phase-file-examples/` Format:**
   Eliminate cross-phase multi-branch merge conflicts and broken historical links by creating phase-scoped `plan.md`, `tasks.md`, and `validation.md` directly inside `specs/phases/phase-<NN>/` and freezing them in place (no directory move, no copy-and-wipe, no `Root plan.md Trimming Rule`).
   - Align all phase-file templates and workflows with `phase-file-examples/` (`plan.md`, `tasks.md`, `validation.md`, `notes.md`).
   - Implement deterministic 3-step phase resolution across all phase-aware `sdd-*` and `task-*` skills: (1) explicit `--phase <NN>` or task-ID prefix `T<N>-XX`, (2) active status header scan under `specs/phases/phase-*/`, (3) legacy fallback to root `specs/tasks.md` with migration hint.

3. **Goal 3 — Enforce Mandatory ≤ 1,000-Line Ceiling on Phase `plan.md` and `tasks.md`:**
   Codify and enforce `wc -l <= 1000` for `specs/phases/phase-<NN>/plan.md` and `specs/phases/phase-<NN>/tasks.md` (Phase 32+) across `specs/constitution.md` §2.6, `sdd-plan`, `sdd-tasks`, `sdd-status`, `sdd-phase-planner`, `sdd-spec-validator`, and automated CI validation (`scripts/ci-validate.sh` / `scripts/ci-lint.sh`).

4. **Goal 4 — SDD Spec Subagent Personas & Orchestrator Alignment:**
   Maintain dedicated custom-agent personas under `agent_personas/` for spec creation, phase planning, and read-only validation (`sdd-spec-author.md`, `sdd-phase-planner.md`, `sdd-spec-validator.md`, aligned alongside `sdd-status-analyzer.md` and `sdd-snapshot-agent.md` — 16 personas total), update `modes/sdd-workflower.yaml` to orchestrate the 8-skill bootstrap and phase lifecycle, verify installers (`install.sh`, `install.ps1`), and publish `v1.26.0`.

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| `DEC-P32-01`–`DEC-P32-06`, `RSK-P32-*` risks, `SPEC-169`–`SPEC-175` recorded | A | T32-01 | governance |
| SDD spec personas aligned (`sdd-spec-author`, `sdd-phase-planner`, `sdd-spec-validator`, `sdd-status-analyzer`, `sdd-snapshot-agent`) | A | T32-02 | authoring |
| `skills/sdd-constitution/` created and validated | B | T32-03 | authoring |
| `skills/sdd-requirements/` created and validated | B | T32-04 | authoring |
| `skills/sdd-plan/` created (absorbs `sdd-plan-next-phase`, ≤ 1,000-line rule) | B | T32-05 | authoring |
| `skills/sdd-tasks/` created (absorbs `sdd-populate-tasks`, ≤ 1,000-line rule) | B | T32-06 | authoring |
| `skills/sdd-validation/` created (`phase-file-examples/validation.md` schema) | B | T32-07 | authoring |
| `skills/sdd-governance/` created (`decisions`, `risk-register`, `spec-index`) | B | T32-08 | authoring |
| `skills/sdd-status/` refactored (consolidates `sdd-validate`, cross-doc + ≤ 1,000-line audit) | C | T32-09 | authoring |
| `skills/sdd-rotate-phase/` refactored (freeze-in-place + 7-section `notes.md`) | C | T32-10 | authoring |
| 4 legacy skills removed (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) | C | T32-11 | refactor |
| `task-implement`, `task-verify`, `task-commit`, `task-merge` updated with 3-step phase resolution | D | T32-12 | authoring |
| `modes/sdd-workflower.yaml` updated; `install.sh`/`install.ps1` `--clean` orphan support verified | D | T32-13 | authoring |
| CI ≤ 1,000-line check added; root `specs/tasks.md` & `specs/validation.md` retired; `constitution.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md` synced | D | T32-14 | governance |
| Full CI suite (`ci-test.sh all`, `ci-lint.sh`), installer dry run, line-count & frozen-history audit | E | T32-15 | validation |
| Pre-tag gates `V32-01`–`V32-14` recorded in `specs/phases/phase-32/validation.md` | E | T32-16 | validation |
| `VERSION` → `1.26.0`, 22 skills synced, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run` | F | T32-17 | release |
| Release PR merged, tag `v1.26.0` & GitHub release published, Phase 32 frozen in place + `notes.md` | F | T32-18 | release |

---

### Workstreams

#### Workstream A — Decisions, Risks & Spec Personas (`T32-01`–`T32-02`)
- Lock architectural decisions `DEC-P32-01` (8-skill SDD lifecycle & deprecation of 4 legacy skills), `DEC-P32-02` (permanent `specs/phases/phase-<NN>/` freeze-in-place layout & 3-step resolution), `DEC-P32-03` (`phase-file-examples/` canonical formatting), `DEC-P32-04` (mandatory ≤ 1,000-line ceiling on `specs/phases/phase-<NN>/{plan,tasks}.md` for Phase 32+), `DEC-P32-05` (SDD spec subagent persona architecture), and `DEC-P32-06` (`MINOR` release `v1.26.0` with `--clean` upgrade notes).
- Verify and align the 3 new personas (`sdd-spec-author.md`, `sdd-phase-planner.md`, `sdd-spec-validator.md`) and update `sdd-status-analyzer.md` and `sdd-snapshot-agent.md` to support permanent `specs/phases/phase-<NN>/` resolution and freeze-in-place behavior (consulting `subagent-creator` per §7.6).

#### Workstream B — Five Core SDD Skills & Governance Skill (`T32-03`–`T32-08`)
- Author all 6 new skills using `templates/skills/` (`SKILL.core.md` for the 5 core pipeline skills, `SKILL.minimal.md` or `SKILL.core.md` for `sdd-governance`), consulting `skill-creator` (§7.5) and adhering to the subagent-free contract (`DEC-P31-01`).
- Each skill owns **Create, Update, and Validate** for its target document(s), carries `README.md`, `references/` (with `## Contents` TOCs and `troubleshooting.md`), `templates/` aligned with `phase-file-examples/`, and `evals/evals.json`.
- `sdd-plan` and `sdd-tasks` enforce the ≤ 1,000-line limit on `specs/phases/phase-<NN>/plan.md` and `tasks.md` and document split-phase guidance when approaching the cap.

#### Workstream C — `sdd-status`, `sdd-rotate-phase` & Legacy Skill Removal (`T32-09`–`T32-11`)
- Refactor `sdd-status` to absorb `sdd-validate`: default read-only mode audits presence/placement, cross-doc traceability across all 5 core specs, `constitution.md` invariants, ≤ 1,000-line compliance, and task/gate progress; opt-in gated sync updates `CHANGELOG.md` or delegates commits to `quick-commit`/`task-commit`.
- Refactor `sdd-rotate-phase` to freeze `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `notes.md` matching `phase-file-examples/notes.md`, update root `specs/plan.md` roadmap row, `specs/phases/README.md`, and `CHANGELOG.md`, and optionally scaffold `phase-<NN+1>/`.
- Refresh legacy pre-Phase-31 `evals/evals.json` assertions in `sdd-status` and `sdd-rotate-phase`, then remove `skills/sdd-docs/`, `skills/sdd-plan-next-phase/`, `skills/sdd-populate-tasks/`, and `skills/sdd-validate/`.

#### Workstream D — Downstream Task Skills, Mode, CI Tooling & Governance Sync (`T32-12`–`T32-14`)
- Update `task-implement`, `task-verify`, `task-commit`, and `task-merge` to resolve `specs/phases/phase-<NN>/tasks.md` via the 3-step algorithm (with legacy root fallback) and refresh `task-verify/evals/evals.json`.
- Update `modes/sdd-workflower.yaml` to orchestrate the 8-skill lifecycle (`sdd-constitution` → `sdd-requirements` → `sdd-plan` → `sdd-tasks` → `sdd-validation` → `sdd-status`), register the 3 new SDD spec personas, and reflect permanent phase paths.
- Update `install.sh` / `install.ps1` `--clean` orphan reporting if needed, add automated ≤ 1,000-line check for `specs/phases/phase-32+/{plan,tasks}.md` in `scripts/ci-lint.sh`, remove temporary root `specs/tasks.md` and `specs/validation.md` pointers, and synchronize `specs/constitution.md` (§2.2, §7.5 = 22 skills), `AGENTS.md`, `skills/AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md`.

#### Workstream E — Validation & Quality Gates (`T32-15`–`T32-16`)
- Execute `scripts/ci-test.sh all`, `scripts/ci-lint.sh`, `install.sh --dry-run` (22 skills, 16 personas), line-count verification (`wc -l <= 1000`), and frozen-history verification (`specs/phases/phase-01`..`phase-31` unmodified).
- Record all 14 pre-tag gates (`V32-01`–`V32-14`) in `specs/phases/phase-32/validation.md`.

#### Workstream F — Release `v1.26.0` & Freeze-in-Place Closeout (`T32-17`–`T32-18`)
- Bump `VERSION` to `1.26.0`, run `scripts/sync-skill-versions.sh` across all 22 skills, author `CHANGELOG.md` (`[1.26.0]`) and `release-notes/RELEASE_NOTES.md` (highlighting `--clean` removal of the 4 retired skills), validate with `scripts/validate-changelog.sh`, and rehearse `scripts/release.sh --dry-run`.
- Merge release PR, publish tag `v1.26.0` + GitHub release, sign off `V32-15`–`V32-17`, mark `specs/phases/phase-32/{plan,tasks,validation}.md` as `🔒 Frozen` in place, write 7-section `specs/phases/phase-32/notes.md`, and mark Phase 32 `✅ Complete` in `specs/plan.md` and `specs/phases/README.md`.

---

## Phase 32 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 32

- **No modification to historical frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-31/`).** The ≤ 1,000-line limit applies strictly to Phase 32 and onward; historical snapshots stay immutable.
- **No modification to `phase-file-examples/`.** It is read-only reference material.
- **No changes to language QA skills (`qa-go`, `qa-python`, `qa-rust`), version-control skills (`git-workflows`, `github-cli`, `quick-commit`), release skills (`release-prepare`, `release-publish`), or authoring skills (`skill-creator`, `subagent-creator`)** beyond `metadata.version` sync in `T32-17`.
- **No re-introduction of `uses_subagents`, `subagent-guide.md`, `companion-skills.md`, or `spawn_subagent` inside any `SKILL.md` body** (`DEC-P31-01` / `DEC-P31-03` remain strictly enforced).
- **No runtime cross-skill imports or new external dependencies** beyond `specs/constitution.md` §3.1.

### Specs and Phase-Notes Update Tracker

| Document | Phase 32 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §2.6 added during planning; §2.2 & §7.5 updated to 22 skills | planning, T32-14 | Version 1.16 → 1.17 |
| `specs/plan.md` | Roadmap row Phase 32 `🔵 In Progress` → `✅ Complete` | planning, T32-18 | Root roadmap only |
| `specs/phases/phase-32/plan.md` | This file (`🔵 Active` → `🔒 Frozen` in place) | planning, T32-18 | `wc -l <= 1000` |
| `specs/phases/phase-32/tasks.md` | `T32-01`–`T32-18` (`🔵 Active` → `🔒 Frozen` in place) | planning, T32-18 | `wc -l <= 1000` |
| `specs/phases/phase-32/validation.md` | `V32-01`–`V32-17` (`🔵 Active` → `🔒 Frozen` in place) | planning, T32-16, T32-18 | Pre-tag vs. release |
| `specs/phases/phase-32/notes.md` | 7-section retrospective created at closeout | T32-18 | Matches `phase-file-examples/notes.md` |
| `specs/decisions.md` | `DEC-P32-01`–`DEC-P32-06` appended | T32-01 | Append-only |
| `specs/risk-register.md` | `RSK-P32-*` added and mitigated | T32-01, T32-16 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-169`–`SPEC-175` added and promoted | T32-01, T32-14 | Retired specs marked Superseded |
| `specs/tasks.md`, `specs/validation.md` | Redirect pointer during Phase 32; removed in `T32-14` | planning, T32-14 | Retired after migration |
| `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `specs/AGENTS.md` | Updated in same PRs as structural changes (§9.3) | planning, T32-02, T32-14 | Mandatory §9.3 |
| `README.md`, `docs/ARCHITECTURE.md`, `CHANGELOG.md` | Synced to 22 skills, 16 personas, permanent layout, `[1.26.0]` | T32-14, T32-17 | |

### Dependencies

- **Phase 31 complete (`v1.25.0`):** Subagent-free skill invariant (`scripts/validate-skill.sh` Checks 1–10) and Bob custom-agent persona CI (`scripts/ci-validate-personas.sh`) are stable baselines.
- **Inter-workstream ordering:** `A (T32-01)` unlocks `B` and `T32-02`; `B` (`T32-03`–`T32-08`) unlocks `C` (`T32-09`–`T32-11`) and `T32-12`; `C + D` unlock `E` (`T32-15`–`T32-16`); all 14 pre-tag gates (`T32-16`) must pass before `F` (`T32-17`–`T32-18`).
- **Parallel opportunities:** `T32-02`, `T32-03`, `T32-04`, `T32-05`, and `T32-08` can run in parallel after `T32-01`; `T32-09` and `T32-12` can run in parallel once `T32-03`–`T32-08` complete.
- **Governance tools:** `skill-creator` (§7.5) before any `skills/` edit; `subagent-creator` (§7.6) before any `agent_personas/` edit; ephemeral venv for `pyyaml` (§3.3); `date +%Y-%m-%d` for all dates (C-05).

### Exit Criteria

- [ ] **EC-32-A1:** `DEC-P32-01`–`DEC-P32-06`, `RSK-P32-*`, and `SPEC-169`–`SPEC-175` recorded in `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.
- [ ] **EC-32-A2:** All 16 agent personas in `agent_personas/` (including `sdd-spec-author`, `sdd-phase-planner`, `sdd-spec-validator`, and aligned `sdd-status-analyzer` / `sdd-snapshot-agent`) pass `scripts/ci-validate-personas.sh`.
- [ ] **EC-32-B1:** `skills/sdd-constitution/` and `skills/sdd-requirements/` exist and pass `scripts/validate-skill.sh` (Checks 1–10).
- [ ] **EC-32-B2:** `skills/sdd-plan/` and `skills/sdd-tasks/` exist, pass `scripts/validate-skill.sh`, follow `phase-file-examples/`, and enforce `wc -l <= 1000`.
- [ ] **EC-32-B3:** `skills/sdd-validation/` and `skills/sdd-governance/` exist and pass `scripts/validate-skill.sh`.
- [ ] **EC-32-C1:** `skills/sdd-status/` consolidates `sdd-validate` (read-only default, 5-core cross-doc checks, ≤ 1,000-line audit, refreshed evals) and passes `scripts/validate-skill.sh`.
- [ ] **EC-32-C2:** `skills/sdd-rotate-phase/` implements freeze-in-place rotation and 7-section `notes.md` and passes `scripts/validate-skill.sh`.
- [ ] **EC-32-C3:** `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, and `sdd-validate` directories are removed; `find skills -name SKILL.md | wc -l` equals `22`.
- [ ] **EC-32-D1:** `task-implement`, `task-verify`, `task-commit`, and `task-merge` support 3-step `specs/phases/phase-<NN>/` resolution and pass `scripts/validate-skill.sh`.
- [ ] **EC-32-D2:** `modes/sdd-workflower.yaml` parses cleanly and orchestrates the 8-skill lifecycle and 16 personas.
- [ ] **EC-32-D3:** CI ≤ 1,000-line phase-spec check implemented; legacy root `specs/tasks.md` and `specs/validation.md` removed; `constitution.md`, all `AGENTS.md` files, `README.md`, and `docs/ARCHITECTURE.md` synchronized.
- [ ] **EC-32-E1:** `scripts/ci-test.sh all` and `scripts/ci-lint.sh` exit 0.
- [ ] **EC-32-E2:** `install.sh --dry-run` lists 22 skills and 16 personas; `--clean` handles the 4 retired skills.
- [ ] **EC-32-E3:** `specs/phases/phase-32/plan.md` and `tasks.md` are both `<= 1000` lines; `specs/phases/phase-01`..`phase-31` unmodified; zero open `🔴` risks.
- [ ] **EC-32-F1:** `VERSION` is `1.26.0` and all 22 `skills/*/SKILL.md` `metadata.version` values equal `"1.26.0"`.
- [ ] **EC-32-F2:** `release-notes/RELEASE_NOTES.md` passes `scripts/validate-changelog.sh` and `CHANGELOG.md` contains `[1.26.0]`.
- [ ] **EC-32-F3:** Tag `v1.26.0` and GitHub release published; Phase 32 artifacts frozen in place with 7-section `specs/phases/phase-32/notes.md`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | SDD skill decomposition | 5 core (`sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`) + `sdd-governance` + consolidated `sdd-status` + `sdd-rotate-phase`; deprecate `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`. |
| D2 | Phase directory layout | Permanent `specs/phases/phase-<NN>/` created from day one and frozen in place via status metadata (no move to `specs/frozen/`). |
| D3 | Phase file format | Align `plan.md`, `tasks.md`, `validation.md`, and `notes.md` with `phase-file-examples/`. |
| D4 | Line-count ceiling | Mandatory `<= 1000` lines for `specs/phases/phase-<NN>/plan.md` and `tasks.md` (Phase 32+). |
| D5 | Spec subagent personas | Create `sdd-spec-author.md`, `sdd-phase-planner.md`, and `sdd-spec-validator.md` in `agent_personas/`. |
| D6 | Target release version | `v1.26.0` (MINOR bump from `1.25.0`, with `--clean` upgrade guidance in release notes). |
