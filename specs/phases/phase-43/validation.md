# Validation — sdd-assistant-agent

**Phase:** 43 — `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment

**Status:** 🔒 Frozen — 13 of 13 gates passed (10 pre-tag passed, 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-43/validation.md` and is never moved on phase rotation. At Phase 43 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-42/validation.md`](../phase-42/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 43
(`sdd-assistant` Issue Remediation `#124`–`#136` & Post-Phase-42 Contract Alignment; Release
`v1.37.0`). Every gate `V43-01` through `V43-13` maps directly to an `EC-43-*` exit criterion in
[`specs/phases/phase-43/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `0c5428c` (`VERSION` `1.36.0`, planned on `2026-12-29`).

**Two marking points:**
- **Pre-tag gates (`V43-01` to `V43-10`):** marked `✅ PASS` by `T43-10` after each evidence
  command has run; the annotated tag `v1.37.0` may be created only after all 10 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V43-11` to `V43-13`):** marked `✅ PASS` by `T43-11` after release
  publication and freeze-in-place closeout via `chore/phase-43-closeout`.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 43 Gate Tables

### Pre-tag Gates (V43-01 to V43-10)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V43-01 | `DEC-P43-01`–`DEC-P43-06`, `RSK-P43-01`–`RSK-P43-05`, and `SPEC-248`–`SPEC-253` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#124`–`#136` open baseline verified | `grep -c "^## DEC-P43-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P43-" specs/risk-register.md` (`5`); `grep -cE '^\\\| SPEC-2(4[8-9]\|5[0-3]) ' specs/spec-index.md` (`6`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-29) | T43-01 | EC-43-A1 |
| V43-02 | `rules/sdd-rules.md` updated for `#124`* (`C-20`), `#125`* (`D-25` Step 1.5), `#126`* (`T<NN>-<XX>` / `D-03`), and `#136` (Pass-4-safe Markdown lookup table, boundary, `###` sub-headings) and passes `ci-lint.sh` Pass 4 (`95` rules) & Pass 5 | `grep -q 'single-file orchestration bookkeeping' rules/sdd-rules.md && grep -q 'docs/phase-<NN>-plan' rules/sdd-rules.md && grep -q 'T02-01' rules/sdd-rules.md && ! grep -q 'T2-01' rules/sdd-rules.md && grep -q '### Skills-Repository Documentation' rules/sdd-rules.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T43-02 | EC-43-A2 |
| V43-03 | `modes/sdd-assistant.yaml` remediates `#124` (`C-20` parity), `#126`* (`T03-01`), `#127` (`--no-pr`/`--base` & `diff_range`), `#132` (`scope: "commit-lint"` + `FAIL`/`blocking_issues` gate), and `#133` (`run_full_suite` split) | `grep -q 'single-file orchestration bookkeeping' modes/sdd-assistant.yaml && ! grep -q 'T3A-01' modes/sdd-assistant.yaml && grep -q 'diff_range' modes/sdd-assistant.yaml && grep -q 'scope: \\"commit-lint\\"' modes/sdd-assistant.yaml && grep -q 'run_full_suite: false' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T43-03 | EC-43-B1 |
| V43-04 | `modes/sdd-assistant.yaml` remediates `#128` (Standalone Operations table), `#129` (Knowledge Capture owners & OS-aware sync), `#130` (Release Stage 2 Gate 5), `#131` (Release phase/rotation order), `#134` (Examples 1/2/4 + banner), and `#135` (Purpose wording) | ``grep -q 'STANDALONE OPERATIONS' modes/sdd-assistant.yaml && grep -q 'D-21' modes/sdd-assistant.yaml && grep -q 'five-stage pipeline' modes/sdd-assistant.yaml && grep -q 'audited by `sdd-spec-validator`' modes/sdd-assistant.yaml && grep -q 'Abbreviated walkthroughs' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`` | ✅ PASS (2026-12-29) | T43-05 | EC-43-B2 |
| V43-05 | `sdd-snapshot-agent.md`, `sdd-spec-validator.md` (`#125`*), and `task-verifier.md` (`#126`*) updated; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) | `grep -q 'chore/phase-<NN>-closeout' agent_personas/sdd-snapshot-agent.md && grep -q 'docs/phase-<NN>-plan' agent_personas/sdd-spec-validator.md && ! grep -rnE 'T[0-9]+[A-Z]-[0-9]+' agent_personas/ && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T43-04 | EC-43-C1 |
| V43-06 | `skills/sdd-rotate-phase/SKILL.md` and `skills/sdd-plan/SKILL.md` document `D-25` Step 1 `--phase <NN>` for `chore/`/`docs/` branches (`#125`); `task-review`/`task-merge` phase-PR gate regex untouched | `grep -q 'chore/phase-<NN>-closeout' skills/sdd-rotate-phase/SKILL.md && grep -q 'docs/phase-<NN>-plan' skills/sdd-plan/SKILL.md && grep -q '\^(feature/)?phase\[-/\]?0\*(\[0-9\]+)' skills/task-review/SKILL.md && grep -q '\^(feature/)?phase\[-/\]?0\*(\[0-9\]+)' skills/task-merge/SKILL.md && ! grep -rn 'phase\[-/\]' skills/task-review/ skills/task-merge/ \| grep -qE 'chore\|docs' && for d in sdd-rotate-phase sdd-plan; do ./scripts/validate-skill.sh "skills/${d}"; done && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T43-06 | EC-43-D1 |
| V43-07 | All 6 remaining skills (`19` files) cleaned of `T<N><Letter>-XX` IDs (`#126`); zero `t[0-9]+[a-z]-[0-9]+` (case-insensitive) hits repo-wide; all eval JSON valid | `! grep -rniE 't[0-9]+[a-z]-[0-9]+' rules/ modes/ agent_personas/ skills/ && for f in skills/{git-workflows,sdd-status,task-implement,task-merge,task-review,task-verify}/evals/*.json; do python3 -m json.tool "$f" >/dev/null; done && for d in git-workflows sdd-status task-implement task-merge task-review task-verify; do ./scripts/validate-skill.sh "skills/${d}"; done && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T43-07 | EC-43-D2 |
| V43-08 | All required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized; `SPEC-248`–`SPEC-253` `6/6 Implemented` | `test "$(grep -cE '^\\\| SPEC-2(4[8-9]\|5[0-3]) .*Implemented' specs/spec-index.md)" -eq 6 && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-29) | T43-08 | EC-43-E1 |
| V43-09 | Full CI suite passes (`ci-lint.sh` Passes 1–5 across `95` rules & `227` files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), all 13 GitHub issues (`#124`–`#136`) closed citing SHAs (`0` open, `0` `in-progress`), DRY/portability/OS-awareness audit passes | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `gh issue list --state open` shows `0` in `#124`–`#136`; `0` `in-progress` | ✅ PASS (2026-12-29) | T43-09 | EC-43-E2 |
| V43-10 | Phase 43 `plan.md` & `tasks.md <= 1,000` lines; all 23 `SKILL.md <= 500` lines; frozen `phase-01`..`phase-42` unmodified vs `0c5428c`; zero open `🔴` risks | `wc -l specs/phases/phase-43/plan.md specs/phases/phase-43/tasks.md` (both `<= 1000`); `git diff --name-status 0c5428c -- specs/phases/ ':!specs/phases/phase-43' ':!specs/phases/README.md'` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-29) | T43-09, T43-10 | EC-43-E3 |

### Release Gates (V43-11 to V43-13)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V43-11 | `VERSION` is `1.37.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.37.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.37.0"`) | ✅ PASS (2026-12-29) | T43-10, T43-11 | EC-43-F1 |
| V43-12 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.37.0]`, and `./scripts/release.sh --dry-run 1.37.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`; `grep -c "\[v1.37.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.37.0` | ✅ PASS (2026-12-29) | T43-10, T43-11 | EC-43-F2 |
| V43-13 | Release PR passes all GitHub Actions checks; tag `v1.37.0` & GitHub Release published; Phase 43 frozen in place with 7-section `specs/phases/phase-43/notes.md` via `chore/phase-43-closeout` | `git tag -l v1.37.0`; `gh release view v1.37.0`; `test -s specs/phases/phase-43/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-43/plan.md specs/phases/phase-43/tasks.md specs/phases/phase-43/validation.md` | ✅ PASS (2026-12-29) | T43-11 | EC-43-F3 |

---

## Evidence Section

<!-- Populated by T43-10 (pre-tag gates V43-01..V43-10) and T43-11 (release gates V43-11..V43-13).
     Label every entry as either "re-run" or "cited". -->

### V43-01 to V43-10 — Pre-tag Gates (✅ PASS — 2026-12-29)

- **V43-01 (cited — `T43-01`, `4b6883b`):** Recorded `DEC-P43-01`–`DEC-P43-06` (`6`), `RSK-P43-01`–`RSK-P43-05` (`5` + `V-RSK-P43-01..05`), and `SPEC-248`–`SPEC-253` (`6`) with zero historical deletions; `specs/plan.md` lists Phase 43 `🔵 In Progress`; verified `in-progress` label exists and `13` issues (`#124`–`#136`) open baseline confirmed.
- **V43-02 (cited — `T43-02`, `743a1af`):** Updated `rules/sdd-rules.md` (`136` → `155` lines, `+25/-6`): `#136` header 4-row Markdown lookup table, OS-aware `D-08`/`D-09` vs. `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary sentence, and `3` `###` conditional sub-headings; `#124`* bounded `C-20` small-edit clause; `#125`* `D-25` Step 1.5 note for `chore/`/`docs/` branches; `#126`* canonical numeric `T<NN>-<XX>` & `D-03` `T02-01`; all 5 grep assertions and `ci-lint.sh` Passes 4–5 (`95` rules `50/45`, `0` malformed bullets, `0` trailing suffixes, `227/227` portable files) exited `0`.
- **V43-03 (cited — `T43-03`, `966d6d8`):** Updated `modes/sdd-assistant.yaml` (`842L`, `+19/-15`): `#124` bounded `C-20` small-edit clause; `#126`* `T3A-01` → `T03-01`; `#127` `--no-pr`/`--base` Inputs, Stage 5 `diff_range` & deferred merge; `#132` Stage 3 & Example 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL` Gate 1 block; `#133` Stage 2 & Example 3 `run_full_suite: false` with `qa-runner-*` (`scope: "all"`) / `run_full_suite: true` fallback; all 5 grep assertions, `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `ci-lint.sh` (`227/227`) exited `0`.
- **V43-04 (cited — `T43-05`, `931dab0`):** Updated `modes/sdd-assistant.yaml` (`874L`, `+86/-54`): `#128` 5-row `STANDALONE OPERATIONS` quick-dispatch table; `#129` explicit Knowledge Capture owners + `D-21` + OS-aware portable `sdd-rules.md` sync; `#130` Release Stage 2/Example 4/Error Recovery Gate 5 (`C-19`) paired with Gate 3 (`C-17`) for `--strategy rebase`; `#131` optional `phase` input, active/frozen/no-`specs/` prerequisites & conflict-free release/rotation orderings; `#134` authoritative `Abbreviated walkthroughs` banner + Examples 1/2/4 updates; `#135` Bootstrap (`audited by \`sdd-spec-validator\``) & Release (`five-stage pipeline`) Purpose wording; all 5 grep assertions, `ci-validate-personas.sh` (`17/17` + `19`), `ci-lint.sh` (`227/227`), and YAML sanity check exited `0`.
- **V43-05 (cited — `T43-04`, `a7c2c7f`):** Activated `subagent-creator` (`D-09`); updated `agent_personas/sdd-snapshot-agent.md` (`101L`, `+1`: `#125`* `chore/phase-<NN>-closeout` & `post-merge` note), `agent_personas/sdd-spec-validator.md` (`115L`, `+1`: `#125`* `chore/phase-<NN>-closeout` / `docs/phase-<NN>-plan` note), and `agent_personas/task-verifier.md` (`85L`, `+2/-2`: `#126`* `T3A-01` → `T03-01` / `T<NN>-<XX>`); all 3 grep assertions, `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `ci-lint.sh` (`227/227`) exited `0`.
- **V43-06 (cited — `T43-06`, `918ccc9`):** Activated `skill-creator` (`D-08`); added 1-line `D-25` Step 1 explicit `--phase <NN>` cross-reference under Step 1.5 in `skills/sdd-rotate-phase/SKILL.md` (`329L`, `+1`: `chore/phase-<NN>-closeout` & `post-merge`) and `skills/sdd-plan/SKILL.md` (`267L`, `+1`: `docs/phase-<NN>-plan`) without widening `^(feature/)?phase[-/]?0*([0-9]+)`; all 5 grep assertions (incl. `task-review`/`task-merge` regex checks), `validate-skill.sh` `2/2`, and `ci-lint.sh` (`227/227`) exited `0`.
- **V43-07 (cited — `T43-07`, `0523b01`):** Activated `skill-creator` (`D-08`); replaced `96` workstream-suffixed task IDs / branch names (`t[0-9]+[a-z]-[0-9]+` → zero-padded numeric `T<NN>-<XX>` / `t<NN>-<XX>`) + `3` companion `T<N>-XX` → `T<NN>-<XX>` grammar updates across `19` files in 6 remaining skills (`git-workflows`, `sdd-status`, `task-implement`, `task-merge`, `task-review`, `task-verify`; `+89/-89`); `0` `t[0-9]+[a-z]-[0-9]+` hits across `rules/`, `modes/`, `agent_personas/`, `skills/`; all `evals/*.json` valid (`python3 -m json.tool`); `validate-skill.sh` `6/6`; `ci-lint.sh` (`227/227`) exited `0`.
- **V43-08 (cited — `T43-08`, `574122d`):** Synchronized `9` governance/docs files (`AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md` keeping `Current Version` at `1.36.0` until `T43-10`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview` only keeping Phase 43 `🔵 In Progress` until `T43-11`, and `specs/spec-index.md` `v6.15` promoting `SPEC-248`–`SPEC-253` `6/6 Implemented`); `3` files audited clean (`scripts/AGENTS.md`, `specs/AGENTS.md`, `docs/INSTALL.md`); `ci-lint.sh` (`227/227`) exited `0`.
- **V43-09 (cited — `T43-09`, `6eb11af`):** Full CI exited `0` (`ci-lint.sh` Passes 1–5 across `23/23` skills, `25/25` phase specs, `95` rules, and `227/227` portable files = `42` primary + `185` support; `ci-validate.sh` `23/23`; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`; `ci-test.sh all`: `13/13` gh, `24/24` commit, `14/14` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `.sh` syntax pass; `pwsh` skipped locally); GitHub audit verified `13/13` issues (`#124`–`#136`) `CLOSED` citing resolving commit SHAs with `0` `in-progress`; `0` `t[0-9]+[a-z]-[0-9]+` hits; empty frozen diff vs `0c5428c`.
- **V43-10 (re-run — `T43-10`):** Re-run `wc -l specs/phases/phase-43/plan.md specs/phases/phase-43/tasks.md` confirmed `130L` and `474L` (both `<= 1,000` lines); max `SKILL.md` is `420L` (`skills/subagent-creator/SKILL.md`, `<= 500` lines); `git diff --name-status 0c5428c -- specs/phases/ ':!specs/phases/phase-43' ':!specs/phases/README.md'` returned empty; `grep -c "^| RSK-.*🔴 Open" specs/risk-register.md` returned `0` after transitioning `RSK-P43-01`–`RSK-P43-05` to `🟢 Mitigated` and `V-RSK-P43-01`–`V-RSK-P43-05` to `✅ PASS (2026-12-29)`.

### V43-11 to V43-13 — Release Gates (✅ PASS — 2026-12-29)

> **Rebase-merge note:** Pre-tag evidence entries (`V43-01`–`V43-10`) cite the original branch SHAs recorded during `T43-01`–`T43-10` on `phase/43-issue-remediation-124-136`; PR `#144` rebase-merged onto `main` as `2139126`..`6ebd5f3`:
> `T43-01` `4b6883b` → `2139126`, `T43-02` `743a1af` → `43c55e5`, `T43-03` `966d6d8` → `a8b83af`, `T43-04` `a7c2c7f` → `1bfaf49`, `T43-05` `931dab0` → `d72eaf6`, `T43-06` `918ccc9` → `5fb085e`, `T43-07` `0523b01` → `49b5ca7`, `T43-08` `574122d` → `2e7b15f`, `T43-09` `6eb11af` → `e992c36`, `T43-10` `0ff3a11` → `6ebd5f3` (tagged `v1.37.0`, annotated tag object `23eba09` / `23eba09b1013bb3edbd45b0c54fda8133e7874c0`).

- **V43-11 (re-run — `T43-11`, `6ebd5f3`):** `cat VERSION` returned `1.37.0` and `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.37.0"` (`README.md` `Current Version` synced to `1.37.0` in `T43-10`).
- **V43-12 (re-run & cited — `T43-10` `0ff3a11` → `6ebd5f3` / `T43-11`):** Re-run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.` (exit `0`) and `grep -c "\[v1.37.0\]" CHANGELOG.md` returned `1` (head entry `## [v1.37.0] - 2026-12-29`). Pre-tag `./scripts/release.sh --dry-run 1.37.0` exited `0` and full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) exited `0` (cited from `T43-10`; post-tag tag `v1.37.0` already exists at `6ebd5f3`).
- **V43-13 (cited & re-run — `T43-11`, 2026-12-29):** Release PR `#144` (`https://github.com/jflopez08/sdd-assistant-agent/pull/144`) passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint`: PASS `13s`; `Skill Lint/lint`: PASS `1m1s`; `Skill Eval/Validate changed skill directories`: PASS `1m27s`) and rebase-merged onto `main` (`2139126`..`6ebd5f3`). Annotated tag `v1.37.0` (tag object `23eba09` / `23eba09b1013bb3edbd45b0c54fda8133e7874c0`, commit `6ebd5f3`) verified reachable on `origin` (`refs/tags/v1.37.0`) and GitHub Release (`https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.37.0`, `tagName: "v1.37.0"`, `publishedAt: "2026-12-30T04:35:26Z"`) published (cited). Post-publish QA checks passed: remote tag reachable `[PASS]`, GitHub Release visible `[PASS]`, `CHANGELOG.md` head entry `## [v1.37.0] - 2026-12-29` `[PASS]` (cited); re-run `grep -c "v1.37.0" install.sh install.ps1` returned `0` for both (`install.sh:0`, `install.ps1:0` — neither embeds a hardcoded version string); `13/13` issues (`#124`–`#136`) `CLOSED` citing resolving commit SHAs with `0` lingering `in-progress` labels (cited). Re-run `git tag -l v1.37.0` returned `v1.37.0`, `git rev-parse --short v1.37.0` returned `23eba09`, and `git rev-parse --short v1.37.0^{commit}` returned `6ebd5f3`; `specs/phases/phase-43/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-43/notes.md` created and non-empty; `specs/plan.md`, `specs/phases/README.md`, and `DEC-P43-06` updated via `chore/phase-43-closeout`.

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Rules Remediation | V43-01, V43-02 | pre-tag | 2 | 0 |
| B — Mode Orchestration Remediation | V43-03, V43-04 | pre-tag | 2 | 0 |
| C — Agent Personas Remediation | V43-05 | pre-tag | 1 | 0 |
| D — Skills Remediation | V43-06, V43-07 | pre-tag | 2 | 0 |
| E — Governance Sync & Full Validation | V43-08, V43-09, V43-10 | pre-tag | 3 | 0 |
| F — Release `v1.37.0` & Freeze-in-Place Closeout | V43-11, V43-12, V43-13 | release | 3 | 0 |
| **Total** | **13** | — | **13** | **0** |
