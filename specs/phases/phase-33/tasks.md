# Current Tasks — sdd-workflower-agent

**Phase:** 33 — Branch-per-Phase Workflow, Conflict-Avoidance Guardrails, Single `rules/sdd-rules.md`, Unified `git-workflows` Skill & Release 1.27.0

**Version:** 1.26.0 → 1.27.0

**Target Release:** `v1.27.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-33/tasks.md` and is never moved on phase rotation. At Phase 33 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-32/tasks.md`](../phase-32/tasks.md). Never modify frozen phase directories.

---

## Phase 33 — Branch-per-Phase Workflow, Rules Consolidation & Unified Git Workflows

### Overview

Phase 33 expands the SDD workflow to support concurrent **branch-per-phase** development
(`phase/<NN>-<slug>` / `feature/phase-<NN>`) with configurable base branches, merge strategy
overrides (`rebase|squash|merge`), branch-name phase inference, two-stage phase rotation
(`--stage phase-branch` / `--stage post-merge`), and six merge-conflict avoidance guardrails
(including `git worktree` recipes). It also consolidates the 4 numbered files in `rules/` into
a single `rules/sdd-rules.md`, unifies `quick-commit`, `task-commit`, and `git-workflows` into
one `skills/git-workflows/` skill (deprecating `quick-commit`, `task-commit`, and
`agent_personas/quick-commit-agent.md` → **20 skills**, **15 personas**, **1 rule file**),
absorbs the two small Phase 32 carryovers, and publishes `v1.27.0` (`1.26.0` → `1.27.0`, MINOR).

**Workstreams:**
- **A — Governance Decisions, Rules Consolidation & Constitution:** 3 tasks (`T33-01`–`T33-03`)
- **B — Unified `git-workflows`, Deprecations & `task-merge` Enhancement:** 3 tasks (`T33-04`–`T33-06`)
- **C — Multi-Branch SDD Skills, Two-Stage Rotation, Mode & Installers:** 3 tasks (`T33-07`–`T33-09`)
- **D — Repository Documentation & Scoped `AGENTS.md` Sync:** 1 task (`T33-10`)
- **E — Validation & Quality Gates:** 2 tasks (`T33-11`–`T33-12`)
- **F — Release `v1.27.0` & Freeze-in-Place Closeout:** 2 tasks (`T33-13`–`T33-14`)

### Task Index

Tasks are ordered strictly by dependency tier (Tier 0 first, ascending; ties sorted by task ID).
No task depends on a task appearing below it. Mark `[x]` only after implementation and the
task's Validation block pass (Rule C-12).

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T33-01 | Record `DEC-P33-01`–`DEC-P33-06`, `RSK-P33-01`–`RSK-P33-06`, and `SPEC-176`–`SPEC-181` | A | — | [x] |
| T33-02 | Consolidate `rules/01-critical.md`–`04-documentation.md` into `rules/sdd-rules.md` and update `rules/AGENTS.md` | A | T33-01 | [x] |
| T33-03 | Amend `specs/constitution.md` (§1.4, §2.2, §2.5, §2.6, §6.3, §7.5, §7.6 + Phase 32 legacy path cleanup) | A | T33-01 | [x] |
| T33-04 | Consolidate `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/` | B | T33-01, T33-02, T33-03 | [x] |
| T33-05 | Remove deprecated `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`; align `git-workflows-runner.md` | B | T33-04 | [x] |
| T33-06 | Enhance `skills/task-merge/` (`--base`, `--strategy`, phase-PR gate) and update cross-skill refs | B | T33-04 | [x] |
| T33-07 | Add branch-name phase inference & conflict-avoidance guardrails across `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-status` & personas | C | T33-03, T33-04 | [x] |
| T33-08 | Add two-stage closeout (`--stage phase-branch` / `--stage post-merge`) to `skills/sdd-rotate-phase/` & `sdd-snapshot-agent.md` | C | T33-07 | [x] |
| T33-09 | Update `modes/sdd-workflower.yaml` and `install.sh` / `install.ps1` (`--clean` retired assets + Phase 32 venv/`$pyExe` fixes) | C | T33-02, T33-05, T33-06, T33-07, T33-08 | [x] |
| T33-10 | Synchronize `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` | D | T33-05, T33-09 | [x] |
| T33-11 | Run full CI suite, installer dry runs (`--dry-run` & `--clean`), line-count & frozen-history audit | E | T33-10 | [x] |
| T33-12 | Record pre-tag gates `V33-01`–`V33-12` in `specs/phases/phase-33/validation.md` and mitigate `RSK-P33-*` | E | T33-11 | [x] |
| T33-13 | Bump `VERSION` to `1.27.0`, sync 20 skills, update `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | T33-12 | [x] |
| T33-14 | Merge release PR, tag & publish `v1.27.0`, close `V33-13`–`V33-15`, freeze Phase 33 & write `notes.md` | F | T33-13 | [x] |

**Parallel opportunities:** `T33-02` and `T33-03` can run in parallel after `T33-01`; `T33-05`,
`T33-06`, and `T33-07` can run in parallel once `T33-04` stabilizes `skills/git-workflows/`.

**Conventions for every task:**
- Branch per task (`feature/<task-id-lowercase>`) or branch-per-phase (`phase/33-multi-branch-git-rules`). Baseline commit: `65811f3`.
- Activate `skill-creator` (`specs/constitution.md` §7.5) before creating/editing any skill under `skills/`; activate `subagent-creator` (§7.6) before editing any file under `agent_personas/`.
- Keep every `SKILL.md` ≤ 500 lines and subagent-free (`DEC-P31-01`); keep `specs/phases/phase-33/plan.md` and `tasks.md` ≤ 1,000 lines (§2.6).
- Run `date +%Y-%m-%d` before writing any dated content (Rule C-05); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Decisions, Rules Consolidation & Constitution

### T33-01 — Record `DEC-P33-01`–`DEC-P33-06`, `RSK-P33-01`–`RSK-P33-06`, and `SPEC-176`–`SPEC-181`

- [x] **Complete**

**Objective:** Lock all Phase 33 architectural decisions, risks, and capability spec entries in the repo-wide governance registers before modifying rules, skills, or personas.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P33-01` through `DEC-P33-06`)
- `specs/risk-register.md` (modified — add `RSK-P33-01` through `RSK-P33-06`)
- `specs/spec-index.md` (modified — add `SPEC-176` through `SPEC-181` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and append to `specs/decisions.md` (strictly append-only):
   - `DEC-P33-01`: Branch-per-phase execution (`phase/<NN>-<slug>` / `feature/phase-<NN>`), configurable `--base <branch>`, and merge strategy override (`rebase|squash|merge`).
   - `DEC-P33-02`: Branch-name phase inference (Step 1.5) and two-stage `sdd-rotate-phase` closeout (`--stage phase-branch` / `--stage post-merge`).
   - `DEC-P33-03`: Branch-per-phase conflict-avoidance guardrails (disjoint ownership, phase-scoped IDs, shared-root-file deferral, periodic base sync, `git worktree` recipes).
   - `DEC-P33-04`: Consolidation of `rules/01-critical.md`–`04-documentation.md` into single `rules/sdd-rules.md` (amending §2.5).
   - `DEC-P33-05`: Unification of `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/` and deprecation of `quick-commit`, `task-commit`, and `agent_personas/quick-commit-agent.md`.
   - `DEC-P33-06`: `MINOR` release `v1.27.0` with `--clean` upgrade notes for retired rules, skills, and persona.
2. Add `RSK-P33-01`–`RSK-P33-06` to `specs/risk-register.md` (stale numbered rule files on user machines; stale retired skills/persona on upgrade; `git-workflows/SKILL.md` exceeding 500-line ceiling during 3-way merge; rebase conflict amplification on long-lived phase branches; shared root living-file merge conflicts across concurrent phases; dangling `quick-commit`/`task-commit` references in evals/docs) with mitigating tasks and gates.
3. Append `SPEC-176`–`SPEC-181` (`Planned`) to `specs/spec-index.md` covering branch-per-phase support, conflict-avoidance guardrails, two-stage rotation, `rules/sdd-rules.md` consolidation, unified `git-workflows` skill, and retired-asset cleanup.

**Validation:**
```bash
grep -c "^## DEC-P33-" specs/decisions.md
# Expected: 6
grep -c "^| RSK-P33-" specs/risk-register.md
# Expected: 6
grep -cE "^\| SPEC-(17[6-9]|18[01]) " specs/spec-index.md
# Expected: 6
```

**Gate:** All 6 decisions, 6 risks, and 6 spec-index entries exist with zero deletions to prior records (`EC-33-A1`, `V33-01`).

**Task record:** 2026-12-24 — `DEC-P33-01`–`06` (`6`), `RSK-P33-01`–`06` (`6`, `🟡 Monitored`), `SPEC-176`–`181` (`6`, `Planned`) recorded; marked `DEC-021`/`DEC-022`/`DEC-027`/`DEC-030` `Superseded` (zero deletions).

---

### T33-02 — Consolidate `rules/01-critical.md`–`04-documentation.md` into `rules/sdd-rules.md` and update `rules/AGENTS.md`

- [x] **Complete**

**Objective:** Replace the 4 numbered rule files in `rules/` with one canonical `rules/sdd-rules.md` while preserving all rule IDs, refreshing stale references, and updating `rules/AGENTS.md`.

**Expected changes:**
- `rules/sdd-rules.md` (created — consolidates Critical `C-00`–`C-19`, Code Style `S-01`–`S-33`, Testing `T-01`–`T-15`, Documentation `D-01`–`D-23`)
- `rules/01-critical.md`, `rules/02-code-style.md`, `rules/03-testing.md`, `rules/04-documentation.md` (deleted)
- `rules/AGENTS.md` (modified — documents single `rules/sdd-rules.md` and intra-file precedence)

**Dependencies:** `T33-01`

**Implementation Steps:**
1. Create `rules/sdd-rules.md` organized into 4 clearly ordered sections: `## Critical Rules (Highest Precedence)` (`C-00`–`C-19`), `## Code Style Rules` (`S-01`–`S-33`), `## Testing Rules` (`T-01`–`T-15`), and `## Documentation & Process Rules` (`D-01`–`D-23`).
2. Update `C-00` to state intra-file section precedence (Critical Rules override Code Style, Testing, and Documentation rules on conflict).
3. Refresh stale rule wordings without renumbering IDs:
   - Update `C-12`, `D-07`, `D-10`, `D-11`, `D-12`, `D-14` from legacy root `specs/tasks.md` / `specs/validation.md` to active `specs/phases/phase-<NN>/{tasks,validation}.md`.
   - Update `S-25` and `D-23` to permit both `feature/<task-id-lowercase>` (per-task PR) and `phase/<NN>-<slug>` / `feature/phase-<NN>` (branch-per-phase PR).
   - Update `D-03` and `D-06` to support configurable `<base-branch>` and approved `--strategy rebase|squash|merge` overrides (defaulting to rebase for task PRs, merge/squash recommended for multi-commit phase branches), plus shared-root-file deferral on concurrent phase branches.
4. Remove `rules/01-critical.md`, `rules/02-code-style.md`, `rules/03-testing.md`, and `rules/04-documentation.md`.
5. Rewrite `rules/AGENTS.md` to document the single consolidated `rules/sdd-rules.md` file, section precedence (`C-00`), and rule-ID maintenance policy.

**Validation:**
```bash
ls rules/ | sort
# Expected: AGENTS.md and sdd-rules.md only
for id in C-00 C-19 S-01 S-25 S-33 T-01 T-15 D-01 D-06 D-23; do
  grep -q "(${id})" rules/sdd-rules.md || { echo "MISSING ${id}"; exit 1; }
done
echo "All rule ID bounds verified"
```

**Gate:** Only `rules/sdd-rules.md` and `rules/AGENTS.md` exist under `rules/`, all rule IDs are preserved, and stale path/branching rules are updated (`EC-33-A2`, `V33-02`).

**Task record:** 2026-12-24 — Created `rules/sdd-rules.md` (`121` lines, `91/91` exact rule IDs preserved `C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`); deleted 4 numbered rule files; updated `rules/AGENTS.md`.

---

### T33-03 — Amend `specs/constitution.md` (§1.4, §2.2, §2.5, §2.6, §6.3, §7.5, §7.6 + Phase 32 legacy path cleanup)

- [x] **Complete**

**Objective:** Synchronize `specs/constitution.md` (v1.17 → v1.18) with branch-per-phase support, single `rules/sdd-rules.md`, 20 skills / 15 personas, and Phase 32 carryover legacy-path cleanups.

**Expected changes:**
- `specs/constitution.md` (modified — v1.17 → v1.18)

**Dependencies:** `T33-01`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and bump `specs/constitution.md` header version from `1.17` to `1.18 (Phase 33 — v1.27.0)`.
2. Update §1.4 (replace legacy `agents/` reference with `agent_personas/` — Phase 32 carryover).
3. Update §2.2 dependency diagram to reflect 20 active skills (unified `git-workflows`, retired `quick-commit`/`task-commit`).
4. Amend §2.5 from numbered `rules/<NN>-<slug>.md` to the single consolidated `rules/sdd-rules.md` convention (`DEC-P33-04`), cleaning up its legacy `specs/tasks.md` mention.
5. Update §2.6 to document **branch-name phase inference** (`phase/<NN>-*` / `feature/phase-<NN>*` as Step 1.5), explicit allowance of concurrent `Status: 🔵 Active` phase branches when disambiguated, and shared-root-file deferral / two-stage closeout (`DEC-P33-02`, `DEC-P33-03`).
6. Amend §6.3 (Merge Requirements) to support both per-task PR (`rebase` default) and branch-per-phase PR (configurable `--base <branch>`, `--strategy rebase|squash|merge`, phase completion gate), and update the legacy `specs/validation.md` mention to `specs/phases/phase-<NN>/validation.md`.
7. Update §7.5 managed skill directories list from 22 to **20** (removing `skills/quick-commit/` and `skills/task-commit/`), update §7.6 persona count to **15** (noting removal of `quick-commit-agent.md`), and append the v1.18 row to the Amendment History table.

**Validation:**
```bash
grep -E "sdd-rules\.md|phase/<NN>|v1\.27\.0|1\.18" specs/constitution.md | head -n 10
grep -cE "skills/quick-commit/|skills/task-commit/" specs/constitution.md
# Expected: 0 in §7.5 active list (historical amendment notes excluded if checked per section)
```

**Gate:** `specs/constitution.md` v1.18 accurately codifies `DEC-P33-01`–`DEC-P33-05`, 20 managed skills, 15 personas, and zero stale legacy paths (`EC-33-A2`, `V33-02`).

**Task record:** 2026-12-24 — Bumped `specs/constitution.md` `1.17` → `1.18 (Phase 33 — v1.27.0)`; §1.3/§7.5 = `20` skills, §7.6 = `15` personas, §1.4 `agent_personas/`, §2.5 `rules/sdd-rules.md`, §2.6 Step 1.5 & two-stage closeout, §6.3 configurable `--base`/`--strategy`; `0` retired skill paths in §7.5.

---

## Workstream B — Unified `git-workflows`, Deprecations & `task-merge` Enhancement

### T33-04 — Consolidate `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/`

- [x] **Complete**

**Objective:** Refactor `skills/git-workflows/` into the single comprehensive Git workflow skill absorbing `task-commit` and `quick-commit`, adding branch-per-phase, `--no-pr`, `--base <branch>`, conflict-avoidance, and `git worktree` workflows while staying ≤ 500 lines and subagent-free.

**Expected changes:**
- `skills/git-workflows/SKILL.md` (modified — ≤ 500 lines, 3 unified workflows, updated trigger description & example prompts covering `/quick-commit`, task commit/PR, phase commit/PR, branching, worktrees, conflicts)
- `skills/git-workflows/reference/` (deleted — merged into `skills/git-workflows/references/` to eliminate duplicate directory)
- `skills/git-workflows/references/` (modified — consolidated `branching.md`, `commits.md`, `pull-requests.md`, `pr-creation-guide.md`, `troubleshooting.md`, with `## Contents` TOCs, branch-per-phase model, 6 conflict-avoidance guardrails, and `git worktree` recipes)
- `skills/git-workflows/templates/` (modified — merge `pr-body.md` and `commit-message.md` alongside existing templates)
- `skills/git-workflows/scripts/` (modified — migrate `validate_commit.py` alongside `validate_commit.sh` / `clean_branches.sh` / `setup_hooks.sh` and reconcile usage)
- `skills/git-workflows/README.md` & `skills/git-workflows/evals/evals.json` (modified — refreshed docs & evals covering all 3 workflows + branch-per-phase + `--no-pr` + `--base`)

**Dependencies:** `T33-01`, `T33-02`, `T33-03`

**Implementation Steps:**
1. Activate `skill-creator` (`specs/constitution.md` §7.5).
2. Diff `skills/git-workflows/reference/` vs `skills/git-workflows/references/`; consolidate all canonical content into `skills/git-workflows/references/` (ensuring every file has a `## Contents` TOC) and delete `skills/git-workflows/reference/`.
3. Port unique assets from `skills/task-commit/` (`references/pr-creation-guide.md`, `templates/pr-body.md`, non-fast-forward & PR troubleshooting) and `skills/quick-commit/` (`scripts/validate_commit.py`, detached-HEAD guard, protected-branch advisory warning block, `/quick-commit` conventions) into `skills/git-workflows/`.
4. Enhance `references/branching.md` and `references/pull-requests.md` with:
   - Branch-per-phase workflow (`phase/<NN>-<slug>` / `feature/phase-<NN>`) alongside TBD and GitFlow.
   - All 6 branch-per-phase conflict-avoidance guardrails (disjoint file ownership, phase-scoped IDs, shared-root-file deferral, periodic base-branch sync, merge/squash strategy for divergent multi-commit phase PRs, and `git worktree` recipes).
   - Configurable `--base <branch>` detection (explicit flag → PR `baseRefName` → `origin/main` / `origin/master`).
5. Rewrite `skills/git-workflows/SKILL.md` (≤ 500 lines, subagent-free per `DEC-P31-01`) with three crisp inline workflows:
   - **Workflow 1 — Tracked Task / Phase Commit & PR** (with `--no-pr` commit-only mode for multi-task phase branches, `--base <branch>`, `phase/<NN>-*` acceptance, and 3-step + branch-name phase resolution).
   - **Workflow 2 — Quick Commit (Ad-hoc / Out-of-Band)** (detached-HEAD guard, protected-branch advisory confirmation, commit validation, push without PR).
   - **Workflow 3 — Branching, Syncing, Worktrees & Conflict Resolution**.
6. Update `skills/git-workflows/README.md` and `skills/git-workflows/evals/evals.json` (plus fix `eval-viewer/generate_review.py` example if needed), then run `./scripts/validate-skill.sh skills/git-workflows`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/git-workflows
test ! -d skills/git-workflows/reference
test "$(wc -l < skills/git-workflows/SKILL.md)" -le 500
grep -E "worktree|--no-pr|--base|phase/<NN>" skills/git-workflows/SKILL.md | head -n 10
```

**Gate:** `skills/git-workflows/` passes Checks 1–10, `SKILL.md` ≤ 500 lines, no duplicate `reference/` dir, and all 3 workflows + branch-per-phase + worktree + conflict avoidance are covered (`EC-33-B1`, `V33-03`).

**Task record:** 2026-12-24 — `skills/git-workflows/SKILL.md` (`317L`, `PASS: git-workflows`); `reference/` merged into `references/` & deleted; ported `validate_commit.py`, `pr-body.md`, `commit-message.md`; tests `6/6` & `10/10` pass; `evals.json` `8` evals OK.

---

### T33-05 — Remove deprecated `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`; align `git-workflows-runner.md`

- [x] **Complete**

**Objective:** Remove the two consolidated skills and the obsolete `quick-commit-agent.md` persona, align `git-workflows-runner.md`, and verify 20 skills / 15 personas pass CI validation.

**Expected changes:**
- `skills/quick-commit/` (deleted)
- `skills/task-commit/` (deleted)
- `agent_personas/quick-commit-agent.md` (deleted)
- `agent_personas/git-workflows-runner.md` (modified — aligned with unified `git-workflows` scripts/checks)
- `agent_personas/AGENTS.md` (modified — 15 personas; remove `quick-commit-agent.md`)

**Dependencies:** `T33-04`

**Implementation Steps:**
1. Activate `subagent-creator` (`specs/constitution.md` §7.6).
2. Remove `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`.
3. Review and update `agent_personas/git-workflows-runner.md` so its `use_skill("git-workflows")` instructions and script paths accurately cover the unified skill (including branch-audit awareness for `phase/<NN>-*` branches).
4. Update `agent_personas/AGENTS.md` to remove `quick-commit-agent.md` and reflect **15** active personas.
5. Run `./scripts/ci-validate-personas.sh` and `./scripts/ci-validate.sh`.

**Validation:**
```bash
test ! -d skills/quick-commit && test ! -d skills/task-commit && test ! -f agent_personas/quick-commit-agent.md
find skills -maxdepth 2 -name SKILL.md | wc -l
# Expected: 20
find agent_personas -maxdepth 1 -name '*.md' ! -name 'AGENTS.md' | wc -l
# Expected: 15
./scripts/ci-validate-personas.sh && ./scripts/ci-validate.sh
```

**Gate:** Deprecated directories/persona deleted, 20 skills and 15 personas pass CI validators with zero errors (`EC-33-B2`, `V33-04`).

**Task record:** 2026-12-24 — Deleted `skills/quick-commit/`, `skills/task-commit/`, `agent_personas/quick-commit-agent.md`; aligned `git-workflows-runner.md` & `agent_personas/AGENTS.md` (`20` skills, `15` personas).

---

### T33-06 — Enhance `skills/task-merge/` (`--base`, `--strategy`, phase-PR gate) and update cross-skill refs

- [x] **Complete**

**Objective:** Lift `task-merge`'s hardcoded `main`-only and rebase-only constraints so it supports configurable base branches, phase-branch PRs, and merge strategy overrides, and remove all cross-skill references to retired `quick-commit` / `task-commit`.

**Expected changes:**
- `skills/task-merge/SKILL.md`, `references/merge-strategies.md`, `references/troubleshooting.md`, `README.md`, `evals/evals.json` (modified)
- `skills/task-implement/SKILL.md`, `README.md` (modified — hand-off updated from `task-commit` to `git-workflows`)
- `skills/task-verify/SKILL.md`, `README.md`, `evals/evals.json` (modified — hand-off updated to `git-workflows`)
- `skills/github-cli/SKILL.md` (modified — routing table updated from `task-commit` to `git-workflows`)
- `skills/subagent-creator/README.md` (modified — remove `quick-commit` reference)

**Dependencies:** `T33-04`

**Implementation Steps:**
1. Activate `skill-creator` (`specs/constitution.md` §7.5).
2. Update `skills/task-merge/SKILL.md` and its references:
   - Replace hardcoded `main` / `origin/main` with `<base-branch>` resolved via `--base <branch>`, `gh pr view --json baseRefName`, or detected `origin/main` / `origin/master`.
   - Accept both `feature/<task-id>` and `phase/<NN>-*` / `feature/phase-<NN>` branches; for phase-branch PRs, add a pre-merge verification check confirming all tasks in `specs/phases/phase-<NN>/tasks.md` are `[x]` and pre-tag gates pass.
   - Add `--strategy rebase|squash|merge` (default `rebase` for single-task PRs; recommend `merge` or `squash` for multi-commit divergent phase PRs to resolve conflicts once rather than per-commit).
   - Update upstream hand-off from `task-commit` to `git-workflows`, and refresh `evals/evals.json` to test `--base`, `--strategy`, and phase-PR handling.
3. Update hand-off and routing references from `task-commit` / `quick-commit` to `git-workflows` in `task-implement`, `task-verify` (including `evals/evals.json`), `github-cli`, and `subagent-creator/README.md`.
4. Validate all modified skills with `./scripts/validate-skill.sh`.

**Validation:**
```bash
for s in task-merge task-implement task-verify github-cli subagent-creator; do
  ./scripts/validate-skill.sh "skills/${s}"
done
grep -rnE "task-commit|quick-commit" skills/task-merge/SKILL.md skills/task-implement/SKILL.md skills/task-verify/SKILL.md skills/github-cli/SKILL.md || echo "0 dangling refs"
```

**Gate:** `task-merge` supports `--base`, `--strategy`, and phase-PR verification; all 5 skills pass `validate-skill.sh` with zero dangling refs to retired skills (`EC-33-B3`, `V33-05`).

**Task record:** 2026-12-24 — `skills/task-merge/` (`320L`, `9` evals) supports `--base`, `--strategy rebase|squash|merge`, Step 1.5, & phase-PR gate; all 5 skills `PASS`, `0` dangling refs in SKILL/README/refs/evals.

---

## Workstream C — Multi-Branch SDD Skills, Two-Stage Rotation, Mode & Installers

### T33-07 — Add branch-name phase inference & conflict-avoidance guardrails across `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-status` & personas

- [x] **Complete**

**Objective:** Extend deterministic phase resolution with branch-name inference (`phase/<NN>-*` / `feature/phase-<NN>*`) and embed the branch-per-phase conflict-avoidance guardrails into the core SDD skills and spec personas.

**Expected changes:**
- `skills/sdd-plan/SKILL.md`, `references/schema-and-validation.md`, `references/phase-plan-format.md` (modified — branch-name inference + disjoint file/module ownership guidance for concurrent phases)
- `skills/sdd-tasks/SKILL.md`, `references/schema-and-validation.md` (modified — branch-name inference + shared-root-file deferral reminder)
- `skills/sdd-validation/SKILL.md`, `references/gate-schema-and-evidence.md` (modified — branch-name inference)
- `skills/sdd-governance/SKILL.md`, `references/governance-schemas.md` (modified — phase-scoped ID enforcement `DEC-P<NN>-*` / `RSK-P<NN>-*` for concurrent branches + shared-root deferral guidance)
- `skills/sdd-status/SKILL.md`, `references/cross-doc-validation.md`, `references/commit-patterns.md`, `README.md` (modified — branch-name inference, replace `task-commit` refs with `git-workflows`, warn against concurrent `--sync` on parallel phase branches)
- `agent_personas/sdd-phase-planner.md`, `agent_personas/sdd-status-analyzer.md` (modified — branch-name inference alignment)

**Dependencies:** `T33-03`, `T33-04`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and `subagent-creator` (§7.6).
2. Add **Step 1.5 (Branch-name inference)** to the phase-resolution block across `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-status`, `sdd-phase-planner.md`, and `sdd-status-analyzer.md`: if Step 1 (`--phase <NN>` / task-ID / gate-ID) is not supplied, inspect `git branch --show-current`; if it matches `^(feature/)?phase-?0*([0-9]+)`, zero-pad and resolve `specs/phases/phase-<NN>/` automatically before falling back to Step 2 active header scan.
3. Add **disjoint file/module ownership** planning guidance (extracting shared prerequisites early) to `sdd-plan` when multiple concurrent phases are planned.
4. Strengthen `sdd-governance` to recommend/enforce phase-scoped IDs (`DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`) whenever concurrent phase branches exist, and document deferring shared living-file edits until integration.
5. Replace remaining `task-commit` mentions in `sdd-status` with `git-workflows` and add an advisory warning against running `--sync` concurrently on parallel phase branches.
6. Validate all modified skills and personas.

**Validation:**
```bash
for s in sdd-plan sdd-tasks sdd-validation sdd-governance sdd-status; do
  ./scripts/validate-skill.sh "skills/${s}"
done
./scripts/ci-validate-personas.sh
grep -rnE "task-commit|quick-commit" skills/sdd-status/SKILL.md skills/sdd-status/README.md || echo "0 dangling refs"
```

**Gate:** All 5 SDD skills and aligned spec personas support branch-name inference + conflict-avoidance guardrails and pass validation (`EC-33-C1`, `V33-06`).

**Task record:** 2026-12-24 — Added Step 1.5 inference, disjoint ownership (`sdd-plan`), root-file deferral (`sdd-tasks`, `sdd-governance`), phase-scoped IDs (`sdd-governance`), & `--sync` warning (`sdd-status`) across 5 skills + 2 personas; all `PASS`, `0` dangling refs.

---

### T33-08 — Add two-stage closeout (`--stage phase-branch` / `--stage post-merge`) to `skills/sdd-rotate-phase/` & `sdd-snapshot-agent.md`

- [x] **Complete**

**Objective:** Enable conflict-free phase closeout on parallel phase branches by supporting two-stage rotation (`phase-branch` pre-PR vs `post-merge` on base branch) while preserving single-stage closeout as default.

**Expected changes:**
- `skills/sdd-rotate-phase/SKILL.md`, `references/phase-rotation-patterns.md`, `references/rotation-checklist.md`, `evals/evals.json` (modified)
- `agent_personas/sdd-snapshot-agent.md` (modified — aligned with two-stage closeout and branch-name inference)

**Dependencies:** `T33-07`

**Implementation Steps:**
1. Activate `skill-creator` (§7.5) and `subagent-creator` (§7.6).
2. Add branch-name phase inference (Step 1.5) and `--stage <full|phase-branch|post-merge>` (default: `full`) to `skills/sdd-rotate-phase/SKILL.md`:
   - `--stage phase-branch` (run on `phase/<NN>-*` before opening the phase PR): runs readiness checks, freezes `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), and writes 7-section `specs/phases/phase-<NN>/notes.md` — **touching zero shared root files**.
   - `--stage post-merge` (run on `<base-branch>` after the phase PR lands): verifies `specs/phases/phase-<NN>/` is already frozen with `notes.md`, then updates shared living files (`specs/plan.md`, `specs/phases/README.md`, `CHANGELOG.md`, `specs/spec-index.md`, `specs/risk-register.md`) and optionally scaffolds `phase-<NN+1>/`.
   - `--stage full` (default): preserves existing single-pass behavior.
3. Document the two-stage pattern in `references/phase-rotation-patterns.md` and `references/rotation-checklist.md`, add eval cases to `evals/evals.json`, and align `agent_personas/sdd-snapshot-agent.md`.
4. Validate with `./scripts/validate-skill.sh skills/sdd-rotate-phase` and `./scripts/ci-validate-personas.sh`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/sdd-rotate-phase
./scripts/ci-validate-personas.sh
grep -E "phase-branch|post-merge" skills/sdd-rotate-phase/SKILL.md | head -n 10
```

**Gate:** `sdd-rotate-phase` and `sdd-snapshot-agent.md` support two-stage closeout + default full closeout and pass validation (`EC-33-C2`, `V33-07`).

**Task record:** 2026-12-24 — `skills/sdd-rotate-phase/SKILL.md` (`315L`, `10` evals, `PASS`) & `sdd-snapshot-agent.md` (`15/15` personas `PASS`) support `--stage full|phase-branch|post-merge` and Step 1.5 inference.

---

### T33-09 — Update `modes/sdd-workflower.yaml` and `install.sh` / `install.ps1` (`--clean` retired assets + Phase 32 venv/`$pyExe` fixes)

- [x] **Complete**

**Objective:** Align the Bob mode orchestrator and both end-user installers with the single `sdd-rules.md` file, 20 skills, 15 personas, branch-per-phase workflow, `--clean` retired-asset removal, and Phase 32 carryover installer fixes.

**Expected changes:**
- `modes/sdd-workflower.yaml` (modified — load single `~/.bob/rules-sdd-workflower/sdd-rules.md`, 20 skills, 15 personas, `git-workflows` replacing `quick-commit`/`task-commit`, remove `quick-commit-agent`, add branch-per-phase + `--stage` guidance)
- `install.sh` (modified — `--clean` removes 4 retired numbered rule files `01-critical.md`–`04-documentation.md`, 2 retired skills `quick-commit`/`task-commit`, and retired persona `quick-commit-agent.md` with replacement hints; add `--system-site-packages` to venv in `install_mode`)
- `install.ps1` (modified — `-Clean` parity with `install.sh`; fix undefined `$pyExe` → `$py.Source` in `Install-Mode`)

**Dependencies:** `T33-02`, `T33-05`, `T33-06`, `T33-07`, `T33-08`

**Implementation Steps:**
1. Update `modes/sdd-workflower.yaml`:
   - Replace the 4 `~/.bob/rules-sdd-workflower/01-*.md`..`04-*.md` bullets with `~/.bob/rules-sdd-workflower/sdd-rules.md`.
   - Remove `quick-commit`, `task-commit`, and `quick-commit-agent`; route all task commits, phase commits, quick commits, and git ops through `git-workflows` and `git-workflows-runner`.
   - Document branch-per-phase (`phase/<NN>-<slug>`, `--no-pr`, `--base`, `--strategy`, two-stage `sdd-rotate-phase`).
   - Validate YAML syntax using a `--system-site-packages` venv with PyYAML.
2. Update `install.sh` and `install.ps1`:
   - Extend `--clean` / `-Clean` (guarded when installing older pinned tags where those artifacts still belong to the release) to remove:
     - Retired numbered rules: `01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md` → replacement hint `sdd-rules.md`.
     - Retired skills: `quick-commit`, `task-commit` → replacement hint `git-workflows`.
     - Retired persona: `quick-commit-agent.md` in `~/.bob/agents/` → replacement hint `git-workflows-runner.md`.
   - Apply Phase 32 carryover fixes: `install.sh` `python3 -m venv --system-site-packages` in `install_mode` (checking `import yaml` before `pip install`); `install.ps1` replace `$pyExe` with `$py.Source` in `Install-Mode`.
3. Verify `bash -n install.sh`, YAML parse of `modes/sdd-workflower.yaml`, and zero deprecated refs in the mode file.

**Validation:**
```bash
bash -n install.sh
grep -cE "01-critical|02-code-style|03-testing|04-documentation|quick-commit|task-commit" modes/sdd-workflower.yaml
# Expected: 0 (except `/quick-commit` trigger phrase routed to git-workflows, if kept — verify no retired skill/persona/rule entries)
grep -n "pyExe" install.ps1 || echo "0 undefined pyExe refs"
```

**Gate:** `modes/sdd-workflower.yaml` parses cleanly with single `sdd-rules.md`, 20 skills, 15 personas; both installers handle `--clean` for all retired artifacts and fix the Phase 32 carryovers (`EC-33-C3`, `V33-08`).

**Task record:** 2026-12-24 — `modes/sdd-workflower.yaml` PyYAML OK (`20` skills, `15` personas, `sdd-rules.md`, `0` retired refs); `bash -n install.sh` OK; `0` `pyExe` refs in `install.ps1`; `--dry-run`, `--clean --dry-run` (`7/7` retired flagged), & old-tag guard OK.

---

## Workstream D — Repository Documentation & Scoped `AGENTS.md` Sync

### T33-10 — Synchronize `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md`

- [x] **Complete**

**Objective:** Update all repository-wide navigation, architecture, installation, and spec-index docs to reflect 20 skills, 15 personas, 1 rule file (`rules/sdd-rules.md`), branch-per-phase support, and conflict-avoidance rules (`specs/constitution.md` §2.4 & §9.3).

**Expected changes:**
- `AGENTS.md` (modified — 20 skills, 15 personas, 1 rule file `rules/sdd-rules.md`, branch-per-phase convention)
- `skills/AGENTS.md` (modified — 20 skills; remove `quick-commit/` and `task-commit/`)
- `README.md` (modified — skill/persona/rule tables & directory tree)
- `docs/ARCHITECTURE.md` (modified — full inventory, mode pipeline, single rule file, branch-per-phase lifecycle)
- `docs/INSTALL.md` (modified — 20 skills, 15 personas, `sdd-rules.md`, `--clean` upgrade guidance)
- `specs/spec-index.md` (modified — promote `SPEC-176`–`SPEC-181` to `Implemented`; mark superseded `quick-commit`/`task-commit`/numbered-rule specs)

**Dependencies:** `T33-05`, `T33-09`

**Implementation Steps:**
1. Update `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, and `docs/INSTALL.md` to reflect 20 skills, 15 personas, `rules/sdd-rules.md`, unified `git-workflows`, and branch-per-phase + conflict-avoidance workflows.
2. Promote `SPEC-176`–`SPEC-181` in `specs/spec-index.md` and mark superseded specs cleanly.
3. Grep across all living docs to confirm zero stale active-inventory references to `01-critical.md`–`04-documentation.md`, `quick-commit`, `task-commit`, or `quick-commit-agent` (historical migration/upgrade notes explicitly excepted).

**Validation:**
```bash
grep -c "sdd-rules.md" AGENTS.md README.md docs/ARCHITECTURE.md docs/INSTALL.md
grep -rnE "skills/quick-commit|skills/task-commit|quick-commit-agent\.md" AGENTS.md skills/AGENTS.md README.md docs/ARCHITECTURE.md || echo "0 dangling active refs"
```

**Gate:** All repository docs and scoped `AGENTS.md` files match the 20-skill, 15-persona, 1-rule-file state with zero dangling active references (`EC-33-D1`, `V33-09`).

**Task record:** 2026-12-24 — Synced `AGENTS.md`, `skills/AGENTS.md`, `README.md` (`1.26.0` preserved), `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` (`SPEC-176`–`181` `Implemented`, `SPEC-006`/`048`–`052`/`074`/`085`–`089`/`142`/`150` `Superseded`); `0` dangling active refs.

---

## Workstream E — Validation & Quality Gates

### T33-11 — Run full CI suite, installer dry runs (`--dry-run` & `--clean`), line-count & frozen-history audit

- [x] **Complete**

**Objective:** Execute the complete automated test, lint, persona, installer, line-count, and immutability verification suite before pre-tag gate sign-off.

**Expected changes:**
- None (read-only verification run; fix any discovered regressions before proceeding)

**Dependencies:** `T33-10`

**Implementation Steps:**
1. Run `./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, and `./scripts/ci-validate-personas.sh`.
2. Run isolated installer dry runs (`HOME=$(mktemp -d)`):
   - `bash install.sh --dry-run` (confirm 20 skills, 15 personas, 1 rule file `sdd-rules.md`).
   - Seed fake retired artifacts (`01-critical.md`–`04-documentation.md`, `quick-commit/`, `task-commit/`, `quick-commit-agent.md`) into the temp `$HOME/.bob/` and run `bash install.sh --clean --dry-run` to confirm all 7 retired artifacts are flagged with replacement hints.
3. Verify line limits (`wc -l specs/phases/phase-33/plan.md specs/phases/phase-33/tasks.md` both `<= 1000`; `wc -l skills/git-workflows/SKILL.md` `<= 500`).
4. Verify historical snapshots `specs/phases/phase-01/` through `specs/phases/phase-32/` and `phase-file-examples/` are completely unmodified since baseline `65811f3`.

**Validation:**
```bash
./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh
wc -l specs/phases/phase-33/plan.md specs/phases/phase-33/tasks.md skills/git-workflows/SKILL.md
git diff --name-status 65811f3 -- specs/phases/phase-01 specs/phases/phase-32 phase-file-examples
# Expected: empty diff on frozen phases and phase-file-examples
```

**Gate:** All CI suites pass, installer dry runs verify 20 skills / 15 personas / 1 rule file + `--clean` removal, line counts pass, and frozen history is untouched (`EC-33-E1`, `EC-33-E2`, `EC-33-E3`, `V33-10`–`V33-12`).

**Task record:** 2026-12-24 — `ci-test.sh all` exit 0 (`20/20`, `15/15`, `21/21`, `11/11`); `ci-lint.sh` exit 0 (`plan.md` `158L`, `tasks.md` `595L`, `git-workflows/SKILL.md` `317L`); `install.sh --dry-run` (`20/15/1`) & `--clean --dry-run` (`7/7` retired flagged); frozen diff vs `65811f3` empty.

---

### T33-12 — Record pre-tag gates `V33-01`–`V33-12` in `specs/phases/phase-33/validation.md` and mitigate `RSK-P33-*`

- [x] **Complete**

**Objective:** Sign off all 12 pre-tag gates with dated `re-run` / `cited` evidence in `specs/phases/phase-33/validation.md` and transition `RSK-P33-01`–`RSK-P33-06` to `🟢 Mitigated`.

**Expected changes:**
- `specs/phases/phase-33/validation.md` (modified — `V33-01`–`V33-12` marked `✅ PASS`, Evidence Section populated, Status counter & Gate Coverage Summary updated to `12 of 15`)
- `specs/risk-register.md` (modified — `RSK-P33-01`–`RSK-P33-06` marked `🟢 Mitigated` with gate evidence)

**Dependencies:** `T33-11`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and populate `specs/phases/phase-33/validation.md` Evidence Section for `V33-01`–`V33-12` (clearly labelled `re-run` or `cited`).
2. Update `V33-01`–`V33-12` status cells to `✅ PASS (YYYY-MM-DD)`, update top `**Status:**` counter to `12 of 15 gates passed (12 pre-tag passed, 3 release pending)`, and synchronize `## Gate Coverage Summary`.
3. Update `RSK-P33-01`–`RSK-P33-06` in `specs/risk-register.md` to `🟢 Mitigated` (index + detail blocks) and verify zero open `🔴` risks remain.

**Validation:**
```bash
grep -E "^\| V33-" specs/phases/phase-33/validation.md | grep -c "✅ PAS[S]"
# Expected: 12
grep -E "^\|.*🔴 Open" specs/risk-register.md || echo "0 open risks"
```

**Gate:** All 12 pre-tag gates show `✅ PASS` with dated evidence and zero `🔴 Open` risks remain (`EC-33-E3`, `V33-12`).

**Task record:** 2026-12-24 — `V33-01`–`V33-12` all `✅ PASS` (`12/15`, `3` release pending) with dated cited/re-run evidence; `RSK-P33-01`–`06` marked `🟢 Mitigated` (`0` open `🔴` data rows).

---

## Workstream F — Release `v1.27.0` & Freeze-in-Place Closeout

### T33-13 — Bump `VERSION` to `1.27.0`, sync 20 skills, update `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release

- [x] **Complete**

**Objective:** Prepare the `v1.27.0` release artifacts, synchronize all 20 skill versions, document upgrade `--clean` steps, and pass release dry-run validation.

**Expected changes:**
- `VERSION` (modified — `1.26.0` → `1.27.0`)
- `skills/*/SKILL.md` (modified — 20 files synced to `"1.27.0"`)
- `CHANGELOG.md` (modified — prepend `## [v1.27.0] - YYYY-MM-DD`)
- `release-notes/RELEASE_NOTES.md` (created/updated with `--clean` upgrade guide)

**Dependencies:** `T33-12`

**Implementation Steps:**
1. Update `VERSION` to `1.27.0` and run `./scripts/sync-skill-versions.sh` to sync all 20 `skills/*/SKILL.md` files.
2. Run `date +%Y-%m-%d`; prepend `## [v1.27.0] - YYYY-MM-DD` to `CHANGELOG.md` and draft `release-notes/RELEASE_NOTES.md` highlighting branch-per-phase support, conflict-avoidance guardrails, single `rules/sdd-rules.md`, unified `git-workflows`, and `install.sh --clean` / `install.ps1 -Clean` upgrade instructions for the 4 retired rule files, 2 retired skills, and `quick-commit-agent.md`.
3. Run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`, `./scripts/ci-lint.sh`, and `DRY_RUN=true ./scripts/release.sh 1.27.0`.

**Validation:**
```bash
cat VERSION
# Expected: 1.27.0
grep -h "  version:" skills/*/SKILL.md | sort | uniq -c
# Expected: 20   version: "1.27.0"
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -c "\[v1.27.0\]" CHANGELOG.md
# Expected: 1
DRY_RUN=true ./scripts/release.sh 1.27.0
```

**Gate:** Version `1.27.0` synced across 20/20 skills, release notes valid, and `release.sh` dry run exits 0 (`EC-33-F1`, `EC-33-F2`, `V33-13`, `V33-14`).

**Task record:** 2026-12-24 — `VERSION` = `1.27.0`, `README.md` = `1.27.0`, `20/20` skills synced; `CHANGELOG.md` `[v1.27.0]` & `RELEASE_NOTES.md` pass `validate-changelog.sh`; `ci-validate.sh`, `ci-lint.sh`, `ci-validate-personas.sh` exit 0.

---

### T33-14 — Merge release PR, tag & publish `v1.27.0`, close `V33-13`–`V33-15`, freeze Phase 33 & write `notes.md`

- [x] **Complete**

**Objective:** Land the release PR, publish tag `v1.27.0` and its GitHub release, sign off the 3 release gates, freeze Phase 33 artifacts in place, write 7-section `notes.md`, and mark Phase 33 complete in living roadmap docs.

**Expected changes:**
- `specs/phases/phase-33/plan.md`, `tasks.md`, `validation.md` (modified — `Status: 🔒 Frozen` in place; `V33-13`–`V33-15` marked `✅ PASS`; `EC-33-*` checked)
- `specs/phases/phase-33/notes.md` (created — 7-section retrospective matching `phase-file-examples/notes.md`)
- `specs/plan.md` & `specs/phases/README.md` (modified — Phase 33 marked `✅ Complete` and registered in Phase History)

**Dependencies:** `T33-13`

**Implementation Steps:**
1. Merge the Phase 33 release PR into `main` (via `task-merge`), push annotated tag `v1.27.0`, and publish the non-draft GitHub release.
2. Run `date +%Y-%m-%d` and mark `V33-13`–`V33-15` as `✅ PASS` in `specs/phases/phase-33/validation.md` (15 of 15 gates passed).
3. Run `sdd-rotate-phase --phase 33` to flip `specs/phases/phase-33/{plan,tasks,validation}.md` to `Status: 🔒 Frozen` in place, author 7-section `specs/phases/phase-33/notes.md`, and update `specs/plan.md` and `specs/phases/README.md`.

**Validation:**
```bash
git tag -l v1.27.0
grep -E "^\| V33-" specs/phases/phase-33/validation.md | grep -vc "✅ PAS[S]"
# Expected: 0
grep -c "Status:.*🔒 Frozen" specs/phases/phase-33/plan.md specs/phases/phase-33/tasks.md specs/phases/phase-33/validation.md
test -s specs/phases/phase-33/notes.md
```

**Gate:** Tag `v1.27.0` and GitHub release published, 15/15 gates `✅ PASS`, Phase 33 frozen in place with 7-section `notes.md`, and living docs updated (`EC-33-F1`–`EC-33-F3`, `V33-13`–`V33-15`).

**Task record:** 2026-12-24 — PR #21 rebase-merged into `main` at `fadf4b0`, annotated tag `v1.27.0` pushed & non-draft GitHub release published; `V33-13`–`V33-15` `✅ PASS` (`15/15`), Phase 33 frozen in place with 7-section `notes.md`, `specs/plan.md`, `specs/phases/README.md`, and `DEC-P33-06` updated.
