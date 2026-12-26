# Phase 40 Plan — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment (`v1.34.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 40 — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.34.0` (`1.33.0` → `1.34.0`, MINOR)  
**Planned On:** 2026-12-25  
**Baseline:** `VERSION` `1.33.0`; planning baseline commit `4060c17` (`main`); prior frozen phase `specs/phases/phase-39/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-40/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 40 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 40 — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment

### Objectives

1. **Goal 1 — Consolidate Rules, Base-Branch Resolution & Mode Ownership DRYly (`#89`, `#90`, `#91`, `#93`):**
   - **`#91` (source-repo rule scoping & `S-15` alignment):** Relocate all **18** source-repository-only rules (`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) under the single canonical `## Skills-Repository Rules (Conditional)` trigger in `rules/sdd-rules.md` (preserving all `95` rule IDs in `- (Letter-##)` format with zero renumbering and clean `task-review` Dimension 3 evaluation on consumer repos). Upgrade `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` from `set -u` → `set -euo pipefail`, and document in `S-15` the deliberate `set -uo pipefail` exception for multi-check/test-aggregating runners (`qa-{go,python,rust}/scripts/run_checks.sh`, `test_clean_branches.sh`, `test_validate_commit.sh`) plus PowerShell `.ps1` parity (`$ErrorActionPreference = 'Stop'`, `Set-StrictMode -Version Latest`).
   - **`#89` (single canonical `<base-branch>` order in `D-22`):** Define one 5-step `<base-branch>` resolution ladder once in `rules/sdd-rules.md` `D-22` — (1) explicit `--base`/caller → (2) existing PR `baseRefName` (when PR-scoped) → (3) `specs/constitution.md` → (4) `git symbolic-ref --short refs/remotes/origin/HEAD` / `origin/{main,master}` / local `{main,master}` → (5) halt & ask via `ask_followup_question` (or return `verdict: "comment"` / `status: "blocked"` in read-only personas) — and replace the five bespoke ladders across `git-workflows`, `task-review`, `task-merge`, `task-reviewer`, and `release-preflight-checker` with concise DRY pointers.
   - **`#90` (owner-selected Option 1 — allow-listed `execute` on `sdd-spec-validator`):** Grant `execute` to `agent_personas/sdd-spec-validator.md` restricted by an explicit OS-aware read-only allow-list (`wc -l`, `grep`, `find`, `date +%Y-%m-%d` ↔ PowerShell `(Get-Content <file> | Measure-Object -Line).Lines`, `Select-String`, `Get-ChildItem`, `Get-Date -Format yyyy-MM-dd`, plus cross-platform `git branch --show-current`, `git status --short`); simplify the 6 `sdd-spec-validator` spawn blocks in `modes/sdd-assistant.yaml` (keeping `line_counts` optional); add a clarifying note in `skills/sdd-status/SKILL.md`.
   - **`#93` (single task `[x]` owner):** Make the parent orchestrator in `modes/sdd-assistant.yaml` Stage 3 the sole owner of `[x]` + dated `**Task record:**` sync during Task Execution (recorded as an explicit `C-20` scoped exception on `sdd-tasks` in `AVAILABLE SKILLS`), keep `task-implementer.md`'s `update_task_checkbox` strictly for standalone Mode B (`false` / unset in Stage 1), align `git-workflows/SKILL.md` Step 2 to confirm `[x]` (marking only when invoked standalone), and document the Stage 3 inline contract in `sdd-tasks/SKILL.md` Workflow 2.

2. **Goal 2 — Make the Release Pipeline Truly Repo-Agnostic & Single-Owner (`#87`, `#88`):**
   - **`#87` (Option 1 — Stage 1 pre-tag `CHANGELOG.md` ownership):** Keep `modes/sdd-assistant.yaml`'s Stage 1 ownership (`release-prepare` updates `CHANGELOG.md` on `release/v<X.Y.Z>` before landing & tagging); convert `release-publish/SKILL.md` Steps A4 & B8 to post-publish verification & OS-aware artifact cleanup (`rm -rf` / `Remove-Item -Recurse -Force`) without prepending again; delete the duplicated changelog-format section in `release-publish/SKILL.md` in favor of a pointer to `release-prepare`; make `scripts/cleanup.sh` idempotent (`T-02`) and align `script-reference.md`.
   - **`#88` (repo-agnostic release skills & coherent `release-changelog-validator`):** Generalize `release-prepare/references/changelog-format.md` to preserve each target project's `# Changelog` header (removing the source-repo `"SDD Workflow Skills"` preamble mandate); add a compact DRY **Optional Scripts & Consumer-Repo Fallbacks** matrix with OS-aware Bash+PowerShell equivalents in `release-prepare/SKILL.md` (fixing Step 7's two-part semver bug to quoted three-part semver per `S-04`/`S-28`) and `release-publish/SKILL.md`; extend `release-changelog-validator.md` to validate both `RELEASE_NOTES.md` and `CHANGELOG.md`, removing the `"training knowledge"` fallback in favor of dual-OS path resolution + explicit inline rules.

3. **Goal 3 — Close Residual Portability, Force-Push & Branch-Prefix Gaps + CI Regression Guards (`#86`, `#92`, `#94`):**
   - **`#86` (`--force-with-lease` follow-up):** Upgrade `task-merge/references/merge-strategies.md` §Safe force updates into the canonical Gate 5 (`C-19`) / `C-02` section (removing the line-48 `--force` loophole); add concise uniform `C-02`/`C-19` guard parentheticals across `task-merge/README.md`, `git-workflows/references/{commits,branching}.md`, and `git-workflows/SKILL.md`; update `task-merge/evals/evals.json` Evals 1 & 7 (`expected_output` & `expectations`).
   - **`#92` (installed rules path & Pass 5 guard):** Replace all 4 `rules/sdd-rules.md` references (`git-workflows/SKILL.md:22,41`, `git-workflows/references/branching.md:51`, `gh-cli-workflows/SKILL.md:23`) with `.bob/rules-sdd-assistant/sdd-rules.md` (with dual-OS global fallback on first mention), and add an unguarded `(?<!rules-sdd-assistant/)rules/sdd-rules\.md` check to `scripts/ci-lint.sh` Pass 5.
   - **`#94` (`S-25` branch-prefix alignment):** Keep `S-25` minimal and canonical (5 SDD pipeline patterns); add a `Scope` column (`SDD Pipeline (S-25)` vs. `Ad-hoc / Non-Pipeline`) to `git-workflows/references/branching.md` (adding `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout`), align Branch Lifetime Policies, and clarify line 131 (`fix/<slug>` as ad-hoc recovery alongside `S-25` prefixes).
   - **CI test expansion:** Wire `skills/git-workflows/scripts/test_clean_branches.sh` into `scripts/ci-test.sh` alongside `test_validate_commit.sh`.

4. **Goal 4 — Enforce Issue Lifecycle, Maintain DRY / Portability / OS-Awareness, Sync All Governance Files & Publish `v1.34.0`:**
   - Move every GitHub issue (`#86`–`#94`) to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) before starting work, and close each issue once verified and pushed, removing `in-progress` and citing every resolving commit SHA.
   - Synchronize all required governance files at phase end: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and living `specs/` (`constitution.md` v1.24 → v1.25 per `D-21`, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, `specs/phases/phase-40/{plan,tasks,validation,notes}.md`).
   - Run full CI validation, bump `VERSION` → `1.34.0`, sync all 23 skills, validate `CHANGELOG.md` & `release-notes/RELEASE_NOTES.md`, rehearse `./scripts/release.sh --dry-run 1.34.0`, merge PR, publish tag `v1.34.0`, and freeze Phase 40 in place via `chore/phase-40-closeout`.

---

### GitHub Issues Resolution Matrix (`#86`–`#94`)

Every issue follows the mandatory lifecycle: **open** → **`in-progress` + assigned `@me`** when work begins → **closed (remove `in-progress`) citing the resolving commit SHA(s)** once verified.

| Issue | Workstream | Task(s) | Primary Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|-------|-----------|---------|------------------------|-----------------------------------------------|
| `#86` | D | T40-07 | `skills/task-merge/{README.md,references/merge-strategies.md,evals/evals.json}`, `skills/git-workflows/{SKILL.md,references/{commits,branching}.md}` | Canonical Gate 5/`C-02` section in `merge-strategies.md` (remove `--force` loophole); uniform DRY `C-02`/`C-19` guard across docs; update Evals 1 & 7 |
| `#87` | B, D | T40-04, T40-08 | `modes/sdd-assistant.yaml`, `skills/release-{prepare,publish}/SKILL.md`, `skills/release-{prepare,publish}/references/script-reference.md`, `scripts/cleanup.sh` | Option 1: Stage 1 (`release-prepare`) owns `CHANGELOG.md`; `release-publish` verifies head entry & cleans artifacts (Bash + PowerShell) without duplicating format block; `cleanup.sh` idempotent (`T-02`) |
| `#88` | B, C, D | T40-04, T40-05, T40-08 | `skills/release-prepare/references/changelog-format.md`, `skills/release-{prepare,publish}/SKILL.md`, `agent_personas/release-changelog-validator.md`, `modes/sdd-assistant.yaml` | Preserve target project's `# Changelog` header; DRY Optional Scripts & Fallbacks table (Bash + PowerShell) + `S-04` semver fix; extend validator to `RELEASE_NOTES.md` + `CHANGELOG.md` & drop `"training knowledge"` fallback |
| `#89` | A, B, C, D | T40-02, T40-03, T40-06, T40-07 | `specs/constitution.md`, `rules/sdd-rules.md`, `agent_personas/{task-reviewer,release-preflight-checker}.md`, `skills/{git-workflows,task-review,task-merge}/SKILL.md`, `skills/git-workflows/references/pull-requests.md` | Single canonical 5-step `D-22` order (explicit → PR `baseRefName` → constitution → `symbolic-ref`/defaults → halt & ask or block); DRY one-line pointers everywhere else |
| `#90` | A, B, C, D | T40-02, T40-04, T40-05, T40-09 | `specs/constitution.md`, `agent_personas/sdd-spec-validator.md`, `modes/sdd-assistant.yaml`, `skills/sdd-status/SKILL.md` | Owner-selected Option 1: add `execute` with OS-aware read-only allow-list (Unix + PowerShell) to `sdd-spec-validator.md`; simplify 6 mode spawns (optional `line_counts`); align `sdd-status/SKILL.md` |
| `#91` | A, B, D | T40-02, T40-03, T40-09, T40-10 | `specs/constitution.md`, `rules/sdd-rules.md`, `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh`, `scripts/ci-test.sh` | Move 18 source-repo rules under conditional `Skills-Repository Rules` (`95` IDs intact); upgrade 3 utility scripts to `set -euo pipefail`; add aggregator exception + PowerShell parity to `S-15`; wire `test_clean_branches.sh` in CI |
| `#92` | D | T40-07, T40-10 | `skills/git-workflows/{SKILL.md,references/branching.md}`, `skills/gh-cli-workflows/SKILL.md`, `scripts/ci-lint.sh` | Replace 4 `rules/sdd-rules.md` refs with `.bob/rules-sdd-assistant/sdd-rules.md` (+ dual-OS global fallback); add unguarded `rules/sdd-rules.md` guard to Pass 5 |
| `#93` | B, C, D | T40-04, T40-06, T40-07, T40-09 | `modes/sdd-assistant.yaml`, `agent_personas/task-implementer.md`, `skills/git-workflows/{SKILL.md,references/pull-requests.md}`, `skills/sdd-tasks/SKILL.md` | Single owner = parent orchestrator in Stage 3 (explicit `C-20` exception on `sdd-tasks`); `task-implementer` leaves `update_task_checkbox` unset in Stage 1; `git-workflows` confirms `[x]` (marks standalone only) |
| `#94` | D | T40-07 | `skills/git-workflows/references/branching.md`, `rules/sdd-rules.md` (`S-25` unchanged) | Keep `S-25` minimal & canonical; add `Scope` column (`SDD Pipeline (S-25)` vs. `Ad-hoc / Non-Pipeline`), add `release/v<X.Y.Z>` & `chore/phase-<NN>-closeout`, align lifetime table & line 131 |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 40 governance baseline (`DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, `SPEC-225`–`SPEC-232`), `specs/plan.md` verified, `in-progress` label & `#86`–`#94` baseline | A | T40-01 | governance |
| `specs/constitution.md` amended (`v1.24` → `v1.25` per `D-21`) & `specs/requirements.md` updated (conditional 18-rule relocation, `S-15` aggregator exception, 5-step `D-22`, `sdd-spec-validator` allow-listed `execute`, Stage 1/3 single ownership, Pass 5 `rules/sdd-rules.md` guard) | A | T40-02 | governance |
| `rules/sdd-rules.md` updated (`95` rules preserved): 18 source-repo rules relocated under `## Skills-Repository Rules (Conditional)` + `S-15` aggregator/PowerShell wording (`#91`), canonical 5-step `D-22` (`#89`) | B | T40-03 | fix |
| `modes/sdd-assistant.yaml` updated DRYly: Stage 3 parent `[x]` `C-20` exception (`#93`), simplified 6 `sdd-spec-validator` spawns (`#90`), Stage 1 changelog validator alignment (`#87`/`#88`) | B | T40-04 | fix |
| `agent_personas/sdd-spec-validator.md` (`#90` allow-listed `execute` + OS-aware Bash/PS) & `agent_personas/release-changelog-validator.md` (`#88` dual-file scope + drop `"training knowledge"`) | C | T40-05 | fix |
| `agent_personas/task-implementer.md` (`#93` Stage 1 `update_task_checkbox` contract), `task-reviewer.md` & `release-preflight-checker.md` (`#89` DRY `D-22` pointers) | C | T40-06 | fix |
| `skills/` Git/PR/Review/Merge remediation: `#86` (`task-merge`, `git-workflows`, evals), `#89` (`D-22` pointers), `#92` (4 `.bob/rules-sdd-assistant/sdd-rules.md` paths), `#93` (`git-workflows` confirm `[x]`), `#94` (`branching.md` `Scope` column & `S-25` alignment) | D | T40-07 | fix |
| `skills/` Release remediation + `scripts/cleanup.sh`: `#87` (Stage 1 single-owner `CHANGELOG.md`, `release-publish` verify+cleanup, idempotent `cleanup.sh`) & `#88` (portable `changelog-format.md`, DRY Optional Scripts & Fallbacks table, `S-04` semver fix) | D | T40-08 | fix |
| `skills/sdd-status/SKILL.md` (`#90`), `skills/sdd-tasks/SKILL.md` (`#93`), and `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` (`#91` `set -euo pipefail`) | D | T40-09 | fix |
| `scripts/ci-lint.sh` Pass 5 unguarded `rules/sdd-rules.md` guard (`#92`) & `scripts/ci-test.sh` wiring for `test_clean_branches.sh` (`#91`) | D | T40-10 | testing |
| All required governance files synchronized: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` → `Implemented`) | E | T40-11 | governance |
| Full CI suite, GitHub issue lifecycle audit (`#86`–`#94` all closed with SHAs), DRY/portability/OS-awareness audit, line-limit (`<= 1,000` & `SKILL.md <= 500`) & frozen-history audits | E | T40-12 | validation |
| Pre-tag gates `V40-01`–`V40-13` recorded, `RSK-P40-01`–`RSK-P40-05` mitigated, `VERSION` → `1.34.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.34.0` | F | T40-13 | release |
| Release PR merged (all CI green), tag `v1.34.0` & GitHub Release published, `V40-14`–`V40-16` closed, Phase 40 frozen in place + 7-section `notes.md` via `chore/phase-40-closeout` | F | T40-14 | release |

---

### Workstreams

#### Workstream A — Governance Baseline, Constitution & Issue Setup (`T40-01`–`T40-02`)
- Record `DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, and `SPEC-225`–`SPEC-232` (`Planned`).
- Amend `specs/constitution.md` (`v1.24` → `v1.25` per `D-21` on §7) and `specs/requirements.md` to codify the 18-rule conditional relocation, `S-15` aggregator exception + PowerShell parity, canonical 5-step `D-22` `<base-branch>` order, `sdd-spec-validator` allow-listed `execute` (`#90`), single-owner `CHANGELOG.md` (Stage 1) & `[x]` sync (Stage 3), and Pass 5 `rules/sdd-rules.md` guard.

#### Workstream B — Rules & Mode Remediation (`T40-03`–`T40-04`)
- `T40-03`: Update `rules/sdd-rules.md` preserving exact `95` rule IDs in `- (Letter-##)` prefix format: relocate 18 source-repo rules under `## Skills-Repository Rules (Conditional)`, update `S-15` (`#91`), and codify canonical 5-step `D-22` (`#89`).
- `T40-04`: Update `modes/sdd-assistant.yaml` DRYly: Stage 3 `sdd-tasks` `C-20` exception (`#93`), simplified 6 `sdd-spec-validator` spawns (`#90`), and Stage 1 release validation alignment (`#87`/`#88`).

#### Workstream C — Agent Personas Remediation (`T40-05`–`T40-06`)
- Activate `subagent-creator` (`D-09` / `specs/constitution.md` §7.6) before editing `agent_personas/`.
- `T40-05`: Remediate `sdd-spec-validator.md` (`#90` Option 1: `execute` + OS-aware read-only allow-list) and `release-changelog-validator.md` (`#88`: dual-file scope + remove `"training knowledge"` contradiction).
- `T40-06`: Remediate `task-implementer.md` (`#93` Stage 1 `update_task_checkbox` contract) and `task-reviewer.md` + `release-preflight-checker.md` (`#89` DRY `D-22` pointers).

#### Workstream D — Skills, Bundled Scripts & CI Guard Remediation (`T40-07`–`T40-10`)
- Activate `skill-creator` (`D-08` / `specs/constitution.md` §7.5) before editing `skills/`.
- `T40-07`: Remediate `git-workflows`, `gh-cli-workflows`, `task-merge`, and `task-review` for `#86`, `#89`, `#92`, `#93`, and `#94`.
- `T40-08`: Remediate `release-prepare`, `release-publish`, and `scripts/cleanup.sh` for `#87` and `#88`.
- `T40-09`: Remediate `sdd-status` (`#90`), `sdd-tasks` (`#93`), and upgrade `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` to `set -euo pipefail` (`#91`).
- `T40-10`: Add unguarded `rules/sdd-rules.md` Pass 5 check in `scripts/ci-lint.sh` (`#92`) and wire `test_clean_branches.sh` into `scripts/ci-test.sh` (`#91`).

#### Workstream E — Governance Synchronization & Full Validation (`T40-11`–`T40-12`)
- `T40-11`: Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` → `Implemented`).
- `T40-12`: Run full CI validation, audit GitHub issue closure (`#86`–`#94` all closed citing SHAs, `0` open, `0` `in-progress`), audit DRY/portability/OS-awareness parity, verify `phase-40/{plan,tasks}.md <= 1,000L` & `SKILL.md <= 500L`, and verify zero diff on frozen `phase-01`..`phase-39`.

#### Workstream F — Release `v1.34.0` & Freeze-in-Place Closeout (`T40-13`–`T40-14`)
- `T40-13`: Close `V40-01`–`V40-13`, mitigate `RSK-P40-01`–`RSK-P40-05`, bump `VERSION` → `1.34.0`, sync 23 skills, update `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md`, validate changelog, and dry-run release.
- `T40-14`: Merge release PR (all CI green), publish tag `v1.34.0` & GitHub Release, close `V40-14`–`V40-16`, freeze Phase 40 in place + 7-section `notes.md` via `chore/phase-40-closeout`.

---

## Phase 40 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 40

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-39/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No adding, deleting, or renumbering any of the `95` rule IDs** in `rules/sdd-rules.md` (relocating the 18 source-repo rules under `## Skills-Repository Rules (Conditional)` preserves all 95 IDs intact).
- **No new skills or custom agent persona `.md` files** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).
- **No expanding `S-25` with ad-hoc prefixes (`fix/`, `hotfix/`, `refactor/`, `test/`)** — `S-25` stays limited to the 5 canonical SDD pipeline patterns; non-pipeline prefixes are explicitly scoped as ad-hoc in `branching.md`.
- **No forcing `-e` onto the 5 multi-check/test-aggregating scripts** (`qa-{go,python,rust}/scripts/run_checks.sh`, `test_clean_branches.sh`, `test_validate_commit.sh`) — they remain `set -uo pipefail` under the documented `S-15` exception.

### Specs and Governance Update Tracker

| Document | Phase 40 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §1.2 `S-15` exception + PS, §2.5 18-rule conditional relocation & Pass 5 `rules/sdd-rules.md` guard, §6.3 5-step `D-22`, §7.6 `sdd-spec-validator` `execute` + `release-changelog-validator` scope | T40-02 | Version `1.24` → `1.25` (`D-21`) |
| `specs/requirements.md` | Single-owner Stage 1 changelog & Stage 3 `[x]`, repo-agnostic release pipeline, canonical `D-22`, clean consumer-repo `sdd-rules.md` | T40-02 | Living root spec |
| `specs/plan.md` | Roadmap row Phase 40 `🔵 In Progress` → `✅ Complete`; Architecture Overview updated | planning, T40-11, T40-14 | Root roadmap |
| `specs/phases/phase-40/{plan,tasks,validation}.md` | Phase 40 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T40-13, T40-14 | `plan`/`tasks` `<= 1000` lines |
| `specs/phases/phase-40/notes.md` | 7-section retrospective created at closeout | T40-14 | Freeze-in-place |
| `specs/phases/README.md` | Register Phase 40 (`v1.34.0`) | T40-14 | Via `chore/phase-40-closeout` |
| `specs/decisions.md` | `DEC-P40-01`–`DEC-P40-06` appended | T40-01, T40-14 | Append-only |
| `specs/risk-register.md` | `RSK-P40-01`–`RSK-P40-05` added and mitigated | T40-01, T40-13 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-225`–`SPEC-232` added & promoted to `Implemented` | T40-01, T40-11 | |
| All 6 `AGENTS.md` files | Root + `skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/` synced (§9.3) | T40-11 | Mandatory §9.3 |
| `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `CHANGELOG.md` | Synced to `#86`–`#94`, DRY/portability/OS-awareness updates & `[v1.34.0]` | T40-11, T40-13 | |

### Dependencies

- **Phase 39 complete (`v1.33.0`, baseline `4060c17`):** `23` skills, `17` custom personas (`19` `allowedSubagents`), `95` rules in `rules/sdd-rules.md`, 3-class `ci-lint.sh` Pass 5 (`226` files), OS-awareness parity across all 4 installed runtime asset classes.
- **Inter-workstream ordering:** `T40-01` → `T40-02` → `T40-03` (`rules/sdd-rules.md`) unlocks parallel `T40-04` (`modes/`), `T40-05` (`sdd-spec-validator` & `release-changelog-validator`), and `T40-06` (`task-implementer`, `task-reviewer`, `release-preflight-checker`); those unlock parallel `T40-07` (`git-workflows`/`gh-cli-workflows`/`task-merge`/`task-review`), `T40-08` (`release-prepare`/`release-publish`/`scripts/cleanup.sh`), and `T40-09` (`sdd-status`/`sdd-tasks`/`git-workflows/scripts/*.sh`); all three converge into `T40-10` (`ci-lint.sh` Pass 5 & `ci-test.sh`) → `T40-11` → `T40-12` → `T40-13` → `T40-14`.
- **Governance tools:** `skill-creator` (§7.5) before editing `skills/`; `subagent-creator` (§7.6) before editing `agent_personas/`; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) for dated entries (`C-05`).

### Exit Criteria

- [x] **EC-40-A1:** `DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, and `SPEC-225`–`SPEC-232` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#86`–`#94` open baseline verified.
- [ ] **EC-40-A2:** `specs/constitution.md` amended to `v1.25` (with `D-21` approval) and `specs/requirements.md` updated for `#87`–`#93` architectural alignments.
- [ ] **EC-40-B1:** `rules/sdd-rules.md` retains all `95` rules in `- (Letter-##)` prefix format with all 18 source-repo rules under `## Skills-Repository Rules (Conditional)`, `S-15` aggregator exception + PowerShell parity (`#91`), and canonical 5-step `D-22` (`#89`).
- [ ] **EC-40-B2:** `modes/sdd-assistant.yaml` records the Stage 3 parent `[x]` `C-20` exception (`#93`), simplifies all 6 `sdd-spec-validator` spawns (`#90`), and stays aligned with Stage 1 release validation (`#87`/`#88`); `ci-validate-personas.sh` passes.
- [ ] **EC-40-C1:** `sdd-spec-validator.md` includes `execute` with explicit OS-aware read-only allow-list (`#90`), and `release-changelog-validator.md` validates both `RELEASE_NOTES.md` and `CHANGELOG.md` without the `"training knowledge"` fallback (`#88`).
- [ ] **EC-40-C2:** `task-implementer.md` documents Stage 1 `update_task_checkbox` unset (`#93`), and `task-reviewer.md` + `release-preflight-checker.md` point DRYly to `D-22` (`#89`); `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`).
- [ ] **EC-40-D1:** `git-workflows`, `gh-cli-workflows`, `task-merge`, and `task-review` remediated for `#86` (`--force-with-lease` docs + evals), `#89` (`D-22` pointers), `#92` (4 `.bob/rules-sdd-assistant/sdd-rules.md` paths), `#93` (`git-workflows` confirm `[x]`), and `#94` (`branching.md` `Scope` column & `S-25` alignment).
- [ ] **EC-40-D2:** `release-prepare`, `release-publish`, and `scripts/cleanup.sh` remediated for `#87` (Stage 1 single-owner `CHANGELOG.md`, `release-publish` verify+cleanup, idempotent `cleanup.sh`) and `#88` (portable `changelog-format.md`, DRY Optional Scripts & Fallbacks table, `S-04` semver fix).
- [ ] **EC-40-D3:** `sdd-status/SKILL.md` (`#90`), `sdd-tasks/SKILL.md` (`#93`), and `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` (`#91` `set -euo pipefail`) updated and verified (`SKILL.md <= 500` lines).
- [ ] **EC-40-D4:** `scripts/ci-lint.sh` Pass 5 blocks unguarded `rules/sdd-rules.md` paths (`#92`), and `scripts/ci-test.sh` executes `test_clean_branches.sh` (`#91`).
- [ ] **EC-40-E1:** All required governance files synchronized: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` `Implemented`).
- [ ] **EC-40-E2:** Full CI suite passes (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), all 9 GitHub issues (`#86`–`#94`) moved through `in-progress` and closed citing resolving commit SHAs (`0` open, `0` `in-progress`), and DRY/portability/OS-awareness audit passes.
- [ ] **EC-40-E3:** `specs/phases/phase-40/{plan,tasks}.md` `<= 1,000` lines; all 23 `skills/*/SKILL.md` `<= 500` lines; frozen `specs/phases/phase-01`–`phase-39` unmodified vs `4060c17`; `RSK-P40-01`–`RSK-P40-05` mitigated (`0` open `🔴` risks).
- [ ] **EC-40-F1:** `VERSION` is `1.34.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.34.0"`.
- [ ] **EC-40-F2:** `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.34.0]`, and `./scripts/release.sh --dry-run 1.34.0` exits `0`.
- [ ] **EC-40-F3:** Release PR passes all GitHub Actions checks, tag `v1.34.0` & GitHub Release published, Phase 40 frozen in place with 7-section `specs/phases/phase-40/notes.md`, and post-merge closeout landed via `chore/phase-40-closeout`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | Owner-selected option (`#90`) | Add `execute` to `sdd-spec-validator.md` with an explicit OS-aware read-only allow-list (Unix + PowerShell equivalents); simplify 6 mode spawns while keeping `line_counts` optional. |
| D2 | Release pipeline ownership & portability (`#87`, `#88`) | `#87` Option 1: Stage 1 (`release-prepare`) owns `CHANGELOG.md`, `release-publish` verifies & cleans artifacts only, `cleanup.sh` idempotent. `#88`: preserve target `# Changelog` header, DRY Optional Scripts & Fallbacks table, extend `release-changelog-validator` to both files & drop `"training knowledge"` fallback. |
| D3 | Rules scoping, `<base-branch>` & `S-15` (`#89`, `#91`) | `#91`: move all 18 source-repo rules under conditional `Skills-Repository Rules` (`95` IDs intact), upgrade 3 utility scripts to `set -euo pipefail`, document aggregator exception + PowerShell parity in `S-15`. `#89`: single 5-step `D-22` (explicit → PR target → constitution → `symbolic-ref`/defaults → halt/ask or block) with DRY pointers. |
| D4 | Ownership, force-push, paths & branch prefixes (`#86`, `#92`, `#93`, `#94`) | `#93`: parent orchestrator owns Stage 3 `[x]` + `**Task record:**` (`C-20` exception on `sdd-tasks`). `#86`: canonical Gate 5/`C-02` section in `merge-strategies.md` (remove `--force` loophole) + uniform pointers & evals. `#92`: 4 `.bob/rules-sdd-assistant/sdd-rules.md` fixes + Pass 5 guard. `#94`: keep `S-25` strict & add `Scope` column (`SDD Pipeline (S-25)` vs `Ad-hoc / Non-Pipeline`) in `branching.md`. |
| D5 | GitHub issue lifecycle & `v1.34.0` release | Move each issue (`#86`–`#94`) to active (`in-progress` + `@me`) before starting work, close removing `in-progress` citing resolving commit SHA(s) once verified, sync all governance/docs/specs, and target **`MINOR` release `v1.34.0`**. |
