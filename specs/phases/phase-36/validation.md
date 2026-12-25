# Validation — sdd-assistant-agent (transitioning from sdd-workflower-agent)

**Phase:** 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` → `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand

**Status:** 🔒 Frozen — 15 of 15 gates passed (12 pre-tag passed, 3 release passed)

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
| V36-12 | Phase 36 `plan.md` & `tasks.md` `<= 1000` lines; frozen `phase-01`..`phase-35` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md` (both `<= 1000`); `git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples` (empty); `grep -c "^\| RSK-.*🔴 Open" specs/risk-register.md` (`0`) | ✅ PASS (2026-12-24) | T36-12, T36-13 | EC-36-E2 |

### Release Gates (V36-13 to V36-15)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V36-13 | `VERSION` is `1.30.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.30.0"` | `cat VERSION`; `grep -h '^  version:' skills/*/SKILL.md \| sort \| uniq -c` (`23   version: "1.30.0"`) | ✅ PASS (2026-12-24) | T36-14, T36-15 | EC-36-F1 |
| V36-14 | Release notes validate cleanly and `CHANGELOG.md` contains `[v1.30.0]` with upgrade/migration notes | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.30.0\]" CHANGELOG.md` (`1`) | ✅ PASS (2026-12-24) | T36-14, T36-15 | EC-36-F2 |
| V36-15 | Release PR passes all GitHub Actions checks (incl. `pwsh` AST check on `install.ps1` & `modes/sdd-assistant.yaml` parity); tag `v1.30.0` & GitHub release published; Phase 36 frozen in place with 7-section `specs/phases/phase-36/notes.md` | `git tag -l v1.30.0`; `test -s specs/phases/phase-36/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md specs/phases/phase-36/validation.md` | ✅ PASS (2026-12-24) | T36-15 | EC-36-F3 |

---

## Evidence Section

<!-- Populated by T36-13 (pre-tag gates V36-01..V36-12) and T36-15 (release gates V36-13..V36-15).
     Label every entry as either "re-run" or "cited". -->

### V36-01 to V36-12 — Pre-tag Gates (✅ PASS — 2026-12-24)

- **V36-01 (cited, T36-01 `45876b0`, 2026-12-24):** Appended `DEC-P36-01`–`DEC-P36-06` (`6`) to `specs/decisions.md`, added `RSK-P36-01`–`RSK-P36-06` (`6`) & `V-RSK-P36-01`–`06` to `specs/risk-register.md` (v2.3), and registered `SPEC-195`–`SPEC-202` (`8`) as `Planned` in `specs/spec-index.md` (v6.0) with zero historical deletions.
- **V36-02 (cited & re-run, T36-02 `a5d5aee` / T36-13, 2026-12-24):** Created canonical Apache License 2.0 root `LICENSE`, removed duplicate `skills/subagent-creator/LICENSE.txt`, and retained `skills/skill-creator/LICENSE.txt`. Re-run `find . -maxdepth 3 -iname '*license*' -not -path './.git/*' | sort` returned exactly `./LICENSE` and `./skills/skill-creator/LICENSE.txt`; `validate-skill.sh skills/subagent-creator` returned `PASS: subagent-creator`.
- **V36-03 (cited, T36-03 `76f57b8`, 2026-12-24):** Amended `specs/constitution.md` (v1.20 → v1.21: `sdd-assistant`, `skills/gh-cli-workflows/`, §1.4 workspace install & `--clean`, §2.5 `rules-sdd-assistant/`, §7.6 `modes/sdd-assistant.yaml`, §9.3 root `LICENSE`) and updated `specs/requirements.md`; all 7 grep checks exited `0`.
- **V36-04 (cited, T36-04 `337470d`, 2026-12-24):** Renamed `skills/github-cli/` → `skills/gh-cli-workflows/` and rewrote `SKILL.md` (`343` lines, subagent-free, 4 structured workflows, `version: "1.29.0"`) and `README.md` (`127` lines) following `skills/git-workflows/`; zero `github-cli` hits and `PASS: gh-cli-workflows`.
- **V36-05 (cited, T36-05 `92ee0a9`, 2026-12-24):** Added `references/releases.md`, fixed `references/{troubleshooting,README}.md` TOCs/links, created 5 `templates/`, 4 `scripts/` (`check_gh_auth.sh`, `pr_status_summary.sh`, `test_gh_scripts.sh` `13/13` pass, `validate_skill.py`), `evals/{evals,train}.json`, and `eval-viewer/{generate_review.py,viewer.html}`. Verified `PASS: gh-cli-workflows`, zero `github-cli` hits across `agent_personas/` & `skills/`, and valid JSON/review viewer output.
- **V36-06 (cited, T36-06 `0e807ea`, 2026-12-24):** Migrated `agent_personas/gh-workflows-runner.md` (`use_skill("gh-cli-workflows")`, fixed `reference/` → `references/`) and 20 files under `skills/` (excl. `skills/gh-cli-workflows/`, owned by `T36-05`). Verified zero `github-cli` hits across `agent_personas/` and `skills/`, `validate_agent.py` valid, and `PASS:` for `git-workflows`, `sdd-rotate-phase`, and `task-merge`.
- **V36-07 (cited, T36-07 `f4260b6`, 2026-12-24):** Renamed `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, `name: 🌱 SDD Assistant`, `gh-cli-workflows`, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback, `17/17` `allowedSubagents:`) and rebranded `rules/sdd-rules.md` header/intro only. Verified PyYAML parse OK, zero legacy strings, and `95` prefix-formatted rule bullets.
- **V36-08 (cited, T36-08 `2e3d5b7`, 2026-12-24):** Rebranded `scripts/` (incl. `ci-validate-personas.sh` Check 4 → `modes/sdd-assistant.yaml`, `ci-test.sh` wired to `gh-cli-workflows` script syntax/tests), `.github/workflows/{skill-lint,agent-persona-lint}.yml`, `templates/modes/mode-template.yaml.doc.md`, and 9 active `skills/` files; fixed `scripts/release.sh` `run_sync` to pass `--dry-run` when `DRY_RUN=true` (Phase 35 Carryover #1). Verified `bash -n`, zero legacy hits, `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`), and `release.sh --dry-run 1.30.0` exit `0`.
- **V36-09 (cited, T36-09 `1cace23` / T36-10 `f37382e`, 2026-12-24):** Updated `install.sh` (`--workspace`/`-w`) and `install.ps1` (`-Workspace`) with workspace-scoped `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` targets, env-var override preservation, workspace trust/`.gitignore` notes, `jflopez08/sdd-assistant-agent` / `rules-sdd-assistant` / `modes/sdd-assistant.yaml` defaults, and `--clean`/`-Clean` v1.30.0 migration (`github-cli`, `rules-sdd-workflower`, legacy `sdd-workflower` mode entry). Verified `bash -n`, `--help`, global `--dry-run`, arg/override checks, real temp-workspace install + `--clean` (`23` skills, `17` agents, `['my-custom-mode', 'sdd-assistant']`), and `./scripts/ci-test.sh syntax` (`15/15`; `pwsh` AST check enforced on CI).
- **V36-10 (cited, T36-11 `69bcf1d`, 2026-12-24):** Synchronized all 6 `AGENTS.md` files, `docs/{INSTALL,ARCHITECTURE}.md`, `README.md` (kept `Current Version` at `1.29.0`, added `## License`), `CONTRIBUTING.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-195`–`SPEC-202` → `Implemented`, `SPEC-022` → `gh-cli-workflows`, v6.1). All `T36-11` grep checks exited `0` with zero stray `sdd-workflower` hits.
- **V36-11 (cited, T36-12 `45c5fb4`, 2026-12-24):** `ci-test.sh all` (`23/23` skills, `13/13` `gh-cli-workflows` tests, `17/17` personas, `21/21` `validate_agent.py` tests, `15/15` shell syntax; `pwsh` enforced on CI), `ci-lint.sh` (`23/23` skills, `10/10` phase specs, `95` rules), `ci-validate.sh` (`23/23`), and `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`) all exited `0`. Temp-workspace `install.sh --workspace ... --clean` smoke test passed (`23` skills, `17` agents, `['keep-me', 'sdd-assistant']`, legacy dirs removed, no `.bob/settings`). `release.sh --dry-run 1.30.0` exited `0` with empty `git status --short`.
- **V36-12 (re-run, T36-12 `45c5fb4` / T36-13, 2026-12-24):** `wc -l specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md` returned `166` and `665` (both `<= 1000`; `tasks.md` was `663` at `T36-12` before its task record); `git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples` returned empty; `find` returned 2 license files (`./LICENSE`, `./skills/skill-creator/LICENSE.txt`); `RSK-P36-01`–`RSK-P36-06` transitioned to `🟢 Mitigated` in `specs/risk-register.md` (`0` open `🔴` risk rows).

### V36-13 to V36-15 — Release Gates (✅ PASS — 2026-12-24)

> **Rebase-merge note:** Pre-tag evidence entries (`V36-01`–`V36-12`) cite the original feature-branch SHAs recorded during `T36-01`–`T36-13`; PR `#32` rebase-merged onto `main` as `a0daf36`..`3ecd854`, with `3ecd854` tagged as `v1.30.0`.

- **V36-13 (cited & re-run, T36-14 / T36-15 `3ecd854`, 2026-12-24):** `cat VERSION` returned `1.30.0` and `grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c` returned `23   version: "1.30.0"` (`README.md` `Current Version` synced to `1.30.0`).
- **V36-14 (cited & re-run, T36-14 / T36-15 `3ecd854`, 2026-12-24):** `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` returned `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.` and `grep -c "\[v1.30.0\]" CHANGELOG.md` returned `1` (with `--clean`/`-Clean` upgrade/migration notes).
- **V36-15 (cited & re-run, T36-15, 2026-12-24):** PR `#32` (`https://github.com/jflopez08/sdd-workflower-agent/pull/32`) passed all 3 GitHub Actions checks (`Agent Persona Lint/lint`: PASS `16s`, verifying `modes/sdd-assistant.yaml` `allowedSubagents:` `17/17` parity & `customInstructions` coverage; `Skill Eval/Validate changed skill directories`: PASS `1m15s`; `Skill Lint/lint`: PASS `1m27s`, incl. native `pwsh` AST parse check on `install.ps1`) and rebase-merged into `main` (`3ecd854`). Tag & GitHub release `v1.30.0` (`3ecd854`, `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.30.0`) published via `./scripts/release.sh 1.30.0`. Re-run `git tag -l v1.30.0` confirmed `v1.30.0`; `specs/phases/phase-36/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`); 7-section `specs/phases/phase-36/notes.md` created and non-empty; `specs/plan.md`, `specs/phases/README.md`, and `DEC-P36-06` updated. GitHub repo slug rename (`jflopez08/sdd-workflower-agent` → `jflopez08/sdd-assistant-agent`) remains a follow-up settings action (old slug auto-redirects).

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance, License & Constitution | V36-01, V36-02, V36-03 | pre-tag | 3 | 0 |
| B — `github-cli` → `gh-cli-workflows` | V36-04, V36-05, V36-06 | pre-tag | 3 | 0 |
| C — `SDD Assistant` Rebrand & Carryover | V36-07, V36-08 | pre-tag | 2 | 0 |
| D — Workspace Install & Docs Sync | V36-09, V36-10 | pre-tag | 2 | 0 |
| E — Validation & Audit | V36-11, V36-12 | pre-tag | 2 | 0 |
| F — Release `v1.30.0` | V36-13, V36-14, V36-15 | release | 3 | 0 |
| **Total** | **15** | — | **15** | **0** |
