# Validation — sdd-assistant-agent

**Phase:** 45 — `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars

**Status:** 🔵 Active — 7 of 11 gates passed (7 of 8 pre-tag passed, 0 of 3 release passed)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-45/validation.md` and is never moved on phase rotation. At Phase 45 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-44/validation.md`](../phase-44/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 45
(`sdd-assistant` Issue Remediation `#157`–`#162`, Named Confirmation Gates & Literal Mode Block
Scalars; Release `v1.39.0`). Every gate `V45-01` through `V45-11` maps directly to an `EC-45-*`
exit criterion in [`specs/phases/phase-45/plan.md`](plan.md) and owning task(s) in
[`specs/phases/phase-45/tasks.md`](tasks.md).

**Baseline ref:** Planning baseline commit `61ce4e3d70edbbbd7c108f6c6a429fb5ca182d3e` (`61ce4e3`,
`VERSION` `1.38.0`, planned on `2026-12-31`).

**Two marking points:**
- **Pre-tag gates (`V45-01` to `V45-08`):** marked `✅ PASS` by `T45-09` after each evidence
  command has run; the annotated tag `v1.39.0` may be created only after all 8 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V45-09` to `V45-11`):** marked `✅ PASS` by `T45-10` after release
  publication and freeze-in-place closeout via `chore/phase-45-closeout`.

**Evidence labelling:** Each gate entry below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 45 Gate Tables

### Pre-tag Gates (V45-01 to V45-08)

| Gate | Description | Evidence command | Status | Owner | EC |
|---|---|---|---|---|---|
| V45-01 | `DEC-P45-01`–`DEC-P45-05`, `RSK-P45-01`–`RSK-P45-05`, and `SPEC-261`–`SPEC-266` recorded with zero historical deletions; `specs/plan.md`, label baseline & 6 open issues (`#157`–`#162`) verified | `grep -c "^## DEC-P45-" specs/decisions.md` (`5`); `grep -c "^\| RSK-P45-" specs/risk-register.md` (`5`); `grep -cE '^\| SPEC-26[1-6] ' specs/spec-index.md` (`6`); `gh label list \| grep -q "in-progress"` | ✅ PASS (2026-12-31) | T45-01 | EC-45-A1 |
| V45-02 | `specs/constitution.md` (`v1.27` §2.6, §7.7, §9.2 per `D-21`) & `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, `D-15`) updated to named gates keeping `95` rules & `ci-lint.sh` Pass 4 green (`#162`*) | `! grep -niE '\bgates?[[:space:]]*[1-5]\b' rules/sdd-rules.md && grep -q '`GATE-COMMIT`' rules/sdd-rules.md && grep -q 'stopped at GATE-COMMIT' rules/sdd-rules.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-31) | T45-02 | EC-45-A2 |
| V45-03 | `modes/sdd-assistant.yaml` updated for `#157` (`sdd-plan` `[delegated: ...]`), `#158`* (`branch` derivation), `#159`*/`#160`* (`whenToUse: \|-` & `customInstructions: \|-`), `#161` (`blocking_findings`/`non_blocking_findings`), and `#162`* (all `50` gate refs + unnumbered list), passing `ci-validate-personas.sh` & `ci-lint.sh` | `! grep -niE '\bgates?[[:space:]]*[1-5]\b' modes/sdd-assistant.yaml && grep -q '^    whenToUse: \|-$' modes/sdd-assistant.yaml && grep -q '^    customInstructions: \|-$' modes/sdd-assistant.yaml && grep -q 'delegated: sdd-spec-author' modes/sdd-assistant.yaml && grep -q 'blocking_findings.*non_blocking_findings' modes/sdd-assistant.yaml && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-31) | T45-03 | EC-45-B1 |
| V45-04 | `agent_personas/sdd-snapshot-agent.md` (`#158`* Option A + Mode A halt, zero `execute`) & `agent_personas/git-workflows-runner.md` (`#162`*) updated via `subagent-creator` (`D-09`), passing `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) | `! grep -niE '\bgates?[[:space:]]*[1-5]\b' agent_personas/*.md && ! grep -q '^  - execute$' agent_personas/sdd-snapshot-agent.md && grep -q '`GATE-PUSH`' agent_personas/git-workflows-runner.md && ./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-31) | T45-04 | EC-45-B2 |
| V45-05 | All `11` files across `skills/{sdd-rotate-phase,git-workflows,task-merge,release-publish,sdd-status}/` updated (`#158`, `#162`*) via `skill-creator` (`D-08`), all `SKILL.md <= 500L` (`S-23`) and `validate-skill.sh` PASS | `! grep -rniE '\bgates?[[:space:]]*[1-5]\b' skills/ && for d in sdd-rotate-phase git-workflows task-merge release-publish sdd-status; do test "$(wc -l < "skills/${d}/SKILL.md")" -le 500 && ./scripts/validate-skill.sh "skills/${d}"; done && python3 -m json.tool skills/task-merge/evals/evals.json >/dev/null && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-31) | T45-05 | EC-45-C1 |
| V45-06 | `scripts/tests/test_install_uninstall.sh` verifies installed `custom_modes.yaml` multi-line table/list/header/trigger preservation (`#159`, `#160`) and `scripts/ci-lint.sh` Pass 5 blocks `\bgates?\s*[1-5]\b` across all `227` runtime/support files (`#162`*) | `bash -n scripts/tests/test_install_uninstall.sh scripts/ci-lint.sh && ./scripts/tests/test_install_uninstall.sh && ./scripts/ci-lint.sh && ./scripts/ci-test.sh syntax` | ✅ PASS (2026-12-31) | T45-06 | EC-45-C2 |
| V45-07 | All required governance files (`docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized with zero active numbered-gate refs; `SPEC-261`–`SPEC-266` `6/6 Implemented` (`#162`) | `test "$(grep -cE '^\| SPEC-26[1-6] .*Implemented' specs/spec-index.md)" -eq 6 && ! grep -rniE '\bgates?[[:space:]]*[1-5]\b' rules/ modes/ agent_personas/ skills/ CONTRIBUTING.md README.md AGENTS.md rules/AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md scripts/AGENTS.md specs/AGENTS.md && ./scripts/ci-lint.sh` | ✅ PASS (2026-12-31) | T45-07 | EC-45-D1 |
| V45-08 | Full CI (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) green; `6/6` issues (`#157`–`#162`) closed citing SHAs (`0` active status/`in-progress`); `phase-45/{plan,tasks}.md <= 1,000L`, `23/23` `SKILL.md <= 500L`, frozen `phase-01`–`phase-44` unmodified vs `61ce4e3`, `0` open `🔴` risks | `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`; `wc -l specs/phases/phase-45/plan.md specs/phases/phase-45/tasks.md` (`<= 1000`); `git diff --name-status 61ce4e3 -- specs/phases/ ':!specs/phases/phase-45' ':!specs/phases/README.md'` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T45-08, T45-09 | EC-45-D2 |

### Release Gates (V45-09 to V45-11)

| Gate | Description | Evidence command | Status | Owner | EC |
|---|---|---|---|---|---|
| V45-09 | `VERSION` is `1.39.0` and all `23` `skills/*/SKILL.md` `metadata.version` values equal `"1.39.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.39.0"`) | ⬜ PENDING | T45-09, T45-10 | EC-45-E1 |
| V45-10 | `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.39.0]` (with gate mapping & consumer re-install callout), and `./scripts/release.sh --dry-run 1.39.0` exits `0` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`; `grep -c "\[v1.39.0\]" CHANGELOG.md` (`1`); `./scripts/release.sh --dry-run 1.39.0` | ⬜ PENDING | T45-09, T45-10 | EC-45-E2 |
| V45-11 | Release PR passes all GitHub Actions checks; tag `v1.39.0` & GitHub Release published; Phase 45 frozen in place with 7-section `specs/phases/phase-45/notes.md` via `chore/phase-45-closeout` | `git tag -l v1.39.0`; `gh release view v1.39.0`; `test -s specs/phases/phase-45/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-45/plan.md specs/phases/phase-45/tasks.md specs/phases/phase-45/validation.md` | ⬜ PENDING | T45-10 | EC-45-E3 |

---

## Evidence Section

<!-- Populated by T45-09 (pre-tag gates V45-01..V45-08) and T45-10 (release gates V45-09..V45-11).
     Label every entry as either "re-run" or "cited" with an ISO date (date +%Y-%m-%d). -->

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|---|---|---|---|---|
| A — Governance Baseline, Constitution (`D-21`) & Rules | V45-01, V45-02 | pre-tag | 2 | 0 |
| B — Mode & Agent Personas Remediation | V45-03, V45-04 | pre-tag | 2 | 0 |
| C — Skills Remediation & CI Regression Guards | V45-05, V45-06 | pre-tag | 2 | 0 |
| D — Governance Synchronization & Full Validation | V45-07, V45-08 | pre-tag | 1 | 1 |
| E — Release `v1.39.0` & Freeze-in-Place Closeout | V45-09, V45-10, V45-11 | release | 0 | 3 |
| **Total** | **11** | — | **7** | **4** |
