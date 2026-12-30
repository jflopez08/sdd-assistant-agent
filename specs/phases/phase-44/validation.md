# Validation — sdd-assistant-agent

**Phase:** 44 — End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`)

**Status:** 🔵 Active — 11 of 15 gates passed (1 pre-tag pending, 3 release pending)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-44/validation.md` and is never moved on phase rotation. At Phase 44 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-43/validation.md`](../phase-43/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 44
(End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability `#138`–`#143`,
`#146`–`#152`; Release `v1.38.0`). Every gate `V44-01` through `V44-15` maps directly to an
`EC-44-*` exit criterion in [`specs/phases/phase-44/plan.md`](plan.md) and owning task(s) in
[`specs/phases/phase-44/tasks.md`](tasks.md).

**Baseline ref:** Planning baseline commit `164a32eb300988b278148b479ffab35f5b2c185d` (`164a32e`,
`VERSION` `1.37.0`, planned on `2026-12-29`).

**Two marking points:**
- **Pre-tag gates (`V44-01` to `V44-12`):** marked `✅ PASS` by `T44-13` after each evidence
  command has run; the annotated tag `v1.38.0` may be created only after all 12 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V44-13` to `V44-15`):** marked `✅ PASS` by `T44-14` after release
  publication and freeze-in-place closeout via `chore/phase-44-closeout`.

**Evidence labelling:** Each gate entry below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 44 Gate Tables

### Pre-tag Gates (V44-01 to V44-12)

| Gate | Description | Evidence command | Status | Owner | EC |
|---|---|---|---|---|---|
| V44-01 | `DEC-P44-01`–`DEC-P44-06`, `RSK-P44-01`–`RSK-P44-05`, and `SPEC-254`–`SPEC-260` recorded with zero historical deletions; `specs/plan.md`, label baseline & 13 open issues (`#138`–`#143`, `#146`–`#152`) verified | `grep -c "^## DEC-P44-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P44-" specs/risk-register.md` (`5`); `grep -cE '^\| SPEC-2(5[4-9]\|60) ' specs/spec-index.md` (`7`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-29) | T44-01 | EC-44-A1 |
| V44-02 | `gh-workflows-runner.md`, `sdd-phase-planner.md`, and `task-reviewer.md` updated (`#138`*, `#140`*, `#142`*, `#150`*, `#152`*) preserving read-only/JSON contracts; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) | `grep -q 'milestone' agent_personas/gh-workflows-runner.md && grep -q 'updatedAt' agent_personas/gh-workflows-runner.md && grep -q 'Insert-Task' agent_personas/sdd-phase-planner.md && grep -q 'closing keyword' agent_personas/task-reviewer.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-02 | EC-44-A2 |
| V44-03 | Stdlib-only `skills/gh-cli-workflows/scripts/issue_triage_summary.py` implemented (`#147`*) and passes offline fixture tests in `test_gh_scripts.sh` + `ci-test.sh` syntax | `python3 -m py_compile skills/gh-cli-workflows/scripts/issue_triage_summary.py && bash skills/gh-cli-workflows/scripts/test_gh_scripts.sh && ./scripts/ci-test.sh syntax && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-03 | EC-44-B1 |
| V44-04 | `skills/gh-cli-workflows/` unified DRYly (`#138`*–`#143`*, `#147`, `#148`*, `#149`*) with Bash/PowerShell parity, `SKILL.md <= 500L` & `validate-skill.sh` PASS | `test "$(wc -l < skills/gh-cli-workflows/SKILL.md)" -le 500 && grep -q 'issue_triage_summary.py' skills/gh-cli-workflows/SKILL.md && grep -q 'status:in-review' skills/gh-cli-workflows/references/issues.md && grep -q '## Related Issues' skills/gh-cli-workflows/templates/pr-body.md && ./scripts/validate-skill.sh skills/gh-cli-workflows && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-04 | EC-44-B2 |
| V44-05 | `skills/git-workflows/` PR templates, closing-keyword/multi-task/`--base` rules & `--body-file` parity harmonized (`#141`) with `validate-skill.sh` PASS | `test "$(wc -l < skills/git-workflows/SKILL.md)" -le 500 && grep -q '## Related Issues' skills/git-workflows/templates/pr-body.md && grep -q '## Related Issues' skills/git-workflows/templates/pr-description.md && grep -q 'Refs #<N>' skills/git-workflows/references/pull-requests.md && ./scripts/validate-skill.sh skills/git-workflows && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-05 | EC-44-C1 |
| V44-06 | `skills/task-review/` closing-keyword/multi-task audit (`#152`, `#149`*) and `skills/task-merge/` post-merge reconciliation (`#148`) pass `validate-skill.sh` | `grep -q ',body' skills/task-review/SKILL.md && grep -q 'Refs #<N>' skills/task-review/references/review-checklist.md && grep -q 'Linked Issues Reconciled' skills/task-merge/templates/final-report.md && for d in task-review task-merge; do ./scripts/validate-skill.sh "skills/${d}"; done && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-06 | EC-44-C2 |
| V44-07 | `sdd-plan`, `sdd-tasks` (`Insert-Task`), `sdd-validation` (`V<NN>-<max+1>` + 6-col `VR-VAL-05`) & `sdd-governance` (`DEC-P<NN>-<XX>`) updated (`#138`*, `#139`, `#142`*, `#143`*) and pass `validate-skill.sh` | `for d in sdd-plan sdd-tasks sdd-validation sdd-governance; do ./scripts/validate-skill.sh "skills/${d}"; done && grep -q 'Insert-Task' skills/sdd-tasks/SKILL.md && grep -q 'max+1' skills/sdd-validation/references/gate-schema-and-evidence.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-07 | EC-44-D1 |
| V44-08 | `sdd-status` (`--with-issues`), `sdd-rotate-phase` (closeout audit + carryover pointer) & `release-prepare` (`D-25` Step 2) updated (`#149`*, `#150`*, `#151`*) and pass `validate-skill.sh` | `for d in sdd-status sdd-rotate-phase release-prepare; do ./scripts/validate-skill.sh "skills/${d}"; done && grep -q '\--with-issues' skills/sdd-status/SKILL.md && grep -q 'D-25' skills/release-prepare/SKILL.md && grep -q 'Resolved Issues' skills/sdd-rotate-phase/templates/phase-notes.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-08 | EC-44-D2 |
| V44-09 | `modes/sdd-assistant.yaml` updated for `#138`, `#140` (+ `whenToUse` issue-create/label/assign triggers), `#142`, `#143`, `#149`, `#150`, `#151` and passes `ci-validate-personas.sh` & `ci-lint.sh` Pass 5 | `grep -q 'create a GitHub issue' modes/sdd-assistant.yaml && grep -q 'label and assign issue' modes/sdd-assistant.yaml && grep -q 'DEC-P<NN>-<XX>' modes/sdd-assistant.yaml && grep -q '\--with-issues' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-09 | EC-44-E1 |
| V44-10 | All 5 `evals/evals.json` files updated (`#146`) and `scripts/ci-test.sh` validates all `skills/*/evals/*.json` files cleanly | `for f in skills/{gh-cli-workflows,git-workflows,sdd-plan,sdd-tasks,sdd-governance}/evals/evals.json; do python3 -m json.tool "$f" >/dev/null; done && ./scripts/ci-test.sh all && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-10 | EC-44-E2 |
| V44-11 | All required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized; `SPEC-254`–`SPEC-260` `7/7 Implemented` | `test "$(grep -cE '^\| SPEC-2(5[4-9]\|60) .*Implemented' specs/spec-index.md)" -eq 7 && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T44-11 | EC-44-E3 |
| V44-12 | Full CI (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) green; `13/13` issues (`#138`–`#143`, `#146`–`#152`) closed citing SHAs (`0` active status/`in-progress`); `phase-44/{plan,tasks}.md <= 1,000L`, `23/23` `SKILL.md <= 500L`, frozen `phase-01`–`phase-43` unmodified vs `164a32e`, `0` open `🔴` risks | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `wc -l specs/phases/phase-44/plan.md specs/phases/phase-44/tasks.md` (`<= 1000`); `git diff --name-status 164a32e -- specs/phases/ ':!specs/phases/phase-44' ':!specs/phases/README.md'` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T44-12, T44-13 | EC-44-E4 |

### Release Gates (V44-13 to V44-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|---|---|---|---|---|---|
| V44-13 | `VERSION` is `1.38.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.38.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.38.0"`) | ⬜ PENDING | T44-13, T44-14 | EC-44-F1 |
| V44-14 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.38.0]`, and `./scripts/release.sh --dry-run 1.38.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`; `grep -c "\[v1.38.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.38.0` | ⬜ PENDING | T44-13, T44-14 | EC-44-F2 |
| V44-15 | Release PR passes all GitHub Actions checks; tag `v1.38.0` & GitHub Release published; Phase 44 frozen in place with 7-section `specs/phases/phase-44/notes.md` via `chore/phase-44-closeout` | `git tag -l v1.38.0`; `gh release view v1.38.0`; `test -s specs/phases/phase-44/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-44/plan.md specs/phases/phase-44/tasks.md specs/phases/phase-44/validation.md` | ⬜ PENDING | T44-14 | EC-44-F3 |

---

## Evidence Section

<!-- Populated by T44-13 (pre-tag gates V44-01..V44-12) and T44-14 (release gates V44-13..V44-15).
     Label every entry as either "re-run" or "cited" with an ISO date (date +%Y-%m-%d). -->

### V44-01 to V44-12 — Pre-tag Gates (Pending `T44-13`)

_Pending execution._

### V44-13 to V44-15 — Release Gates (Pending `T44-14`)

_Pending execution._

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|---|---|---|---|---|
| A — Governance Baseline & Agent Personas | V44-01, V44-02 | pre-tag | 2 | 0 |
| B — `gh-cli-workflows` Core, Templates & Helper | V44-03, V44-04 | pre-tag | 2 | 0 |
| C — Git PR Traceability, Review & Merge | V44-05, V44-06 | pre-tag | 2 | 0 |
| D — SDD Lifecycle Skills | V44-07, V44-08 | pre-tag | 2 | 0 |
| E — Mode Orchestration, Evals/CI & Full Validation | V44-09, V44-10, V44-11, V44-12 | pre-tag | 3 | 1 |
| F — Release `v1.38.0` & Freeze-in-Place Closeout | V44-13, V44-14, V44-15 | release | 0 | 3 |
| **Total** | **15** | — | **11** | **4** |
