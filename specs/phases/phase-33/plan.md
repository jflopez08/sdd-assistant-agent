# Phase 33 Plan — Branch-per-Phase Workflow, Rules Consolidation & Unified Git Workflows (v1.27.0)

**Project:** `sdd-workflower-agent`  
**Phase:** 33 — Branch-per-Phase Workflow, Conflict-Avoidance Guardrails, Single `rules/sdd-rules.md`, Unified `git-workflows` Skill & Release 1.27.0  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.27.0` (`1.26.0` → `1.27.0`, MINOR)  
**Planned On:** 2026-12-23  
**Baseline:** `VERSION` `1.26.0`; planning baseline commit `65811f390a5e44a4917ab9931797623182c3b18d` (`65811f3`); prior frozen phase `specs/phases/phase-32/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-33/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 33 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 33 — Branch-per-Phase Workflow, Rules Consolidation & Unified Git Workflows

### Objectives

1. **Goal 1 — Support Branch-per-Phase Execution & Lift Multi-Branch Limitations:**
   Expand the SDD lifecycle beyond single-branch, task-per-PR, `main`-only workflows so multiple engineers can work concurrently on dedicated phase branches (`phase/<NN>-<slug>` or `feature/phase-<NN>`) and open a PR only after completing all phase tasks:
   - Replace hardcoded `main` / `origin/main` targets with a configurable `--base <branch>` across `git-workflows` and `task-merge`.
   - Support commit-only (`--no-pr`) task commits on phase branches, phase-completion verification before phase PR merge, and explicit merge strategy selection (`--strategy rebase|squash|merge`, defaulting to `rebase` for task PRs).
   - Extend 3-step phase resolution with automatic **branch-name inference** (`phase/<NN>-*` / `feature/phase-<NN>*` → `specs/phases/phase-<NN>/`) while retaining explicit `--phase <NN>` / `T<N>-XX` precedence.
   - Add `git worktree` workflow guidance for simultaneous local multi-branch/multi-phase work.

2. **Goal 2 — Codify Branch-per-Phase Conflict-Avoidance Guardrails & Two-Stage Rotation:**
   Eliminate recurring merge conflicts across parallel phase branches by embedding six concrete guardrails into `specs/constitution.md`, `rules/sdd-rules.md`, `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-rotate-phase`, `task-merge`, and `git-workflows`:
   - Disjoint file/module ownership planning per phase during `sdd-plan` (extracting shared prerequisites early).
   - Pre-allocated phase numbers and phase-scoped IDs (`T<NN>-XX`, `V<NN>-XX`, `DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`).
   - Deferring edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge closeout/integration.
   - **Two-stage `sdd-rotate-phase` closeout:** `--stage phase-branch` (pre-PR: freeze `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place + write `notes.md` strictly inside the phase directory) and `--stage post-merge` (post-PR on base branch: update shared root living docs), while preserving single-stage closeout as the default.
   - Periodic syncing of the base branch into long-lived phase branches and merge/squash strategy guidance for divergent multi-commit phase PRs.
   - `git worktree` isolation for concurrent local phase work.

3. **Goal 3 — Consolidate `rules/` into a Single `rules/sdd-rules.md`:**
   Merge `rules/01-critical.md` (`C-00`–`C-19`), `rules/02-code-style.md` (`S-01`–`S-33`), `rules/03-testing.md` (`T-01`–`T-15`), and `rules/04-documentation.md` (`D-01`–`D-23`) into a single `rules/sdd-rules.md` (retaining intra-file precedence of Critical Rules `C-00`–`C-19` over subsequent sections), update stale path/branching rules, remove the 4 numbered rule files, amend `specs/constitution.md` §2.5, and teach `install.sh --clean` / `install.ps1 -Clean` to clean up the retired numbered rule files on upgrade.

4. **Goal 4 — Consolidate `quick-commit`, `task-commit`, and `git-workflows` into One Unified `git-workflows` Skill:**
   Merge all commit, PR, branching, syncing, conflict-resolution, and worktree workflows into `skills/git-workflows/` (≤ 500-line `SKILL.md`, subagent-free per `DEC-P31-01`, unifying its duplicate `reference/` and `references/` directories into `references/`). Deprecate and remove `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` (net repository totals: **20 skills**, **15 personas**, **1 rule file**), update all downstream skills, `modes/sdd-workflower.yaml`, installers (`--clean` orphan removal + Phase 32 carryover fixes), docs, and publish `v1.27.0`.

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| `DEC-P33-01`–`DEC-P33-06`, `RSK-P33-01`–`RSK-P33-06`, `SPEC-176`–`SPEC-181` recorded | A | T33-01 | governance |
| `rules/sdd-rules.md` created (all `C-*`/`S-*`/`T-*`/`D-*` rules updated & merged); 4 legacy rule files removed; `rules/AGENTS.md` updated | A | T33-02 | refactor |
| `specs/constitution.md` amended (§1.4, §2.2, §2.5, §2.6, §6.3, §7.5 = 20 skills, §7.6 = 15 personas + Phase 32 legacy path cleanup) | A | T33-03 | governance |
| `skills/git-workflows/` consolidated (absorbs `task-commit` + `quick-commit`, unifies `references/`, adds `--no-pr`, `--base`, `phase/<NN>-*`, conflict avoidance, `git worktree`, refreshed evals) | B | T33-04 | authoring |
| `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` removed; `git-workflows-runner.md` & `agent_personas/AGENTS.md` aligned | B | T33-05 | refactor |
| `skills/task-merge/` enhanced (`--base`, `--strategy`, phase-PR gate, `git-workflows` hand-off, refreshed evals); `task-implement`, `task-verify`, `github-cli`, `subagent-creator` refs updated | B | T33-06 | authoring |
| Branch-name phase inference & conflict-avoidance guardrails added to `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-status` (+ `sdd-phase-planner.md`, `sdd-status-analyzer.md`) | C | T33-07 | authoring |
| `skills/sdd-rotate-phase/` (+ `sdd-snapshot-agent.md`) updated with two-stage closeout (`--stage phase-branch` / `--stage post-merge`) and refreshed evals | C | T33-08 | authoring |
| `modes/sdd-workflower.yaml` updated (single `sdd-rules.md`, 20 skills, 15 personas, branch-per-phase); `install.sh`/`install.ps1` `--clean` updated (+ Phase 32 venv/`$pyExe` fixes) | C | T33-09 | authoring |
| `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` synchronized (zero dangling refs) | D | T33-10 | governance |
| Full CI suite (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`), installer `--dry-run`/`--clean`, line-count & frozen-history audit | E | T33-11 | validation |
| Pre-tag gates `V33-01`–`V33-12` recorded in `specs/phases/phase-33/validation.md`; `RSK-P33-*` mitigated | E | T33-12 | validation |
| `VERSION` → `1.27.0`, 20 skills synced, `CHANGELOG.md` (`[v1.27.0]`) & `RELEASE_NOTES.md` validated, `DRY_RUN=true ./scripts/release.sh 1.27.0` | F | T33-13 | release |
| Release PR merged, tag `v1.27.0` & GitHub release published, `V33-13`–`V33-15` closed, Phase 33 frozen in place + 7-section `notes.md` | F | T33-14 | release |

---

### Workstreams

#### Workstream A — Governance Decisions, Rules Consolidation & Constitution (`T33-01`–`T33-03`)
- Record architectural decisions `DEC-P33-01` (branch-per-phase & configurable base/merge strategy), `DEC-P33-02` (branch-name phase inference & two-stage phase rotation), `DEC-P33-03` (branch-per-phase conflict-avoidance guardrails & `git worktree` guidance), `DEC-P33-04` (consolidation of `rules/` into single `rules/sdd-rules.md`, superseding numbered-file convention in §2.5), `DEC-P33-05` (unification of `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/` and deprecation of `quick-commit-agent.md`), and `DEC-P33-06` (`MINOR` release `v1.27.0` with `--clean` upgrade notes).
- Consolidate all 4 rule files into `rules/sdd-rules.md` preserving every rule ID (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`), refreshing stale references (`specs/tasks.md` → `specs/phases/phase-<NN>/tasks.md`, `specs/validation.md` → `specs/phases/phase-<NN>/validation.md`, branch-per-phase & merge strategy options, and `git-workflows` consolidation), removing `01-critical.md`–`04-documentation.md`, and updating `rules/AGENTS.md`.
- Update `specs/constitution.md` (v1.17 → v1.18) across §1.4, §2.2, §2.5, §2.6, §6.3, §7.5 (20 managed skill directories), and §7.6 (15 personas), including the Phase 32 carryover cleanup of legacy `agents/`, `specs/tasks.md`, and `specs/validation.md` mentions.

#### Workstream B — Unified `git-workflows`, Deprecations & `task-merge` Enhancement (`T33-04`–`T33-06`)
- Consult `skill-creator` (§7.5) and refactor `skills/git-workflows/` as the single Git workflow skill (≤ 500 lines in `SKILL.md`, subagent-free, passing Checks 1–10):
  - **Tracked Task / Phase Commit & PR workflow** (from `task-commit`, adding `--no-pr` commit-only mode for multi-task phase branches, `--base <branch>`, `phase/<NN>-*` support, and phase resolution with branch-name inference).
  - **Quick Commit workflow** (from `quick-commit`, retaining `/quick-commit` trigger phrasing, detached-HEAD guard, protected-branch advisory warning, and commit-message validation script).
  - **Branching, Syncing, Worktrees & Conflict Avoidance** (merging duplicate `reference/` into `references/`, consolidating `commit-message-guide.md`, `pr-creation-guide.md`, `branching.md`, `pull-requests.md`, `troubleshooting.md`, `templates/pr-body.md`, and adding branch-per-phase + `git worktree` recipes).
- Delete `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`; consult `subagent-creator` (§7.6) to verify/align `agent_personas/git-workflows-runner.md` and update `agent_personas/AGENTS.md`.
- Enhance `skills/task-merge/` with `--base <branch>`, `--strategy rebase|squash|merge`, phase-branch PR completion verification (tasks `[x]` + gates passing), and `git-workflows` hand-off; update cross-skill references and eval fixtures in `task-implement`, `task-verify`, `github-cli`, and `subagent-creator`.

#### Workstream C — Multi-Branch SDD Skills, Two-Stage Rotation, Mode & Installers (`T33-07`–`T33-09`)
- Update `sdd-plan`, `sdd-tasks`, `sdd-governance`, and `sdd-status` (plus `sdd-phase-planner.md` and `sdd-status-analyzer.md`) to support branch-name phase inference (`phase/<NN>-*` / `feature/phase-<NN>*`), disjoint file/module ownership planning in `sdd-plan`, phase-scoped ID conventions (`DEC-P<NN>-*`, `RSK-P<NN>-*`), and shared-root-file deferral warnings during concurrent phase work.
- Update `sdd-rotate-phase` (and `sdd-snapshot-agent.md`) to add `--stage phase-branch` (phase-local in-place freeze + 7-section `notes.md` prior to PR) and `--stage post-merge` (shared root living docs update after PR lands on base branch), while keeping full single-stage rotation as default.
- Update `modes/sdd-workflower.yaml` to load single `~/.bob/rules-sdd-workflower/sdd-rules.md`, register 20 skills and 15 personas (replacing `quick-commit`/`task-commit` with `git-workflows`, removing `quick-commit-agent`), and support branch-per-phase pipelines.
- Update `install.sh` and `install.ps1` so `--clean` / `-Clean` removes the 4 retired numbered rule files (`01-critical.md`–`04-documentation.md`), the 2 retired skills (`quick-commit`, `task-commit`), and the retired persona (`quick-commit-agent.md`) with replacement hints (guarded for pinned older tags), and apply the Phase 32 carryover fixes (`install.ps1` `$pyExe` → `$py.Source`; `install.sh` `--system-site-packages` on venv).

#### Workstream D — Repository Documentation & Scoped `AGENTS.md` Sync (`T33-10`)
- Synchronize `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` to reflect 20 skills, 15 personas, 1 consolidated rule file (`rules/sdd-rules.md`), branch-per-phase workflows, and conflict-avoidance guidance; confirm zero dangling references to retired artifacts.

#### Workstream E — Validation & Quality Gates (`T33-11`–`T33-12`)
- Execute `scripts/ci-test.sh all`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/ci-validate-personas.sh`, `install.sh --dry-run` / `--clean --dry-run` (verifying 20 skills, 15 personas, 1 rule file), line-count checks (`specs/phases/phase-33/{plan,tasks}.md <= 1000`, `skills/git-workflows/SKILL.md <= 500`), and frozen-history verification (`specs/phases/phase-01/`–`phase-32/` unmodified).
- Record all 12 pre-tag gates (`V33-01`–`V33-12`) in `specs/phases/phase-33/validation.md` and transition `RSK-P33-*` to `🟢 Mitigated`.

#### Workstream F — Release `v1.27.0` & Freeze-in-Place Closeout (`T33-13`–`T33-14`)
- Bump `VERSION` to `1.27.0`, run `scripts/sync-skill-versions.sh` across all 20 skills, update `CHANGELOG.md` (`[v1.27.0]`) and `release-notes/RELEASE_NOTES.md` (with `--clean` upgrade guidance for retired rules, skills, and persona), validate with `scripts/validate-changelog.sh`, and rehearse `DRY_RUN=true ./scripts/release.sh 1.27.0`.
- Merge release PR, publish tag `v1.27.0` + GitHub release, sign off `V33-13`–`V33-15`, freeze `specs/phases/phase-33/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-33/notes.md`, and mark Phase 33 `✅ Complete` in `specs/plan.md` and `specs/phases/README.md`.

---

## Phase 33 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 33

- **No modification to historical frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-32/`).**
- **No modification to `phase-file-examples/`.**
- **No automated orchestration daemon or external multi-repo worktree manager** — `git worktree` support is provided via documented recipes and safe CLI commands inside `git-workflows`.
- **No changes to language QA skills (`qa-go`, `qa-python`, `qa-rust`), release skills (`release-prepare`, `release-publish`), or `skill-creator`** beyond `metadata.version` sync in `T33-13` (and removing any dangling `quick-commit`/`task-commit` references if found).
- **No re-introduction of `uses_subagents`, `subagent-guide.md`, `companion-skills.md`, or `spawn_subagent` inside any `SKILL.md` body** (`DEC-P31-01` / `DEC-P31-03` remain strictly enforced).
- **No `scripts/release.sh` host-default overhaul** (Phase 32 carryover item #3 remains deferred to a future release-tooling phase).

### Specs and Phase-Notes Update Tracker

| Document | Phase 33 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §1.4, §2.2, §2.5, §2.6, §6.3, §7.5 (20 skills), §7.6 (15 personas) | T33-03 | Version 1.17 → 1.18 |
| `specs/plan.md` | Roadmap row Phase 33 `🔵 In Progress` → `✅ Complete` | planning, T33-14 | Root roadmap only |
| `specs/phases/phase-33/plan.md` | This file (`🔵 Active` → `🔒 Frozen` in place) | planning, T33-14 | `wc -l <= 1000` |
| `specs/phases/phase-33/tasks.md` | `T33-01`–`T33-14` (`🔵 Active` → `🔒 Frozen` in place) | planning, T33-14 | `wc -l <= 1000` |
| `specs/phases/phase-33/validation.md` | `V33-01`–`V33-15` (`🔵 Active` → `🔒 Frozen` in place) | planning, T33-12, T33-14 | Pre-tag vs. release |
| `specs/phases/phase-33/notes.md` | 7-section retrospective created at closeout | T33-14 | Matches `phase-file-examples/notes.md` |
| `specs/decisions.md` | `DEC-P33-01`–`DEC-P33-06` appended | T33-01 | Append-only |
| `specs/risk-register.md` | `RSK-P33-01`–`RSK-P33-06` added and mitigated | T33-01, T33-12 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-176`–`SPEC-181` added; retired skill/rule specs marked Superseded | T33-01, T33-10 | |
| `AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md` | Updated in same PRs as structural changes (§9.3) | T33-02, T33-05, T33-10 | Mandatory §9.3 |
| `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `CHANGELOG.md` | Synced to 20 skills, 15 personas, 1 rule file, `[v1.27.0]` | T33-10, T33-13 | |

### Dependencies

- **Phase 32 complete (`v1.26.0`):** Permanent `specs/phases/phase-<NN>/` layout, 8-skill SDD lifecycle, CI ≤ 1,000-line enforcement (`scripts/ci-lint.sh` Pass 3), and `--clean` installer support are stable baselines.
- **Inter-workstream ordering:** `A (T33-01)` unlocks `T33-02` and `T33-03`; `T33-01`–`T33-03` unlock `T33-04`; `T33-04` unlocks `T33-05`, `T33-06`, and `T33-07`; `T33-07` unlocks `T33-08`; `T33-02` + `T33-05`–`T33-08` unlock `T33-09`; `T33-05` + `T33-09` unlock `D (T33-10)`; `D` unlocks `E (T33-11`–`T33-12)`; all 12 pre-tag gates (`T33-12`) must pass before `F (T33-13`–`T33-14)`.
- **Parallel opportunities:** `T33-02` and `T33-03` can run in parallel after `T33-01`; `T33-05`, `T33-06`, and `T33-07` can run in parallel once `T33-04` stabilizes `git-workflows` interfaces.
- **Governance tools:** `skill-creator` (§7.5) before any `skills/` edit; `subagent-creator` (§7.6) before any `agent_personas/` edit; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` for all dates (`C-05`).

### Exit Criteria

- [x] **EC-33-A1:** `DEC-P33-01`–`DEC-P33-06`, `RSK-P33-01`–`RSK-P33-06`, and `SPEC-176`–`SPEC-181` recorded in `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.
- [x] **EC-33-A2:** `rules/sdd-rules.md` consolidates all `C-*`/`S-*`/`T-*`/`D-*` rules with updated branch-per-phase and permanent-phase guidance; `01-critical.md`–`04-documentation.md` removed; `rules/AGENTS.md` and `specs/constitution.md` (§1.4, §2.2, §2.5, §2.6, §6.3, §7.5, §7.6) updated.
- [x] **EC-33-B1:** `skills/git-workflows/` absorbs `task-commit` and `quick-commit`, unifies `references/` (no duplicate `reference/` dir), adds `--no-pr`, `--base <branch>`, `phase/<NN>-*`, conflict-avoidance & `git worktree` docs, stays `<= 500` lines, and passes `scripts/validate-skill.sh` (Checks 1–10).
- [x] **EC-33-B2:** `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` are removed; `find skills -name SKILL.md | wc -l` equals `20` and `agent_personas/` has `15` personas passing `scripts/ci-validate-personas.sh`.
- [ ] **EC-33-B3:** `skills/task-merge/` supports `--base <branch>`, `--strategy rebase|squash|merge`, and phase-branch PR verification; `task-implement`, `task-verify`, `github-cli`, and `subagent-creator` have zero dangling `quick-commit`/`task-commit` references and pass `scripts/validate-skill.sh`.
- [ ] **EC-33-C1:** `sdd-plan`, `sdd-tasks`, `sdd-governance`, and `sdd-status` (+ spec personas) implement branch-name phase inference and branch-per-phase conflict-avoidance guardrails and pass `scripts/validate-skill.sh`.
- [ ] **EC-33-C2:** `sdd-rotate-phase` (+ `sdd-snapshot-agent.md`) implements two-stage closeout (`--stage phase-branch` / `--stage post-merge`) alongside single-stage default and passes `scripts/validate-skill.sh`.
- [ ] **EC-33-C3:** `modes/sdd-workflower.yaml` parses cleanly with single `sdd-rules.md`, 20 skills, and 15 personas; `install.sh` / `install.ps1` `--clean` removes the 4 retired rules, 2 retired skills, and `quick-commit-agent.md` with Phase 32 venv/`$pyExe` fixes verified.
- [ ] **EC-33-D1:** `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` are synchronized with zero dangling references to retired skills, personas, or numbered rule files.
- [ ] **EC-33-E1:** `scripts/ci-test.sh all`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-personas.sh` exit 0.
- [ ] **EC-33-E2:** `install.sh --dry-run` and `--clean --dry-run` report 20 skills, 15 personas, 1 rule file, and clean removal of retired artifacts.
- [ ] **EC-33-E3:** `specs/phases/phase-33/plan.md` and `tasks.md` are both `<= 1000` lines; `specs/phases/phase-01`–`phase-32` unmodified; zero open `🔴` risks.
- [ ] **EC-33-F1:** `VERSION` is `1.27.0` and all 20 `skills/*/SKILL.md` `metadata.version` values equal `"1.27.0"`.
- [ ] **EC-33-F2:** `release-notes/RELEASE_NOTES.md` passes `scripts/validate-changelog.sh` and `CHANGELOG.md` contains `[v1.27.0]`.
- [ ] **EC-33-F3:** Tag `v1.27.0` and GitHub release published; Phase 33 artifacts frozen in place with 7-section `specs/phases/phase-33/notes.md`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | Multi-branch SDD model | Support both per-task PR (default) and branch-per-phase PR (`phase/<NN>-<slug>` / `feature/phase-<NN>`) with configurable `--base <branch>` and `--strategy rebase\|squash\|merge`. |
| D2 | Conflict avoidance & rotation | Codify disjoint ownership, phase-scoped IDs, shared-root-file deferral, periodic sync, `git worktree` recipes, and two-stage `sdd-rotate-phase` (`--stage phase-branch` / `--stage post-merge`). |
| D3 | Rules consolidation | Consolidate `rules/01-critical.md`–`04-documentation.md` into single `rules/sdd-rules.md` (preserving all rule IDs and `C-*` top precedence) and amend `specs/constitution.md` §2.5. |
| D4 | Git skill consolidation | Consolidate `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/`; deprecate and remove `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` (20 skills, 15 personas). |
| D5 | Target release version | `v1.27.0` (MINOR bump from `1.26.0`, with `--clean` upgrade notes for retired rules, skills, and persona). |
| D6 | Phase 32 carryovers | Absorb `install.sh` (`--system-site-packages`) / `install.ps1` (`$py.Source`) venv fixes in `T33-09` and `specs/constitution.md` legacy-path cleanups (`agents/`, `specs/tasks.md`, `specs/validation.md`) in `T33-03`. |
