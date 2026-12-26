# Current Tasks — sdd-assistant-agent

**Phase:** 40 — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment

**Version:** 1.33.0 → 1.34.0

**Target Release:** `v1.34.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-40/tasks.md` and is never moved on phase rotation. At Phase 40 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-39/tasks.md`](../phase-39/tasks.md). Never modify frozen phase directories.

---

## Phase 40 — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment

### Overview

Phase 40 resolves all 9 open GitHub issues (`#86`–`#94`) with strict DRYness, post-install
portability, and cross-platform OS-awareness (macOS/Linux + Windows PowerShell): relocating all
18 source-repository rules under `## Skills-Repository Rules (Conditional)` while keeping `95`
rule IDs intact (`#91`), consolidating `<base-branch>` resolution into one canonical 5-step
`D-22` ladder (`#89`), granting allow-listed read-only `execute` to `sdd-spec-validator` (`#90`),
making Stage 1 the sole `CHANGELOG.md` owner (`#87`) and the release pipeline truly repo-agnostic
(`#88`), establishing the parent orchestrator in Stage 3 as sole task `[x]` owner (`#93`),
closing residual `--force-with-lease` (`#86`), `rules/sdd-rules.md` (`#92`), and `S-25`
branch-prefix (`#94`) gaps, adding CI regression guards (`ci-lint.sh` Pass 5 & `ci-test.sh`),
tracking every issue from `in-progress` through closure citing resolving commit SHAs, syncing all
governance files, and targeting **`v1.34.0`** (`1.33.0` → `1.34.0`, MINOR). Net repository totals
remain **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents = `19`
`allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline, Constitution & Issue Setup:** 2 tasks (`T40-01`–`T40-02`)
- **B — Rules & Mode Remediation:** 2 tasks (`T40-03`–`T40-04`)
- **C — Agent Personas Remediation:** 2 tasks (`T40-05`–`T40-06`)
- **D — Skills, Bundled Scripts & CI Guard Remediation:** 4 tasks (`T40-07`–`T40-10`)
- **E — Governance Synchronization & Full Validation:** 2 tasks (`T40-11`–`T40-12`)
- **F — Release `v1.34.0` & Freeze-in-Place Closeout:** 2 tasks (`T40-13`–`T40-14`)

### Task Index

Tasks are ordered strictly by dependency tier (no task depends on a task appearing below it).
Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T40-01 | Record `DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, `SPEC-225`–`SPEC-232`, verify `specs/plan.md`, `in-progress` label & `#86`–`#94` baseline | A | — | — | [x] |
| T40-02 | Amend `specs/constitution.md` (`v1.24` → `v1.25` per `D-21`) and update `specs/requirements.md` (18-rule conditional relocation, `S-15` exception, 5-step `D-22`, `sdd-spec-validator` `execute`, Stage 1/3 single ownership, Pass 5 guard) | A | `#89`*, `#90`*, `#91`* | T40-01 | [x] |
| T40-03 | Update `rules/sdd-rules.md` (`95` rules preserved): move 18 source-repo rules under `## Skills-Repository Rules (Conditional)` + `S-15` aggregator/PowerShell wording (`#91`), canonical 5-step `D-22` (`#89`) | B | `#89`*, `#91`* | T40-02 | [x] |
| T40-04 | Update `modes/sdd-assistant.yaml` DRYly: Stage 3 parent `[x]` `C-20` exception (`#93`), simplified 6 `sdd-spec-validator` spawns (`#90`), Stage 1 release validation alignment (`#87`/`#88`) | B | `#87`*, `#88`*, `#90`*, `#93`* | T40-03 | [x] |
| T40-05 | Remediate `sdd-spec-validator.md` (`#90` allow-listed OS-aware `execute`) & `release-changelog-validator.md` (`#88` dual-file scope & remove `"training knowledge"` fallback) | C | `#88`*, `#90`* | T40-03 | [x] |
| T40-06 | Remediate `task-implementer.md` (`#93` Stage 1 `update_task_checkbox` contract) and `task-reviewer.md` + `release-preflight-checker.md` (`#89` DRY `D-22` pointers) | C | `#89`*, `#93`* | T40-03 | [x] |
| T40-07 | Remediate `git-workflows`, `gh-cli-workflows`, `task-merge`, and `task-review` for `#86`, `#89`, `#92`*, `#93`*, and `#94` | D | `#86`, `#89`, `#92`*, `#93`*, `#94` | T40-03, T40-04, T40-06 | [x] |
| T40-08 | Remediate `release-prepare`, `release-publish`, and `scripts/cleanup.sh` for `#87` (Stage 1 single-owner `CHANGELOG.md`, idempotent cleanup) & `#88` (repo-agnostic fallbacks, `changelog-format.md`, `S-04` semver fix) | D | `#87`, `#88` | T40-04, T40-05 | [x] |
| T40-09 | Remediate `sdd-status/SKILL.md` (`#90`), `sdd-tasks/SKILL.md` (`#93`), and upgrade `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` to `set -euo pipefail` (`#91`*) | D | `#90`, `#91`*, `#93` | T40-04, T40-05, T40-06 | [x] |
| T40-10 | Add unguarded `rules/sdd-rules.md` Pass 5 check in `scripts/ci-lint.sh` (`#92`) and wire `test_clean_branches.sh` into `scripts/ci-test.sh` (`#91`) | D | `#91`, `#92` | T40-07, T40-08, T40-09 | [x] |
| T40-11 | Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` → `Implemented`) | E | — | T40-10 | [x] |
| T40-12 | Run full CI suite, GitHub issue lifecycle audit (`#86`–`#94` all closed with SHAs), DRY/portability/OS-awareness audit, line-limit & frozen-history audits | E | `#86`–`#94` (audit) | T40-11 | [x] |
| T40-13 | Record pre-tag gates `V40-01`–`V40-13`, mitigate `RSK-P40-*`, bump `VERSION` → `1.34.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T40-12 | [x] |
| T40-14 | Merge release PR, publish tag `v1.34.0` & GitHub Release, close `V40-14`–`V40-16`, freeze Phase 40 in place & write 7-section `notes.md` via `chore/phase-40-closeout` | F | — | T40-13 | [x] |

*\*Partial multi-task issue work: `#87`, `#88`, `#89`, `#90`, `#91`, `#92`, `#93` span multiple tasks. Move each issue to active (`in-progress` + `@me`) on its first task, and close it only once its final task is committed and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** After `T40-03`, `T40-04` (`modes/`), `T40-05` (`sdd-spec-validator` + `release-changelog-validator`), and `T40-06` (`task-implementer`, `task-reviewer`, `release-preflight-checker`) have disjoint file ownership and can run in parallel. Once those complete, `T40-07`, `T40-08`, and `T40-09` have disjoint skill ownership and can run in parallel.

**Conventions for every task:**
- Branch: `phase/40-issue-remediation-alignment` (or `feature/phase-40`) from `main` baseline `4060c17`, or per-task `feature/t40-<NN>`.
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
  Once resolved, verified, and committed (with commit pushed to the branch), close it removing `in-progress` and highlighting every resolving commit SHA:
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-40/plan.md` and `tasks.md` `<= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-39/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (Rule `C-05`); use `python3 -m venv --system-site-packages` (Windows: `py -3 -m venv`) for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline, Constitution & Issue Setup

### T40-01 — Record Phase 40 Decisions, Risks, Spec Index & Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 40 architectural decisions (refined resolutions for `#86`–`#94`), risks, and capability specs in governance registers, verify `specs/plan.md`, and confirm the GitHub `in-progress` label and `#86`–`#94` baseline.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P40-01` through `DEC-P40-06`)
- `specs/risk-register.md` (modified — add `RSK-P40-01` through `RSK-P40-05`)
- `specs/spec-index.md` (modified — add `SPEC-225` through `SPEC-232` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P40-01`–`DEC-P40-06` to `specs/decisions.md` (append-only):
   - `DEC-P40-01`: `#91` relocation of all 18 source-repo rules under `## Skills-Repository Rules (Conditional)` (preserving `95` rule IDs), hybrid `S-15` fix (3 utility scripts → `set -euo pipefail`, explicit aggregator exception + PowerShell parity), and `#89` single canonical 5-step `D-22` `<base-branch>` resolution with halt/ask (or block) terminal behavior.
   - `DEC-P40-02`: `#90` owner-selected Option 1 (grant `execute` to `sdd-spec-validator.md` with explicit OS-aware read-only allow-list; simplify 6 mode spawns keeping `line_counts` optional) and `#93` single task `[x]` owner (parent orchestrator in Stage 3 via explicit `C-20` scoped exception on `sdd-tasks`; `task-implementer` leaves `update_task_checkbox` unset in Stage 1; `git-workflows` confirms `[x]`).
   - `DEC-P40-03`: `#87` Option 1 (Stage 1 `release-prepare` owns `CHANGELOG.md`; `release-publish` verifies head entry & cleans artifacts only; idempotent `scripts/cleanup.sh`) and `#88` repo-agnostic release pipeline (generic `# Changelog` header, DRY Optional Scripts & Fallbacks matrix, dual-file `release-changelog-validator` without `"training knowledge"` fallback).
   - `DEC-P40-04`: `#86` canonical Gate 5/`C-02` section in `merge-strategies.md` (removing `--force` loophole) + uniform pointers & evals, `#92` `.bob/rules-sdd-assistant/sdd-rules.md` path fix + Pass 5 regression guard, and `#94` keeping `S-25` strict with `Scope` column in `branching.md`.
   - `DEC-P40-05`: `specs/constitution.md` amendment `v1.24` → `v1.25` (§1.2, §2.5, §6.3, §7.6 per `D-21`).
   - `DEC-P40-06`: `MINOR` release `v1.34.0` (`1.33.0` → `1.34.0`; `23` skills, `17` custom personas + `2` built-ins = `19` `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P40-01`–`RSK-P40-05` to `specs/risk-register.md` (18-rule relocation or `D-21` Pass 4 breakage; `sdd-spec-validator` `execute` scope creep beyond read-only allow-list; `set -euo pipefail` breaking edge cases in `git-workflows` utility scripts; Pass 5 `rules/sdd-rules.md` regex false positives on guarded source-repo notes; incomplete `#86`–`#94` lifecycle or frozen-phase edits).
3. Register `SPEC-225`–`SPEC-232` as `Planned` in `specs/spec-index.md`.
4. Confirm `specs/plan.md` lists Phase 40 (`🔵 In Progress`), `gh label list` contains `in-progress`, and `#86`–`#94` are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P40-" specs/decisions.md
grep -c "^| RSK-P40-" specs/risk-register.md
grep -cE "^\| SPEC-2(2[5-9]|3[0-2]) " specs/spec-index.md
grep -q "Phase 40" specs/plan.md
gh label list | grep -q "in-progress"
```
Expected: `6`, `5`, `8`, exit `0` on `plan.md` and `in-progress` label checks (zero historical deletions).

**Gate:** `V40-01` (`EC-40-A1`)

**Task record:** Completed 2026-12-25 (`DEC-P40-01`–`DEC-P40-06` = `6`, `RSK-P40-01`–`RSK-P40-05` = `5` + `V-RSK-P40-01..05`, `SPEC-225`–`SPEC-232` = `8`, `specs/spec-index.md` `v6.8`, `specs/risk-register.md` `v2.7`; `specs/plan.md` lists Phase 40 `🔵 In Progress`; `in-progress` label verified; `#86`–`#94` open baseline confirmed; zero historical deletions).

---

### T40-02 — Amend `specs/constitution.md` (`v1.24` → `v1.25`) & Update `specs/requirements.md`

- [x] **Complete**

**Objective:** Codify the 18-rule conditional relocation, `S-15` aggregator exception + PowerShell parity, canonical 5-step `D-22`, `sdd-spec-validator` allow-listed `execute` (`#90`), Stage 1/3 single ownership (`#87`, `#93`), and Pass 5 `rules/sdd-rules.md` guard in the constitution and requirements.

**Expected changes:**
- `specs/constitution.md` (modified — §1.2, §2.5, §6.3, §7.6, Version History `1.25`; §7 change approved per `D-21`)
- `specs/requirements.md` (modified — clean consumer-repo `sdd-rules.md`, canonical 5-step `<base-branch>`, allow-listed `sdd-spec-validator`, repo-agnostic single-owner release pipeline, Pass 5 `rules/sdd-rules.md` guard)

**Dependencies:** `T40-01`

**Implementation Steps:**
1. Move `#89`, `#90`, and `#91` to active: `gh issue edit 89 90 91 --add-assignee @me --add-label in-progress`.
2. Read `specs/constitution.md` and update:
   - §1.2: document the `set -uo pipefail` exception for multi-check/test-aggregating scripts alongside PowerShell `.ps1` strict mode (`$ErrorActionPreference = 'Stop'`, `Set-StrictMode -Version Latest`).
   - §2.5: record relocation of the 18 source-repository rules (`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) under `## Skills-Repository Rules (Conditional)` preserving all `95` rule IDs; add unguarded `rules/sdd-rules.md` to the Post-Install Portability Invariant enforced by Pass 5.
   - §6.3: align `<base-branch>` resolution with canonical 5-step `D-22`.
   - §7.6 (per `D-21`, referencing owner approval on `#90`): update `sdd-spec-validator.md` to `[read, execute, skill]` with explicit OS-aware read-only allow-list (`line_counts` optional); record `release-changelog-validator.md` dual-file validation scope without `"training knowledge"` fallback.
   - Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append Version History row `1.25` (`Phase 40 — v1.34.0`).
3. Update `specs/requirements.md` to record `#86`–`#94` invariants.

**Validation:**
```bash
grep -q "1.25" specs/constitution.md
grep -q "set -uo pipefail" specs/constitution.md
grep -q "baseRefName" specs/constitution.md specs/requirements.md
grep -q "allow-list" specs/constitution.md
```
Expected: exit `0` on all checks.

**Gate:** `V40-02` (`EC-40-A2`)

**Task record:** Completed 2026-12-25 (`specs/constitution.md` v1.24 → v1.25, `921L` — §1.2 `S-15` aggregator exception + PowerShell strict mode, §2.5 18-rule conditional relocation & Pass 5 `rules/sdd-rules.md` guard, §6.3 canonical 5-step `D-22` incl. `baseRefName`, §7.6 per `D-21`/`#90` `sdd-spec-validator` `[read, execute, skill]` allow-list & dual-file `release-changelog-validator` without `"training knowledge"`, §9.2 row `1.25`; `specs/requirements.md`, `376L`; `#89`, `#90`, `#91` moved to `in-progress`; validation greps `1.25`, `set -uo pipefail`, `baseRefName`, `allow-list` all exited `0`).

---

## Workstream B — Rules & Mode Remediation

### T40-03 — Update `rules/sdd-rules.md` (`#89`*, `#91`*, `95` Rules Preserved)

- [x] **Complete**

**Objective:** Relocate all 18 source-repository rules under `## Skills-Repository Rules (Conditional)`, update `S-15` with the aggregator exception + PowerShell parity, and codify the single canonical 5-step `<base-branch>` resolution order in `D-22` while preserving exact `95` rule IDs.

**Expected changes:**
- `rules/sdd-rules.md` (modified — relocate `S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20` into `## Skills-Repository Rules (Conditional)`; update `S-15` and `D-22`; keep `S-25` canonical; preserve exact `95` rules in `- (Letter-##)` prefix format)

**Dependencies:** `T40-02`

**Implementation Steps:**
1. In `rules/sdd-rules.md`:
   - **`#91` (rule scoping):** Move `S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, and `D-20` (18 rules) out of the always-on sections into `## Skills-Repository Rules (Conditional)` (now 40 conditional rules; 55 always-on rules; total unchanged at `95`). Verify no always-on rule references `scripts/`, `docs/ARCHITECTURE.md`, or `.github/workflows/`.
   - **`#91` (`S-15`):** Update `S-15` to require `set -euo pipefail` for Bash scripts while explicitly permitting `set -uo pipefail` for test/check-aggregating runners that collect multiple failures and exit non-zero, and noting PowerShell `.ps1` equivalents (`$ErrorActionPreference = 'Stop'`, `Set-StrictMode -Version Latest`).
   - **`#89` (`D-22`):** Replace the 3-step `<base-branch>` ladder with the canonical 5-step order: (1) explicit `--base <branch>` / caller-supplied `base_branch` / user instruction → (2) existing PR target (`gh pr view [<pr>] --json baseRefName --jq '.baseRefName'`, when PR-scoped) → (3) `specs/constitution.md` (when declared) → (4) `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), falling back to `origin/main` → `origin/master` → local `main` / `master` → (5) halt and ask via `ask_followup_question` (or return `verdict: "comment"` / `status: "blocked"` in read-only subagents) when unresolved.
2. Verify `ci-lint.sh` Pass 4 (`95` rules, `0` malformed, `0` trailing suffixes) and Pass 5 (`0` leaks).

**Validation:**
```bash
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
awk '/^## Skills-Repository Rules/{exit} {print}' rules/sdd-rules.md | ! grep -qE 'docs/ARCHITECTURE\.md|\.github/workflows/|scripts/'
grep -q 'set -uo pipefail' rules/sdd-rules.md
grep -q 'baseRefName' rules/sdd-rules.md
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks (`95` rules; zero source-repo refs above the conditional section).

**Gate:** `V40-03` (`EC-40-B1`)

**Task record:** Completed 2026-12-25 (`rules/sdd-rules.md` `+19/-19`: 18 source-repo rules relocated under `## Skills-Repository Rules (Conditional)` → `55` always-on + `40` conditional = `95` exact IDs preserved, `D-08` adjacent to `D-09`, `S-25` unchanged, `S-15` aggregator `set -uo pipefail` exception + PowerShell strict mode, canonical 5-step `D-22` incl. `baseRefName` & halt/ask/block; `0` source-repo refs above conditional section via `! awk ... | grep -qE`; `./scripts/ci-lint.sh` exit `0` — `23/23` skills, `19/19` phase specs, `95` rules, `226` portable files).

---

### T40-04 — Update `modes/sdd-assistant.yaml` (`#87`*, `#88`*, `#90`*, `#93`*)

- [x] **Complete**

**Objective:** Align `modes/sdd-assistant.yaml` DRYly with Stage 3 parent `[x]` ownership (`#93`), `sdd-spec-validator` allow-listed `execute` (`#90`), and Stage 1 release changelog ownership/validation (`#87`, `#88`).

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — `AVAILABLE SKILLS` `sdd-tasks` `C-20` exception, Task Execution Stage 3 & Example 3 wording, 6 `sdd-spec-validator` spawn blocks simplified, Stage 1 release validation wording verified)

**Dependencies:** `T40-03`

**Implementation Steps:**
1. Move `#87`, `#88`, and `#93` to active: `gh issue edit 87 88 93 --add-assignee @me --add-label in-progress` (`#90` already `in-progress`).
2. **`#93`:** Update `AVAILABLE SKILLS` `sdd-tasks` tag to `[delegated: sdd-phase-planner; parent inline exception for Stage 3 single-task [x] + Task record sync per C-20 scoped exception]`. In Stage 3 and Example 3, state the parent applies `sdd-tasks` Workflow 2 format (both Task Index `[x]` and body `- [x] **Complete**` + `**Task record:**` dated via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`).
3. **`#90`:** Simplify all 6 `sdd-spec-validator` spawn blocks across Workflows 1, 2, 5 and Examples 1, 2, 5 so the parent no longer pre-computes `wc -l` / `Measure-Object -Line` before every spawn (since `sdd-spec-validator` runs its allow-listed commands directly; retain optional `line_counts` mention only if needed).
4. **`#87`/`#88`:** Confirm Release Pipeline Stage 1 (`release-prepare` + `release-changelog-validator`) and Stage 4 (`release-publish` + `release-qa-reviewer`) cleanly reflect Stage 1 `CHANGELOG.md` ownership and dual-file validation.
5. Validate with `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`.

**Validation:**
```bash
grep -q 'parent inline exception for Stage 3' modes/sdd-assistant.yaml
! grep -q 'line_counts: {"plan.md"' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: exit `0` on all checks.

**Gate:** `V40-04` (`EC-40-B2`)

**Task record:** Completed 2026-12-25 (`modes/sdd-assistant.yaml` `+20/-20`: `AVAILABLE SKILLS` `sdd-tasks` `C-20` Stage 3 exception + Workflow 3/Example 3 single-owner `[x]`/`**Task record:**` sync (`#93`); all 6 `sdd-spec-validator` spawns simplified removing mandatory `wc -l`/`Measure-Object -Line` pre-computation (`#90`); Stage 1/4 release validation aligned for single-owner `CHANGELOG.md` & artifact-cleanup-only `release-publish` (`#87`/`#88`); YAML parsed `19` `allowedSubagents`; `ci-validate-personas.sh` & `ci-lint.sh` exit `0`; `#87`, `#88`, `#93` moved to `in-progress`).

---

## Workstream C — Agent Personas Remediation

### T40-05 — Remediate `sdd-spec-validator.md` (`#90`) & `release-changelog-validator.md` (`#88`)

- [x] **Complete**

**Objective:** Implement owner-selected Option 1 (`execute` + OS-aware read-only allow-list) in `sdd-spec-validator.md` and extend `release-changelog-validator.md` to validate both `RELEASE_NOTES.md` and `CHANGELOG.md` without the `"training knowledge"` contradiction.

**Expected changes:**
- `agent_personas/sdd-spec-validator.md` (modified — add `execute` to `groups:`, define explicit OS-aware read-only allow-list, run `wc -l`/`grep`/`find`/`git branch --show-current`/`git status --short`/`date` + PowerShell equivalents directly, keep `line_counts` as optional cross-check)
- `agent_personas/release-changelog-validator.md` (modified — extend scope to `RELEASE_NOTES.md` + `CHANGELOG.md` header/head-entry/duplicate checks; remove `"training knowledge"` fallback; resolve `changelog-format.md` via `use_skill` → `.bob/skills/...` → `~/.bob/skills/...` / `$HOME\.bob\skills\...` falling back strictly to explicit inline rules)

**Dependencies:** `T40-03`

**Implementation Steps:**
1. Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing `agent_personas/`.
2. Update `agent_personas/sdd-spec-validator.md` (`#90` Option 1):
   - Add `- execute` under `groups:` (block list: `read`, `execute`, `skill`).
   - Replace `"Never execute shell commands"` with an explicit read-only allow-list covering both OSes:
     - macOS/Linux: `wc -l`, `grep` (incl. `grep -c "✅ PAS[S]"`), `find`, `date +%Y-%m-%d`, `git branch --show-current`, `git status --short`.
     - Windows PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines`, `Select-String`, `Get-ChildItem`, `Get-Date -Format yyyy-MM-dd`, `git branch --show-current`, `git status --short`.
   - Keep strictly read-only prohibition on file edits and mutating git commands; keep optional caller-supplied `line_counts` as a cross-check.
3. Update `agent_personas/release-changelog-validator.md` (`#88`):
   - Extend `## Your task` to validate both `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md` (when present: `# Changelog` header without requiring a repo-specific project name, valid head-entry formatting when post-sync or no duplicate version when pre-sync).
   - Keep `"Never infer a rule that is not explicitly stated"` and delete `"load the embedded rule set from your training knowledge"` (line 43), replacing with dual-OS path lookup + explicit inline checklist fallback.
4. Validate with `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`.

**Validation:**
```bash
grep -q '^  - execute$' agent_personas/sdd-spec-validator.md
grep -q 'Select-String' agent_personas/sdd-spec-validator.md
grep -q 'Get-ChildItem' agent_personas/sdd-spec-validator.md
! grep -qi 'training knowledge' agent_personas/release-changelog-validator.md
grep -q '\$HOME\\\.bob\\skills\\release-prepare' agent_personas/release-changelog-validator.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: exit `0` on all checks.

**Gate:** `V40-05` (`EC-40-C1`)

**Task record:** Completed 2026-12-25 (`subagent-creator` read per `D-09`; `agent_personas/sdd-spec-validator.md` `+11/-8`: `execute` added with explicit OS-aware read-only allow-list [Unix + PowerShell], optional `line_counts` cross-check, `edit`/mutating git still forbidden; `agent_personas/release-changelog-validator.md` `+25/-19`: dual-file `RELEASE_NOTES.md` + `CHANGELOG.md` validation, `"training knowledge"` fallback deleted in favor of dual-OS path resolution + explicit inline checklist rules; greps, `ci-validate-personas.sh` `17/17`, and `ci-lint.sh` exit `0`).

---

### T40-06 — Remediate `task-implementer.md` (`#93`), `task-reviewer.md` & `release-preflight-checker.md` (`#89`)

- [x] **Complete**

**Objective:** Align `task-implementer.md` with Stage 3 parent `[x]` ownership and replace bespoke `<base-branch>` defaults in `task-reviewer.md` and `release-preflight-checker.md` with DRY `D-22` pointers.

**Expected changes:**
- `agent_personas/task-implementer.md` (modified — clarify `update_task_checkbox` is standalone Mode B only and always omitted/`false` in `sdd-assistant` Stage 1)
- `agent_personas/task-reviewer.md` (modified — replace line 23/47 bespoke base-branch order with DRY `D-22` pointer returning `verdict: "comment"` when unresolvable)
- `agent_personas/release-preflight-checker.md` (modified — replace line 18/29 `main` fallback with DRY `D-22` pointer returning `status: "blocked"` when unresolvable)

**Dependencies:** `T40-03`

**Implementation Steps:**
1. Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`).
2. Update `agent_personas/task-implementer.md` lines 19 & 56 (`#93`): state clearly that `sdd-assistant` Stage 1 leaves `update_task_checkbox` unset (`false`) because the parent orchestrator marks `[x]` + `**Task record:**` in Stage 3 after Stage 2 verification passes (`C-12`); `update_task_checkbox: true` applies only to standalone Mode B / non-pipeline callers.
3. Update `agent_personas/task-reviewer.md` lines 23 & 47 and `agent_personas/release-preflight-checker.md` lines 18 & 29 (`#89`): point to canonical 5-step `D-22` (returning `verdict: "comment"` / `status: "blocked"` if unresolved rather than silently guessing `main`).
4. Validate with `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`.

**Validation:**
```bash
grep -q 'Stage 3' agent_personas/task-implementer.md
grep -q 'D-22' agent_personas/task-reviewer.md
grep -q 'D-22' agent_personas/release-preflight-checker.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: exit `0` on all checks (`17/17` personas + `19` `allowedSubagents`).

**Gate:** `V40-06` (`EC-40-C2`)

**Task record:** Completed 2026-12-25 (`subagent-creator` read per `D-09`; `agent_personas/task-implementer.md` `+3/-3`: Stage 1 always leaves `update_task_checkbox` unset, `true` standalone Mode B only; `agent_personas/task-reviewer.md` `+2/-2` & `agent_personas/release-preflight-checker.md` `+2/-2`: DRY canonical 5-step `D-22` pointers returning `verdict: "comment"` / `status: "blocked"` when unresolvable; greps, `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`, and `ci-lint.sh` exit `0`).

---

## Workstream D — Skills, Bundled Scripts & CI Guard Remediation

### T40-07 — Remediate `git-workflows`, `gh-cli-workflows`, `task-merge` & `task-review` (`#86`, `#89`, `#92`*, `#93`*, `#94`)

- [x] **Complete**

**Objective:** Close all residual `--force-with-lease` docs/evals (`#86`), unify `<base-branch>` pointers (`#89`), fix all 4 `rules/sdd-rules.md` paths (`#92`), align `git-workflows` `[x]` confirmation (`#93`), and reconcile `branching.md` prefixes with `S-25` (`#94`).

**Expected changes:**
- `skills/task-merge/{README.md,references/merge-strategies.md,SKILL.md,evals/evals.json}` (modified — `#86`, `#89`)
- `skills/git-workflows/{SKILL.md,references/{branching,commits,pull-requests}.md}` (modified — `#86`, `#89`, `#92`, `#93`, `#94`)
- `skills/gh-cli-workflows/SKILL.md` (modified — `#92`)
- `skills/task-review/SKILL.md` (modified — `#89`)

**Dependencies:** `T40-03`, `T40-04`, `T40-06`

**Implementation Steps:**
1. Move `#86`, `#92`, and `#94` to active: `gh issue edit 86 92 94 --add-assignee @me --add-label in-progress` (`#89`, `#93` already `in-progress`).
2. Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`).
3. **`#86` (`--force-with-lease`):**
   - Rewrite `skills/task-merge/references/merge-strategies.md` `## Safe force updates` (lines 44–51) as the canonical `task-merge` Gate 5 (`C-19`) / `C-02` section (matching `task-merge/SKILL.md:329` and removing the line-48 `--force` loophole).
   - Add the concise uniform `C-02`/`C-19` guard parenthetical to `skills/task-merge/README.md` (lines 24, 85), `skills/git-workflows/references/commits.md` (line 324), `skills/git-workflows/references/branching.md` (lines 228–233), and `skills/git-workflows/SKILL.md` (line 49).
   - Update `skills/task-merge/evals/evals.json` Evals 1 & 7 (`expected_output` lines 5, 81 + `expectations` lines 11, 85) to require Gate 5 (`C-19`) approval naming the personal branch before `--force-with-lease`.
4. **`#89` (`<base-branch>`):** Replace bespoke ladders in `skills/git-workflows/SKILL.md:143`, `skills/task-review/SKILL.md:91-96`, and `skills/task-merge/SKILL.md:111-117` with concise DRY pointers to `D-22`; update `skills/git-workflows/references/pull-requests.md:66-82` to match canonical 5-step `D-22` with paired Bash + PowerShell `symbolic-ref` / `gh pr view` commands.
5. **`#92` (rules path):** Replace all 4 `rules/sdd-rules.md` occurrences (`git-workflows/SKILL.md:22,41`, `git-workflows/references/branching.md:51`, `gh-cli-workflows/SKILL.md:23`) with `.bob/rules-sdd-assistant/sdd-rules.md` (including dual-OS global fallback on first mention in each `SKILL.md`).
6. **`#93` (`[x]` ownership):** Update `skills/git-workflows/SKILL.md` Step 2 item 3 (line 98), Hand-off (line 314), and `skills/git-workflows/references/pull-requests.md:90` to confirm `<TASK-ID>` is already marked `[x]` with dated `**Task record:**` (marking only when invoked standalone after verification passes).
7. **`#94` (`S-25` prefixes):** Add a `Scope` column (`SDD Pipeline (S-25)` vs. `Ad-hoc / Non-Pipeline`) to `skills/git-workflows/references/branching.md` lines 26–38 (adding `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout`), align Branch Lifetime Policies (lines 316–328), and clarify line 131 (`fix/<slug>` as ad-hoc recovery alongside `S-25` prefixes).
8. Validate with `./scripts/ci-lint.sh`; commit, push, and close `#86`, `#89` (citing `T40-02`+`T40-03`+`T40-06`+`T40-07` SHAs), and `#94` removing `in-progress` (`#92` closes after `T40-10`; `#93` closes after `T40-09`).

**Validation:**
```bash
! grep -rn 'rules/sdd-rules\.md' skills/ --exclude='AGENTS.md' | grep -v 'rules-sdd-assistant'
! grep -q 'Use `--force` only when' skills/task-merge/references/merge-strategies.md
grep -q 'Gate 5' skills/task-merge/references/merge-strategies.md skills/task-merge/evals/evals.json
grep -q 'chore/phase-<NN>-closeout' skills/git-workflows/references/branching.md
python3 -m json.tool skills/task-merge/evals/evals.json >/dev/null
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks; all edited `SKILL.md <= 500` lines.

**Gate:** `V40-07` (`EC-40-D1`)

**Task record:** Completed 2026-12-25 (`skill-creator` read per `D-08`; 10 files updated across `task-merge`, `git-workflows`, `gh-cli-workflows`, `task-review`: `#86` canonical Gate 5/`C-02` section in `merge-strategies.md` removing `--force` loophole + uniform guards + Evals 1 & 7; `#89` DRY 5-step `D-22` pointers + paired Bash/PS `pull-requests.md`; `#92` all 4 `rules/sdd-rules.md` paths → `.bob/rules-sdd-assistant/sdd-rules.md` + dual-OS fallback; `#93` `git-workflows` confirms `[x]`; `#94` `Scope` column & `release/v<X.Y.Z>`/`chore/phase-<NN>-closeout` in `branching.md`; `SKILL.md` lines `312`/`343`/`325`/`206 <= 500`; JSON valid, `validate-skill.sh` `4/4`, `ci-lint.sh` exit `0`).

---

### T40-08 — Remediate `release-prepare`, `release-publish` & `scripts/cleanup.sh` (`#87`, `#88`)

- [x] **Complete**

**Objective:** Establish Stage 1 (`release-prepare`) as sole owner of `CHANGELOG.md`, make the release skills repo-agnostic with a DRY Optional Scripts & Fallbacks table (Bash + PowerShell), fix `release-prepare` Step 7 semver bug, and make `scripts/cleanup.sh` idempotent.

**Expected changes:**
- `skills/release-prepare/references/changelog-format.md` (modified — generalize for any target project; preserve existing `# Changelog` header; label source-repo scripts as optional)
- `skills/release-prepare/SKILL.md` (modified — Stage 1 `CHANGELOG.md` ownership, DRY Optional Scripts & Fallbacks table, fix Step 7 two-part semver bug to quoted three-part semver per `S-04`/`S-28`, update line 174 `cleanup.sh` wording)
- `skills/release-publish/SKILL.md` (modified — convert Steps A4 & B8 to post-publish verification & OS-aware artifact cleanup without prepending, replace duplicated `## CHANGELOG.md Format` block with DRY pointer, add Optional Scripts & Fallbacks table, update `metadata.short_description`)
- `skills/release-{prepare,publish}/references/script-reference.md` (modified — align `cleanup.sh` docs with idempotent Stage 1 / artifact-cleanup behavior)
- `scripts/cleanup.sh` (modified — idempotent `prepend_changelog()` skipping cleanly when head entry already contains the version from `RELEASE_NOTES.md`)

**Dependencies:** `T40-04`, `T40-05`

**Implementation Steps:**
1. Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`).
2. Update `skills/release-prepare/references/changelog-format.md` (`#88`): remove the hard-coded `"SDD Workflow Skills"` preamble mandate; state that target projects keep their existing `# Changelog` header (or scaffold a generic Keep a Changelog header) while the version-entry format applies universally; label `validate-changelog.sh`/`cleanup.sh` as optional automation scripts when present.
3. Update `skills/release-prepare/SKILL.md` (`#87`, `#88`): own updating `CHANGELOG.md` in Stage 1 (validate `RELEASE_NOTES.md` before prepending; update line 174); add a compact DRY **Optional Scripts & Consumer-Repo Fallbacks** table (Bash + PowerShell); fix Step 7 lines 274–276 to quoted three-part semver (`"1.9.0"`, matching `S-04`/`S-28`).
4. Update `skills/release-publish/SKILL.md` (`#87`, `#88`): convert Steps A4 & B8 to post-publish verification & artifact cleanup (`rm -rf dist release` / PowerShell `Remove-Item -Recurse -Force -ErrorAction SilentlyContinue dist, release`) — never prepend into `CHANGELOG.md`; replace the duplicated `## CHANGELOG.md Format` block with a 2-line pointer to `release-prepare`; add the compact Optional Scripts & Fallbacks table (noting docs/skill/source-only repos skip archive steps); update `metadata.short_description`.
5. Make `scripts/cleanup.sh` idempotent (`T-02`): check whether the version heading from `RELEASE_NOTES.md` already matches the head entry in `CHANGELOG.md` before running duplicate-failing validation / prepending; test `--dry-run` (`T-01`) and `bash -n scripts/cleanup.sh`; align `release-{prepare,publish}/references/script-reference.md`.
6. Validate with `./scripts/ci-lint.sh`; commit, push, and close `#87` (citing `T40-04`+`T40-08` SHAs) and `#88` (citing `T40-04`+`T40-05`+`T40-08` SHAs) removing `in-progress`.

**Validation:**
```bash
bash -n scripts/cleanup.sh
./scripts/cleanup.sh --dry-run
! grep -q 'All notable changes to the SDD Workflow Skills' skills/release-prepare/references/changelog-format.md
grep -q 'Remove-Item' skills/release-publish/SKILL.md
! grep -q 'strip the patch segment' skills/release-prepare/SKILL.md
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks; `release-{prepare,publish}/SKILL.md <= 500` lines.

**Gate:** `V40-08` (`EC-40-D2`)

**Task record:** Completed 2026-12-25 (`skill-creator` read per `D-08`; 6 files updated: `changelog-format.md` generalized for any project, `release-prepare/SKILL.md` `371L` sole Stage 1 `CHANGELOG.md` owner + DRY Optional Scripts & Fallbacks table + `S-04` 3-part quoted semver fix, `release-publish/SKILL.md` `388L` post-publish verify & OS-aware artifact cleanup only + DRY pointer + updated `short_description`, both `script-reference.md` aligned, `scripts/cleanup.sh` idempotent `[vX.Y.Z]` skip; `bash -n`, `./scripts/cleanup.sh --dry-run`, temp-copy idempotency, `validate-skill.sh` `2/2`, and `ci-lint.sh` exit `0`).

---

### T40-09 — Remediate `sdd-status` (`#90`), `sdd-tasks` (`#93`) & Bundled `git-workflows` Scripts (`#91`*)

- [x] **Complete**

**Objective:** Align `sdd-status/SKILL.md` with `sdd-spec-validator`'s allow-listed `execute` (`#90`), document Stage 3 parent `[x]` sync in `sdd-tasks/SKILL.md` (`#93`), and upgrade the 3 single-operation `git-workflows` scripts from `set -u` to `set -euo pipefail` (`#91`).

**Expected changes:**
- `skills/sdd-status/SKILL.md` (modified — add concise note that `sdd-spec-validator` runs the OS-aware read-only allow-list directly and never `--sync`)
- `skills/sdd-tasks/SKILL.md` (modified — add concise note in Workflow 2 confirming Stage 3 parent inline `[x]` + `**Task record:**` sync)
- `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` (modified — upgrade `set -u` → `set -euo pipefail` with guarded non-zero probes)

**Dependencies:** `T40-04`, `T40-05`, `T40-06`

**Implementation Steps:**
1. Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`).
2. Add the concise `sdd-spec-validator` allow-list note to `skills/sdd-status/SKILL.md` (`#90`) and the concise Stage 3 parent-ownership note to `skills/sdd-tasks/SKILL.md` Workflow 2 (`#93`).
3. Upgrade `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` from `set -u` to `set -euo pipefail`, guarding any expected non-zero command probes cleanly so exit codes remain unchanged; verify with `bash -n`, `bash skills/git-workflows/scripts/test_clean_branches.sh`, and `bash skills/git-workflows/scripts/test_validate_commit.sh`.
4. Validate with `./scripts/ci-lint.sh`; commit, push, and close `#90` (citing `T40-02`+`T40-04`+`T40-05`+`T40-09` SHAs) and `#93` (citing `T40-04`+`T40-06`+`T40-07`+`T40-09` SHAs) removing `in-progress` (`#91` closes after `T40-10`).

**Validation:**
```bash
for s in clean_branches.sh setup_hooks.sh validate_commit.sh; do
  grep -q '^set -euo pipefail$' "skills/git-workflows/scripts/${s}"
  bash -n "skills/git-workflows/scripts/${s}"
done
bash skills/git-workflows/scripts/test_clean_branches.sh
bash skills/git-workflows/scripts/test_validate_commit.sh
grep -q 'sdd-spec-validator' skills/sdd-status/SKILL.md
grep -q 'Stage 3' skills/sdd-tasks/SKILL.md
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks; all tests pass.

**Gate:** `V40-09` (`EC-40-D3`)

**Task record:** Completed 2026-12-25 (`skill-creator` read per `D-08`; `skills/sdd-status/SKILL.md` `299L` allow-list/no-`--sync` note (`#90`); `skills/sdd-tasks/SKILL.md` `259L` Workflow 2 Stage 3 `C-20` exception note (`#93`); `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` upgraded to `set -euo pipefail` with guarded probes + fixed `bad substitution` bug in `clean_branches.sh` (`#91`); `bash -n`, `test_clean_branches.sh` `10/10`, `test_validate_commit.sh` `24/24`, `setup_hooks.sh` 6 edge cases, `validate-skill.sh` `2/2`, and `ci-lint.sh` exit `0`).

---

### T40-10 — Harden `scripts/ci-lint.sh` Pass 5 (`#92`) & Wire `test_clean_branches.sh` in `scripts/ci-test.sh` (`#91`)

- [x] **Complete**

**Objective:** Prevent `rules/sdd-rules.md` path regressions in CI Pass 5 and execute `test_clean_branches.sh` automatically inside `scripts/ci-test.sh`.

**Expected changes:**
- `scripts/ci-lint.sh` (modified — add unguarded `(?<!rules-sdd-assistant/)rules/sdd-rules\.md` portability check with explicit `"source repository"` guard across all 3 asset classes in Pass 5)
- `scripts/ci-test.sh` (modified — run `skills/git-workflows/scripts/test_clean_branches.sh` in `validate` alongside `test_validate_commit.sh`)

**Dependencies:** `T40-07`, `T40-08`, `T40-09`

**Implementation Steps:**
1. Extend `scripts/ci-lint.sh` Pass 5 to flag unguarded `rules/sdd-rules.md` references (excluding `.bob/rules-sdd-assistant/sdd-rules.md` and lines explicitly marked `"source repository"`, mirroring the `agent_personas/` guard). Run an isolated negative check confirming unguarded leaks fail and guarded mentions pass.
2. Wire `skills/git-workflows/scripts/test_clean_branches.sh` into `scripts/ci-test.sh` `validate`.
3. Verify `bash -n scripts/ci-lint.sh scripts/ci-test.sh`, `./scripts/ci-lint.sh`, and `./scripts/ci-test.sh all`; commit, push, and close `#91` (citing `T40-02`+`T40-03`+`T40-09`+`T40-10` SHAs) and `#92` (citing `T40-07`+`T40-10` SHAs) removing `in-progress`.

**Validation:**
```bash
bash -n scripts/ci-lint.sh scripts/ci-test.sh
grep -q 'rules/sdd-rules' scripts/ci-lint.sh
grep -q 'test_clean_branches.sh' scripts/ci-test.sh
./scripts/ci-lint.sh && ./scripts/ci-test.sh all
```
Expected: exit `0`; Pass 5 catches unguarded `rules/sdd-rules.md`; `ci-test.sh all` runs `test_clean_branches.sh` and passes.

**Gate:** `V40-10` (`EC-40-D4`)

**Task record:** Completed 2026-12-25 (`scripts/ci-lint.sh` `+5/-0`: Pass 5 unguarded `(?<!rules-sdd-assistant/)rules/sdd-rules\.md` guard reusing `agent_personas_guard_re` across all 3 classes / `226` files, isolated negative test `4/4` PASS (`#92`); `scripts/ci-test.sh` `+14/-0`: wired `test_clean_branches.sh` `10/10` into `run_validate()` alongside `test_validate_commit.sh` `24/24` (`#91`); `bash -n`, `ci-lint.sh`, and `ci-test.sh all` exit `0` — `23/23` skills, `13/13` gh, `24/24` commit, `10/10` branches, `74/74` install/uninstall, `17/17` personas + `19` `allowedSubagents`, `21/21` `validate_agent.py`, `21/21` `.sh` syntax).

---

## Workstream E — Governance Synchronization & Full Validation

### T40-11 — Synchronize All Governance Files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`)

- [x] **Complete**

**Objective:** Synchronize all required governance, architecture, installation, and living specification documents with the exact post-Phase-40 codebase.

**Expected changes:**
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md` (modified — reflect `#86`–`#94`: 40-rule conditional `Skills-Repository Rules` + 55 always-on = `95` rules, `S-15` aggregator exception, canonical 5-step `D-22`, `sdd-spec-validator` allow-listed `execute`, Stage 1 changelog & Stage 3 `[x]` single ownership, Pass 5 `rules/sdd-rules.md` guard, `test_clean_branches.sh` in `ci-test.sh`)
- `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md` (modified — reflect Phase 40 architecture & release workflow updates; keep `README.md` `Current Version` at `1.33.0` until `T40-13`)
- `specs/plan.md` & `specs/spec-index.md` (modified — update Architecture Overview component descriptions and promote `SPEC-225`–`SPEC-232` → `Implemented`)

**Dependencies:** `T40-10`

**Implementation Steps:**
1. Update all 6 `AGENTS.md` files (`specs/constitution.md` §9.3) to accurately describe the post-Phase-40 codebase.
2. Update `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, and `docs/ARCHITECTURE.md` to match Phase 40 behavior (preserving `README.md` `Current Version` at `1.33.0` until `T40-13`).
3. Update `specs/plan.md` Architecture Overview (keep Phase 40 Roadmap row `🔵 In Progress` until `T40-14`) and promote `SPEC-225`–`SPEC-232` to `Implemented` in `specs/spec-index.md`.

**Validation:**
```bash
grep -q 'test_clean_branches.sh' scripts/AGENTS.md docs/ARCHITECTURE.md
grep -q '40' rules/AGENTS.md
grep -q 'allow-list' agent_personas/AGENTS.md
test "$(grep -cE '^\| SPEC-2(2[5-9]|3[0-2]) .*Implemented' specs/spec-index.md)" -eq 8
```
Expected: exit `0` on all checks.

**Gate:** `V40-11` (`EC-40-E1`)

**Task record:** Completed 2026-12-25 (12 files synced `+173/-136`: all 6 `AGENTS.md` files, `README.md` keeping `Current Version` `1.33.0`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md` Architecture Overview keeping Phase 40 `🔵 In Progress`, `specs/spec-index.md` `v6.9` with `SPEC-225`–`SPEC-232` `8/8 Implemented`; all validation greps passed).

---

### T40-12 — Full CI Suite, GitHub Issue Closure (`#86`–`#94`), DRY/Portability/OS-Awareness, Line-Limit & Frozen-History Audits

- [x] **Complete**

**Objective:** Verify end-to-end repository quality, confirm all 9 GitHub issues (`#86`–`#94`) are closed citing resolving commit SHAs with zero `in-progress` labels, confirm DRYness / post-install portability / OS-awareness parity, and verify line-limit and frozen-history invariants.

**Expected changes:**
- No source mutations expected (audit-only task; fix any defects before marking complete)

**Dependencies:** `T40-11`

**Implementation Steps:**
1. Run full CI suite: `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Audit GitHub issues `#86`–`#94`: confirm `0` open issues in `#86`–`#94`, `0` issues retaining `in-progress`, and every closed issue has a closure comment citing its resolving commit SHA(s).
3. Audit DRYness, post-install portability, and OS-awareness:
   - `grep -rn 'force-with-lease' skills/` — zero unguarded recommendations.
   - `grep -rn 'rules/sdd-rules\.md' skills/ --exclude='AGENTS.md' | grep -v 'rules-sdd-assistant'` — zero hits.
   - All 23 `skills/*/SKILL.md` `<= 500` lines (`S-23`).
4. Verify `specs/phases/phase-40/plan.md` and `tasks.md` are `<= 1,000` lines (`wc -l`) and frozen historical phases `specs/phases/phase-01/` through `specs/phases/phase-39/` have zero diff against planning baseline `4060c17`.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
gh issue list --state open --json number --jq '[.[] | select(.number >= 86 and .number <= 94)] | length'
gh issue list --state all --label in-progress --json number --jq 'length'
awk 'ENDFILE{if(FNR>500){print FILENAME": "FNR; exit 1}}' skills/*/SKILL.md
wc -l specs/phases/phase-40/plan.md specs/phases/phase-40/tasks.md
git diff --name-status 4060c17 -- specs/phases/phase-01 specs/phases/phase-39
```
Expected: CI exits `0`; open issues in `#86`–`#94` = `0`; `in-progress` count = `0`; all `SKILL.md <= 500` lines; both phase files `<= 1000` lines; frozen diff empty.

**Gate:** `V40-12`, `V40-13` (`EC-40-E2`, `EC-40-E3`)

**Task record:** Completed 2026-12-25 (full CI suite exit `0` — `ci-lint.sh` Passes 1–5: `23/23` skills, `19/19` phase specs, `95` rules, `226` portable files [`42` primary + `184` support]; `ci-validate.sh` `23/23`; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`; `ci-test.sh all`: `13/13` gh, `24/24` commit, `10/10` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `21/21` `.sh` syntax [`pwsh` skipped locally]; GitHub audit: `0` open in `#86`–`#94`, `0` `in-progress`, `9/9` closed citing resolving SHAs; `0` unguarded `force-with-lease` recs, `0` unguarded `rules/sdd-rules.md`; max `SKILL.md` `420L` [`subagent-creator`]; `plan.md` `171L` / `tasks.md` `610L`; empty frozen diff `phase-01`..`phase-39` vs `4060c17`).

---

## Workstream F — Release `v1.34.0` & Freeze-in-Place Closeout

### T40-13 — Record Pre-Tag Gates, Mitigate Risks, Bump `VERSION` → `1.34.0`, Sync Skills & Dry-Run Release

- [x] **Complete**

**Objective:** Close all pre-tag gates (`V40-01`–`V40-13`), mitigate all Phase 40 risks, bump version to `1.34.0` across `VERSION`, 23 skills, `README.md`, `CHANGELOG.md`, and `release-notes/RELEASE_NOTES.md`, and rehearse release dry-run.

**Expected changes:**
- `specs/phases/phase-40/validation.md` (modified — record `V40-01`–`V40-13` `✅ PASS` with dated evidence)
- `specs/risk-register.md` (modified — transition `RSK-P40-01`–`RSK-P40-05` to `🟢 Mitigated`)
- `VERSION` (modified — `1.33.0` → `1.34.0`)
- `skills/*/SKILL.md` (modified — 23 files synced to `"1.34.0"` via `scripts/sync-skill-versions.sh`)
- `README.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` (modified — `[v1.34.0]` dated via `date +%Y-%m-%d`)

**Dependencies:** `T40-12`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and record `V40-01`–`V40-13` `✅ PASS` in `specs/phases/phase-40/validation.md`; transition `RSK-P40-01`–`RSK-P40-05` to `🟢 Mitigated` in `specs/risk-register.md`.
2. Update `VERSION` to `1.34.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` current version row to `1.34.0`.
3. Draft `release-notes/RELEASE_NOTES.md`, validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`, then prepend `[v1.34.0]` into `CHANGELOG.md` using `date +%Y-%m-%d` (Stage 1 single-owner flow per `#87`).
4. Commit release prep changes (behind Gate 1) and rehearse `./scripts/release.sh --dry-run 1.34.0`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.34.0"
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -c "\[v1.34.0\]" CHANGELOG.md
grep -c "^| RSK-.*🔴 Open" specs/risk-register.md
./scripts/release.sh --dry-run 1.34.0
```
Expected: `1.34.0`, `23   version: "1.34.0"`, changelog OK, `1`, `0` open `🔴` risks, dry-run exits `0`.

**Gate:** `V40-13`, `V40-14`, `V40-15` (`EC-40-E3`, `EC-40-F1`, `EC-40-F2`)

**Task record:** Completed 2026-12-25 (`V40-01`–`V40-13` recorded `✅ PASS` with labelled `cited`/`re-run` evidence in `validation.md` [`13/16`]; `RSK-P40-01`–`RSK-P40-05` transitioned to `🟢 Mitigated` + `V-RSK-P40-01..05` `✅ PASS` [`0` open `🔴` risks]; `VERSION` & `README.md` bumped to `1.34.0`; `23/23` `skills/*/SKILL.md` synced to `"1.34.0"` with `0` missing `iconName`/`example_prompts`; `RELEASE_NOTES.md` validated via `validate-changelog.sh` and `[v1.34.0]` prepended to `CHANGELOG.md` [`1` match]; full CI suite exit `0`; `plan.md` `171L` / `tasks.md` `612L`; empty frozen diff vs `4060c17`; `./scripts/release.sh --dry-run 1.34.0` verified after commit).

---

### T40-14 — Merge Release PR, Publish `v1.34.0`, Close `V40-14`–`V40-16` & Freeze Phase 40 in Place

- [x] **Complete**

**Objective:** Merge the release PR with all CI checks green, publish annotated tag `v1.34.0` and GitHub Release, close release gates, freeze Phase 40 in place, and land post-merge closeout via `chore/phase-40-closeout`.

**Expected changes:**
- `specs/phases/phase-40/{plan,tasks,validation}.md` (modified — `Status: 🔒 Frozen` in place; `V40-14`–`V40-16` `✅ PASS`)
- `specs/phases/phase-40/notes.md` (created — 7-section retrospective dated via `date +%Y-%m-%d`)
- `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md` (modified — Phase 40 `✅ Complete`, registered in Phase History, `DEC-P40-06` gates checked)

**Dependencies:** `T40-13`

**Implementation Steps:**
1. Open and merge the Phase 40 release PR into `main` behind Gates 2 & 3 (verifying all GitHub Actions checks pass, including hardened `ci-lint.sh` Pass 5 and `ci-validate-personas.sh`).
2. On clean updated `main`, confirm Gate 4 (`C-18`) + Gate 5 (`C-19`), create & push annotated tag `v1.34.0`, and publish GitHub Release `v1.34.0` with `release-notes/RELEASE_NOTES.md`.
3. Cut `chore/phase-40-closeout` from `main` (per `S-25`), record `V40-14`–`V40-16` `✅ PASS`, freeze `specs/phases/phase-40/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-40/notes.md` (`date +%Y-%m-%d`), update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P40-06`, and merge the closeout PR into `main`.

**Validation:**
```bash
git tag -l v1.34.0
gh release view v1.34.0 --json tagName --jq '.tagName'
test -s specs/phases/phase-40/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-40/plan.md specs/phases/phase-40/tasks.md specs/phases/phase-40/validation.md
grep -E "^\| V40-" specs/phases/phase-40/validation.md | grep -vc "✅ PAS[S]"
```
Expected: `v1.34.0` (tag & release), non-empty `notes.md`, `1` frozen header per file, `0` pending gates.

**Gate:** `V40-14`, `V40-15`, `V40-16` (`EC-40-F1`, `EC-40-F2`, `EC-40-F3`)

**Task record:** Completed 2026-12-25 (PR `#96` passed all 3 GitHub Actions checks on first run [`Agent Persona Lint/lint` `16s`, `Skill Eval/Validate changed skill directories` `1m16s`, `Skill Lint/lint` `1m30s` incl. `pwsh` AST check on `install.ps1` & hardened Pass 5] and rebase-merged onto `main` as `876d7fd`..`3be1031`; annotated tag `v1.34.0` → `3be1031` & GitHub Release published; `9/9` issues [`#86`–`#94`] closed citing resolving commit SHAs [`0` open, `0` `in-progress`]; `V40-14`–`V40-16` marked `✅ PASS` [`16/16`]; Phase 40 frozen in place [`Status: 🔒 Frozen`], 7-section `specs/phases/phase-40/notes.md` created, and `specs/plan.md`, `specs/phases/README.md`, and `DEC-P40-06` updated via `chore/phase-40-closeout`).
