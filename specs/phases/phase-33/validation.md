# Validation — sdd-workflower-agent

**Phase:** 33 — Branch-per-Phase Workflow, Conflict-Avoidance Guardrails, Single `rules/sdd-rules.md`, Unified `git-workflows` Skill & Release 1.27.0

**Status:** 🔒 Frozen — 15 of 15 gates passed (12 pre-tag passed, 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-33/validation.md` and is never moved on phase rotation. At Phase 33 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-32/validation.md`](../phase-32/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 33
(Branch-per-Phase Workflow, Conflict-Avoidance Guardrails, Single `rules/sdd-rules.md`, Unified
`git-workflows` Skill & Release `v1.27.0`). Every gate `V33-01` through `V33-15` maps directly
to an `EC-33-*` exit criterion in [`specs/phases/phase-33/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `65811f390a5e44a4917ab9931797623182c3b18d` (`65811f3`,
`VERSION` `1.26.0`, planned on `2026-12-23`).

**Two marking points:**
- **Pre-tag gates (`V33-01` to `V33-12`):** marked `✅ PASS` by `T33-12` after each evidence
  command has run; the annotated tag `v1.27.0` may be created only after all 12 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V33-13` to `V33-15`):** marked `✅ PASS` by `T33-14` after release
  publication and freeze-in-place closeout.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 33 Gate Tables

### Pre-tag Gates (V33-01 to V33-12)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V33-01 | `DEC-P33-01`–`DEC-P33-06`, `RSK-P33-01`–`RSK-P33-06`, and `SPEC-176`–`SPEC-181` recorded with zero historical deletions | `grep -c "^## DEC-P33-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P33-" specs/risk-register.md` (`6`); `grep -cE "^\| SPEC-(17[6-9]\|18[01]) " specs/spec-index.md` (`6`) | ✅ PASS (2026-12-24) | T33-01 | EC-33-A1 |
| V33-02 | `rules/sdd-rules.md` consolidates all `C-*`/`S-*`/`T-*`/`D-*` rules; `01-critical.md`–`04-documentation.md` removed; `rules/AGENTS.md` & `specs/constitution.md` v1.18 updated | `ls rules/ \| sort` (`AGENTS.md`, `sdd-rules.md`); rule ID grep checks; `grep -q "1.18" specs/constitution.md` | ✅ PASS (2026-12-24) | T33-02, T33-03 | EC-33-A2 |
| V33-03 | `skills/git-workflows/` consolidates `task-commit` + `quick-commit`, unifies `references/` (no `reference/` dir), adds `--no-pr`/`--base`/`phase/<NN>-*`/worktrees/conflict-avoidance, ≤ 500L, passes Checks 1–10 | `./scripts/validate-skill.sh skills/git-workflows && test ! -d skills/git-workflows/reference && test "$(wc -l < skills/git-workflows/SKILL.md)" -le 500` | ✅ PASS (2026-12-24) | T33-04 | EC-33-B1 |
| V33-04 | `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` removed; 20 skills & 15 personas pass CI validation | `find skills -maxdepth 2 -name SKILL.md \| wc -l` (`20`); `find agent_personas -maxdepth 1 -name '*.md' ! -name 'AGENTS.md' \| wc -l` (`15`); `./scripts/ci-validate-personas.sh && ./scripts/ci-validate.sh` | ✅ PASS (2026-12-24) | T33-05 | EC-33-B2 |
| V33-05 | `skills/task-merge/` supports `--base`, `--strategy rebase\|squash\|merge`, and phase-PR gate; `task-implement`, `task-verify`, `github-cli`, `subagent-creator` pass `validate-skill.sh` with 0 dangling refs | `for s in task-merge task-implement task-verify github-cli subagent-creator; do ./scripts/validate-skill.sh "skills/$s"; done` | ✅ PASS (2026-12-24) | T33-06 | EC-33-B3 |
| V33-06 | `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `sdd-status` (+ spec personas) implement branch-name phase inference & branch-per-phase conflict-avoidance guardrails | `for s in sdd-plan sdd-tasks sdd-validation sdd-governance sdd-status; do ./scripts/validate-skill.sh "skills/$s"; done && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-24) | T33-07 | EC-33-C1 |
| V33-07 | `skills/sdd-rotate-phase/` (+ `sdd-snapshot-agent.md`) implements two-stage closeout (`--stage phase-branch` / `--stage post-merge`) alongside full default | `./scripts/validate-skill.sh skills/sdd-rotate-phase && ./scripts/ci-validate-personas.sh && grep -q "phase-branch" skills/sdd-rotate-phase/SKILL.md` | ✅ PASS (2026-12-24) | T33-08 | EC-33-C2 |
| V33-08 | `modes/sdd-workflower.yaml` parses cleanly (single `sdd-rules.md`, 20 skills, 15 personas); `install.sh` / `install.ps1` `--clean` removes 4 retired rules, 2 skills, 1 persona (+ Phase 32 venv/`$pyExe` fixes) | Venv PyYAML parse of `modes/sdd-workflower.yaml`; `bash -n install.sh`; `grep -q "pyExe" install.ps1` fails (`0` matches) | ✅ PASS (2026-12-24) | T33-09 | EC-33-C3 |
| V33-09 | `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` synced with zero dangling active refs | `grep -c "sdd-rules.md" AGENTS.md README.md docs/ARCHITECTURE.md docs/INSTALL.md` (all `>= 1`); zero dangling retired skill/persona refs | ✅ PASS (2026-12-24) | T33-10 | EC-33-D1 |
| V33-10 | Full CI suite passes with zero errors | `./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh` exits 0 | ✅ PASS (2026-12-24) | T33-11 | EC-33-E1 |
| V33-11 | Installer dry run lists 20 skills, 15 personas, 1 rule file; `--clean --dry-run` flags all 7 retired artifacts with replacement hints | `HOME=$(mktemp -d) bash install.sh --dry-run` and seeded `--clean --dry-run` | ✅ PASS (2026-12-24) | T33-11 | EC-33-E2 |
| V33-12 | Phase 33 `plan.md` & `tasks.md` `<= 1000` lines; `phase-01`..`phase-32` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-33/plan.md specs/phases/phase-33/tasks.md` (both `<= 1000`); `git diff --name-status 65811f3 -- specs/phases/phase-01 specs/phases/phase-32 phase-file-examples` (empty); `grep -c "🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-24) | T33-11, T33-12 | EC-33-E3 |

### Release Gates (V33-13 to V33-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V33-13 | `VERSION` is `1.27.0` and all 20 `skills/*/SKILL.md` `metadata.version` values equal `"1.27.0"` | `cat VERSION`; `grep -h "  version:" skills/*/SKILL.md \| sort \| uniq -c` (`20   version: "1.27.0"`) | ✅ PASS (2026-12-24) | T33-13, T33-14 | EC-33-F1 |
| V33-14 | Release notes validate cleanly and `CHANGELOG.md` contains `[v1.27.0]` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.27.0\]" CHANGELOG.md` (`1`) | ✅ PASS (2026-12-24) | T33-13, T33-14 | EC-33-F2 |
| V33-15 | Tag `v1.27.0` and GitHub release published; Phase 33 frozen in place with 7-section `specs/phases/phase-33/notes.md` | `git tag -l v1.27.0`; `test -s specs/phases/phase-33/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-33/plan.md specs/phases/phase-33/tasks.md specs/phases/phase-33/validation.md` | ✅ PASS (2026-12-24) | T33-14 | EC-33-F3 |

---

## Evidence Section

<!-- Populated by T33-12 (pre-tag gates V33-01..V33-12) and T33-14 (release gates V33-13..V33-15).
     Label every entry as either "re-run" or "cited". -->

### V33-01 to V33-12 — Pre-tag Gates (12/12 Passed — `T33-12`, 2026-12-24)

- **V33-01 (cited, T33-01 `1364cf3`, 2026-12-24):** `DEC-P33-01`–`DEC-P33-06` (`6`), `RSK-P33-01`–`RSK-P33-06` (`6`), and `SPEC-176`–`SPEC-181` (`6`) recorded; `DEC-021`/`DEC-022`/`DEC-027`/`DEC-030` marked `Superseded` with zero historical deletions.
- **V33-02 (cited, T33-02 `ce50626` / T33-03 `d976a09`, 2026-12-24):** `rules/sdd-rules.md` (`121L`, `91/91` exact rule IDs) consolidates all 4 numbered rule files (deleted); `rules/AGENTS.md` updated; `specs/constitution.md` bumped to `v1.18 (Phase 33 — v1.27.0)` (`20` skills, `15` personas, `agent_personas/`, `rules/sdd-rules.md`, Step 1.5, two-stage closeout, `--base`/`--strategy`).
- **V33-03 (cited, T33-04 `3530993`, 2026-12-24):** `skills/git-workflows/SKILL.md` (`317L`, `<= 500`, Checks 1–10 `PASS`); `reference/` merged into `references/` and deleted; `validate_commit.py`, `pr-body.md`, `commit-message.md`, `8` evals; `test_validate_commit.sh` `6/6` & `test_clean_branches.sh` `10/10`.
- **V33-04 (cited, T33-05 `3e8329d`, 2026-12-24):** Deleted `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`; `20` skills / `15` personas; `./scripts/ci-validate-personas.sh` `15/15` & `./scripts/ci-validate.sh` `20/20`.
- **V33-05 (cited, T33-06 `e062ab2`, 2026-12-24):** `skills/task-merge/` (`320L`, `9` evals: `--base`, `--strategy`, phase-PR gate); `task-implement`, `task-verify`, `github-cli`, and `subagent-creator` all `PASS` with `0` dangling refs.
- **V33-06 (cited, T33-07 `bbd5ebb` / regex fix `d391e76`, 2026-12-24):** Step 1.5 & conflict-avoidance guardrails added across `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `sdd-status`, `sdd-phase-planner.md`, and `sdd-status-analyzer.md`; Step 1.5 regex widened `phase-?` → `phase[-/]?` across 23 files so `phase/<NN>-<slug>` branches match; all `5` skills `PASS`, `0` dangling refs.
- **V33-07 (cited, T33-08 `e08899e`, 2026-12-24):** `skills/sdd-rotate-phase/` (`315L`, `10` evals, `PASS`) and `sdd-snapshot-agent.md` implement two-stage closeout (`--stage full|phase-branch|post-merge`).
- **V33-08 (cited, T33-09 `9f14f89`, 2026-12-24):** `modes/sdd-workflower.yaml` PyYAML parse OK (`20` skills, `15` personas, `sdd-rules.md`, `0` retired hits); `install.sh` (`bash -n` OK, `--system-site-packages`) and `install.ps1` (`0` `pyExe` refs, `-Clean` parity) verified.
- **V33-09 (cited, T33-10 `90b7bdc`, 2026-12-24):** `AGENTS.md`, `skills/AGENTS.md`, `README.md` (`1.26.0` preserved), `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` (`SPEC-176`–`SPEC-181` `Implemented`) synced with `0` dangling active refs.
- **V33-10 (cited, T33-11 `a4fc755`, 2026-12-24):** `./scripts/ci-test.sh all` exit `0` (`20/20`, `15/15`, `21/21`, `11/11`); `./scripts/ci-lint.sh` exit `0` (`phase-33/plan.md` `158/1000`, `phase-33/tasks.md` `595/1000`, `git-workflows/SKILL.md` `317/500`).
- **V33-11 (cited, T33-11 `a4fc755`, 2026-12-24):** `install.sh --dry-run` lists `20/15/1` (skills/personas/rule file); seeded `install.sh --clean --dry-run` flags `7/7` retired artifacts with replacement hints.
- **V33-12 (re-run, T33-11 `a4fc755` / T33-12, 2026-12-24):** `wc -l specs/phases/phase-33/plan.md specs/phases/phase-33/tasks.md` returned `158` and `597` (both `<= 1000`); `git diff --name-status 65811f3 -- specs/phases/phase-01..phase-32 phase-file-examples` empty; `RSK-P33-01`–`RSK-P33-06` transitioned to `🟢 Mitigated` in `specs/risk-register.md` (`0` open `🔴` risk data rows).

### V33-13 to V33-15 — Release Gates (3/3 Passed — `T33-14`, 2026-12-24)

- **V33-13 (re-run, T33-14, 2026-12-24):** `cat VERSION` returned `1.27.0`; `grep -h "  version:" skills/*/SKILL.md | sort | uniq -c` returned `20   version: "1.27.0"` (plus 1 unrelated inline example `search:  version: "1.8"` in `skills/release-prepare/SKILL.md:292`).
- **V33-14 (re-run, T33-14, 2026-12-24):** `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.`; `grep -c "\[v1.27.0\]" CHANGELOG.md` returned `1`.
- **V33-15 (re-run, T33-14, 2026-12-24):** Release PR #21 rebase-merged into `main` at `fadf4b0`; `git tag -l v1.27.0` returned `v1.27.0`; non-draft GitHub release published at `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.27.0`; `specs/phases/phase-33/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`) and 7-section `specs/phases/phase-33/notes.md` created.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance, Rules & Constitution | V33-01, V33-02 | pre-tag | 2 | 0 |
| B — Unified `git-workflows`, Deprecations & `task-merge` | V33-03, V33-04, V33-05 | pre-tag | 3 | 0 |
| C — Multi-Branch SDD, Two-Stage Rotation, Mode & Installers | V33-06, V33-07, V33-08 | pre-tag | 3 | 0 |
| D — Docs & Scoped `AGENTS.md` Sync | V33-09 | pre-tag | 1 | 0 |
| E — Validation & Audit | V33-10, V33-11, V33-12 | pre-tag | 3 | 0 |
| F — Release `v1.27.0` | V33-13, V33-14, V33-15 | release | 3 | 0 |
| **Total** | **15** | — | **15** | **0** |
