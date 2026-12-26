# Validation — sdd-assistant-agent

**Phase:** 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability

**Status:** 🔵 Active — 11 of 15 gates passed (11 of 12 pre-tag passed, 0 of 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-38/validation.md` and is never moved on phase rotation. At Phase 38 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-37/validation.md`](../phase-37/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 38
(`sdd-assistant` Issue Remediation `#55`–`#70`, DRY Consolidation & Post-Install Portability;
Release `v1.32.0`). Every gate `V38-01` through `V38-15` maps directly to an `EC-38-*` exit
criterion in [`specs/phases/phase-38/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `6c09798` (`VERSION` `1.31.0`, planned on `2026-12-25`).

**Two marking points:**
- **Pre-tag gates (`V38-01` to `V38-12`):** marked `✅ PASS` by `T38-12` after each evidence
  command has run; the annotated tag `v1.32.0` may be created only after all 12 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V38-13` to `V38-15`):** marked `✅ PASS` by `T38-13` after release
  publication and freeze-in-place closeout via `chore/phase-38-closeout`.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 38 Gate Tables

### Pre-tag Gates (V38-01 to V38-12)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V38-01 | `DEC-P38-01`–`DEC-P38-06` (incl. `#55` residual ADR), `RSK-P38-01`–`RSK-P38-05`, and `SPEC-210`–`SPEC-216` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#55`–`#70` baseline verified | `grep -c "^## DEC-P38-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P38-" specs/risk-register.md` (`5`); `grep -cE "^\| SPEC-21[0-6] " specs/spec-index.md` (`7`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-25) | T38-01 | EC-38-A1 |
| V38-02 | `specs/constitution.md` amended to v1.23 and `specs/requirements.md` updated (portability invariant, 4-state `D-25` Step 4, `chore/phase-<NN>-closeout`, universal active-phase line cap, removed `phase-file-examples/` refs) | `grep -q "1.23" specs/constitution.md && grep -q "chore/phase-<NN>-closeout" specs/constitution.md && grep -q "portability" specs/constitution.md specs/requirements.md && ! grep -q "phase-file-examples" specs/constitution.md` | ✅ PASS (2026-12-25) | T38-02 | EC-38-A2 |
| V38-03 | `rules/sdd-rules.md` retains all `95` rules in `- (Letter-##)` prefix format with updated `C-14`, `S-25`/`D-23`, `D-24` (Option 1), `D-25` Step 4 (4-state), and zero repo-only leaks (Portability #2) | `test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95 && ! grep -qE 'create_pull_request\|Phase 32\+\|DEC-P\|specs/constitution\.md.*§' rules/sdd-rules.md && grep -q 'chore/phase-<NN>-closeout' rules/sdd-rules.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T38-03 | EC-38-B1 |
| V38-04 | `modes/sdd-assistant.yaml` DRYly consolidates delegation (`#55`, `#66`) & rule loading (`#56`, `#65`), uses count-free `D-25` (`#57`), 1-line `D-25 Step 4` pointer (`#58`), updated `C-14` summary (`#64`), inline-tagged 23-skill `AVAILABLE SKILLS` (`#70`), and Portability #1 | `! grep -nE '3-step\|specs/constitution\.md.*§\|§2\.6\|§7\.[56]' modes/sdd-assistant.yaml && test "$(grep -c 'ad-hoc/non-persona exploration' modes/sdd-assistant.yaml)" -eq 1 && test "$(grep -c 'overrides the generic' modes/sdd-assistant.yaml)" -eq 1 && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-25) | T38-04 | EC-38-C1 |
| V38-05 | Task Execution Workflow 3 & Example 3 run `git-workflows-runner` (with `commit_message`) before Gate 1, enforce Gate 1 → Gate 5 → `gh-workflows-runner` + conditional Gate 2 (`--no-pr`), and re-open gates on failure (`#62`, `#69`) | `grep -q 'commit_message' modes/sdd-assistant.yaml && grep -q 'omitted when \`--no-pr\`' modes/sdd-assistant.yaml && grep -q 're-opens that gate' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-25) | T38-05 | EC-38-C2 |
| V38-06 | Compact Shared Stage 0 + 1-line pointers cover non-task workflows (`#60`), `post-merge` uses `chore/phase-<NN>-closeout` (`#59`), and Release Pipeline + Example 4 follow the repo-agnostic two-phase flow with Gate 4 + Gate 5 (`#61`) | `grep -q 'Shared Stage 0' modes/sdd-assistant.yaml && grep -q 'chore/phase-<NN>-closeout' modes/sdd-assistant.yaml && grep -q 'release/v<X.Y.Z>' modes/sdd-assistant.yaml && ! grep -qE 'scripts/release\.sh\|DEC-P' modes/sdd-assistant.yaml` | ✅ PASS (2026-12-25) | T38-06 | EC-38-C3 |
| V38-07 | `agent_personas/` updated (`git-workflows-runner`, `task-implementer`, `release-preflight-checker`, `sdd-snapshot-agent`, `sdd-phase-planner`, `sdd-spec-validator`) resolving `#59`, `#61`, `#67`, `#68` & Portability #3; `ci-validate-personas.sh` passes | `grep -q 'commit_message' agent_personas/git-workflows-runner.md && grep -q '\.bob/rules-sdd-assistant/sdd-rules.md' agent_personas/task-implementer.md && ! grep -rnE 'go-qa\|python-qa\|rust-qa\|phase-file-examples\|DEC-P\|specs/constitution\.md.*§\|§7\.[56]' agent_personas/*.md && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-25) | T38-07 | EC-38-D1 |
| V38-08 | `skills/` updated (`git-workflows`, `sdd-rotate-phase`, `sdd-*`, `task-implement`, `task-verify`, `release-prepare`, `subagent-creator`) resolving `#57`, `#59`, `#63`, `#64` & Portability #4; all 23 skills pass validation | `! grep -rnE 'create_pull_request\|3-step\|Phase 32\+\|phase-file-examples\|specs/root-files-conventions\|DEC-P[0-9]' skills/*/SKILL.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T38-08 | EC-38-D2 |
| V38-09 | `scripts/ci-lint.sh` enforces Pass 5 post-install portability across all 4 installed asset classes and Pass 3 `<= 1,000`-line check on `NN >= 32` + any non-`🔒 Frozen` phase spec | `bash -n scripts/ci-lint.sh && grep -q 'Pass 5' scripts/ci-lint.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T38-09 | EC-38-D3 |
| V38-10 | All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` `Implemented`) synchronized | `! grep -q 'phase-file-examples' specs/AGENTS.md && grep -q 'Pass 5' AGENTS.md scripts/AGENTS.md docs/ARCHITECTURE.md && test "$(grep -cE '^\| SPEC-21[0-6] .*Implemented' specs/spec-index.md)" -eq 7` | ✅ PASS (2026-12-25) | T38-10 | EC-38-E1 |
| V38-11 | Full CI suite passes (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) and all 16 GitHub issues (`#55`–`#70`) are closed citing resolving commit SHAs (`0` open, `0` `in-progress`) | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `gh issue list --state open` shows `0` open in `#55`–`#70`; `0` `in-progress` | ✅ PASS (2026-12-25) | T38-11 | EC-38-E2 |
| V38-12 | Phase 38 `plan.md` & `tasks.md` `<= 1,000` lines; frozen `phase-01`..`phase-37` unmodified vs `6c09798`; zero open `🔴` risks | `wc -l specs/phases/phase-38/plan.md specs/phases/phase-38/tasks.md` (both `<= 1000`); `git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T38-11, T38-12 | EC-38-E3 |

### Release Gates (V38-13 to V38-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V38-13 | `VERSION` is `1.32.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.32.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.32.0"`) | ⬜ PENDING | T38-12, T38-13 | EC-38-F1 |
| V38-14 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.32.0]`, and `./scripts/release.sh --dry-run 1.32.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.32.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.32.0` | ⬜ PENDING | T38-12, T38-13 | EC-38-F2 |
| V38-15 | Release PR passes all GitHub Actions checks (incl. `ci-lint.sh` Pass 5); tag `v1.32.0` & GitHub release published; Phase 38 frozen in place with 7-section `specs/phases/phase-38/notes.md` via `chore/phase-38-closeout` | `git tag -l v1.32.0`; `gh release view v1.32.0`; `test -s specs/phases/phase-38/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-38/plan.md specs/phases/phase-38/tasks.md specs/phases/phase-38/validation.md` | ⬜ PENDING | T38-13 | EC-38-F3 |

---

## Evidence Section

<!-- Populated by T38-12 (pre-tag gates V38-01..V38-12) and T38-13 (release gates V38-13..V38-15).
     Label every entry as either "re-run" or "cited". -->

*Pending Phase 38 task execution.*

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V38-01, V38-02 | pre-tag | 2 | 0 |
| B — Rules Consolidation & Remediation | V38-03 | pre-tag | 1 | 0 |
| C — Mode DRY Consolidation, Gates, Branching & Release | V38-04, V38-05, V38-06 | pre-tag | 3 | 0 |
| D — Personas, Skills & CI Portability Enforcement | V38-07, V38-08, V38-09 | pre-tag | 3 | 0 |
| E — Governance Sync & Full Validation | V38-10, V38-11, V38-12 | pre-tag | 2 | 1 |
| F — Release `v1.32.0` & Freeze-in-Place Closeout | V38-13, V38-14, V38-15 | release | 0 | 3 |
| **Total** | **15** | — | **11** | **4** |
