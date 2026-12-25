# Validation — sdd-assistant-agent (transitioning from sdd-workflower-agent)

**Phase:** 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` → `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand

**Status:** 🔵 Active — 11 of 15 gates passed (1 pre-tag pending, 3 release pending)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-36/validation.md` and is never moved on phase rotation. At Phase 36 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-35/validation.md`](../phase-35/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 36
(Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` →
`gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand; Release `v1.30.0`). Every gate
`V36-01` through `V36-15` maps directly to an `EC-36-*` exit criterion in
[`specs/phases/phase-36/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `a15b783daa9a5eb0e8e3451287eebe5c68c6dc13` (`a15b783`,
`VERSION` `1.29.0`, planned on `2026-12-24`).

**Two marking points:**
- **Pre-tag gates (`V36-01` to `V36-12`):** marked `✅ PASS` by `T36-13` after each evidence
  command has run; the annotated tag `v1.30.0` may be created only after all 12 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V36-13` to `V36-15`):** marked `✅ PASS` by `T36-15` after release
  publication and freeze-in-place closeout.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 36 Gate Tables

### Pre-tag Gates (V36-01 to V36-12)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V36-01 | `DEC-P36-01`–`DEC-P36-06`, `RSK-P36-01`–`RSK-P36-06`, and `SPEC-195`–`SPEC-202` recorded with zero historical deletions | `grep -c "^## DEC-P36-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P36-" specs/risk-register.md` (`6`); `grep -cE "^\| SPEC-(19[5-9]\|20[0-2]) " specs/spec-index.md` (`8`) | ✅ PASS (2026-12-24) | T36-01 | EC-36-A1 |
| V36-02 | Canonical Apache 2.0 `LICENSE` at repo root; `skills/skill-creator/LICENSE.txt` retained; `skills/subagent-creator/LICENSE.txt` removed | `test -f LICENSE && test -f skills/skill-creator/LICENSE.txt && test ! -f skills/subagent-creator/LICENSE.txt && find . -maxdepth 3 -iname '*license*' -not -path './.git/*' \| sort` | ✅ PASS (2026-12-24) | T36-02 | EC-36-A2 |
| V36-03 | `specs/constitution.md` amended to v1.21 and `specs/requirements.md` updated (`SDD Assistant`, `gh-cli-workflows`, workspace install, `modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, `LICENSE`) | `grep -q "1.21" specs/constitution.md && grep -q "skills/gh-cli-workflows/" specs/constitution.md && grep -q "modes/sdd-assistant.yaml" specs/constitution.md && ! grep -q "skills/github-cli/" specs/constitution.md && grep -q "gh-cli-workflows" specs/requirements.md` | ✅ PASS (2026-12-24) | T36-03 | EC-36-A3 |
| V36-04 | `skills/github-cli/` renamed to `skills/gh-cli-workflows/`; `SKILL.md` (`<= 500` lines, subagent-free) & `README.md` refactored following `git-workflows` format | `test ! -d skills/github-cli && grep -q '^name: gh-cli-workflows$' skills/gh-cli-workflows/SKILL.md && test "$(wc -l < skills/gh-cli-workflows/SKILL.md)" -le 500 && ! grep -q "github-cli" skills/gh-cli-workflows/SKILL.md skills/gh-cli-workflows/README.md` | ✅ PASS (2026-12-24) | T36-04 | EC-36-B1 |
| V36-05 | `skills/gh-cli-workflows/` enhanced with `references/` TOCs (incl. `releases.md`), `templates/`, `scripts/` (+ passing offline tests), `evals/`, and `eval-viewer/` mirroring `git-workflows` | `./scripts/validate-skill.sh skills/gh-cli-workflows && bash skills/gh-cli-workflows/scripts/test_gh_scripts.sh && test -f skills/gh-cli-workflows/evals/evals.json && test -f skills/gh-cli-workflows/eval-viewer/viewer.html && test -d skills/gh-cli-workflows/templates` | ✅ PASS (2026-12-24) | T36-05 | EC-36-B2 |
| V36-06 | `agent_personas/gh-workflows-runner.md` (`use_skill("gh-cli-workflows")`) and all active `skills/` migrated with zero stale `github-cli` hits | `grep -q 'use_skill("gh-cli-workflows")' agent_personas/gh-workflows-runner.md && ! grep -rn "github-cli" agent_personas/ skills/` | ✅ PASS (2026-12-24) | T36-06 | EC-36-B3 |
| V36-07 | `modes/sdd-workflower.yaml` renamed to `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` + global fallback) and `rules/sdd-rules.md` rebranded (`95` rules intact) | `test ! -f modes/sdd-workflower.yaml && grep -q "slug: sdd-assistant" modes/sdd-assistant.yaml && grep -q ".bob/rules-sdd-assistant/sdd-rules.md" modes/sdd-assistant.yaml && ! grep -iE "sdd-workflower\|sdd workflower\|github-cli" modes/sdd-assistant.yaml rules/sdd-rules.md && test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95` | ✅ PASS (2026-12-24) | T36-07 | EC-36-C1 |
| V36-08 | `scripts/`, `.github/workflows/`, `templates/modes/`, and remaining active `skills/` rebranded to `sdd-assistant` / `sdd-assistant-agent`; `scripts/release.sh` `run_sync` propagates `--dry-run` | `bash -n scripts/ci-validate-personas.sh scripts/ci-test.sh scripts/cleanup.sh scripts/release.sh && ! grep -rniE "sdd-workflower\|sdd workflower" scripts/ .github/ templates/ skills/ --exclude-dir=__pycache__ && ./scripts/ci-validate-personas.sh && ./scripts/release.sh --dry-run 1.30.0` | ✅ PASS (2026-12-24) | T36-08 | EC-36-C2 |
| V36-09 | `install.sh` (`--workspace`/`-w`) and `install.ps1` (`-Workspace`) support workspace-scoped `.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}`, `jflopez08/sdd-assistant-agent` defaults, and `--clean`/`-Clean` migration (`github-cli`, `rules-sdd-workflower/`, `sdd-workflower` mode entry) | `bash -n install.sh && ./scripts/ci-test.sh syntax && grep -q 'jflopez08/sdd-assistant-agent' install.sh install.ps1 && grep -q 'rules-sdd-assistant' install.sh install.ps1 && bash install.sh --dry-run` + temp-workspace install & `--clean` integration run | ✅ PASS (2026-12-24) | T36-09, T36-10 | EC-36-D1 |
| V36-10 | Living `specs/` (`plan.md`, `spec-index.md`), `docs/` (`INSTALL.md`, `ARCHITECTURE.md`), `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` files synchronized | Grep checks across all 6 `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, and `specs/spec-index.md` for `jflopez08/sdd-assistant-agent`, `--workspace`, `gh-cli-workflows`, `Apache`, `modes/sdd-assistant.yaml`, and zero stray `sdd-workflower` refs | ✅ PASS (2026-12-24) | T36-11 | EC-36-D2 |
| V36-11 | Full CI suite passes (`23/23` skills, `17/17` personas, `95` rules, `modes/sdd-assistant.yaml` `Mode-parity: PASS`); end-to-end workspace install + `--clean` and `./scripts/release.sh --dry-run 1.30.0` verified | `./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh`; temp-workspace install + `--clean` assertions; `./scripts/release.sh --dry-run 1.30.0` | ✅ PASS (2026-12-24) | T36-12 | EC-36-E1 |
| V36-12 | Phase 36 `plan.md` & `tasks.md` `<= 1000` lines; frozen `phase-01`..`phase-35` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md` (both `<= 1000`); `git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T36-12, T36-13 | EC-36-E2 |

### Release Gates (V36-13 to V36-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V36-13 | `VERSION` is `1.30.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.30.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.30.0"`) | ⬜ PENDING | T36-14, T36-15 | EC-36-F1 |
| V36-14 | Release notes validate cleanly and `CHANGELOG.md` contains `[v1.30.0]` with upgrade/migration notes | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.30.0\]" CHANGELOG.md` (`1`) | ⬜ PENDING | T36-14, T36-15 | EC-36-F2 |
| V36-15 | Release PR passes all GitHub Actions checks (incl. `pwsh` AST check on `install.ps1` & `modes/sdd-assistant.yaml` parity); tag `v1.30.0` & GitHub release published; Phase 36 frozen in place with 7-section `specs/phases/phase-36/notes.md` | `git tag -l v1.30.0`; `test -s specs/phases/phase-36/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md specs/phases/phase-36/validation.md` | ⬜ PENDING | T36-15 | EC-36-F3 |

---

## Evidence Section

<!-- Populated by T36-13 (pre-tag gates V36-01..V36-12) and T36-15 (release gates V36-13..V36-15).
     Label every entry as either "re-run" or "cited". -->

### V36-01 to V36-12 — Pre-tag Gates (PENDING)

- _Pending execution of `T36-01` through `T36-13`._

### V36-13 to V36-15 — Release Gates (PENDING)

- _Pending release PR merge, `v1.30.0` tag/publication, and freeze-in-place closeout (`T36-14`–`T36-15`)._

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance, License & Constitution | V36-01, V36-02, V36-03 | pre-tag | 3 | 0 |
| B — `github-cli` → `gh-cli-workflows` | V36-04, V36-05, V36-06 | pre-tag | 3 | 0 |
| C — `SDD Assistant` Rebrand & Carryover | V36-07, V36-08 | pre-tag | 2 | 0 |
| D — Workspace Install & Docs Sync | V36-09, V36-10 | pre-tag | 2 | 0 |
| E — Validation & Audit | V36-11, V36-12 | pre-tag | 1 | 1 |
| F — Release `v1.30.0` | V36-13, V36-14, V36-15 | release | 0 | 3 |
| **Total** | **15** | — | **11** | **4** |
