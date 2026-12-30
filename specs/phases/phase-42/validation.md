# Validation — sdd-assistant-agent

**Phase:** 42 — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment

**Status:** 🔒 Frozen — 11 of 11 gates passed (8 pre-tag passed, 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-42/validation.md` and is never moved on phase rotation. At Phase 42 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-41/validation.md`](../phase-41/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 42
(`sdd-assistant` Issue Remediation `#114`–`#120` & Post-Phase-41 Contract Alignment; Release
`v1.36.0`). Every gate `V42-01` through `V42-11` maps directly to an `EC-42-*` exit criterion in
[`specs/phases/phase-42/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `f150234` (`VERSION` `1.35.0`, planned on `2026-12-29`).

**Two marking points:**
- **Pre-tag gates (`V42-01` to `V42-08`):** marked `✅ PASS` by `T42-08` after each evidence
  command has run; the annotated tag `v1.36.0` may be created only after all 8 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V42-09` to `V42-11`):** marked `✅ PASS` by `T42-09` after release
  publication and freeze-in-place closeout via `chore/phase-42-closeout`.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 42 Gate Tables

### Pre-tag Gates (V42-01 to V42-08)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V42-01 | `DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04`, and `SPEC-243`–`SPEC-247` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#114`–`#120` open baseline verified | `grep -c "^## DEC-P42-" specs/decisions.md` (`5`); `grep -c "^\| RSK-P42-" specs/risk-register.md` (`4`); `grep -cE "^\| SPEC-24[3-7] " specs/spec-index.md` (`5`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-29) | T42-01 | EC-42-A1 |
| V42-02 | `modes/sdd-assistant.yaml` splits `task-verifier` vs. `qa-runner-*` fail-fast/completion (`#116`) and pairs conditional Gate 5 (`C-19`) with Gate 3 (`C-17`) for `--strategy rebase` (`#119`) | `grep -q 'blocking_issues.*null' modes/sdd-assistant.yaml && grep -q 'Gate 5' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T42-02 | EC-42-A2 |
| V42-03 | `sdd-snapshot-agent.md` (`#118`), `release-qa-reviewer.md` (`#120`), and `git-workflows-runner.md` (`#117`*) updated; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) | `grep -q 'scaffold_next' agent_personas/sdd-snapshot-agent.md && grep -q 'optional' agent_personas/release-qa-reviewer.md && grep -q 'D-22' agent_personas/git-workflows-runner.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T42-03 | EC-42-B1 |
| V42-04 | Zero `"Architecture & Alignment"` hits (`#115`), zero `default: \`main\`` hits in `skills/` (`#117`), `clean_branches.sh` `D-22` fallback & `test_clean_branches.sh` pass | `! grep -rn 'Architecture & Alignment' skills/ modes/ agent_personas/ rules/ && ! grep -rn 'default: \`main\`' skills/ && bash skills/git-workflows/scripts/test_clean_branches.sh && for d in task-review git-workflows gh-cli-workflows; do ./scripts/validate-skill.sh "skills/${d}"; done && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T42-04 | EC-42-C1 |
| V42-05 | Zero stale `CHANGELOG.md` write refs across `skills/sdd-rotate-phase/` and `skills/sdd-status/` incl. `evals/train.json` (`#114`); `rotation-checklist.md:181` guard retained | `python3 -m json.tool skills/sdd-rotate-phase/evals/evals.json >/dev/null && python3 -m json.tool skills/sdd-status/evals/evals.json >/dev/null && python3 -m json.tool skills/sdd-status/evals/train.json >/dev/null && for d in sdd-rotate-phase sdd-status; do ./scripts/validate-skill.sh "skills/${d}"; done && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T42-05 | EC-42-C2 |
| V42-06 | Required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized; `SPEC-243`–`SPEC-247` `5/5 Implemented` | `test "$(grep -cE '^\| SPEC-24[3-7] .*Implemented' specs/spec-index.md)" -eq 5 && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T42-06 | EC-42-D1 |
| V42-07 | Full CI suite passes (`ci-lint.sh` Passes 1–5 across `227` files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), all 7 GitHub issues (`#114`–`#120`) closed citing SHAs (`0` open, `0` `in-progress`), DRY/portability/OS-awareness audit passes | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `gh issue list --state open` shows `0` in `#114`–`#120`; `0` `in-progress` | ✅ PASS (2026-12-29) | T42-07 | EC-42-D2 |
| V42-08 | Phase 42 `plan.md` & `tasks.md <= 1,000` lines; all 23 `SKILL.md <= 500` lines; frozen `phase-01`..`phase-41` unmodified vs `f150234`; zero open `🔴` risks | `wc -l specs/phases/phase-42/plan.md specs/phases/phase-42/tasks.md` (both `<= 1000`); `git diff --name-status f150234 -- specs/phases/phase-01 specs/phases/phase-41` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-29) | T42-07, T42-08 | EC-42-D3 |

### Release Gates (V42-09 to V42-11)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V42-09 | `VERSION` is `1.36.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.36.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.36.0"`) | ✅ PASS (2026-12-29) | T42-08, T42-09 | EC-42-E1 |
| V42-10 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.36.0]`, and `./scripts/release.sh --dry-run 1.36.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`; `grep -c "\[v1.36.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.36.0` | ✅ PASS (2026-12-29) | T42-08, T42-09 | EC-42-E2 |
| V42-11 | Release PR passes all GitHub Actions checks; tag `v1.36.0` & GitHub Release published; Phase 42 frozen in place with 7-section `specs/phases/phase-42/notes.md` via `chore/phase-42-closeout` | `git tag -l v1.36.0`; `gh release view v1.36.0`; `test -s specs/phases/phase-42/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-42/plan.md specs/phases/phase-42/tasks.md specs/phases/phase-42/validation.md` | ✅ PASS (2026-12-29) | T42-09 | EC-42-E3 |

---

## Evidence Section

<!-- Populated by T42-08 (pre-tag gates V42-01..V42-08) and T42-09 (release gates V42-09..V42-11).
     Label every entry as either "re-run" or "cited". -->

### V42-01 to V42-08 — Pre-tag Gates (✅ PASS — 2026-12-29)

- **V42-01 (cited — `T42-01`, `b0be49f`):** Recorded `DEC-P42-01`–`DEC-P42-05` (`5`), `RSK-P42-01`–`RSK-P42-04` (`4` + `V-RSK-P42-01..04`), and `SPEC-243`–`SPEC-247` (`5`) with zero historical deletions (`specs/risk-register.md` `v2.9`, `specs/spec-index.md` `v6.12`); `specs/plan.md` lists Phase 42 `🔵 In Progress`; verified `in-progress` label exists and `#114`–`#120` open baseline confirmed.
- **V42-02 (cited — `T42-02`, `7f2f08d`):** Updated `modes/sdd-assistant.yaml` (`838L`, `+5/-4`): split Stage 2 (`L561`) and Completion Criteria (`L585`) for `task-verifier` (`overall_status`) vs. `qa-runner-*` (`blocking_issues` non-`null` / failing findings, `#116`); paired conditional Gate 5 (`C-19`, naming the personal branch for `--force-with-lease`) alongside Gate 3 (`C-17`) in Stage 5 (`L576`) and Example 3 (`L740`) for `--strategy rebase` (`#119`); `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and `ci-lint.sh` (`227/227`) exited `0`.
- **V42-03 (cited — `T42-03`, `e0f538d`):** Updated `agent_personas/sdd-snapshot-agent.md` (`+11/-9`: optional `scaffold_next` in `full`/`post-merge` only, no-overwrite guard, `files_written` reuse, no invented date, `execute` omitted, `#118`), `agent_personas/release-qa-reviewer.md` (`+3/-4`: optional/self-discovered `project context`, `<VERSION>` required, `#120`), and `agent_personas/git-workflows-runner.md` (`+2/-2`: script-level `D-22` fallback, `#117`*); `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and `ci-lint.sh` (`227/227`) exited `0`.
- **V42-04 (cited — `T42-04`, `e37fccb`):** Unified all 5 canonical dimension names including `"Architecture & Maintainability"` across `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` (`#115`); replaced `default: main` with `*(resolved per \`D-22\`)*` in both `pr-body.md` templates (`git-workflows`, `gh-cli-workflows`, `#117`); updated `skills/git-workflows/scripts/clean_branches.sh` (`+45/-10`) with script-level `D-22` fallback supporting remote-only refs and `exit 1` `--base` hint; `skills/git-workflows/scripts/test_clean_branches.sh` passed `14/14`; `validate-skill.sh` `3/3` and `ci-lint.sh` (`227/227`) exited `0`.
- **V42-05 (cited — `T42-05`, `54a7428`):** Cleaned `15` stale `CHANGELOG.md` write-ref files across `skills/sdd-rotate-phase/` (incl. `evals/train.json:51`) and `skills/sdd-status/` (incl. `templates/status-commit-message.md:22,74`, `templates/status-report.md`, `evals/train.json:23,27`, `references/commit-patterns.md:121`, OS-aware read-only `references/troubleshooting.md` §9) (`#114`); retained `rotation-checklist.md:181` read-only guard; `python3 -m json.tool` `3/3`, `validate-skill.sh` `2/2`, and `ci-lint.sh` (`227/227`) exited `0`.
- **V42-06 (cited — `T42-06`, `adc7b4c`):** Synchronized `9` governance/docs files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md` keeping `Current Version` at `1.35.0` until `T42-08`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview` only, and `specs/spec-index.md` `v6.13` with `SPEC-243`–`SPEC-247` `5/5 Implemented`); `rules/AGENTS.md`, `specs/AGENTS.md`, and `docs/INSTALL.md` audited clean; `ci-lint.sh` (`227/227`) exited `0`.
- **V42-07 (cited — `T42-07`, `2bfeeb2`):** Full CI suite exited `0` (`ci-lint.sh` Passes 1–5 across `23/23` skills, `23/23` phase specs, `95` rules, and `227/227` portable files = `42` primary + `185` support; `ci-validate.sh` `23/23`; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`; `ci-test.sh all`: `13/13` gh, `24/24` commit, `14/14` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `21/21` `.sh` syntax; `pwsh` skipped locally); GitHub audit verified `7/7` issues (`#114`–`#120`) `CLOSED` citing resolving commit SHAs with `0` `in-progress`; zero `"Architecture & Alignment"` hits and zero `default: main` hits in `skills/`; empty frozen diff vs `f150234`.
- **V42-08 (re-run — `T42-08`):** Re-run `wc -l specs/phases/phase-42/plan.md specs/phases/phase-42/tasks.md` confirmed `120L` and `387L` (both `<= 1,000` lines); max `SKILL.md` is `420L` (`skills/subagent-creator/SKILL.md`, `<= 500` lines); `git diff --name-status f150234 -- specs/phases/phase-01 specs/phases/phase-41` returned empty; `grep -c "^| RSK-.*🔴 Open" specs/risk-register.md` returned `0` after transitioning `RSK-P42-01`–`RSK-P42-04` to `🟢 Mitigated` and `V-RSK-P42-01`–`V-RSK-P42-04` to `✅ PASS (2026-12-29)`.

### V42-09 to V42-11 — Release Gates (✅ PASS — 2026-12-29)

> **Rebase-merge note:** Pre-tag evidence entries (`V42-01`–`V42-08`) cite the original branch SHAs recorded during `T42-01`–`T42-08` on `phase/42-issue-remediation`; PR `#122` rebase-merged onto `main` as `a0b55db`..`cbf9a21`:
> `T42-01` `b0be49f` → `a0b55db`, `T42-02` `7f2f08d` → `1cae654`, `T42-03` `e0f538d` → `51de2a7`, `T42-05` `54a7428` → `c0d576a`, `T42-04` `e37fccb` → `c258e92`, `T42-06` `adc7b4c` → `f6423b9`, `T42-07` `2bfeeb2` → `f49e0a4`, `T42-08` `84c04bf` → `cbf9a21` (tagged `v1.36.0`, annotated tag object `e6cfe35` / `e6cfe350fc486696d6f13f8d50fc8fabbf61d034`).

- **V42-09 (re-run — `T42-09`, `cbf9a21`):** `cat VERSION` returned `1.36.0` and `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.36.0"` (`README.md` `Current Version` synced to `1.36.0` in `T42-08`).
- **V42-10 (re-run & cited — `T42-08` `84c04bf` → `cbf9a21` / `T42-09`):** Re-run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.` (exit `0`) and `grep -c "\[v1.36.0\]" CHANGELOG.md` returned `1` (head entry `## [v1.36.0] - 2026-12-29`). Pre-tag `./scripts/release.sh --dry-run 1.36.0` exited `0` and full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) exited `0` (cited from `T42-08`; post-tag tag `v1.36.0` already exists at `cbf9a21`).
- **V42-11 (cited & re-run — `T42-09`, 2026-12-29):** Release PR `#122` (`https://github.com/jflopez08/sdd-assistant-agent/pull/122`) passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint`: PASS `12s`; `Skill Eval/Validate changed skill directories`: PASS `1m14s`; `Skill Lint/lint`: PASS `1m24s`) and rebase-merged onto `main` (`a0b55db`..`cbf9a21`). Annotated tag `v1.36.0` (tag object `e6cfe35` / `e6cfe350fc486696d6f13f8d50fc8fabbf61d034`, commit `cbf9a21`) verified reachable on `origin` and GitHub Release (`https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.36.0`, `tagName: "v1.36.0"`, `publishedAt: "2026-12-30T01:40:10Z"`) published (cited). Post-publish QA checks passed: remote tag reachable `[PASS]`, GitHub Release visible `[PASS]`, `CHANGELOG.md` head entry `## [v1.36.0] - 2026-12-29` `[PASS]` (cited); re-run `grep -c "v1.36.0" install.sh install.ps1` returned `0` for both (`install.sh:0`, `install.ps1:0` — neither embeds a hardcoded version string); `7/7` issues (`#114`–`#120`) `CLOSED` citing resolving commit SHAs with `0` lingering `in-progress` labels (cited). Re-run `git tag -l v1.36.0` returned `v1.36.0`, `git rev-parse --short v1.36.0` returned `e6cfe35`, and `git rev-parse --short v1.36.0^{commit}` returned `cbf9a21`; `specs/phases/phase-42/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-42/notes.md` created and non-empty; `specs/plan.md`, `specs/phases/README.md`, and `DEC-P42-05` updated via `chore/phase-42-closeout`.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Mode Remediation | V42-01, V42-02 | pre-tag | 2 | 0 |
| B — Agent Personas Remediation | V42-03 | pre-tag | 1 | 0 |
| C — Skills Remediation | V42-04, V42-05 | pre-tag | 2 | 0 |
| D — Governance Sync & Full Validation | V42-06, V42-07, V42-08 | pre-tag | 3 | 0 |
| E — Release `v1.36.0` & Freeze-in-Place Closeout | V42-09, V42-10, V42-11 | release | 3 | 0 |
| **Total** | **11** | — | **11** | **0** |
