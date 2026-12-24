# Validation — sdd-workflower-agent

**Phase:** 32 — 8-Skill SDD Lifecycle, Permanent `specs/phases/phase-##/` Layout, Spec Personas & Release 1.26.0

**Status:** 🔒 Frozen — 17 of 17 gates passed (14 pre-tag, 3 release)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-32/validation.md` and is never moved on phase rotation. At Phase 32 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-31/validation.md`](../phase-31/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 32 (8-Skill
SDD Lifecycle, Permanent `specs/phases/phase-##/` Layout, Spec Personas & Release `v1.26.0`).
Every gate `V32-01` through `V32-17` maps directly to an `EC-32-*` exit criterion in
[`specs/phases/phase-32/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `98d71a426ba0949f4fc8baa5aa9d69b0689ecffa` (`98d71a4`,
`VERSION` `1.25.0`, planned on `2026-12-23`).

**Two marking points:**
- **Pre-tag gates (`V32-01` to `V32-14`):** marked `✅ PASS` by `T32-16` after each evidence
  command has run; the annotated tag `v1.26.0` may be created only after all 14 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V32-15` to `V32-17`):** marked `✅ PASS` by `T32-18` after release
  publication and freeze-in-place closeout.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 32 Gate Tables

### Pre-tag Gates (V32-01 to V32-14)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V32-01 | `DEC-P32-01`–`DEC-P32-06`, `RSK-P32-*`, and `SPEC-169`–`SPEC-175` recorded | `grep -c "^## DEC-P32-" specs/decisions.md` (`6`); `grep -c "^| RSK-P32-" specs/risk-register.md` (`6`); `grep -cE "^\| SPEC-(169\|17[0-5]) " specs/spec-index.md` (`7`) | ✅ PASS (2026-12-23) | T32-01 | EC-32-A1 |
| V32-02 | All 16 agent personas pass `scripts/ci-validate-personas.sh` (parity, schema, skill-group) | `./scripts/ci-validate-personas.sh` exits 0 with 16/16 pass | ✅ PASS (2026-12-23) | T32-02 | EC-32-A2 |
| V32-03 | `sdd-constitution` and `sdd-requirements` pass `scripts/validate-skill.sh` (Checks 1–10) | `./scripts/validate-skill.sh skills/sdd-constitution && ./scripts/validate-skill.sh skills/sdd-requirements` | ✅ PASS (2026-12-23) | T32-03, T32-04 | EC-32-B1 |
| V32-04 | `sdd-plan` and `sdd-tasks` pass `validate-skill.sh` and enforce `phase-file-examples/` format + ≤ 1,000-line ceiling | `./scripts/validate-skill.sh skills/sdd-plan && ./scripts/validate-skill.sh skills/sdd-tasks` | ✅ PASS (2026-12-23) | T32-05, T32-06 | EC-32-B2 |
| V32-05 | `sdd-validation` and `sdd-governance` pass `scripts/validate-skill.sh` (Checks 1–10) | `./scripts/validate-skill.sh skills/sdd-validation && ./scripts/validate-skill.sh skills/sdd-governance` | ✅ PASS (2026-12-23) | T32-07, T32-08 | EC-32-B3 |
| V32-06 | `sdd-status` consolidates `sdd-validate` (read-only default, 5-core cross-doc checks, ≤ 1,000-line audit, refreshed evals) | `./scripts/validate-skill.sh skills/sdd-status` | ✅ PASS (2026-12-23) | T32-09 | EC-32-C1 |
| V32-07 | `sdd-rotate-phase` implements freeze-in-place rotation + 7-section `notes.md` (obsolete trimming guide removed) | `./scripts/validate-skill.sh skills/sdd-rotate-phase && test ! -f skills/sdd-rotate-phase/references/plan-md-trimming-guide.md` | ✅ PASS (2026-12-23) | T32-10 | EC-32-C2 |
| V32-08 | 4 deprecated skills removed (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`); skill count equals 22 | `find skills -maxdepth 2 -name SKILL.md \| wc -l` (`22`) and `./scripts/ci-validate.sh` exits 0 | ✅ PASS (2026-12-23) | T32-11 | EC-32-C3 |
| V32-09 | `task-implement`, `task-verify`, `task-commit`, `task-merge` support 3-step `specs/phases/phase-##/` resolution and pass `validate-skill.sh` | `for s in task-implement task-verify task-commit task-merge; do ./scripts/validate-skill.sh "skills/$s"; done` | ✅ PASS (2026-12-23) | T32-12 | EC-32-D1 |
| V32-10 | `modes/sdd-workflower.yaml` parses cleanly (venv PyYAML) and has 0 references to deprecated skills | Venv YAML parse + `grep -cE "sdd-docs\|sdd-plan-next-phase\|sdd-populate-tasks\|sdd-validate" modes/sdd-workflower.yaml` (`0`) | ✅ PASS (2026-12-23) | T32-13 | EC-32-D2 |
| V32-11 | CI ≤ 1,000-line phase-spec check passes; root `specs/tasks.md` & `specs/validation.md` retired; `constitution.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md` synced | `./scripts/ci-lint.sh && test ! -f specs/tasks.md && test ! -f specs/validation.md` | ✅ PASS (2026-12-23) | T32-14 | EC-32-D3 |
| V32-12 | Full CI suite passes with zero errors | `./scripts/ci-test.sh all && ./scripts/ci-lint.sh` exits 0 | ✅ PASS (2026-12-23) | T32-15 | EC-32-E1 |
| V32-13 | Installer dry run lists 22 skills and 16 personas; `--clean` handles the 4 retired skills | `HOME=$(mktemp -d) bash install.sh --dry-run` (22 skills, 16 personas) | ✅ PASS (2026-12-23) | T32-15 | EC-32-E2 |
| V32-14 | Phase 32 `plan.md` and `tasks.md` are `<= 1000` lines; `phase-01`..`phase-31` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-32/plan.md specs/phases/phase-32/tasks.md` (both `<= 1000`); `git diff --name-status 98d71a4 -- specs/phases/phase-01 specs/phases/phase-31 phase-file-examples` (empty) | ✅ PASS (2026-12-23) | T32-15, T32-16 | EC-32-E3 |

### Release Gates (V32-15 to V32-17)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V32-15 | `VERSION` is `1.26.0` and all 22 `skills/*/SKILL.md` `metadata.version` values equal `"1.26.0"` | `cat VERSION`; `grep -h "  version:" skills/*/SKILL.md \| sort \| uniq -c` (`22   version: "1.26.0"`) | ✅ PASS (2026-12-23) | T32-17, T32-18 | EC-32-F1 |
| V32-16 | Release notes validate cleanly and `CHANGELOG.md` contains `[v1.26.0]` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.26.0\]" CHANGELOG.md` (`1`) | ✅ PASS (2026-12-23) | T32-17, T32-18 | EC-32-F2 |
| V32-17 | Tag `v1.26.0` and GitHub release published; Phase 32 frozen in place with 7-section `specs/phases/phase-32/notes.md` | `git tag -l v1.26.0`; `test -s specs/phases/phase-32/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-32/plan.md specs/phases/phase-32/tasks.md specs/phases/phase-32/validation.md` | ✅ PASS (2026-12-23) | T32-18 | EC-32-F3 |

---

## Evidence Section

<!-- Populated by T32-16 (pre-tag gates V32-01..V32-14) and T32-18 (release gates V32-15..V32-17).
     Label every entry as either "re-run" or "cited". -->

### V32-01 to V32-14 — Pre-tag Gates (14/14 Passed — `T32-16`, 2026-12-23)

- **V32-01 (cited, T32-01, 2026-12-23):** `DEC-P32-01`–`DEC-P32-06` (`6`), `RSK-P32-01`–`RSK-P32-06` (`6`), and `SPEC-169`–`SPEC-175` (`7`) verified with zero historical deletions.
- **V32-02 (cited, T32-02, 2026-12-23):** `./scripts/ci-validate-personas.sh` exited 0 (Parity PASS, Schema 16/16, Skill-group 16/16, 0 errors/warnings); `agent_personas/AGENTS.md` matches 16/16.
- **V32-03 (cited, T32-03/T32-04, 2026-12-23):** `validate-skill.sh` passed Checks 1–10 on `sdd-constitution` (193L) and `sdd-requirements` (209L).
- **V32-04 (cited, T32-05/T32-06, 2026-12-23):** `validate-skill.sh` passed Checks 1–10 on `sdd-plan` (251L) and `sdd-tasks` (241L); both enforce `phase-file-examples/` format and `<= 1,000`-line cap.
- **V32-05 (cited, T32-07/T32-08, 2026-12-23):** `validate-skill.sh` passed Checks 1–10 on `sdd-validation` (243L) and `sdd-governance` (230L).
- **V32-06 (cited, T32-09, 2026-12-23):** `validate-skill.sh skills/sdd-status` PASS (`SKILL.md` 277L, read-only default + `<= 1,000`-line check + 74 links OK + 7 subagent-free evals).
- **V32-07 (cited, T32-10, 2026-12-23):** `validate-skill.sh skills/sdd-rotate-phase` PASS (`SKILL.md` 282L, freeze-in-place + 7-section `phase-notes.md`, `plan-md-trimming-guide.md` deleted, 7 evals).
- **V32-08 (cited, T32-11, 2026-12-23):** Deleted 4 legacy skill dirs (63 files); `find skills -maxdepth 2 -name SKILL.md | wc -l` = `22`; `./scripts/ci-validate.sh` exit 0 (22/22 YAML & Structure PASS).
- **V32-09 (cited, T32-12, 2026-12-23):** `validate-skill.sh` 4/4 PASS on `task-implement`, `task-verify`, `task-commit`, `task-merge`; 3-step phase resolution added and `task-verify`/`task-implement` evals refreshed.
- **V32-10 (cited, T32-13, 2026-12-23):** `modes/sdd-workflower.yaml` parsed via `--system-site-packages` venv PyYAML (8/8 skills, 16/16 personas, `0` deprecated skill refs); `install.sh` / `install.ps1` `--clean` updated for 4 retired skills (`bash -n install.sh` OK).
- **V32-11 (cited, T32-14, 2026-12-23):** `scripts/ci-lint.sh` Pass 3 added (22/22 skills; `plan.md` 162/1000, `tasks.md` 656/1000; synthetic 1001L FAIL verified); root stubs absent; `constitution.md` v1.17, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` synced.
- **V32-12 (re-run, T32-15, 2026-12-23):** `./scripts/ci-test.sh all` exit 0 (22/22 skills, 16/16 personas, 21/21 unit tests, 11/11 syntax); `./scripts/ci-lint.sh` exit 0 (22/22 skills, 2/2 phase specs).
- **V32-13 (re-run, T32-15, 2026-12-23):** `install.sh --dry-run` lists 22 skills, 16 personas, 4 rules; `install.sh --clean --dry-run` flags all 4 retired skills with replacement hints.
- **V32-14 (re-run, T32-15/T32-16, 2026-12-23):** `specs/phases/phase-32/plan.md` (`162L`) and `tasks.md` (`658L`) both `<= 1000`; `git diff --name-status 98d71a4 -- specs/phases/phase-01..phase-31 phase-file-examples` empty; `RSK-P32-01`–`RSK-P32-06` marked `🟢 Mitigated` (0 open `🔴` risks).

### V32-15 to V32-17 — Release Gates (3/3 Passed — `T32-18`, 2026-12-23)

- **V32-15 (cited/re-run, T32-17/T32-18, 2026-12-23):** `VERSION` is `1.26.0`; all 22 `skills/*/SKILL.md` `metadata.version` lines equal `"1.26.0"`; `DRY_RUN=true ./scripts/release.sh 1.26.0` exit 0.
- **V32-16 (cited/re-run, T32-17/T32-18, 2026-12-23):** `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` exit 0; `CHANGELOG.md` contains `[v1.26.0]` (`1`).
- **V32-17 (re-run, T32-18, 2026-12-23):** PR #18 rebased and merged to `main`; annotated tag `v1.26.0` pushed and non-draft GitHub release published at `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.26.0`; `specs/phases/phase-32/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-32/notes.md` created.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Personas | V32-01, V32-02 | pre-tag | 2 | 0 |
| B — Core & Governance Skills | V32-03, V32-04, V32-05 | pre-tag | 3 | 0 |
| C — Status, Rotate & Deprecation | V32-06, V32-07, V32-08 | pre-tag | 3 | 0 |
| D — Task Skills, Mode, CI & Docs | V32-09, V32-10, V32-11 | pre-tag | 3 | 0 |
| E — Validation & Audit | V32-12, V32-13, V32-14 | pre-tag | 3 | 0 |
| F — Release `v1.26.0` | V32-15, V32-16, V32-17 | release | 3 | 0 |
| **Total** | **17** | — | **17** | **0** |
