# Phase 42 Plan — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment (`v1.36.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 42 — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.36.0` (`1.35.0` → `1.36.0`, MINOR)  
**Planned On:** 2026-12-29  
**Baseline:** `VERSION` `1.35.0`; planning baseline commit `f150234` (`main`); prior frozen phase `specs/phases/phase-41/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-42/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 42 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 42 — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment

### Objectives

1. **Goal 1 — Remediate Mode Orchestration & Gate Contracts (`#116`, `#119`):**
   - **`#116` (`qa-runner-*` fail-fast & completion criteria):** Keep the 5 `qa-runner-*.md` JSON schemas untouched (DRY, zero persona churn); split `modes/sdd-assistant.yaml` Stage 2 (`L560`) and Completion Criteria (`L584`) so `task-verifier` uses `overall_status` + non-empty `blocking_issues` while `qa-runner-*` uses `blocking_issues` non-`null` (`string | null`) or any failing `test_results`, lint, type, format, or syntax finding per `T-09`.
   - **`#119` (conditional Gate 5 `C-19` before `task-merge --strategy rebase`):** Update `modes/sdd-assistant.yaml` Task Execution Stage 5 and Example 3 (`L739`) to pair **Gate 5 (`C-19`, naming the personal branch for `--force-with-lease`)** with **Gate 3 (`C-17`)** **specifically when `--strategy rebase` (default)** pushes `--force-with-lease` (not required for `--strategy merge`/`squash` when no history rewrite occurs), passing both approved payloads verbatim per **Gate Pre-Approval Handoff**.

2. **Goal 2 — Align Agent Persona Contracts (`#117`*, `#118`, `#120`):**
   - **`#118` (`sdd-snapshot-agent` `scaffold_next: true`):** Add optional `scaffold_next` (boolean, default `false`) to `agent_personas/sdd-snapshot-agent.md` Mode A/B — permitted **only** in `full` and `post-merge` (strictly skipped in `phase-branch` with a warning if `true`); update Behaviour rule (`L68`) to permit creating `Status: 🔲 Planned` placeholder headers at `specs/phases/phase-<NN+1>/{plan,tasks,validation}.md`; enforce no-overwrite when `phase-<NN+1>/` already exists (record skip in `warnings`); reuse existing `files_written` array (no new JSON key); do not invent a snapshot date for placeholders.
   - **`#120` (`release-qa-reviewer` optional `project context`):** Update `agent_personas/release-qa-reviewer.md` (`L3`, `L13–L14`, `L65`) to mark `project context` (`PROJECT_TYPE`, script presence, install script presence) optional / self-discovered (already uses paired Bash/PowerShell checks and `[SKIP]` for absent scripts), keeping `modes/sdd-assistant.yaml` Stage 4 & Example 4 (`L769`) unchanged for standalone and post-install portability.
   - **`#117`* (`git-workflows-runner.md` base-branch note):** Update `agent_personas/git-workflows-runner.md` (`L25`, `L37`) so the description matches `clean_branches.sh`'s script-level `D-22` fallback when `--base` is omitted (after persona-level `D-22` resolution).

3. **Goal 3 — Remediate Skills, Templates, Scripts & Evals (`#114`, `#115`, `#117`):**
   - **`#114` (single `CHANGELOG.md` writer across secondary docs, templates & evals):** Remove all stale `CHANGELOG.md` write references across `skills/sdd-rotate-phase/` (`README.md`, `templates/`, `references/`, `evals/evals.json`) and `skills/sdd-status/` (`templates/status-report.md`, `references/`, `evals/evals.json`, and **`evals/train.json`** `L23`/`L27`); replace `skills/sdd-status/references/commit-patterns.md:122` with a 1-line `release-prepare` owner pointer; update `skills/sdd-status/references/troubleshooting.md` §9 to remove `## [Unreleased]` guidance and use read-only OS-aware conflict verification (Bash `grep` / PowerShell `Select-String`); preserve `skills/sdd-rotate-phase/references/rotation-checklist.md:181` read-only guard.
   - **`#115` (unified dimension 5 name):** Replace `"Architecture & Alignment"` → `"Architecture & Maintainability"` in `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` and verify all 5 dimension names match `SKILL.md` and `task-reviewer.md`.
   - **`#117` (remove hardcoded `default: main` in templates & `clean_branches.sh`):** Replace `*(default: \`main\`)*` → `*(resolved per \`D-22\`)*` in `skills/git-workflows/templates/pr-body.md:10` and `skills/gh-cli-workflows/templates/pr-body.md:10`. Update `skills/git-workflows/scripts/clean_branches.sh` (`L3`, `L43`, `L63–L77`) to resolve `--base` fallback in script-checkable `D-22` order (`origin/HEAD` → `origin/main` → `origin/master` → local `main` → local `master` → exit `1` asking for `--base`), supporting remote-only refs (`origin/trunk`), keeping `specs/constitution.md` parsing out of shell scripts (post-install portable), keeping `--dry-run`, exit codes, and `set -euo pipefail` unchanged, and adding unit tests in `test_clean_branches.sh`. Leave `skills/git-workflows/evals/evals.json:86,89` intact (explicitly asks for `main`).

4. **Goal 4 — Enforce Issue Lifecycle, DRY / Portability / OS-Awareness, Governance Sync & Release `v1.36.0`:**
   - Move every GitHub issue (`#114`–`#120`) to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) before starting work, and close each issue once verified and pushed, removing `in-progress` and citing every resolving commit SHA.
   - Maintain strict DRYness, post-install portability (`ci-lint.sh` Pass 5 across all `227` files), and OS-awareness (paired Bash + PowerShell commands/paths) throughout.
   - Synchronize all required governance files at phase end: relevant `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and living `specs/` (`plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, `specs/phases/phase-42/{plan,tasks,validation,notes}.md`), validate full CI, and publish **`v1.36.0`** (`1.35.0` → `1.36.0`, MINOR).

---

### GitHub Issues Resolution Matrix (`#114`–`#120`)

Every issue follows the mandatory lifecycle: **open** → **`in-progress` + assigned `@me`** when work begins → **closed (remove `in-progress`) citing resolving commit SHA(s)** once verified and pushed.

| Issue | Workstream | Task(s) | Primary Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|-------|-----------|---------|------------------------|-----------------------------------------------|
| `#114` | C | T42-05 | `skills/sdd-rotate-phase/{README.md,templates/*,references/*,evals/evals.json}`, `skills/sdd-status/{templates/status-report.md,references/*,evals/evals.json,evals/train.json}` | Remove all stale `CHANGELOG.md` write refs (incl. `train.json`); 1-line owner pointer in `commit-patterns.md:122`; read-only OS-aware §9 in `troubleshooting.md`; keep `rotation-checklist.md:181` guard |
| `#115` | C | T42-04 | `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` | Rename `"Architecture & Alignment"` → `"Architecture & Maintainability"`; verify all 5 dimension names match `SKILL.md` & `task-reviewer.md` |
| `#116` | A | T42-02 | `modes/sdd-assistant.yaml` | Split Stage 2 (`L560`) & Completion Criteria (`L584`): `task-verifier` checks `overall_status`; `qa-runner-*` checks `blocking_issues` non-`null` (`string \| null`) or any failing findings |
| `#117` | B, C | T42-03, T42-04 | `skills/{git-workflows,gh-cli-workflows}/templates/pr-body.md`, `skills/git-workflows/scripts/{clean_branches.sh,test_clean_branches.sh}`, `agent_personas/git-workflows-runner.md` | Replace `default: main` with `resolved per D-22`; script-level `D-22` fallback in `clean_branches.sh` supporting remote-only refs (`origin/trunk`) + exit `1` `--base` hint; unit tests |
| `#118` | B | T42-03 | `agent_personas/sdd-snapshot-agent.md` | Document optional `scaffold_next` (`full`/`post-merge` only; skipped in `phase-branch`); allow `Status: 🔲 Planned` headers in `phase-<NN+1>/`; no-overwrite guard; reuse `files_written`; no guessed date |
| `#119` | A | T42-02 | `modes/sdd-assistant.yaml` | Pair Gate 5 (`C-19`, naming branch for `--force-with-lease`) with Gate 3 (`C-17`) in Stage 5 & Example 3 (`L739`) specifically when `--strategy rebase` runs; pass both payloads verbatim |
| `#120` | B | T42-03 | `agent_personas/release-qa-reviewer.md` | Make `project context` (`PROJECT_TYPE`, script presence, install script presence) optional / self-discovered (`L3`, `L13–L14`, `L65`); keep `modes/sdd-assistant.yaml` Stage 4 & Example 4 unchanged |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 42 governance baseline (`DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04`, `SPEC-243`–`SPEC-247` `Planned`), `specs/plan.md`, `in-progress` label & `#114`–`#120` baseline | A | T42-01 | governance |
| `modes/sdd-assistant.yaml` updated DRYly for `#116` (`qa-runner-*` fail-fast & completion criteria split) and `#119` (conditional Gate 5 `C-19` with Gate 3 `C-17` for `--strategy rebase`) | A | T42-02 | fix |
| `agent_personas/{sdd-snapshot-agent,release-qa-reviewer,git-workflows-runner}.md` updated (`#118`, `#120`, `#117`*) | B | T42-03 | fix |
| `skills/task-review/` (`#115`), `skills/git-workflows/` (`pr-body.md`, `clean_branches.sh`, `test_clean_branches.sh`, `#117`), and `skills/gh-cli-workflows/templates/pr-body.md` (`#117`*) remediated | C | T42-04 | fix |
| `skills/sdd-rotate-phase/` and `skills/sdd-status/` (incl. `evals/train.json`, `commit-patterns.md`, `troubleshooting.md` §9) cleaned of stale `CHANGELOG.md` write refs (`#114`) | C | T42-05 | fix |
| Required governance files synchronized: relevant `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` (`SPEC-243`–`SPEC-247` → `Implemented`) | D | T42-06 | governance |
| Full CI suite (`ci-lint.sh` Passes 1–5 incl. `227` portable files), `#114`–`#120` issue lifecycle audit (`7/7` closed with SHAs), DRY/portability/OS-awareness, line-limit & frozen-history audits | D | T42-07 | validation |
| Pre-tag gates `V42-01`–`V42-08` recorded, `RSK-P42-01`–`RSK-P42-04` mitigated, `VERSION` → `1.36.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.36.0` | E | T42-08 | release |
| Release PR merged (all CI green), tag `v1.36.0` & GitHub Release published, `V42-09`–`V42-11` closed, Phase 42 frozen in place + 7-section `notes.md` via `chore/phase-42-closeout` | E | T42-09 | release |

---

### Workstreams

- **Workstream A — Governance Baseline & Mode Remediation (`T42-01`–`T42-02`):** Record `DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04`, `SPEC-243`–`SPEC-247`; fix `modes/sdd-assistant.yaml` for `#116` and `#119`.
- **Workstream B — Agent Personas Remediation (`T42-03`, `subagent-creator` per `D-09`):** Update `sdd-snapshot-agent.md` (`#118`), `release-qa-reviewer.md` (`#120`), and `git-workflows-runner.md` (`#117`*).
- **Workstream C — Skills Remediation (`T42-04`–`T42-05`, `skill-creator` per `D-08`):** Remediate `task-review`/`git-workflows`/`gh-cli-workflows` (`#115`, `#117`) and `sdd-rotate-phase`/`sdd-status` (`#114`) while preserving `SKILL.md <= 500L`, Check 8, and Pass 5.
- **Workstream D — Governance Sync & Full Validation (`T42-06`–`T42-07`):** Sync all required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`); pass full CI, `7/7` issue closure audit (`#114`–`#120`), DRY/portability/OS-awareness, line-limit, and frozen-history audits.
- **Workstream E — Release `v1.36.0` & Freeze-in-Place Closeout (`T42-08`–`T42-09`):** Close `V42-01`–`V42-08`, mitigate risks, bump `VERSION` → `1.36.0`, sync 23 skills, validate changelog/dry-run, merge release PR, publish `v1.36.0`, and freeze Phase 42 in place via `chore/phase-42-closeout`.

---

## Phase 42 Exit Criteria (`EC-42-*`)

| ID | Criterion | Gate | Done |
|----|-----------|------|------|
| `EC-42-A1` | `DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04`, and `SPEC-243`–`SPEC-247` recorded; `in-progress` label and `#114`–`#120` open baseline verified | `V42-01` | [x] |
| `EC-42-A2` | `modes/sdd-assistant.yaml` splits `task-verifier` vs. `qa-runner-*` fail-fast/completion (`#116`) and pairs Gate 5 (`C-19`) with Gate 3 (`C-17`) for `--strategy rebase` (`#119`) | `V42-02` | [x] |
| `EC-42-B1` | `sdd-snapshot-agent.md` (`#118`), `release-qa-reviewer.md` (`#120`), and `git-workflows-runner.md` (`#117`*) updated and pass `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) | `V42-03` | [x] |
| `EC-42-C1` | Zero `"Architecture & Alignment"` hits (`#115`), zero `default: \`main\`` hits in `skills/` (`#117`), `clean_branches.sh` `D-22` fallback + `test_clean_branches.sh` green | `V42-04` | [ ] |
| `EC-42-C2` | Zero stale `CHANGELOG.md` write refs across `sdd-rotate-phase` and `sdd-status` incl. `evals/train.json` (`#114`); `rotation-checklist.md:181` guard retained | `V42-05` | [x] |
| `EC-42-D1` | All required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`) synchronized; `SPEC-243`–`SPEC-247` `5/5 Implemented` | `V42-06` | [ ] |
| `EC-42-D2` | Full CI (`ci-lint.sh` Passes 1–5 across `227` files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) green; `7/7` issues (`#114`–`#120`) closed citing SHAs (`0` `in-progress`) | `V42-07` | [ ] |
| `EC-42-D3` | Phase 42 `plan.md` & `tasks.md <= 1,000L`, all `23` `SKILL.md <= 500L`, frozen `phase-01`–`phase-41` unmodified vs `f150234`, zero open `🔴` risks | `V42-08` | [ ] |
| `EC-42-E1` | `VERSION` is `1.36.0` and all `23` `skills/*/SKILL.md` `metadata.version` equal `"1.36.0"` | `V42-09` | [ ] |
| `EC-42-E2` | `RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.36.0]`, and `release.sh --dry-run 1.36.0` exits `0` | `V42-10` | [ ] |
| `EC-42-E3` | Release PR passes CI & merges; tag `v1.36.0` & GitHub Release published; Phase 42 frozen in place with 7-section `notes.md` via `chore/phase-42-closeout` | `V42-11` | [ ] |

---

## Non-Goals for Phase 42

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-41/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No editing `rules/sdd-rules.md`** (remains `95` rules: `50` always-on + `45` conditional).
- **No adding `overall_status` to the 5 `qa-runner-*.md` personas** (`#116` resolves strictly in `modes/sdd-assistant.yaml`).
- **No new JSON top-level key in `sdd-snapshot-agent.md`** (`#118` reuses `files_written`).
- **No `specs/constitution.md` parsing in shell scripts** (`#117` keeps constitution step in persona/skill layers for post-install portability).
- **No new skills or custom agent persona `.md` files** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).

---

## Specs and Governance Update Tracker

| Document | Phase 42 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/plan.md` | Roadmap row Phase 42 `🔵 In Progress` → `✅ Complete`; Phase 42 dependency bullet | planning, T42-06, T42-09 | Root roadmap |
| `specs/decisions.md` | Append `DEC-P42-01`–`DEC-P42-05` | T42-01 | Append-only |
| `specs/risk-register.md` | Add & mitigate `RSK-P42-01`–`RSK-P42-04` | T42-01, T42-08 | Living register |
| `specs/spec-index.md` | Register `SPEC-243`–`SPEC-247` (`Planned` → `Implemented`) | T42-01, T42-06 | Living index |
| `specs/phases/phase-42/{plan,tasks,validation}.md` | Phase 42 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T42-08, T42-09 | `plan`/`tasks <= 1000` lines |
| `specs/phases/phase-42/notes.md` | 7-section retrospective created at closeout | T42-09 | Freeze-in-place |
| `AGENTS.md` (root + scoped as affected), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md` | Sync post-Phase-42 repo state & `Current Version` (`1.36.0` at `T42-08`) | T42-06, T42-08 | Governance sync |
