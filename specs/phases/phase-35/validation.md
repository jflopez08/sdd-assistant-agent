# Validation — sdd-workflower-agent

**Phase:** 35 — `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment

**Status:** 🔒 Frozen — 16 of 16 gates passed (13 pre-tag passed, 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-35/validation.md` and is never moved on phase rotation. At Phase 35 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-34/validation.md`](../phase-34/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 35
(`task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates &
Public GitHub Alignment; Release `v1.29.0`). Every gate `V35-01` through `V35-16` maps directly
to an `EC-35-*` exit criterion in [`specs/phases/phase-35/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `069f7e707141d686294ea9f8652ba5fd60341431` (`069f7e7`,
`VERSION` `1.28.0`, planned on `2026-12-24`).

**Two marking points:**
- **Pre-tag gates (`V35-01` to `V35-13`):** marked `✅ PASS` by `T35-14` after each evidence
  command has run; the annotated tag `v1.29.0` may be created only after all 13 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V35-14` to `V35-16`):** marked `✅ PASS` by `T35-16` after release
  publication and freeze-in-place closeout.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 35 Gate Tables

### Pre-tag Gates (V35-01 to V35-13)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V35-01 | `DEC-P35-01`–`DEC-P35-06`, `RSK-P35-01`–`RSK-P35-06`, and `SPEC-188`–`SPEC-194` recorded with zero historical deletions | `grep -c "^## DEC-P35-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P35-" specs/risk-register.md` (`6`); `grep -cE "^\| SPEC-1(8[89]\|9[0-4]) " specs/spec-index.md` (`7`) | ✅ PASS (2026-12-24) | T35-01 | EC-35-A1 |
| V35-02 | `specs/constitution.md` amended to v1.20 (§1.3/§2.2/§7.5 23 skills, §7.6 17 personas & `allowedSubagents:` CI gate, §2.5 prefix CI gate) | `grep -q "1.20" specs/constitution.md && grep -q "skills/task-review/" specs/constitution.md && grep -q "skills/qa-bash/" specs/constitution.md && grep -q "skills/qa-powershell/" specs/constitution.md && grep -q "qa-runner-bash.md" specs/constitution.md && grep -q "qa-runner-powershell.md" specs/constitution.md` | ✅ PASS (2026-12-24) | T35-02 | EC-35-A2 |
| V35-03 | `skills/task-review/` created (read-only 5-dimension review & phase-PR gate, passes `validate-skill.sh`) and `agent_personas/task-reviewer.md` updated to `use_skill("task-review")` | `./scripts/validate-skill.sh skills/task-review && grep -q 'use_skill("task-review")' agent_personas/task-reviewer.md && ! grep -q 'use_skill("task-merge")' agent_personas/task-reviewer.md` | ✅ PASS (2026-12-24) | T35-03 | EC-35-B1 |
| V35-04 | `skills/task-merge/` refactored to merge-only with lightweight pre-merge guardrails (`C-17`/`C-19`, review & phase-gate verification, cross-referencing `task-review`) | `./scripts/validate-skill.sh skills/task-merge && test ! -f skills/task-merge/references/review-checklist.md && test ! -f skills/task-merge/templates/review-report.md && grep -q "task-review" skills/task-merge/SKILL.md` | ✅ PASS (2026-12-24) | T35-04 | EC-35-B2 |
| V35-05 | `skills/qa-bash/` created following `qa-*` pattern (`shellcheck`, `shfmt`, `bash -n`, `bats`) and passes `validate-skill.sh` | `./scripts/validate-skill.sh skills/qa-bash && bash -n skills/qa-bash/scripts/run_checks.sh skills/qa-bash/scripts/bootstrap_qa.sh && bash skills/qa-bash/scripts/run_checks.sh --project-dir scripts --scope syntax` | ✅ PASS (2026-12-24) | T35-05 | EC-35-C1 |
| V35-06 | `skills/qa-powershell/` created following `qa-*` pattern (`PSScriptAnalyzer`, AST parser, `Pester` v5, `pwsh`/PS 5.1+) and passes `validate-skill.sh` | `./scripts/validate-skill.sh skills/qa-powershell && bash -n skills/qa-powershell/scripts/run_checks.sh skills/qa-powershell/scripts/bootstrap_qa.sh` | ✅ PASS (2026-12-24) | T35-06 | EC-35-C2 |
| V35-07 | `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md` created (`read`, `execute`, `skill`; `use_skill("qa-bash")` / `use_skill("qa-powershell")`) and pass `validate_agent.py` | `scripts/validate_agent.py` on both personas (via PyYAML venv) | ✅ PASS (2026-12-24) | T35-07, T35-08 | EC-35-C3 |
| V35-08 | `scripts/release.sh` defaults to `GH_HOST=github.com` with `--dry-run` CLI flag; `install.sh` & `install.ps1` default to `github.com` + `jflopez08/sdd-workflower-agent` with optional `GH_TOKEN` | `bash -n scripts/release.sh install.sh && grep -q 'GH_HOST="${GH_HOST:-github.com}"' scripts/release.sh install.sh && grep -q 'jflopez08/sdd-workflower-agent' install.sh install.ps1 && ./scripts/release.sh --help` | ✅ PASS (2026-12-24) | T35-09 | EC-35-D1 |
| V35-09 | `modes/sdd-workflower.yaml` updated (`23` skills, `17/17` `allowedSubagents:` parity, Stage 2 Bash/PS QA, Stage 5 `task-review`/`task-merge`) and parses cleanly with PyYAML | PyYAML `allowedSubagents:` `17/17` exact parity & `customInstructions` coverage assertion | ✅ PASS (2026-12-24) | T35-10 | EC-35-D2 |
| V35-10 | CI parity gates promoted (`ci-lint.sh` rules prefix check, `ci-validate-personas.sh` `allowedSubagents:` parity, `ci-test.sh` & `.github/workflows/skill-lint.yml` `pwsh` AST check + workflow triggers) | `./scripts/ci-lint.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all` + PyYAML parse of `.github/workflows/{skill-lint,agent-persona-lint}.yml` | ✅ PASS (2026-12-24) | T35-11 | EC-35-D3 |
| V35-11 | `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md` synced (`23` skills, `17` personas, `https://github.com/jflopez08/sdd-workflower-agent`) | Grep checks across docs & scoped `AGENTS.md` for `jflopez08/sdd-workflower-agent`, `task-review`, `qa-bash`, `qa-powershell`, `qa-runner-bash`, `qa-runner-powershell`, and zero legacy `jfls/` defaults | ✅ PASS (2026-12-24) | T35-12 | EC-35-D4 |
| V35-12 | Full CI suite passes (`23/23` skills, `17/17` personas, rules & mode parity); `install.sh --dry-run` (`23/17/1`) and `./scripts/release.sh --dry-run 1.29.0` verified | `./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh`; `bash install.sh --dry-run`; `./scripts/release.sh --dry-run 1.29.0` | ✅ PASS (2026-12-24) | T35-13 | EC-35-E1 |
| V35-13 | Phase 35 `plan.md` & `tasks.md` `<= 1000` lines; `phase-01`..`phase-34` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-35/plan.md specs/phases/phase-35/tasks.md` (both `<= 1000`); `git diff --name-status 069f7e7 -- specs/phases/phase-01 specs/phases/phase-34 phase-file-examples` (empty); `grep -c "🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-24) | T35-13, T35-14 | EC-35-E2 |

### Release Gates (V35-14 to V35-16)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V35-14 | `VERSION` is `1.29.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.29.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.29.0"`) | ✅ PASS (2026-12-24) | T35-15, T35-16 | EC-35-F1 |
| V35-15 | Release notes validate cleanly and `CHANGELOG.md` contains `[v1.29.0]` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.29.0\]" CHANGELOG.md` (`1`) | ✅ PASS (2026-12-24) | T35-15, T35-16 | EC-35-F2 |
| V35-16 | Release PR passes all GitHub Actions checks (including `pwsh` AST check on `install.ps1`); tag `v1.29.0` & GitHub release published; Phase 35 frozen in place with 7-section `specs/phases/phase-35/notes.md` | `git tag -l v1.29.0`; `test -s specs/phases/phase-35/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-35/plan.md specs/phases/phase-35/tasks.md specs/phases/phase-35/validation.md` | ✅ PASS (2026-12-24) | T35-16 | EC-35-F3 |

---

## Evidence Section

<!-- Populated by T35-14 (pre-tag gates V35-01..V35-13) and T35-16 (release gates V35-14..V35-16).
     Label every entry as either "re-run" or "cited". -->

### V35-01 to V35-13 — Pre-tag Gates (PASS — 2026-12-24)

- **V35-01 (cited, T35-01 `e0a2350`, 2026-12-24):** `DEC-P35-01`–`DEC-P35-06` (`6`), `RSK-P35-01`–`RSK-P35-06` (`6`), and `SPEC-188`–`SPEC-194` (`7`) appended across `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md` with zero historical deletions.
- **V35-02 (cited, T35-02 `84ed615`, 2026-12-24):** `specs/constitution.md` amended to v1.20 (§1.3, §2.2, §2.5, §7.5, §7.6, §9.2) covering 23 managed skills, 17 active personas, `allowedSubagents:` CI parity gate, and `rules/sdd-rules.md` prefix CI gate; grep checks exit `0`.
- **V35-03 (cited, T35-03 `2b26a4e`, 2026-12-24):** `skills/task-review/` created (`209L`, `PASS: task-review`), `agent_personas/task-reviewer.md` updated to `use_skill("task-review")`, and `ci-validate-personas.sh` passed `15/15`.
- **V35-04 (cited, T35-04 `61a62d2`, 2026-12-24):** `skills/task-merge/` refactored to merge-only execution with lightweight pre-merge guardrails (`330L`, `PASS: task-merge`); duplicated `references/review-checklist.md` and `templates/review-report.md` removed; `task-review` cross-referenced.
- **V35-05 (cited, T35-05 `ae507ed`, 2026-12-24):** `skills/qa-bash/` created (`196L`, `PASS: qa-bash`); `bash -n` OK on `run_checks.sh` & `bootstrap_qa.sh`; `run_checks.sh --project-dir scripts --scope syntax` passed `11/11`.
- **V35-06 (cited, T35-06 `3174f18`, 2026-12-24):** `skills/qa-powershell/` created (`256L`, `PASS: qa-powershell`); `bash -n` OK on `run_checks.sh` & `bootstrap_qa.sh`; missing-`pwsh` handling verified.
- **V35-07 (cited, T35-07 `a02ffc0` / T35-08 `5875449`, 2026-12-24):** `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md` created (`read`, `execute`, `skill`; `use_skill("qa-bash")` / `use_skill("qa-powershell")`); `scripts/validate_agent.py` exited `0` (`Agent file is valid.`) for both personas.
- **V35-08 (cited, T35-09 `518b9d7`, 2026-12-24):** `scripts/release.sh` defaulted to `GH_HOST=github.com` with `--dry-run`/`--help` flags; `install.sh` & `install.ps1` defaulted to `github.com` and `jflopez08/sdd-workflower-agent`; `bash -n` OK, zero `jfls/`/`github.ibm.com`, `release.sh --help` exit `0`.
- **V35-09 (cited, T35-10 `a76555e`, 2026-12-24):** `modes/sdd-workflower.yaml` updated (`23` skills, `17/17` `allowedSubagents:` & `customInstructions` parity PASS, Stage 2 Bash/PS QA, Stage 5 `task-review`/`task-merge` split).
- **V35-10 (cited, T35-11 `dcf495c`, 2026-12-24):** `ci-lint.sh` (`23/23` skills, `8/8` phase specs, `95` rules), `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`), `ci-test.sh all` (`21/21` unit tests, `12/12` shell syntax, clean `[WARN]` when `pwsh` absent locally), and `.github/workflows/{skill-lint,agent-persona-lint}.yml` YAML parse all passed.
- **V35-11 (cited, T35-12 `8a9c913`, 2026-12-24):** 8 doc/`AGENTS.md`/`spec-index.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, `specs/spec-index.md`) synced (`23` skills, `17` personas, `jflopez08/sdd-workflower-agent`, zero `jfls/`, `SPEC-188`–`SPEC-194` `Implemented`).
- **V35-12 (cited, T35-13 `3fd9d69`, 2026-12-24):** `./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, and `./scripts/ci-validate-personas.sh` all exited `0` (`23/23` skills, `17/17` personas, `95` rules, `Mode-parity: PASS`, `21/21` unit tests, `12/12` syntax); `install.sh --dry-run` (`23/17/1`, `jflopez08`) and `./scripts/release.sh --dry-run 1.29.0` (`GH_HOST=github.com`) exited `0`.
- **V35-13 (re-run, T35-13 `3fd9d69` / T35-14, 2026-12-24):** `wc -l specs/phases/phase-35/plan.md specs/phases/phase-35/tasks.md` returned `169` and `640` (both `<= 1000`); `git diff --name-status 069f7e7 -- specs/phases/phase-01 specs/phases/phase-34 phase-file-examples` returned empty; `RSK-P35-01`–`RSK-P35-06` transitioned to `🟢 Mitigated` in `specs/risk-register.md` (`0` open `🔴` risk data rows; line 20 Status Legend definition unchanged).

### V35-14 to V35-16 — Release Gates (PASS — 2026-12-24)

- **V35-14 (re-run, T35-15 `ce7f70c` / T35-16, 2026-12-24):** `cat VERSION` returned `1.29.0`; `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.29.0"`.
- **V35-15 (re-run, T35-15 `ce7f70c` / T35-16, 2026-12-24):** `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.`; `grep -c "\[v1.29.0\]" CHANGELOG.md` returned `1`.
- **V35-16 (cited & re-run, T35-16, 2026-12-24):** Release PR #28 (`https://github.com/jflopez08/sdd-workflower-agent/pull/28`) passed all 3 GitHub Actions checks (`Skill Eval` 1m17s, `Agent Persona Lint` 13s, `Skill Lint` 1m30s including `pwsh` AST syntax check on `install.ps1`) and was rebase-merged onto `main` (`e68e3c7`..`ce7f70c`). Annotated tag `v1.29.0` (on `ce7f70c`) was pushed to `origin` and GitHub release published via `./scripts/release.sh 1.29.0` (`GH_HOST=github.com`) at `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.29.0`. Phase 35 artifacts (`plan.md`, `tasks.md`, `validation.md`) frozen in place (`Status: 🔒 Frozen`), 7-section `specs/phases/phase-35/notes.md` created, and `specs/plan.md`, `specs/phases/README.md`, and `specs/decisions.md` (`DEC-P35-06`) updated.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V35-01, V35-02 | pre-tag | 2 | 0 |
| B — `task-merge` Split (`task-review` + `task-merge`) | V35-03, V35-04 | pre-tag | 2 | 0 |
| C — Bash & PowerShell QA Skills & Personas | V35-05, V35-06, V35-07 | pre-tag | 3 | 0 |
| D — Tooling, Mode, CI Parity Gates & Docs | V35-08, V35-09, V35-10, V35-11 | pre-tag | 4 | 0 |
| E — Validation & Audit | V35-12, V35-13 | pre-tag | 2 | 0 |
| F — Release `v1.29.0` | V35-14, V35-15, V35-16 | release | 3 | 0 |
| **Total** | **16** | — | **16** | **0** |
