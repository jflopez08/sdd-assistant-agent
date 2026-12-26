# Validation — sdd-assistant-agent

**Phase:** 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability

**Status:** 🔒 Frozen — 15 of 15 gates passed (12 pre-tag passed, 3 release passed)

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
| V38-12 | Phase 38 `plan.md` & `tasks.md` `<= 1,000` lines; frozen `phase-01`..`phase-37` unmodified vs `6c09798`; zero open `🔴` risks | `wc -l specs/phases/phase-38/plan.md specs/phases/phase-38/tasks.md` (both `<= 1000`); `git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-25) | T38-11, T38-12 | EC-38-E3 |

### Release Gates (V38-13 to V38-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V38-13 | `VERSION` is `1.32.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.32.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.32.0"`) | ✅ PASS (2026-12-25) | T38-12, T38-13 | EC-38-F1 |
| V38-14 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.32.0]`, and `./scripts/release.sh --dry-run 1.32.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.32.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.32.0` | ✅ PASS (2026-12-25) | T38-12, T38-13 | EC-38-F2 |
| V38-15 | Release PR passes all GitHub Actions checks (incl. `ci-lint.sh` Pass 5); tag `v1.32.0` & GitHub release published; Phase 38 frozen in place with 7-section `specs/phases/phase-38/notes.md` via `chore/phase-38-closeout` | `git tag -l v1.32.0`; `gh release view v1.32.0`; `test -s specs/phases/phase-38/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-38/plan.md specs/phases/phase-38/tasks.md specs/phases/phase-38/validation.md` | ✅ PASS (2026-12-25) | T38-13 | EC-38-F3 |

---

## Evidence Section

<!-- Populated by T38-12 (pre-tag gates V38-01..V38-12) and T38-13 (release gates V38-13..V38-15).
     Label every entry as either "re-run" or "cited". -->

### V38-01 to V38-12 — Pre-tag Gates (✅ PASS — 2026-12-25)

- **V38-01 (cited — `T38-01`, `854cb9b`):** Recorded `DEC-P38-01`–`DEC-P38-06` (`6`, incl. `#55` residual ADR strictly in `specs/decisions.md`), `RSK-P38-01`–`RSK-P38-05` (`5`), and `SPEC-210`–`SPEC-216` (`7`) with zero historical deletions (`specs/spec-index.md` `v6.4`, `specs/risk-register.md` `v2.5`); verified `specs/plan.md` lists Phase 38 `🔵 In Progress`, `in-progress` label exists, `#55` moved to `in-progress` + assigned `@me`, and `#55`–`#70` open baseline confirmed.
- **V38-02 (cited & re-run — `T38-02`, `e936b8a`):** Amended `specs/constitution.md` v1.22 → v1.23 and updated `specs/requirements.md` (post-install portability invariant across all 4 asset classes, 4-state `D-25` Step 4 + 4 standalone/read-only exceptions, `chore/phase-<NN>-closeout` post-merge closeout, universal active/new phase `<= 1,000`-line cap with `phase-01`–`phase-31` grandfathered, §9.2 row `1.23`). Re-run `grep -n "phase-file-examples" specs/constitution.md` confirmed the stale normative §2.6 `phase-file-examples` reference was removed; the remaining 4 hits are intentional non-stale entries — prohibition lists in §2.5 (L243) and §7.6 (L698), immutable historical Version History row `1.16` (L813), and §9.2 row `1.23` summary (L820).
- **V38-03 (cited — `T38-03`, `6e68172`):** Updated `rules/sdd-rules.md` preserving all `95` rule IDs in `- (Letter-##)` prefix format (`D-22` untouched): stripped `DEC-P33-04`/`DEC-P34-06`/`modes/sdd-assistant.yaml` from header prose, reworded `C-14` dropping `create_pull_request`, extended `S-25` with `docs/<slug>`/`chore/phase-<NN>-closeout`/`release/v<X.Y.Z>` (referenced from `D-23`), generalized `D-24` to universal active/new `<= 1,000` lines with pre-existing `Status: 🔒 Frozen` exemption (dropping `Phase 32+` and `specs/constitution.md §2.6`), and updated `D-25` to count-free label + 4-state Step 4 retaining 4 standalone/read-only exceptions; `ci-lint.sh` passed (`95` rules, `0` stray, `0` malformed, `0` trailing suffixes).
- **V38-04 (cited — `T38-04`, `856e7c9`):** Consolidated `modes/sdd-assistant.yaml` (`-19` lines / `711L`): single canonical `SUBAGENT DELEGATION — MANDATORY (C-20)` and `NORMATIVE RULES — MANDATORY LOADING (C-00)` blocks (with context-injection guard, public GitHub URL + install commands, `ad-hoc/non-persona exploration` = `1`, `overrides the generic` = `1`), inline 3-tier + meta tagging across all `23` `AVAILABLE SKILLS`, count-free `D-25`, aligned `C-14` summary, 1-line `D-25 Step 4` pointer, and zero `3-step`/`§2.6`/`§7.5`/`§7.6` leaks; `ci-validate-personas.sh` passed (`17/17` + `19` `allowedSubagents`).
- **V38-05 (cited — `T38-05`, `d730899`):** Reordered Workflow 3 Task Execution Stages 3–4 and Example 3 in `modes/sdd-assistant.yaml`: `git-workflows-runner` runs with proposed `commit_message` before Gate 1 (halting on lint failure per `C-13`), Stage 4 enforces Gate 1 (`C-15`) → Gate 5 (`C-19`) → conditional `gh-workflows-runner` + Gate 2 (`C-16`, omitted when `--no-pr`), and post-gate failure re-opens that gate; `ci-validate-personas.sh` passed (`17/17` + `19` `allowedSubagents`).
- **V38-06 (cited — `T38-06`, `5901ffd`):** Added compact `Shared Stage 0 (Branch & Landing Policy — C-01, S-25, D-23)` + 1-line landing pointers on Knowledge Capture and Workflows 1/2/5, `chore/phase-<NN>-closeout` post-merge closeout in Workflow 5 & Example 5, and repo-agnostic 5-stage Two-Phase Release Pipeline (`release/v<X.Y.Z>`, Gate 4 + Gate 5) in Workflow 4 & Example 4 with zero `scripts/release.sh`/`DEC-P`/`§2.3` leaks (`747L`); `ci-validate-personas.sh` passed (`17/17` + `19` `allowedSubagents`).
- **V38-07 (cited — `T38-07`, `03cca35`):** Updated 6 `agent_personas/*.md` files (`subagent-creator` consulted per §7.6): `git-workflows-runner` (optional `commit_message` input + `git log -1` fallback), `task-implementer` (`.bob/rules-sdd-assistant/sdd-rules.md`, `qa-go`/`qa-python`/`qa-rust`/`qa-bash`/`qa-powershell`, `.bob/agents/` + `D-08`/`D-09`), `release-preflight-checker` (repo-agnostic untracked `release-notes/RELEASE_NOTES.md` tolerance), `sdd-snapshot-agent` (`chore/phase-<NN>-closeout` + Portability #3), and `sdd-phase-planner`/`sdd-spec-validator` (Portability #3); zero leaks; `ci-validate-personas.sh` passed (`17/17` + `19` `allowedSubagents`).
- **V38-08 (cited — `T38-08`, `13c6093`):** Updated 12 `skills/*/SKILL.md` + 6 supporting refs/templates (`skill-creator` consulted per §7.5): count-free `D-25` & `#deterministic-phase-resolution` anchors, `C-14` without `create_pull_request`, `chore/phase-<NN>-closeout`, universal `D-24` line cap, and zero `phase-file-examples`/`DEC-P`/`DEC-021`/`specs/root-files-conventions`/`§2.6`/`§7.5`/`§7.6` leaks; `12/12` `validate-skill.sh` PASS and `ci-lint.sh` passed (`23/23` skills, `14/14` phase specs, `95` rules).
- **V38-09 (cited — `T38-09`, `b78e72f`):** Extended `scripts/ci-lint.sh` Pass 3 (`NN >= 32` or non-`🔒 Frozen` phase specs, exempting pre-Phase-32 `**Status:** ✅ Complete` legacy snapshots) and added Pass 5 post-install portability scan across all `42` installed runtime assets (`modes/`, `rules/`, `agent_personas/` excl. `AGENTS.md`, `skills/*/SKILL.md`; `DEC-0*` exempted only in `skills/sdd-governance/SKILL.md`, `docs/INSTALL.md`/`scripts/release.sh` scoped to non-skill assets); `bash -n scripts/ci-lint.sh` and `./scripts/ci-lint.sh` passed (`23/23` skills, `15/15` phase specs, `95` rules, `42/42` portability assets clean; isolated test caught `10/10` injected leaks).
- **V38-10 (cited — `T38-10`, `00d6747`):** Synchronized all 6 `AGENTS.md` files (removing stale `phase-file-examples/` from `specs/AGENTS.md`), `README.md` (keeping `Current Version` at `1.31.0` until `T38-12`), `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` promoted to `Implemented`, `v6.5`).
- **V38-11 (cited — `T38-11`, `c1eba22`):** Full CI suite exited `0`: `ci-lint.sh` (`23/23` skills, `15/15` phase specs, `95` rules / `0` stray / `0` malformed / `0` trailing suffixes, `42` portability assets / `0` prohibited refs), `ci-validate.sh` (`23/23` YAML + `23/23` structure), `ci-validate-personas.sh` (`17/17` schema, `17/17` skill-group, `19` `allowedSubagents` mode-parity PASS), `ci-test.sh all` (`23/23` metadata, `13/13` `gh-cli-workflows`, `54/54` `install.sh` uninstall, `17/17` personas, `21/21` `validate_agent.py`, `16/16` shell scripts syntax OK [`pwsh` skipped locally]); GitHub audit confirmed `0` open issues in `#55`–`#70`, `0` `in-progress` labels, and `16/16` closed citing resolving commit SHAs.
- **V38-12 (cited & re-run — `T38-11` `c1eba22`, `T38-12`):** Re-run confirmed `specs/phases/phase-38/plan.md` and `tasks.md` are both `<= 1,000` lines (`186L` and `587L` post-`T38-12` record); `git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37` returned empty; `grep -c "^| RSK-.*🔴 Open" specs/risk-register.md` returned `0` after `T38-12` transitioned `RSK-P38-01`–`RSK-P38-05` to `🟢 Mitigated`.

### V38-13 to V38-15 — Release Gates (✅ PASS — 2026-12-25)

> **Rebase-merge note:** Pre-tag evidence entries (`V38-01`–`V38-12`) cite the original feature-branch SHAs recorded during `T38-01`–`T38-12`; PR `#72` rebase-merged onto `main` as `d72b84d`..`9b01729`:
> `T38-01` `854cb9b` → `d72b84d`, `T38-02` `e936b8a` → `08ba0ac`, `T38-03` `6e68172` → `a434c2b`, `T38-04` `856e7c9` → `645f756`, `T38-07` `03cca35` → `e0860f4`, `T38-08` `13c6093` → `ba9d79c`, `T38-05` `d730899` → `17a17ce`, `T38-06` `5901ffd` → `39e2484`, `T38-09` `b78e72f` → `8d7b8d1`, `T38-10` `00d6747` → `4bcc0e3`, `T38-11` `c1eba22` → `493d1b8`, `T38-12` `408520b` → `9b01729` (tagged `v1.32.0`).

- **V38-13 (re-run — `T38-13`, `9b01729`):** `cat VERSION` returned `1.32.0` and `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.32.0"` (`README.md` `Current Version` synced to `1.32.0` in `T38-12`).
- **V38-14 (re-run & cited — `T38-12` `408520b` → `9b01729` / `T38-13`):** Re-run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.` and `grep -c "\[v1.32.0\]" CHANGELOG.md` returned `1`. Pre-tag `./scripts/release.sh --dry-run 1.32.0` exited `0` and full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) exited `0` (cited from `T38-12`; post-tag tag `v1.32.0` already exists at `9b01729`).
- **V38-15 (cited & re-run — `T38-13`, 2026-12-25):** Release PR `#72` (`https://github.com/jflopez08/sdd-assistant-agent/pull/72`) passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint`: PASS `14s`; `Skill Lint/lint`: PASS `1m18s`; `Skill Eval/Validate changed skill directories`: PASS `1m16s`) and rebase-merged onto `main` (`d72b84d`..`9b01729`). Annotated tag `v1.32.0` (`9b01729`) and GitHub Release (`https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.32.0`) published; `16/16` issues (`#55`–`#70`) closed with `0` open and `0` lingering `in-progress` labels. Re-run `git tag -l v1.32.0` returned `v1.32.0`; `specs/phases/phase-38/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-38/notes.md` created and non-empty; `specs/plan.md`, `specs/phases/README.md`, and `DEC-P38-06` updated on `chore/phase-38-closeout`.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V38-01, V38-02 | pre-tag | 2 | 0 |
| B — Rules Consolidation & Remediation | V38-03 | pre-tag | 1 | 0 |
| C — Mode DRY Consolidation, Gates, Branching & Release | V38-04, V38-05, V38-06 | pre-tag | 3 | 0 |
| D — Personas, Skills & CI Portability Enforcement | V38-07, V38-08, V38-09 | pre-tag | 3 | 0 |
| E — Governance Sync & Full Validation | V38-10, V38-11, V38-12 | pre-tag | 3 | 0 |
| F — Release `v1.32.0` & Freeze-in-Place Closeout | V38-13, V38-14, V38-15 | release | 3 | 0 |
| **Total** | **15** | — | **15** | **0** |
