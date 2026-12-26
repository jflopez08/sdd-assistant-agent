# Validation — sdd-assistant-agent

**Phase:** 40 — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment

**Status:** 🔵 Active — 12 of 16 gates passed (12 pre-tag passed, 1 pre-tag pending, 3 release pending)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-40/validation.md` and is never moved on phase rotation. At Phase 40 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-39/validation.md`](../phase-39/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 40
(`sdd-assistant` Issue Remediation `#86`–`#94`, DRY Rule Scoping, Release Portability &
Ownership Alignment; Release `v1.34.0`). Every gate `V40-01` through `V40-16` maps directly to
an `EC-40-*` exit criterion in [`specs/phases/phase-40/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `4060c17` (`VERSION` `1.33.0`, planned on `2026-12-25`).

**Two marking points:**
- **Pre-tag gates (`V40-01` to `V40-13`):** marked `✅ PASS` by `T40-13` after each evidence
  command has run; the annotated tag `v1.34.0` may be created only after all 13 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V40-14` to `V40-16`):** marked `✅ PASS` by `T40-14` after release
  publication and freeze-in-place closeout via `chore/phase-40-closeout`.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 40 Gate Tables

### Pre-tag Gates (V40-01 to V40-13)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V40-01 | `DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, and `SPEC-225`–`SPEC-232` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#86`–`#94` baseline verified | `grep -c "^## DEC-P40-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P40-" specs/risk-register.md` (`5`); `grep -cE "^\| SPEC-2(2[5-9]\|3[0-2]) " specs/spec-index.md` (`8`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-25) | T40-01 | EC-40-A1 |
| V40-02 | `specs/constitution.md` amended to `v1.25` (with `D-21` approval) and `specs/requirements.md` updated for `#87`–`#93` architectural alignments | `grep -q "1.25" specs/constitution.md && grep -q "set -uo pipefail" specs/constitution.md && grep -q "baseRefName" specs/constitution.md specs/requirements.md && grep -q "allow-list" specs/constitution.md` | ✅ PASS (2026-12-25) | T40-02 | EC-40-A2 |
| V40-03 | `rules/sdd-rules.md` retains all `95` rules in `- (Letter-##)` prefix format with all 18 source-repo rules under `## Skills-Repository Rules (Conditional)`, `S-15` aggregator exception + PowerShell parity (`#91`), and canonical 5-step `D-22` (`#89`) | `test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95 && awk '/^## Skills-Repository Rules/{exit} {print}' rules/sdd-rules.md \| ! grep -qE 'docs/ARCHITECTURE\.md\|\.github/workflows/\|scripts/' && grep -q 'set -uo pipefail' rules/sdd-rules.md && grep -q 'baseRefName' rules/sdd-rules.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-03 | EC-40-B1 |
| V40-04 | `modes/sdd-assistant.yaml` records Stage 3 parent `[x]` `C-20` exception (`#93`), simplifies all 6 `sdd-spec-validator` spawns (`#90`), and aligns Stage 1 release validation (`#87`/`#88`); `ci-validate-personas.sh` passes | `grep -q 'parent inline exception for Stage 3' modes/sdd-assistant.yaml && ! grep -q 'line_counts: {"plan.md"' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-04 | EC-40-B2 |
| V40-05 | `sdd-spec-validator.md` includes `execute` with OS-aware read-only allow-list (`#90`), and `release-changelog-validator.md` validates both `RELEASE_NOTES.md` and `CHANGELOG.md` without `"training knowledge"` fallback (`#88`) | `grep -q '^  - execute$' agent_personas/sdd-spec-validator.md && grep -q 'Select-String' agent_personas/sdd-spec-validator.md && ! grep -qi 'training knowledge' agent_personas/release-changelog-validator.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-05 | EC-40-C1 |
| V40-06 | `task-implementer.md` documents Stage 1 `update_task_checkbox` unset (`#93`), and `task-reviewer.md` + `release-preflight-checker.md` point DRYly to `D-22` (`#89`); `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) | `grep -q 'Stage 3' agent_personas/task-implementer.md && grep -q 'D-22' agent_personas/task-reviewer.md agent_personas/release-preflight-checker.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-06 | EC-40-C2 |
| V40-07 | `git-workflows`, `gh-cli-workflows`, `task-merge`, and `task-review` remediated for `#86`, `#89`, `#92`, `#93`, and `#94` | `! grep -rn 'rules/sdd-rules\.md' skills/ --exclude='AGENTS.md' \| grep -v 'rules-sdd-assistant' && ! grep -q 'Use \`--force\` only when' skills/task-merge/references/merge-strategies.md && grep -q 'Gate 5' skills/task-merge/references/merge-strategies.md skills/task-merge/evals/evals.json && grep -q 'chore/phase-<NN>-closeout' skills/git-workflows/references/branching.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-07 | EC-40-D1 |
| V40-08 | `release-prepare`, `release-publish`, and `scripts/cleanup.sh` remediated for `#87` (Stage 1 single-owner `CHANGELOG.md`, `release-publish` verify+cleanup, idempotent `cleanup.sh`) and `#88` (portable `changelog-format.md`, DRY Optional Scripts & Fallbacks table, `S-04` semver fix) | `bash -n scripts/cleanup.sh && ./scripts/cleanup.sh --dry-run && ! grep -q 'All notable changes to the SDD Workflow Skills' skills/release-prepare/references/changelog-format.md && grep -q 'Remove-Item' skills/release-publish/SKILL.md && ! grep -q 'strip the patch segment' skills/release-prepare/SKILL.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-08 | EC-40-D2 |
| V40-09 | `sdd-status/SKILL.md` (`#90`), `sdd-tasks/SKILL.md` (`#93`), and `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` (`#91` `set -euo pipefail`) updated and verified | `for s in clean_branches.sh setup_hooks.sh validate_commit.sh; do grep -q '^set -euo pipefail$' "skills/git-workflows/scripts/${s}"; done && bash skills/git-workflows/scripts/test_clean_branches.sh && bash skills/git-workflows/scripts/test_validate_commit.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T40-09 | EC-40-D3 |
| V40-10 | `scripts/ci-lint.sh` Pass 5 blocks unguarded `rules/sdd-rules.md` paths (`#92`), and `scripts/ci-test.sh` executes `test_clean_branches.sh` (`#91`) | `bash -n scripts/ci-lint.sh scripts/ci-test.sh && grep -q 'rules/sdd-rules' scripts/ci-lint.sh && grep -q 'test_clean_branches.sh' scripts/ci-test.sh && ./scripts/ci-lint.sh && ./scripts/ci-test.sh all` | ✅ PASS (2026-12-25) | T40-10 | EC-40-D4 |
| V40-11 | All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` `Implemented`) synchronized | `grep -q 'test_clean_branches.sh' scripts/AGENTS.md docs/ARCHITECTURE.md && grep -q 'allow-list' agent_personas/AGENTS.md && test "$(grep -cE '^\| SPEC-2(2[5-9]\|3[0-2]) .*Implemented' specs/spec-index.md)" -eq 8` | ✅ PASS (2026-12-25) | T40-11 | EC-40-E1 |
| V40-12 | Full CI suite passes (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), all 9 GitHub issues (`#86`–`#94`) closed citing resolving commit SHAs (`0` open, `0` `in-progress`), and DRY/portability/OS-awareness audit passes | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `gh issue list --state open` shows `0` open in `#86`–`#94`; `0` `in-progress` | ✅ PASS (2026-12-25) | T40-12 | EC-40-E2 |
| V40-13 | Phase 40 `plan.md` & `tasks.md` `<= 1,000` lines; all 23 `SKILL.md <= 500` lines; frozen `phase-01`..`phase-39` unmodified vs `4060c17`; zero open `🔴` risks | `wc -l specs/phases/phase-40/plan.md specs/phases/phase-40/tasks.md` (both `<= 1000`); `git diff --name-status 4060c17 -- specs/phases/phase-01 specs/phases/phase-39` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T40-12, T40-13 | EC-40-E3 |

### Release Gates (V40-14 to V40-16)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V40-14 | `VERSION` is `1.34.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.34.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.34.0"`) | ⬜ PENDING | T40-13, T40-14 | EC-40-F1 |
| V40-15 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.34.0]`, and `./scripts/release.sh --dry-run 1.34.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.34.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.34.0` | ⬜ PENDING | T40-13, T40-14 | EC-40-F2 |
| V40-16 | Release PR passes all GitHub Actions checks (incl. hardened `ci-lint.sh` Pass 5); tag `v1.34.0` & GitHub Release published; Phase 40 frozen in place with 7-section `specs/phases/phase-40/notes.md` via `chore/phase-40-closeout` | `git tag -l v1.34.0`; `gh release view v1.34.0`; `test -s specs/phases/phase-40/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-40/plan.md specs/phases/phase-40/tasks.md specs/phases/phase-40/validation.md` | ⬜ PENDING | T40-14 | EC-40-F3 |

---

## Evidence Section

<!-- Populated by T40-13 (pre-tag gates V40-01..V40-13) and T40-14 (release gates V40-14..V40-16).
     Label every entry as either "re-run" or "cited". -->

_Pending execution of Phase 40 tasks (`T40-01`–`T40-14`)._

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V40-01, V40-02 | pre-tag | 2 | 0 |
| B — Rules & Mode Remediation | V40-03, V40-04 | pre-tag | 2 | 0 |
| C — Agent Personas Remediation | V40-05, V40-06 | pre-tag | 2 | 0 |
| D — Skills, Bundled Scripts & CI Guards | V40-07, V40-08, V40-09, V40-10 | pre-tag | 4 | 0 |
| E — Governance Sync & Full Validation | V40-11, V40-12, V40-13 | pre-tag | 2 | 1 |
| F — Release `v1.34.0` & Freeze-in-Place Closeout | V40-14, V40-15, V40-16 | release | 0 | 3 |
| **Total** | **16** | — | **12** | **4** |
