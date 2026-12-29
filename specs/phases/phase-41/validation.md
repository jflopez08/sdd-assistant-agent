# Validation — sdd-assistant-agent

**Phase:** 41 — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment

**Status:** 🔵 Active — 13 of 17 gates passed (13 pre-tag passed, 0 release passed)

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
| V41-14 | Phase 41 `plan.md` & `tasks.md` `<= 1,000` lines; all 23 `SKILL.md <= 500` lines; frozen `phase-01`..`phase-40` unmodified vs `d20fb5b`; zero open `🔴` risks | `wc -l specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md` (both `<= 1000`); `git diff --name-status d20fb5b -- specs/phases/phase-01 specs/phases/phase-40` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T41-13, T41-14 | EC-41-E3 |

### Release Gates (V41-15 to V41-17)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V41-15 | `VERSION` is `1.35.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.35.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.35.0"`) | ⬜ PENDING | T41-14, T41-15 | EC-41-F1 |
| V41-16 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.35.0]`, and `./scripts/release.sh --dry-run 1.35.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`; `grep -c "\[v1.35.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.35.0` | ⬜ PENDING | T41-14, T41-15 | EC-41-F2 |
| V41-17 | Release PR passes all GitHub Actions checks; tag `v1.35.0` & GitHub Release published; Phase 41 frozen in place with 7-section `specs/phases/phase-41/notes.md` via `chore/phase-41-closeout` | `git tag -l v1.35.0`; `gh release view v1.35.0`; `test -s specs/phases/phase-41/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md specs/phases/phase-41/validation.md` | ⬜ PENDING | T41-15 | EC-41-F3 |

---

## Evidence Section

<!-- Populated by T41-14 (pre-tag gates V41-01..V41-14) and T41-15 (release gates V41-15..V41-17).
     Label every entry as either "re-run" or "cited". -->

*Pending execution of Phase 41 (`T41-01`–`T41-15`).*

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V41-01, V41-02 | pre-tag | 2 | 0 |
| B — Rules & Mode + Issue-to-Plan | V41-03, V41-04 | pre-tag | 2 | 0 |
| C — Agent Personas Remediation | V41-05, V41-06 | pre-tag | 2 | 0 |
| D — Skills & `gh-cli-workflows` Enhancement | V41-07, V41-08, V41-09, V41-10, V41-11 | pre-tag | 5 | 0 |
| E — Governance Sync & Full Validation | V41-12, V41-13, V41-14 | pre-tag | 2 | 1 |
| F — Release `v1.35.0` & Freeze-in-Place Closeout | V41-15, V41-16, V41-17 | release | 0 | 3 |
| **Total** | **17** | — | **13** | **4** |
