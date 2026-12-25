# Validation — sdd-assistant-agent

**Phase:** 37 — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall

**Status:** 🔒 Frozen — 15 of 15 gates passed (12 pre-tag passed, 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-37/validation.md` and is never moved on phase rotation. At Phase 37 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-36/validation.md`](../phase-36/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 37
(`sdd-assistant` Issue Remediation `#38`–`#50`, Built-In Subagent Support & Surgical Installer
Uninstall; Release `v1.31.0`). Every gate `V37-01` through `V37-15` maps directly to an
`EC-37-*` exit criterion in [`specs/phases/phase-37/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `35a7597` (`VERSION` `1.30.0`, planned on `2026-12-25`).

**Two marking points:**
- **Pre-tag gates (`V37-01` to `V37-12`):** marked `✅ PASS` by `T37-13` after each evidence
  command has run; the annotated tag `v1.31.0` may be created only after all 12 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V37-13` to `V37-15`):** marked `✅ PASS` by `T37-14` after release
  publication and freeze-in-place closeout.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 37 Gate Tables

### Pre-tag Gates (V37-01 to V37-12)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V37-01 | `DEC-P37-01`–`DEC-P37-06`, `RSK-P37-01`–`RSK-P37-05`, and `SPEC-203`–`SPEC-209` recorded with zero historical deletions; `specs/plan.md` updated; `in-progress` label & `#38` AC verified | `grep -c "^## DEC-P37-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P37-" specs/risk-register.md` (`5`); `grep -cE "^\| SPEC-20[3-9] " specs/spec-index.md` (`7`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-25) | T37-01 | EC-37-A1 |
| V37-02 | `specs/constitution.md` amended to v1.22 and `specs/requirements.md` updated (`--uninstall`, built-in `explore`/`general`, conditional Skills-Repository Rules, `D-25` Step 4) | `grep -q "1.22" specs/constitution.md && grep -q -- "--uninstall" specs/constitution.md specs/requirements.md && grep -q "Skills-Repository Rules" specs/constitution.md` | ✅ PASS (2026-12-25) | T37-02 | EC-37-A2 |
| V37-03 | Issues `#38` & `#39` resolved: built-in `explore`/`general` in `allowedSubagents` (`19` total), zero `name: "general"` in named-persona calls or `C-20`/`T-07`, delegation precedence explicit, `ci-validate-personas.sh` Check 4 passes | `! grep -n 'name: "general"' modes/sdd-assistant.yaml rules/sdd-rules.md && grep -qE '^      - explore$' modes/sdd-assistant.yaml && grep -qE '^      - general$' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-25) | T37-03 | EC-37-B1 |
| V37-04 | Issue `#40` resolved: zero `use_skill` `skill:`/`input:` object calls in `modes/sdd-assistant.yaml`; all parameters expressed in prose alongside `skill_name` | `! grep -nE 'use_skill:.*(skill:\|input:)' modes/sdd-assistant.yaml && grep -q 'skill_name:' modes/sdd-assistant.yaml` | ✅ PASS (2026-12-25) | T37-04 | EC-37-B2 |
| V37-05 | Issues `#41`, `#43`, `#44`, `#47`, `#49` (and mode parts of `#42`, `#46`, `#50`) resolved in `modes/sdd-assistant.yaml` | `! grep -n 'rules/sdd-rules.md' modes/sdd-assistant.yaml && ! grep -n 'mode.*audit' modes/sdd-assistant.yaml && ! grep -n 'clean on \`main\`' modes/sdd-assistant.yaml && grep -q 'AVAILABLE SKILLS' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-25) | T37-05 | EC-37-C1 |
| V37-06 | Issues `#42` & `#46` resolved in `skills/task-review/`, `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md` | `! grep -rn 'rules/sdd-rules.md' skills/task-review/ agent_personas/task-reviewer.md && grep -q 'base_branch' agent_personas/release-preflight-checker.md && ./scripts/validate-skill.sh skills/task-review && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-25) | T37-06 | EC-37-C2 |
| V37-07 | Issues `#45`, `#48`, `#50` (and rules parts of `#42`, `#46`) resolved in `rules/sdd-rules.md` (`95` rules intact, conditional 5th section, zero undefined refs, `D-15` `none (<reason>)`, `D-22` `<base-branch>`, `D-25` Step 4) | `test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95 && grep -q '^## Skills-Repository Rules' rules/sdd-rules.md && ! grep -qE 'Gate V-03\|Workstream A\|Workstream B\|§3\.1' rules/sdd-rules.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-25) | T37-07 | EC-37-C3 |
| V37-08 | `install.sh` (`-u`/`--uninstall`) and `install.ps1` (`-Uninstall`/`-u`) implement surgical, idempotent removal across global & workspace scopes with `--dry-run`, env overrides, and offline/piped support | `bash -n install.sh && bash install.sh --help \| grep -q -- '--uninstall' && grep -q '\[Alias("u")\]' install.ps1 && ./scripts/ci-test.sh syntax` | ✅ PASS (2026-12-25) | T37-08, T37-09 | EC-37-D1 |
| V37-09 | Automated uninstall integration test suite passes (global, workspace, `--dry-run`, preservation of unrelated user assets, idempotency, offline piped run) | `test -x scripts/tests/test_install_uninstall.sh && bash scripts/tests/test_install_uninstall.sh && ./scripts/ci-test.sh all` | ✅ PASS (2026-12-25) | T37-10 | EC-37-D2 |
| V37-10 | All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-203`–`SPEC-209` `Implemented`) synchronized | `grep -q -- '--uninstall' AGENTS.md README.md docs/INSTALL.md && grep -q 'explore' AGENTS.md agent_personas/AGENTS.md docs/ARCHITECTURE.md && test "$(grep -cE '^\| SPEC-20[3-9] .*Implemented' specs/spec-index.md)" -eq 7` | ✅ PASS (2026-12-25) | T37-11 | EC-37-E1 |
| V37-11 | Full CI suite passes (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`) and all 13 GitHub issues (`#38`–`#50`) are closed citing resolving commit SHAs | `./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh`; `gh issue list --state open` shows `0` open issues in `#38`–`#50` | ✅ PASS (2026-12-25) | T37-12 | EC-37-E2 |
| V37-12 | Phase 37 `plan.md` & `tasks.md` `<= 1000` lines; frozen `phase-01`..`phase-36` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-37/plan.md specs/phases/phase-37/tasks.md` (both `<= 1000`); `git diff --name-status 35a7597 -- specs/phases/phase-01 specs/phases/phase-36 phase-file-examples` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-25) | T37-12, T37-13 | EC-37-E3 |

### Release Gates (V37-13 to V37-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V37-13 | `VERSION` is `1.31.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.31.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.31.0"`) | ✅ PASS (2026-12-25) | T37-13, T37-14 | EC-37-F1 |
| V37-14 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.31.0]`, and `./scripts/release.sh --dry-run 1.31.0` exits 0 | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.31.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.31.0` | ✅ PASS (2026-12-25) | T37-13, T37-14 | EC-37-F2 |
| V37-15 | Release PR passes all GitHub Actions checks (incl. `pwsh` AST check on `install.ps1` & `ci-validate-personas.sh` Check 4); tag `v1.31.0` & GitHub release published; Phase 37 frozen in place with 7-section `specs/phases/phase-37/notes.md` | `git tag -l v1.31.0`; `test -s specs/phases/phase-37/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-37/plan.md specs/phases/phase-37/tasks.md specs/phases/phase-37/validation.md` | ✅ PASS (2026-12-25) | T37-14 | EC-37-F3 |

---

## Evidence Section

<!-- Populated by T37-13 (pre-tag gates V37-01..V37-12) and T37-14 (release gates V37-13..V37-15).
     Label every entry as either "re-run" or "cited". -->

### V37-01 to V37-12 — Pre-tag Gates (✅ PASS — 2026-12-25)

- **V37-01 (cited — `T37-01`, `c7a3e3d`):** Recorded `DEC-P37-01`–`DEC-P37-06` (`6`), `RSK-P37-01`–`RSK-P37-05` (`5`), and `SPEC-203`–`SPEC-209` (`7`) with zero historical deletions; updated `specs/plan.md`; verified `in-progress` label and `#38` acceptance criteria on GitHub.
- **V37-02 (cited — `T37-02`, `f62d087`):** Amended `specs/constitution.md` to v1.22 and updated `specs/requirements.md` covering `--uninstall`/`-u`, built-in `explore`/`general` in `allowedSubagents`, conditional `Skills-Repository Rules` section, and `D-25` Step 4.
- **V37-03 (cited & re-run — `T37-03`, `e3b8bdf`):** Added built-in `explore` and `general` to `modes/sdd-assistant.yaml` `allowedSubagents:` (`19` total = `17` custom personas + `2` built-ins); rewrote named-persona `spawn_subagent` calls and `C-20`/`T-07`; added delegation precedence; allow-listed built-ins in `scripts/ci-validate-personas.sh` Check 4 (re-run green in `T37-13`); closed `#38` and `#39`.
- **V37-04 (cited — `T37-04`, `43c4177`):** Replaced all `use_skill` `skill:`/`input:` object calls in `modes/sdd-assistant.yaml` with `skill_name: "<skill>"` and conversational prose parameters; closed `#40`.
- **V37-05 (cited & re-run — `T37-05`, `5d0133e`):** Resolved `#41`, `#43`, `#44`, `#47`, `#49` and mode parts of `#42`, `#46`, `#50` in `modes/sdd-assistant.yaml` (canonical `.bob/` rules lookup + missing-rules error, `release-notes/RELEASE_NOTES.md`, aligned `release-prepare`, `<base-branch>`, grouped `AVAILABLE SKILLS`, workflow-scope precedence + optional labels, missing-`specs/` precondition); `ci-validate-personas.sh` re-run green in `T37-13`.
- **V37-06 (cited & re-run — `T37-06`, `c0e1684`):** Updated `skills/task-review/` and `agent_personas/task-reviewer.md` for installed `.bob/` paths (`#42`) and added optional `base_branch` to `agent_personas/release-preflight-checker.md` (`#46`); skill and persona validation re-run green via `ci-validate.sh` / `ci-validate-personas.sh` in `T37-13`.
- **V37-07 (cited & re-run — `T37-07`, `0bc910c`):** Reorganized skills-repo-only rules into conditional 5th `## Skills-Repository Rules` section preserving all `95` rule IDs in `- (Letter-##)` prefix format with zero undefined local refs (`#45`), updated `D-09` (`#42`), amended `D-15` (`none (<reason>)`, `#48`), defined 3-step `<base-branch>` resolution in `D-22` (`#46`), and added Step 4 missing-`specs/` fallback in `D-25` (`#50`); closed `#45`, `#48`, and multi-task `#42`/`#46`/`#50` citing all resolving SHAs; `ci-lint.sh` re-run green in `T37-13`.
- **V37-08 (cited & re-run — `T37-08` `469c56c`, `T37-09` `1ed5fd6`, `T37-10` `7b59341`):** Implemented surgical, idempotent `-u`/`--uninstall` (`install.sh`) and `-Uninstall`/`-u` (`install.ps1`) supporting global/workspace scopes, `--dry-run`, `--clean`, env overrides, and offline/piped execution (incl. post-clean empty dir fix in `7b59341`); syntax checks re-run green via `ci-test.sh all` in `T37-13`.
- **V37-09 (cited & re-run — `T37-10`, `7b59341`):** Added `scripts/tests/test_install_uninstall.sh` (`54/54` assertions passing covering global, workspace, `--dry-run`, preservation of unrelated user assets, idempotency, and offline piped runs), wired into `scripts/ci-test.sh`; re-run green via `ci-test.sh all` in `T37-13`.
- **V37-10 (cited — `T37-11`, `45e660e`):** Synchronized all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-203`–`SPEC-209` → `Implemented`).
- **V37-11 (cited & re-run — `T37-12`, `7d6336d`):** All `13/13` GitHub issues (`#38`–`#50`) closed citing resolving commit SHAs (`0` open, `0` `in-progress`); full CI suite (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) re-run green in `T37-13`.
- **V37-12 (cited & re-run — `T37-12` `7d6336d`, `T37-13`):** Re-run confirmed `specs/phases/phase-37/plan.md` (`200L`) and `tasks.md` (`614L`; `612L` at `7d6336d`) are both `<= 1000` lines; `git diff --name-status 35a7597 -- specs/phases/phase-01 specs/phases/phase-36 phase-file-examples` returned empty; `grep -c "^| RSK-.*🔴 Open" specs/risk-register.md` returned `0` after `T37-13` risk transitions.

### V37-13 to V37-15 — Release Gates (✅ PASS — 2026-12-25)

> **Rebase-merge note:** Pre-tag evidence entries (`V37-01`–`V37-12`) cite the original feature-branch SHAs recorded during `T37-01`–`T37-13`; PR `#52` rebase-merged onto `main` as `eb596d7`..`cc6c5a8`:
> `T37-01` `c7a3e3d` → `eb596d7`, `T37-02` `f62d087` → `b9108a8`, `T37-03` `e3b8bdf` → `a336e3f`, `T37-08` `469c56c` → `b72905c`, `T37-09` `1ed5fd6` → `347b33d`, `T37-04` `43c4177` → `c2b0cfd`, `T37-06` `c0e1684` → `adf2941`, `T37-07` `0bc910c` → `c15b3b5`, `T37-10` `7b59341` → `7079b4a`, `T37-05` `5d0133e` → `91bd3ec`, `T37-11` `45e660e` → `9f1a3a9`, `T37-12` `7d6336d` → `3c6815b`, `T37-13` `334bb69` → `cc6c5a8` (tagged `v1.31.0`).

- **V37-13 (re-run — `T37-14`, `cc6c5a8`):** `cat VERSION` returned `1.31.0` and `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.31.0"` (`README.md` `Current Version` synced to `1.31.0` in `T37-13`).
- **V37-14 (re-run & cited — `T37-13` `334bb69` → `cc6c5a8` / `T37-14`):** Re-run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.` and `grep -c "\[v1.31.0\]" CHANGELOG.md` returned `1`. Pre-tag `./scripts/release.sh --dry-run 1.31.0` exited `0` (cited from `T37-13`; post-tag re-run stops at preflight as expected because tag `v1.31.0` already exists at `cc6c5a8`).
- **V37-15 (cited & re-run — `T37-14`, 2026-12-25):** Release PR `#52` (`https://github.com/jflopez08/sdd-assistant-agent/pull/52`) passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint`: PASS `15s`, verifying `modes/sdd-assistant.yaml` `19` `allowedSubagents` = `17` custom personas + `2` built-in agents `explore`, `general`; `Skill Lint/lint`: PASS `1m3s`, including native `pwsh` AST parse check on `install.ps1`; `Skill Eval/Validate changed skill directories`: PASS `1m42s`) and rebase-merged onto `main` (`eb596d7`..`cc6c5a8`). Annotated tag `v1.31.0` (`cc6c5a8`) and GitHub Release (`https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.31.0`) published. Re-run `git tag -l v1.31.0` returned `v1.31.0`; `specs/phases/phase-37/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-37/notes.md` created and non-empty; `specs/plan.md`, `specs/phases/README.md`, and `DEC-P37-06` updated.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V37-01, V37-02 | pre-tag | 2 | 0 |
| B — Tool-Contract & Delegation Fixes (`#38`–`#40`) | V37-03, V37-04 | pre-tag | 2 | 0 |
| C — Paths, Release, Scoping & Missing `specs/` (`#41`–`#50`) | V37-05, V37-06, V37-07 | pre-tag | 3 | 0 |
| D — Surgical Installer Uninstall & Tests | V37-08, V37-09 | pre-tag | 2 | 0 |
| E — Governance Sync & Full Validation | V37-10, V37-11, V37-12 | pre-tag | 3 | 0 |
| F — Release `v1.31.0` & Freeze-in-Place Closeout | V37-13, V37-14, V37-15 | release | 3 | 0 |
| **Total** | **15** | — | **15** | **0** |
