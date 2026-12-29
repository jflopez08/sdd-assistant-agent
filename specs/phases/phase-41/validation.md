# Validation — sdd-assistant-agent

**Phase:** 41 — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment

**Status:** 🔒 Frozen — 17 of 17 gates passed (14 pre-tag passed, 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-41/validation.md` and is never moved on phase rotation. At Phase 41 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-40/validation.md`](../phase-40/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 41
(`sdd-assistant` Issue Remediation `#98`–`#110`, GitHub Issue-to-Plan Workflow & Runtime
Contract Alignment; Release `v1.35.0`). Every gate `V41-01` through `V41-17` maps directly to
an `EC-41-*` exit criterion in [`specs/phases/phase-41/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `d20fb5b` (`VERSION` `1.34.0`, planned on `2026-12-27`).

**Two marking points:**
- **Pre-tag gates (`V41-01` to `V41-14`):** marked `✅ PASS` by `T41-14` after each evidence
  command has run; the annotated tag `v1.35.0` may be created only after all 14 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V41-15` to `V41-17`):** marked `✅ PASS` by `T41-15` after release
  publication and freeze-in-place closeout via `chore/phase-41-closeout`.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 41 Gate Tables

### Pre-tag Gates (V41-01 to V41-14)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V41-01 | `DEC-P41-01`–`DEC-P41-07`, `RSK-P41-01`–`RSK-P41-06`, and `SPEC-233`–`SPEC-242` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#98`–`#110` open baseline verified | `grep -c "^## DEC-P41-" specs/decisions.md` (`7`); `grep -c "^\| RSK-P41-" specs/risk-register.md` (`6`); `grep -cE "^\| SPEC-2(3[3-9]\|4[0-2]) " specs/spec-index.md` (`10`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-29) | T41-01 | EC-41-A1 |
| V41-02 | `specs/constitution.md` amended to `v1.26` (with `D-21` approval) and `specs/requirements.md` updated for `#98`–`#110` and `gh-cli-workflows` issue-to-plan | `grep -q "1.26" specs/constitution.md && grep -q "50 always-on" specs/constitution.md && grep -q "diff_range" specs/constitution.md specs/requirements.md && grep -q "issue-remediation-plan" specs/requirements.md` | ✅ PASS (2026-12-29) | T41-02 | EC-41-A2 |
| V41-03 | `rules/sdd-rules.md` retains all `95` exact rule IDs (`50` always-on + `45` conditional with `S-20`–`S-24` relocated), `T-10` uses `Validation` block, and `D-03` references `D-22` | `test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95 && awk '/^## Skills-Repository Rules/{exit} {print}' rules/sdd-rules.md \| ! grep -qE '^- \(S-2[0-4]\) ' && grep -q "Validation block" rules/sdd-rules.md && ! grep -q '(default: \`main\`)' rules/sdd-rules.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-03 | EC-41-B1 |
| V41-04 | `modes/sdd-assistant.yaml` remediates `#98`–`#105`, `#107`–`#108` DRYly and adds the **GitHub Issue-to-Plan** workflow/option & triggers; `ci-validate-personas.sh` and `ci-lint.sh` pass | `! grep -nE 'default: (\`)?main(\`)?' modes/sdd-assistant.yaml && grep -q 'run_full_suite: true' modes/sdd-assistant.yaml && grep -q 'Gate Pre-Approval Handoff' modes/sdd-assistant.yaml && grep -q 'Headless Delegated Execution' modes/sdd-assistant.yaml && grep -q 'Issue-to-Plan' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-04 | EC-41-B2 |
| V41-05 | `sdd-spec-author.md`, `sdd-snapshot-agent.md`, and `gh-workflows-runner.md` updated for `#98`, `#99`, `#107`, and issue-reading planning support | `grep -q 'defer_root_edits' agent_personas/sdd-spec-author.md && ! grep -q 'CHANGELOG.md' agent_personas/sdd-snapshot-agent.md && grep -q 'issue_numbers' agent_personas/gh-workflows-runner.md && ! grep -q '^  - execute$' agent_personas/sdd-spec-author.md agent_personas/sdd-snapshot-agent.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-05 | EC-41-C1 |
| V41-06 | `task-reviewer.md`, `task-verifier.md`, and `git-workflows-runner.md` updated for `#102`, `#103`, `#106`, and `#109`; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) | `grep -q 'diff_range' agent_personas/task-reviewer.md && grep -q '"task \| phase \| pr \| diff \| files"' agent_personas/task-reviewer.md && ! grep -q 'Task record:\*\* Verified ' agent_personas/task-verifier.md && grep -q 'D-22' agent_personas/git-workflows-runner.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-06 | EC-41-C2 |
| V41-07 | `skills/gh-cli-workflows/` enhanced with single/multi-issue reading, ambiguity classification, `templates/issue-remediation-plan.md`, and `in-progress` → close-with-SHA lifecycle (`SKILL.md <= 500L`) | `test "$(wc -l < skills/gh-cli-workflows/SKILL.md)" -le 500 && test -s skills/gh-cli-workflows/templates/issue-remediation-plan.md && python3 -m json.tool skills/gh-cli-workflows/evals/evals.json >/dev/null && ./scripts/validate-skill.sh skills/gh-cli-workflows && bash skills/gh-cli-workflows/scripts/test_gh_scripts.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-07 | EC-41-D1 |
| V41-08 | `skills/{task-review,task-merge,git-workflows}/` remediated for `#101`, `#102`, `#103`, `#105`, `#106`, `#108`, and `#110` | `for d in task-review task-merge git-workflows; do ./scripts/validate-skill.sh "skills/${d}"; done && grep -q 'Architecture & Maintainability' skills/task-review/SKILL.md skills/task-review/references/review-checklist.md && grep -q 'release/v<X.Y.Z>' skills/task-merge/SKILL.md skills/git-workflows/SKILL.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-08 | EC-41-D2 |
| V41-09 | `skills/release-{prepare,publish}/SKILL.md` remediated for `#100` (zero `git commit`/`--amend` in `release-publish`, OS-aware verify, mode QA delegation) and `#101` | `! grep -q 'git commit' skills/release-publish/SKILL.md && grep -q 'release-qa-reviewer' skills/release-publish/SKILL.md && grep -q 'Get-Content VERSION' skills/release-publish/SKILL.md && ./scripts/validate-skill.sh skills/release-prepare && ./scripts/validate-skill.sh skills/release-publish && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-09 | EC-41-D3 |
| V41-10 | `skills/sdd-rotate-phase`, `sdd-status`, and the 6 SDD authoring skills remediated for `#98`, `#99`, `#101`, and `#108` | `for d in sdd-rotate-phase sdd-status sdd-governance sdd-constitution sdd-requirements sdd-plan sdd-tasks sdd-validation; do ./scripts/validate-skill.sh "skills/${d}"; done && ! grep -q 'Phase <NN> Complete' skills/sdd-rotate-phase/SKILL.md && ! grep -q '### In Progress' skills/sdd-status/SKILL.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-10 | EC-41-D4 |
| V41-11 | `skills/{task-verify,task-implement}/` remediated for `#108` and `#109` (`Validation` block, DRY `D-25` Step 1.5, standalone qualifier) | `! grep -rn 'Verification block' skills/ agent_personas/ rules/ modes/ && grep -q 'Step 1.5' skills/task-verify/SKILL.md skills/task-implement/SKILL.md && grep -q 'standalone use' skills/task-implement/SKILL.md && ./scripts/validate-skill.sh skills/task-verify && ./scripts/validate-skill.sh skills/task-implement && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T41-11 | EC-41-D5 |
| V41-12 | All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-233`–`SPEC-242` `Implemented`) synchronized | `grep -q 'issue-remediation-plan' skills/AGENTS.md docs/ARCHITECTURE.md && grep -q '50 always-on' AGENTS.md rules/AGENTS.md docs/ARCHITECTURE.md && test "$(grep -cE '^\| SPEC-2(3[3-9]\|4[0-2]) .*Implemented' specs/spec-index.md)" -eq 10` | ✅ PASS (2026-12-29) | T41-12 | EC-41-E1 |
| V41-13 | Full CI suite passes (`ci-lint.sh` Passes 1–5 across `227` files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), all 13 GitHub issues (`#98`–`#110`) closed citing SHAs (`0` open, `0` `in-progress`), DRY/portability/OS-awareness audit passes | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `gh issue list --state open` shows `0` in `#98`–`#110`; `0` `in-progress` | ✅ PASS (2026-12-29) | T41-13 | EC-41-E2 |
| V41-14 | Phase 41 `plan.md` & `tasks.md` `<= 1,000` lines; all 23 `SKILL.md <= 500` lines; frozen `phase-01`..`phase-40` unmodified vs `d20fb5b`; zero open `🔴` risks | `wc -l specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md` (both `<= 1000`); `git diff --name-status d20fb5b -- specs/phases/phase-01 specs/phases/phase-40` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-29) | T41-13, T41-14 | EC-41-E3 |

### Release Gates (V41-15 to V41-17)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V41-15 | `VERSION` is `1.35.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.35.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.35.0"`) | ✅ PASS (2026-12-29) | T41-14, T41-15 | EC-41-F1 |
| V41-16 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.35.0]`, and `./scripts/release.sh --dry-run 1.35.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`; `grep -c "\[v1.35.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.35.0` | ✅ PASS (2026-12-29) | T41-14, T41-15 | EC-41-F2 |
| V41-17 | Release PR passes all GitHub Actions checks; tag `v1.35.0` & GitHub Release published; Phase 41 frozen in place with 7-section `specs/phases/phase-41/notes.md` via `chore/phase-41-closeout` | `git tag -l v1.35.0`; `gh release view v1.35.0`; `test -s specs/phases/phase-41/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md specs/phases/phase-41/validation.md` | ✅ PASS (2026-12-29) | T41-15 | EC-41-F3 |

---

## Evidence Section

<!-- Populated by T41-14 (pre-tag gates V41-01..V41-14) and T41-15 (release gates V41-15..V41-17).
     Label every entry as either "re-run" or "cited". -->

### V41-01 to V41-14 — Pre-tag Gates (✅ PASS — 2026-12-29)

- **V41-01 (cited — `T41-01`, `0e30f04`):** Recorded `DEC-P41-01`–`DEC-P41-07` (`7`), `RSK-P41-01`–`RSK-P41-06` (`6` + `V-RSK-P41-01..06`), and `SPEC-233`–`SPEC-242` (`10`) with zero historical deletions (`specs/risk-register.md` `v2.8`, `specs/spec-index.md` `v6.10`); verified `in-progress` label exists and `#98`–`#110` open baseline confirmed.
- **V41-02 (cited — `T41-02`, `2db067f`):** Amended `specs/constitution.md` `v1.25` → `v1.26` (`948L`, with `D-21` approval on `§7.6`) and updated `specs/requirements.md` (`450L`) for `#98`–`#110` (`50 always-on` conditional relocation, `diff_range`, `issue-remediation-plan`); `#109` moved to `in-progress`.
- **V41-03 (cited — `T41-03`, `aafb39c`):** Updated `rules/sdd-rules.md` (`136L`): preserved all `95` exact rule IDs in `- (Letter-##)` prefix format (`50 always-on + 45 conditional = 95`, `S-20`–`S-24` relocated under `## Skills-Repository Rules (Conditional)`), standardized `T-10` to `Validation block`, and aligned `D-03` to `D-22` (removing hardcoded `default: main`); `#105` moved to `in-progress`; `./scripts/ci-lint.sh` exited `0`.
- **V41-04 (cited — `T41-04`, `6c10c0f`):** Updated `modes/sdd-assistant.yaml` (`837L`): remediated `#98`–`#105`, `#107`–`#109` DRYly (caller-supplied `date`, single `CHANGELOG.md` writer, Gate Pre-Approval Handoff, Runner Input Derivation w/ `run_full_suite: true`, zero hardcoded `default: main`, `D-06` OS-aware concurrency pre-check, Headless Delegated Execution) and added the **GitHub Issue-to-Plan** workflow/option & triggers; `ci-validate-personas.sh` and `ci-lint.sh` exited `0`.
- **V41-05 (cited — `T41-05`, `4521ebb`):** Updated `agent_personas/sdd-spec-author.md` (`65L`: `defer_root_edits`, caller-supplied `date`, `execute` omitted), `agent_personas/sdd-snapshot-agent.md` (`98L`: no `CHANGELOG.md` edits, caller-supplied `date`, `execute` omitted), and `agent_personas/gh-workflows-runner.md` (`68L`: `issue_numbers` issue-reading planning support); `ci-validate-personas.sh` and `ci-lint.sh` exited `0`.
- **V41-06 (cited — `T41-06`, `11d9adb`):** Updated `agent_personas/task-reviewer.md` (`135L`: `diff_range`, 5-input `scope.review_type`, lossless verdict rules), `agent_personas/task-verifier.md` (`85L`: `suggested_task_record` aligned without `"Verified "`), and `agent_personas/git-workflows-runner.md` (`73L`: `D-22` dynamic protected branches); `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and `ci-lint.sh` exited `0`.
- **V41-07 (cited — `T41-07`, `7985b28`):** Enhanced `skills/gh-cli-workflows/` (`SKILL.md` `353L`, `templates/issue-remediation-plan.md` `82L`, `references/issues.md` `563L`, `README.md`, `evals/evals.json` [+2 evals]) with OS-aware single/multi-issue reading, ambiguity classification, remediation plan generation, and `in-progress` → close-with-SHA lifecycle; `test_gh_scripts.sh` `13/13`, `validate-skill.sh`, and `ci-lint.sh` exited `0`.
- **V41-08 (cited — `T41-08`, `9d3e9ac`):** Remediated `skills/task-review/SKILL.md` (`213L`), `skills/task-merge/SKILL.md` (`337L`), and `skills/git-workflows/SKILL.md` (`327L`) (+ refs/template) for `#101`, `#102`, `#103`, `#105`, `#106`, `#108`, and `#110`; `validate-skill.sh` `3/3` and `ci-lint.sh` exited `0`.
- **V41-09 (cited — `T41-09`, `6daccb7`):** Remediated `skills/release-publish/SKILL.md` (`385L`: zero `git commit`/`--amend`, OS-aware `Get-Content VERSION` verification, `release-qa-reviewer` mode QA delegation) and `skills/release-prepare/SKILL.md` (`377L`: optional `README.md` row) for `#100` and `#101`; `validate-skill.sh` `2/2` and `ci-lint.sh` exited `0`.
- **V41-10 (cited — `T41-10`, `ecc348a`):** Remediated `skills/sdd-rotate-phase/SKILL.md` (`328L` + refs), `skills/sdd-status/SKILL.md` (`302L` + ref/README), and the 6 SDD authoring skills (`196L`–`266L`) for `#98`, `#99`, `#101`, and `#108`; `validate-skill.sh` `8/8` and `ci-lint.sh` exited `0`.
- **V41-11 (cited — `T41-11`, `8eb19e3`):** Remediated `skills/task-verify/SKILL.md` (`133L` + refs/README/template) and `skills/task-implement/SKILL.md` (`132L` + README/evals) for `#108` and `#109` (`Validation` block, DRY `D-25` Step 1.5, standalone qualifier); `validate-skill.sh` `2/2` and `ci-lint.sh` exited `0`.
- **V41-12 (cited — `T41-12`, `7b2e75f`):** Synchronized `12` governance/docs files (all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` `v6.11` with `SPEC-233`–`SPEC-242` `10/10 Implemented`); all validation greps passed.
- **V41-13 (cited — `T41-13`, `f088b37`):** Full CI suite exited `0` (`ci-lint.sh` Passes 1–5 across `227` Pass-5 files = `42` primary + `185` support, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`); `13/13` GitHub issues (`#98`–`#110`) closed citing resolving commit SHAs (`0` open, `0` `in-progress`); empty frozen diff vs `d20fb5b`.
- **V41-14 (re-run — `T41-14`):** Re-run `wc -l specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md` confirmed `162L` and `690L` (both `<= 1,000` lines); max `SKILL.md` is `420L` (`skills/subagent-creator/SKILL.md`, `<= 500` lines); `git diff --name-status d20fb5b -- specs/phases/phase-01 specs/phases/phase-40` returned empty; `grep -c "^| RSK-.*🔴 Open" specs/risk-register.md` returned `0` after transitioning `RSK-P41-01`–`RSK-P41-06` to `🟢 Mitigated`.

### V41-15 to V41-17 — Release Gates (✅ PASS — 2026-12-29)

> **Rebase-merge note:** Pre-tag evidence entries (`V41-01`–`V41-14`) cite the original branch SHAs recorded during `T41-01`–`T41-14` on `phase/41-issue-remediation-issue-planning`; PR `#112` rebase-merged onto `main` as `aeff40f`..`17d9386`:
> `T41-01` `0e30f04` → `aeff40f`, `T41-02` `2db067f` → `e73f3a3`, `T41-03` `aafb39c` → `94b3a3b`, `T41-04` `6c10c0f` → `e4e4816`, `T41-05` `4521ebb` → `439e774`, `T41-06` `11d9adb` → `737c253`, `T41-07` `7985b28` → `51d177c`, `T41-08` `9d3e9ac` → `3792a85`, `T41-09` `6daccb7` → `4ae0d0e`, `T41-10` `ecc348a` → `a13cec1`, `T41-11` `8eb19e3` → `9842446`, `T41-12` `7b2e75f` → `3f9006f`, `T41-13` `f088b37` → `90c6c20`, `T41-14` `bd77b8c` → `17d9386` (tagged `v1.35.0`, annotated tag object `529a5eb`).

- **V41-15 (re-run — `T41-15`, `17d9386`):** `cat VERSION` returned `1.35.0` and `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.35.0"` (`README.md` `Current Version` synced to `1.35.0` in `T41-14`).
- **V41-16 (re-run & cited — `T41-14` `bd77b8c` → `17d9386` / `T41-15`):** Re-run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.` and `grep -c "\[v1.35.0\]" CHANGELOG.md` returned `1`. Pre-tag `./scripts/release.sh --dry-run 1.35.0` exited `0` and full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) exited `0` (cited from `T41-14`; post-tag tag `v1.35.0` already exists at `17d9386`).
- **V41-17 (cited & re-run — `T41-15`, 2026-12-29):** Release PR `#112` (`https://github.com/jflopez08/sdd-assistant-agent/pull/112`) passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint`: PASS `14s`; `Skill Lint/lint`: PASS `1m21s`; `Skill Eval/Validate changed skill directories`: PASS `1m48s`) and rebase-merged onto `main` (`aeff40f`..`17d9386`). Annotated tag `v1.35.0` (tag object `529a5eb`, commit `17d9386`) and GitHub Release (`https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.35.0`, `tagName: "v1.35.0"`) published (cited); `13/13` issues (`#98`–`#110`) closed citing resolving commit SHAs with `0` open and `0` lingering `in-progress` labels (cited). Re-run `git tag -l v1.35.0` returned `v1.35.0`, `git rev-parse --short v1.35.0` returned `529a5eb`, and `git rev-parse --short v1.35.0^{commit}` returned `17d9386`; `specs/phases/phase-41/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-41/notes.md` created and non-empty; `specs/plan.md`, `specs/phases/README.md`, and `DEC-P41-07` updated via `chore/phase-41-closeout`.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V41-01, V41-02 | pre-tag | 2 | 0 |
| B — Rules & Mode + Issue-to-Plan | V41-03, V41-04 | pre-tag | 2 | 0 |
| C — Agent Personas Remediation | V41-05, V41-06 | pre-tag | 2 | 0 |
| D — Skills & `gh-cli-workflows` Enhancement | V41-07, V41-08, V41-09, V41-10, V41-11 | pre-tag | 5 | 0 |
| E — Governance Sync & Full Validation | V41-12, V41-13, V41-14 | pre-tag | 3 | 0 |
| F — Release `v1.35.0` & Freeze-in-Place Closeout | V41-15, V41-16, V41-17 | release | 3 | 0 |
| **Total** | **17** | — | **17** | **0** |
