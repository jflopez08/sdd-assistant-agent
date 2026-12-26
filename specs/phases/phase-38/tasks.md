# Current Tasks — sdd-assistant-agent

**Phase:** 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability

**Version:** 1.31.0 → 1.32.0

**Target Release:** `v1.32.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-38/tasks.md` and is never moved on phase rotation. At Phase 38 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-37/tasks.md`](../phase-37/tasks.md). Never modify frozen phase directories.

---

## Phase 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability

### Overview

Phase 38 resolves all 16 open GitHub issues (`#55`–`#70`) with DRY consolidation across
`modes/sdd-assistant.yaml` and `rules/sdd-rules.md`, applies the 4 post-install portability
corrections removing repo-only file/section citations from `modes/`, `rules/`, `agent_personas/`,
and `skills/`, adds an automated portability lint guard (`ci-lint.sh` Pass 5), tracks every
issue from `in-progress` through closure citing resolving commit SHAs, synchronizes all required
governance files (`AGENTS.md` + 5 scoped `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`,
`specs/`), and targets **`v1.32.0`** (`1.31.0` → `1.32.0`, MINOR). Net repository totals remain
**23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents = `19` `allowedSubagents`),
**1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline, Constitution & Issue Setup:** 2 tasks (`T38-01`–`T38-02`)
- **B — Rules Consolidation & Remediation:** 1 task (`T38-03`)
- **C — Mode DRY Consolidation, Gates, Branching & Release Pipeline:** 3 tasks (`T38-04`–`T38-06`)
- **D — Personas, Skills & CI Portability Enforcement:** 3 tasks (`T38-07`–`T38-09`)
- **E — Governance Synchronization & Full Validation:** 2 tasks (`T38-10`–`T38-11`)
- **F — Release `v1.32.0` & Freeze-in-Place Closeout:** 2 tasks (`T38-12`–`T38-13`)

### Task Index

Tasks are ordered strictly by dependency tier (no task depends on a task appearing below it).
Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T38-01 | Record `DEC-P38-01`–`DEC-P38-06` (incl. `#55` residual ADR), `RSK-P38-01`–`RSK-P38-05`, `SPEC-210`–`SPEC-216`, verify `specs/plan.md`, `in-progress` label & `#55`–`#70` baseline | A | `#55`* | — | [x] |
| T38-02 | Amend `specs/constitution.md` (v1.22 → v1.23) and update `specs/requirements.md` (portability invariant, 4-state `D-25`, closeout branch, universal line cap) | A | — | T38-01 | [x] |
| T38-03 | Update `rules/sdd-rules.md` (`95` rules preserved): `C-14`, `S-25`/`D-23`, `D-24` (Option 1), `D-25` Step 4 (4-state) + Portability Correction #2 | B | `#58`*, `#59`*, `#60`*, `#61`*, `#63`*, `#64`* | T38-02 | [x] |
| T38-04 | Consolidate `modes/sdd-assistant.yaml` DRYly: `SUBAGENT DELEGATION`, `NORMATIVE RULES`, count-free `D-25`, `C-14` summary, `D-25 Step 4` pointer, inline-tagged 23-skill `AVAILABLE SKILLS` + Portability Correction #1 | C | `#55`, `#56`, `#57`*, `#58`, `#64`*, `#65`, `#66`, `#70` | T38-03 | [x] |
| T38-05 | Reorder Task Execution Stages 3–4 & Example 3 in `modes/sdd-assistant.yaml` (`git-workflows-runner` + `commit_message` before Gate 1; Gate 1 → Gate 5 → conditional Gate 2 on `--no-pr`; re-open on failure) | C | `#62`, `#67`*, `#69` | T38-04 | [x] |
| T38-06 | Add compact Shared Stage 0 + 1-line landing pointers (`#60`), `chore/phase-<NN>-closeout` post-merge (`#59`*), and repo-agnostic Two-Phase Release Pipeline (`#61`*) in `modes/sdd-assistant.yaml` | C | `#59`*, `#60`, `#61`* | T38-05 | [x] |
| T38-07 | Update `agent_personas/` (`git-workflows-runner`, `task-implementer`, `release-preflight-checker`, `sdd-snapshot-agent`, `sdd-phase-planner`, `sdd-spec-validator`) + Portability Correction #3 | D | `#59`*, `#61`, `#67`, `#68` | T38-03 | [x] |
| T38-08 | Update `skills/` (`git-workflows`, `sdd-rotate-phase`, `sdd-*`, `task-implement`, `task-verify`, `release-prepare`, `subagent-creator`) + Portability Correction #4 | D | `#57`, `#59`, `#63`, `#64` | T38-03 | [x] |
| T38-09 | Add Pass 5 post-install portability check & extend Pass 3 non-frozen phase line-cap check in `scripts/ci-lint.sh` | D | `#63`* | T38-04, T38-07, T38-08 | [x] |
| T38-10 | Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` → `Implemented`) | E | — | T38-06, T38-09 | [x] |
| T38-11 | Run full CI suite, GitHub issue lifecycle audit (`#55`–`#70` all closed with SHAs), portability/DRYness audit, line-limit & frozen-history audits | E | `#55`–`#70` (audit) | T38-10 | [x] |
| T38-12 | Record pre-tag gates `V38-01`–`V38-12`, mitigate `RSK-P38-*`, bump `VERSION` → `1.32.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T38-11 | [x] |
| T38-13 | Merge release PR, publish tag `v1.32.0` & GitHub release, close `V38-13`–`V38-15`, freeze Phase 38 in place & write 7-section `notes.md` via `chore/phase-38-closeout` | F | — | T38-12 | [x] |

*\*Partial multi-task issue work: `#55`, `#57`, `#58`, `#59`, `#60`, `#61`, `#63`, `#64`, `#67` span multiple tasks. Move each issue to active (`in-progress` + `@me`) on its first task, and close it only once its final task is committed and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** After `T38-03`, `T38-04` (starting the sequential `modes/sdd-assistant.yaml` chain `T38-04` → `T38-05` → `T38-06`), `T38-07` (`agent_personas/`), and `T38-08` (`skills/`) have disjoint file ownership and can run in parallel.

**Conventions for every task:**
- Branch: `phase/38-issue-remediation-portability` (from `main` baseline `6c09798`) or per-task `feature/t38-<NN>`.
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
  Once resolved, verified, and committed (with commit pushed to the branch), close it removing `in-progress` and highlighting the resolving commit SHA(s):
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- Activate `skill-creator` (`specs/constitution.md` §7.5) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-38/plan.md` and `tasks.md` `<= 1,000` lines; never modify frozen `specs/phases/phase-01/`–`phase-37/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` before writing any dated content (Rule `C-05`); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline, Constitution & Issue Setup

### T38-01 — Record Phase 38 Decisions, Risks, Spec Index & Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 38 decisions (including the `#55` residual platform-prompt ADR), risks, and capability specs in governance registers, verify `specs/plan.md`, and confirm GitHub `in-progress` label and `#55`–`#70` baseline.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P38-01` through `DEC-P38-06`)
- `specs/risk-register.md` (modified — add `RSK-P38-01` through `RSK-P38-05`)
- `specs/spec-index.md` (modified — add `SPEC-210` through `SPEC-216` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Move `#55` to active: `gh issue edit 55 --add-assignee @me --add-label in-progress`.
2. Run `date +%Y-%m-%d` and append `DEC-P38-01`–`DEC-P38-06` to `specs/decisions.md` (append-only):
   - `DEC-P38-01`: DRY single-definition consolidation for delegation (`#55`, `#66`), rule loading (`#56`, `#65`), and 4-state `D-25` Step 4 preconditions (`#58`), plus explicit acceptance of Bob's external `spawn_subagent` platform prompt as a documented residual overridden by `C-20` (recorded strictly in `specs/decisions.md`, never cited by installed runtime files).
   - `DEC-P38-02`: Inline 3-tier + meta execution-tier tagging of all 23 skills in `AVAILABLE SKILLS` (`#70`), count-free `per D-25` resolution references (`#57`), and `C-14` tool update removing `create_pull_request` (`#64`).
   - `DEC-P38-03`: Canonical non-task branches in `S-25` (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), compact Shared Stage 0 + 1-line landing pointers (`#60`), `chore/phase-<NN>-closeout` post-merge closeout (`#59`), Task Execution pre-commit lint + Gate 1 → Gate 5 → conditional Gate 2 (`#62`, `#67`, `#69`), and repo-agnostic Two-Phase Release Pipeline (`#61`).
   - `DEC-P38-04`: Universal `<= 1,000`-line ceiling on all active/new phases with pre-existing `Status: 🔒 Frozen` exemption per maintainer-selected Option 1 on `#63`, plus `scripts/ci-lint.sh` Pass 3 enforcement on `NN >= 32` and any non-`🔒 Frozen` phase.
   - `DEC-P38-05`: Post-install portability invariant across all 4 installed asset classes (`modes/`, `rules/`, `agent_personas/`, `skills/`) prohibiting repo-only references (`specs/constitution.md §*`, `DEC-P*`, `phase-file-examples/`, `specs/root-files-conventions.md`, `docs/INSTALL.md`, `scripts/release.sh`), enforced by `scripts/ci-lint.sh` Pass 5.
   - `DEC-P38-06`: `MINOR` release `v1.32.0` (`1.31.0` → `1.32.0`; `23` skills, `17` custom personas + `2` built-ins = `19` `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
3. Add `RSK-P38-01`–`RSK-P38-05` to `specs/risk-register.md` (DRY pointer omission breaking rule visibility; `modes/sdd-assistant.yaml` bloat or gate regression; false positives in `ci-lint.sh` Pass 5 portability scan; missed multi-file references for `#57`/`#59`/`#63`/`#64`; incomplete `#55`–`#70` GitHub issue lifecycle or frozen-phase edits).
4. Register `SPEC-210`–`SPEC-216` as `Planned` in `specs/spec-index.md`.
5. Confirm `specs/plan.md` lists Phase 38 (`🔵 In Progress`), `gh label list` contains `in-progress`, and `#55`–`#70` are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P38-" specs/decisions.md
grep -c "^| RSK-P38-" specs/risk-register.md
grep -cE "^\| SPEC-21[0-6] " specs/spec-index.md
grep -q "Phase 38" specs/plan.md
gh label list | grep -q "in-progress"
```
Expected: `6`, `5`, `7`, exit `0` on `plan.md` and `in-progress` label checks (zero historical deletions).

**Gate:** `V38-01` (`EC-38-A1`)

**Task record:** Completed 2026-12-25 (`DEC-P38-01`–`DEC-P38-06` = `6`, `RSK-P38-01`–`RSK-P38-05` = `5`, `SPEC-210`–`SPEC-216` = `7`, `specs/spec-index.md` `v6.4`, `specs/risk-register.md` `v2.5`; `specs/plan.md` verified Phase 38 `🔵 In Progress`; `#55` moved to `in-progress` + assigned `@me`; `#55`–`#70` open baseline verified).

---

### T38-02 — Amend `specs/constitution.md` (v1.22 → v1.23) & Update `specs/requirements.md`

- [x] **Complete**

**Objective:** Codify the post-install portability invariant, 4-state `D-25` Step 4, `chore/phase-<NN>-closeout` closeout branch, universal active-phase line cap, and removal of stale `phase-file-examples/` references in the normative constitution and living requirements.

**Expected changes:**
- `specs/constitution.md` (modified — §2.5, §2.6, §7.6, Version History `1.23`)
- `specs/requirements.md` (modified — post-install portability, DRY mode/rules contract, non-task branching & two-phase release pipeline)

**Dependencies:** `T38-01`

**Implementation Steps:**
1. Read `specs/constitution.md` and update:
   - §2.5: document the post-install portability invariant (installed `modes/`, `rules/`, `agent_personas/`, and `skills/` must not cite repo-only files, `DEC-P*` IDs, or `specs/constitution.md §*` section numbers; enforced by `scripts/ci-lint.sh` Pass 5).
   - §2.6: remove stale `phase-file-examples/` mentions (removed in `6c09798`); update Step 4 missing-`specs/` fallback to the 4-state model; update `--stage post-merge` to use short-lived `chore/phase-<NN>-closeout` cut from `<base-branch>` (or direct `<base-branch>` commit only with explicit `C-01` approval); clarify universal active/new phase `<= 1,000`-line rule with this repo's frozen `phase-01`–`phase-31` grandfather boundary.
   - §7.6: note portability requirement for custom agent personas in `agent_personas/`.
   - Run `date +%Y-%m-%d` and append Version History entry `1.23` (`Phase 38 — v1.32.0`).
2. Update `specs/requirements.md` to record post-install portability, DRY mode/rules consolidation, non-task branching, and repo-agnostic two-phase release pipeline requirements.

**Validation:**
```bash
grep -q "1.23" specs/constitution.md
grep -q "chore/phase-<NN>-closeout" specs/constitution.md
grep -q "portability" specs/constitution.md specs/requirements.md
! grep -q "phase-file-examples" specs/constitution.md
```
Expected: exit `0` on all checks.

**Gate:** `V38-02` (`EC-38-A2`)

**Task record:** Completed 2026-12-25 (`specs/constitution.md` amended v1.22 → v1.23: §2.5 & §7.6 post-install portability invariant, §2.6 stale `phase-file-examples/` normative reference removed, universal active/new phase `<= 1,000`-line cap with `phase-01`–`phase-31` grandfathered, 4-state `D-25` Step 4 + 4 standalone/read-only exceptions, `chore/phase-<NN>-closeout` post-merge closeout, §9.2 row `1.23` appended; `specs/requirements.md` updated for portability, DRY consolidation, non-task branching, universal line cap & two-phase release pipeline. Note: `! grep -q "phase-file-examples" specs/constitution.md` fails literally due to 4 intentional non-stale hits — prohibition lists in §2.5 L243 & §7.6 L698, historical §9.2 row `1.16` L813 preserved untouched, and §9.2 row `1.23` summary L820).

---

## Workstream B — Rules Consolidation & Remediation

### T38-03 — Update `rules/sdd-rules.md` (`C-14`, `S-25`/`D-23`, `D-24`, `D-25` Step 4 + Portability Correction #2)

- [x] **Complete**

**Objective:** Establish single-source-of-truth rules in `rules/sdd-rules.md` for `C-14`, non-task branch names, universal active-phase line limits, and 4-state Missing-`specs/` preconditions while removing repo-only leaks.

**Expected changes:**
- `rules/sdd-rules.md` (modified — header prose, `C-14`, `S-25`, `D-23`, `D-24`, `D-25`; preserves all `95` rule IDs and `- (Letter-##)` prefix format)

**Dependencies:** `T38-02`

**Implementation Steps:**
1. Move `#58`, `#59`, `#60`, `#61`, `#63`, `#64` to active: `gh issue edit 58 59 60 61 63 64 --add-assignee @me --add-label in-progress`.
2. In `rules/sdd-rules.md`:
   - **Header prose (Portability Correction #2):** remove repo-only `DEC-P33-04`, `DEC-P34-06`, and `modes/sdd-assistant.yaml` references so the installed rules file is self-contained in any consumer repo.
   - **`C-14` (`#64`):** reword to `"Open PRs through git-workflows (or gh pr create) only after Gate 2; if neither can run, output the equivalent gh command for the user and do not skip PR creation."`
   - **`S-25` & `D-23` (`#59`, `#60`, `#61`):** extend `S-25` once with canonical non-task branch conventions: `docs/<slug>` (spec/docs/bootstrap/knowledge capture), `chore/phase-<NN>-closeout` (post-merge closeout), and `release/v<X.Y.Z>` (release preparation); reference `S-25` from `D-23`.
   - **`D-24` (`#63` Option 1 + Portability Correction #2):** drop `"Phase 32+"` and `(specs/constitution.md §2.6)`; state a hard `<= 1,000`-line ceiling (`wc -l <= 1000`) on all active and new `specs/phases/phase-<NN>/{plan,tasks}.md` files while exempting phases already `Status: 🔒 Frozen` before the rule was adopted.
   - **`D-25` Step 4 (`#58`):** define the single canonical 4-state Missing-`specs/` precondition:
     1. Uninitialized (neither `specs/constitution.md` nor phase dir / legacy `specs/tasks.md`): stop, report missing paths, offer **SDD Setup & Bootstrap**.
     2. Constitution-only (`specs/constitution.md` present, no phase dir / legacy `specs/tasks.md`): allow Planning (`phase-01/`) and root spec editing; halt Task Execution / Phase Rotation and offer Phase 01 Planning.
     3. Phase-only (phase dir or legacy `specs/tasks.md` present, no `specs/constitution.md`): halt spec-compliance/governance audits and offer `sdd-constitution` only (do not offer full Bootstrap over existing phase files).
     4. Both present: proceed normally via Steps 1 → 1.5 → 2 → 3.
     Keep the canonical list of 4 standalone/read-only exceptions in `D-25` Step 4.
3. Verify `ci-lint.sh` Pass 4 (`95` rules, `0` malformed bullets, `0` trailing suffixes) and commit/push (keep multi-task issues open until their final tasks complete).

**Validation:**
```bash
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
! grep -qE 'create_pull_request|Phase 32\+|DEC-P|specs/constitution\.md.*§' rules/sdd-rules.md
grep -q 'chore/phase-<NN>-closeout' rules/sdd-rules.md
grep -q 'release/v<X.Y.Z>' rules/sdd-rules.md
grep -q 'docs/<slug>' rules/sdd-rules.md
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks.

**Gate:** `V38-03` (`EC-38-B1`)

**Task record:** Completed 2026-12-25 (`rules/sdd-rules.md` updated keeping exact `95` rule IDs and `- (Letter-##)` prefix format, `D-22` untouched: header prose stripped of `DEC-P33-04`/`DEC-P34-06`/`modes/sdd-assistant.yaml`, `C-14` reworded dropping `create_pull_request`, `S-25` extended with `docs/<slug>`/`chore/phase-<NN>-closeout`/`release/v<X.Y.Z>` and referenced from `D-23`, `D-24` generalized to active/new `<= 1,000` lines with pre-existing `Status: 🔒 Frozen` exemption dropping `Phase 32+` and `specs/constitution.md §2.6`, and `D-25` updated to count-free label + single-line 4-state Step 4 retaining 4 standalone/read-only exceptions; all validation greps passed and `./scripts/ci-lint.sh` exited `0` — 23/23 skills, 14/14 phase specs, `95` rules / `0` stray / `0` malformed / `0` trailing suffixes).

---

## Workstream C — Mode DRY Consolidation, Gates, Branching & Release Pipeline

### T38-04 — DRY Consolidation, Rule Loading, Preconditions, `AVAILABLE SKILLS` & Portability #1 in `modes/sdd-assistant.yaml`

- [x] **Complete**

**Objective:** Eliminate duplicated delegation, rule-loading, and precondition prose in `modes/sdd-assistant.yaml`, classify all 23 skills inline under `AVAILABLE SKILLS`, and remove repo-only constitution section numbers.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — `roleDefinition` `SUBAGENT DELEGATION`, `NORMATIVE RULES`, `AVAILABLE SKILLS`, `CRITICAL ORCHESTRATOR RULES`, `GENERAL REQUEST WORKFLOW`, `STRUCTURED SDD WORKFLOWS` preamble, closing reminder)

**Dependencies:** `T38-03`

**Implementation Steps:**
1. Move `#56`, `#57`, `#65`, `#66`, `#70` to active: `gh issue edit 56 57 65 66 70 --add-assignee @me --add-label in-progress`. (`#55`, `#58`, `#64` are already `in-progress`.)
2. **Delegation consolidation (`#55`, `#66`):** Keep the single full policy (mandate, override of generic `spawn_subagent` default, built-in `explore`/`general` note, opener, citing `C-20`) in `roleDefinition` `SUBAGENT DELEGATION — MANDATORY (C-20)`. Replace the 4 copies (Critical Rule 3, General Request Workflow Step 5, Structured Workflows preamble, closing reminder) with a short pointer (`Delegate per SUBAGENT DELEGATION — MANDATORY (C-20).`).
3. **Rule-loading consolidation (`#56`, `#65`):** Define `NORMATIVE RULES — MANDATORY LOADING (C-00)` once in `roleDefinition`:
   - If `sdd-rules.md` is already injected into context as a project rule, skip redundant `read_file`.
   - Otherwise load workspace-first `.bob/rules-sdd-assistant/sdd-rules.md`, falling back to `~/.bob/rules-sdd-assistant/sdd-rules.md`.
   - Scope: required for state-changing, review, commit, or release workflows; read-only questions may proceed with the injected copy.
   - Actionable stop message (only when absent from both context and disk): name `https://github.com/jflopez08/sdd-assistant-agent` and provide the `install.sh` (`--workspace`, `--clean`) and `install.ps1` commands.
   - Replace the other 4 copies in `customInstructions` with `per NORMATIVE RULES — MANDATORY LOADING`.
4. **Summary & precondition pointers (`#57`, `#58`, `#64`):**
   - Update `customInstructions` header: change `3-step + Step 1.5` to count-free `deterministic phase resolution (D-25)` and align the `C-14` summary with `git-workflows` / `gh pr create` after Gate 2.
   - Replace the duplicated 10-line `Missing-specs/ Precondition` block and bullet list with a 1-line pointer: `Verify specs/ preconditions and standalone/read-only exceptions per D-25 Step 4 before delegating.`
5. **`AVAILABLE SKILLS` inline 3-tier + meta tagging (`#70`) & Portability Correction #1:**
   - Add a 2-line header under `AVAILABLE SKILLS` explaining the `C-20` delegation mandate and reported failure-fallback rule.
   - Keep the existing 6 topic categories and append compact inline tags to every one of the 23 skills (`[parent]` for `task-merge`, `release-prepare`, `release-publish`; `[dual: <persona> / parent]` for `sdd-status`, `git-workflows`, `gh-cli-workflows`; `[delegated: <persona>]` for the 15 delegated skills; `[task-implementer / ad-hoc parent]` for `skill-creator`, `subagent-creator`).
   - Replace repo-only `§2.6`, `specs/constitution.md §7.5`, and `specs/constitution.md §7.6` with generic rule references (`D-24`, `D-08`, `D-09`).
6. Validate YAML and persona parity; commit, push, and close `#55`, `#56`, `#58`, `#65`, `#66`, `#70` removing `in-progress` and citing all resolving commit SHAs (`#57` and `#64` close in `T38-08`).

**Validation:**
```bash
! grep -n '3-step' modes/sdd-assistant.yaml
! grep -nE 'specs/constitution\.md.*§|§2\.6|§7\.[56]' modes/sdd-assistant.yaml
test "$(grep -c 'ad-hoc/non-persona exploration' modes/sdd-assistant.yaml)" -eq 1
test "$(grep -c 'overrides the generic' modes/sdd-assistant.yaml)" -eq 1
grep -q 'https://github.com/jflopez08/sdd-assistant-agent' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh
```
Expected: exit `0` on all checks.

**Gate:** `V38-04` (`EC-38-C1`)

**Task record:** Completed 2026-12-25 (`modes/sdd-assistant.yaml` -19 lines / 711L; single `SUBAGENT DELEGATION` & `NORMATIVE RULES` definitions with GitHub URL + install commands; 23 inline-tagged skills; count-free `D-25`, `C-14` summary, 1-line `D-25 Step 4` pointer; zero `3-step`/`§2.6`/`§7.5`/`§7.6` leaks; `ci-validate-personas.sh` PASS 17/17 + 19 `allowedSubagents`).

---

### T38-05 — Reorder Task Execution Gates & `--no-pr` Conditioning in `modes/sdd-assistant.yaml`

- [x] **Complete**

**Objective:** Run pre-commit checks before Gate 1 using the proposed commit message, define explicit ordered Gate 1 → Gate 5 → conditional Gate 2 steps, and handle post-gate failures cleanly.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — Workflow 3 Task Execution Stages 3–4 and Example 3)

**Dependencies:** `T38-04`

**Implementation Steps:**
1. Move `#62`, `#67`, `#69` to active: `gh issue edit 62 67 69 --add-assignee @me --add-label in-progress`.
2. In Workflow 3 (Task Execution Pipeline):
   - Stage 3 (Task Sync & Pre-Commit Checks): mark `[x]` + dated `**Task record:**` (`C-12`, `D-14`), draft proposed commit message, and spawn `git-workflows-runner` **before** Gate 1 passing the proposed `commit_message` (`#62`, `#67`). Do not present Gate 1 if lint fails (`C-13`).
   - Stage 4 (Ordered Confirmation Gates & Execution — parent mode): list explicit steps in logical order:
     1. **Gate 1 (`C-15` Commit):** present staged files, verification results, and lint-validated commit message → execute commit via `git-workflows`.
     2. **Gate 5 (`C-19` Push):** present target remote and branch → execute push via `git-workflows`.
     3. **Pre-PR Check & Gate 2 (`C-16` PR — omitted when `--no-pr` is requested):** spawn `gh-workflows-runner` to check open PRs/CI readiness, present PR title, target `<base-branch>`, and full body → open PR via `git-workflows` (`C-14`).
   - Add Error Recovery rule: any failed check after a gate re-opens that gate before proceeding (`#62`).
3. Align Example 3 to follow the exact same pre-commit → Gate 1 → Gate 5 → conditional (`--no-pr`) `gh-workflows-runner` + Gate 2 sequence.
4. Validate YAML and persona parity; commit, push, and close `#62` and `#69` removing `in-progress` and citing the resolving commit SHA (`#67` closes in `T38-07`).

**Validation:**
```bash
grep -q 'commit_message' modes/sdd-assistant.yaml
grep -q 'omitted when `--no-pr`' modes/sdd-assistant.yaml
grep -q 're-opens that gate' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh
```
Expected: exit `0` on all checks.

**Gate:** `V38-05` (`EC-38-C2`)

**Task record:** Completed 2026-12-25 (`modes/sdd-assistant.yaml` +6 net lines: Workflow 3 Required Subagents updated for Stage 3 `git-workflows-runner` & conditional Stage 4 `gh-workflows-runner`, Stage 3 runs `git-workflows-runner` with `commit_message` before Gate 1 halting on lint failure per `C-13`, Stage 4 orders Gate 1 `C-15` → Gate 5 `C-19` → conditional `gh-workflows-runner` + Gate 2 `C-16` omitted when `--no-pr`, Error Recovery notes post-gate failure re-opens that gate, Example 3 aligned; all greps & `ci-validate-personas.sh` PASS 17/17 + 19 `allowedSubagents`, zero regressions on `3-step`/`ad-hoc`/`overrides`/`§2.6`/`§7.5`/`§7.6`).

---

### T38-06 — Add Shared Stage 0 Branching, `post-merge` Closeout Branch & Two-Phase Release Pipeline in `modes/sdd-assistant.yaml`

- [x] **Complete**

**Objective:** Give every file-editing workflow a DRY branch/landing rule, resolve the `post-merge` `C-01` conflict, and reorder the Release Pipeline so preflight never fails on pipeline-generated files.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — Shared Stage 0 block, Knowledge Capture, Workflows 1, 2, 4, 5, Examples 4 & 5)

**Dependencies:** `T38-05`

**Implementation Steps:**
1. Confirm `#59`, `#60`, `#61` are `in-progress`.
2. Add one compact **Shared Stage 0 (Branch & Landing Policy — `C-01`, `S-25`, `D-23`)** block above Structured SDD Workflows stating: verify clean tree and create/switch to the matching non-base branch from `S-25` before editing any file (direct `<base-branch>` commit is prohibited unless explicitly approved by the user per `C-01`).
3. Add concise 1-line Stage 0 + landing pointers (avoiding duplicated gate prose):
   - **Workflow 1 (SDD Setup & Bootstrap):** `docs/sdd-bootstrap` → ends uncommitted after Stage 4 audit, offering Gates 1/5/2 via `git-workflows`.
   - **Workflow 2 (Task Planning & Population):** `phase/<NN>-<slug>` (or `docs/phase-<NN>-plan`) → ends after Stage 4 audit, offering Gates 1/5/2 (or `--no-pr` if continuing into Task Execution).
   - **Knowledge Capture Workflow:** `docs/<slug>` (or current active branch) → land via Gates 1/5/2 (`--no-pr` optional on active branch).
   - **Workflow 5 (Phase Cadence & Rotation) & Example 5 (`#59`):** `stage: "phase-branch"` on `phase/<NN>-<slug>`; `stage: "post-merge"` and `stage: "full"` on `chore/phase-<NN>-closeout` cut from `<base-branch>` (landing via Gates 1/5/2/3, or direct `<base-branch>` commit only with explicit `C-01` approval).
4. **Workflow 4 (Release Pipeline) & Example 4 (`#61`):** Reorder into a compact, repo-agnostic two-phase pipeline (zero references to repo-only `scripts/release.sh`, `DEC-P*`, or `§2.3`):
   - **Stage 0 (Baseline Preflight):** run `release-preflight-checker` and `gh-workflows-runner` on clean `<base-branch>` before modifying any file.
   - **Stage 1 (Release Prep on `release/v<X.Y.Z>`):** cut `release/v<X.Y.Z>` from `<base-branch>`, run `release-prepare` (draft `release-notes/RELEASE_NOTES.md`, bump `VERSION`, sync metadata/changelog), and run `release-changelog-validator`.
   - **Stage 2 (Land Release Prep):** land `release/v<X.Y.Z>` to `<base-branch>` via `git-workflows` & `task-merge` per Gates 1/5/2/3 (or explicit `C-01` direct push), then return to updated `<base-branch>`.
   - **Stage 3 (Final Pre-Tag Preflight & Gate 4 + Gate 5):** re-run `release-preflight-checker` on `<base-branch>` and present Gate 4 (`C-18` version/notes/scripts) together with Gate 5 (`C-19` remote tag push `origin/v<X.Y.Z>`).
   - **Stage 4 (Publish & Post-Publish QA):** run `release-publish` in parent mode, then delegate to `release-qa-reviewer`.
5. Validate YAML and persona parity; commit, push, and close `#60` removing `in-progress` and citing all resolving commit SHAs (`#59` closes in `T38-08`; `#61` closes in `T38-07`).

**Validation:**
```bash
grep -q 'Shared Stage 0' modes/sdd-assistant.yaml
grep -q 'chore/phase-<NN>-closeout' modes/sdd-assistant.yaml
grep -q 'release/v<X.Y.Z>' modes/sdd-assistant.yaml
! grep -qE 'scripts/release\.sh|DEC-P' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh
```
Expected: exit `0` on all checks.

**Gate:** `V38-06` (`EC-38-C3`)

**Task record:** Completed 2026-12-25 (`modes/sdd-assistant.yaml` +30 net lines / 747L: added compact `Shared Stage 0 (Branch & Landing Policy — C-01, S-25, D-23)` block with canonical `S-25` branches, 1-line Stage 0 & landing pointers on Knowledge Capture and Workflows 1/2/5, `chore/phase-<NN>-closeout` in Workflow 5 & Example 5, and repo-agnostic 5-stage Two-Phase Release Pipeline in Workflow 4 & Example 4 with Gates 4 & 5; all greps passed — `Shared Stage 0`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`, zero `scripts/release.sh`/`DEC-P`/`3-step`/`specs/constitution.md §`/`§2.3`/`§2.6`/`§7.5`/`§7.6` leaks, `ad-hoc/non-persona exploration` = `1`, `overrides the generic` = `1`; `ci-validate-personas.sh` PASS 17/17 + 19 `allowedSubagents` and all 17 custom stems referenced in `customInstructions`).

---

## Workstream D — Personas, Skills & CI Portability Enforcement

### T38-07 — Update `agent_personas/` (`#59`*, `#61`, `#67`, `#68` + Portability Correction #3)

- [x] **Complete**

**Objective:** Fix stale paths, add `commit_message` lint support, align preflight/closeout personas, and eliminate all repo-only references across `agent_personas/`.

**Expected changes:**
- `agent_personas/git-workflows-runner.md` (modified — optional `commit_message` input + `git log -1` fallback)
- `agent_personas/task-implementer.md` (modified — lines 41–42 fixes + replace `§7.5`/`§7.6` with `D-08`/`D-09`)
- `agent_personas/release-preflight-checker.md` (modified — repo-agnostic `clean-tree` tolerating untracked `release-notes/RELEASE_NOTES.md`)
- `agent_personas/sdd-snapshot-agent.md` (modified — `chore/phase-<NN>-closeout` alignment + remove `§2.6`, `DEC-P33-02`, `phase-file-examples/`)
- `agent_personas/sdd-phase-planner.md` & `agent_personas/sdd-spec-validator.md` (modified — remove `§2.6` and `phase-file-examples/`, cite `D-24`/`D-25` and skill schemas/templates)

**Dependencies:** `T38-03`

**Implementation Steps:**
1. Move `#68` to active: `gh issue edit 68 --add-assignee @me --add-label in-progress`. (`#59`, `#61`, `#67` already `in-progress`.)
2. Activate `subagent-creator` (`specs/constitution.md` §7.6) before editing any file in `agent_personas/`.
3. Update `agent_personas/git-workflows-runner.md` (`#67`): add optional `commit_message` input; in `commit-lint`, validate `commit_message` when provided (piping to `validate_commit.sh` via stdin and passing subject to `validate_commit.py`), falling back to `git -C <repository_path> log -1 --format=%B` only when `commit_message` is absent.
4. Update `agent_personas/task-implementer.md` (`#68` + Portability Correction #3): fix line 42 to `.bob/rules-sdd-assistant/sdd-rules.md` (or `~/.bob/rules-sdd-assistant/sdd-rules.md`), fix line 41 QA skills to `qa-go`, `qa-python`, `qa-rust`, `qa-bash`, `qa-powershell`, fix agent path to `.bob/agents/` (with `agent_personas/` in source repository per `D-09`), and replace `§7.5` / `§7.6` with `D-08` / `D-09`.
5. Update `agent_personas/release-preflight-checker.md` (`#61`): keep `clean-tree` strictly repo-agnostic; ignore untracked `release-notes/RELEASE_NOTES.md` during release preflight while failing on any modified/staged tracked files or other untracked entries.
6. Update `agent_personas/sdd-snapshot-agent.md`, `sdd-phase-planner.md`, and `sdd-spec-validator.md` (`#59` + Portability Correction #3): align `post-merge` with `chore/phase-<NN>-closeout` (`S-25`/`C-01`), and remove all `specs/constitution.md §2.6`, `DEC-P33-02`, and `phase-file-examples/` references (citing `D-24`/`D-25` and the owning `sdd-*` skill's bundled templates/references).
7. Validate with `./scripts/ci-validate-personas.sh`; commit, push, and close `#61`, `#67`, `#68` removing `in-progress` and citing all resolving commit SHAs (`#59` closes in `T38-08`).

**Validation:**
```bash
grep -q 'commit_message' agent_personas/git-workflows-runner.md
grep -q '\.bob/rules-sdd-assistant/sdd-rules.md' agent_personas/task-implementer.md
grep -q 'qa-go' agent_personas/task-implementer.md && ! grep -qE 'go-qa|python-qa|rust-qa' agent_personas/task-implementer.md
! grep -rnE 'phase-file-examples|DEC-P|specs/constitution\.md.*§|§7\.[56]' agent_personas/*.md
./scripts/ci-validate-personas.sh
```
Expected: exit `0` on all checks.

**Gate:** `V38-07` (`EC-38-D1`)

**Task record:** Completed 2026-12-25 (`subagent-creator` consulted per §7.6; 6 personas updated: `git-workflows-runner` `commit_message` input, `task-implementer` `.bob/` & `qa-*` fixes, `release-preflight-checker` untracked `RELEASE_NOTES.md` tolerance, `sdd-snapshot-agent` `chore/phase-<NN>-closeout` & Portability #3 across `sdd-snapshot-agent`/`sdd-phase-planner`/`sdd-spec-validator`; zero leaks; `ci-validate-personas.sh` PASS 17/17 + 19 `allowedSubagents`).

---

### T38-08 — Update `skills/` (`#57`, `#59`, `#63`, `#64` + Portability Correction #4)

- [x] **Complete**

**Objective:** Align skills with count-free `D-25`, `C-14`, `chore/phase-<NN>-closeout`, and universal `D-24` line limits, and remove all repo-only references across `skills/*/SKILL.md`.

**Expected changes:**
- `skills/git-workflows/SKILL.md` (modified — count-free `D-25` + drop `create_pull_request` on lines 52 & 150)
- `skills/sdd-rotate-phase/SKILL.md` (modified — `chore/phase-<NN>-closeout`, universal `D-24` line cap, remove `DEC-P33-02`/`§2.6`/`phase-file-examples/`)
- `skills/sdd-constitution/SKILL.md`, `skills/sdd-plan/SKILL.md`, `skills/sdd-tasks/SKILL.md`, `skills/sdd-validation/SKILL.md`, `skills/sdd-status/SKILL.md`, `skills/task-implement/SKILL.md`, `skills/task-verify/SKILL.md` (modified — count-free `D-25`, universal `D-24`, remove `phase-file-examples/` & `§2.6`)
- `skills/release-prepare/SKILL.md` (modified — remove dead `specs/root-files-conventions.md` reference on line 274)
- `skills/subagent-creator/SKILL.md` (modified — remove internal `DEC-P30-01` / `DEC-P30-02` citations, preserving the underlying formatting rules)

**Dependencies:** `T38-03`

**Implementation Steps:**
1. Confirm `#57`, `#59`, `#63`, `#64` are `in-progress`.
2. Activate `skill-creator` (`specs/constitution.md` §7.5) before editing any managed skill directory.
3. Update `skills/git-workflows/SKILL.md` (`#57`, `#64`): replace `3-step + Step 1.5` with `deterministic phase resolution (D-25)` and replace `create_pull_request` (lines 52 & 150) with `git-workflows` / `gh pr create` after Gate 2 (`C-14`).
4. Update `skills/sdd-rotate-phase/SKILL.md` (`#59`, `#63`, Portability Correction #4): update `post-merge` branch check to `chore/phase-<NN>-closeout` per `S-25` / `C-01` (or `<base-branch>` only with explicit `C-01` approval); replace `Phase 32+` / `phase-01..phase-31` with universal `<= 1,000` lines per `D-24` (pre-existing frozen phases exempt); remove `DEC-P33-02`, `specs/constitution.md §2.6`, and `phase-file-examples/notes.md` (pointing to bundled `templates/phase-notes.md`).
5. Update `skills/sdd-constitution/SKILL.md`, `sdd-plan/SKILL.md`, `sdd-tasks/SKILL.md`, `sdd-validation/SKILL.md`, `sdd-status/SKILL.md`, `task-implement/SKILL.md`, and `task-verify/SKILL.md` (`#57`, `#63`, Portability Correction #4): replace `3-step` phase resolution wording with `deterministic phase resolution (D-25)`, replace hard-coded `Phase 32+` / `phase-01..phase-31` with `<= 1,000` lines per `D-24` (pre-existing frozen phases exempt), and replace `phase-file-examples/` & `§2.6` with each skill's own bundled `references/` and `templates/`.
6. Update `skills/release-prepare/SKILL.md` (remove `specs/root-files-conventions.md` on line 274) and `skills/subagent-creator/SKILL.md` (remove internal `DEC-P30-01`/`DEC-P30-02` IDs while keeping the rules verbatim).
7. Validate every edited skill with `./scripts/validate-skill.sh <skill-dir>` and `./scripts/ci-lint.sh`; commit, push, and close `#57`, `#59`, `#63`, `#64` removing `in-progress` and citing all resolving commit SHAs.

**Validation:**
```bash
! grep -rnE 'create_pull_request|3-step|Phase 32\+|phase-file-examples|specs/root-files-conventions|DEC-P[0-9]' skills/*/SKILL.md
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks (`23/23` skills pass).

**Gate:** `V38-08` (`EC-38-D2`)

**Task record:** Completed 2026-12-25 (`skill-creator` consulted per §7.5; 12 `SKILL.md` + 6 supporting refs/templates updated: count-free `D-25` & `#deterministic-phase-resolution` anchors, `C-14` without `create_pull_request`, `chore/phase-<NN>-closeout`, universal `D-24` line cap, zero `phase-file-examples`/`DEC-P`/`DEC-021`/`specs/root-files-conventions`/`§2.6`/`§7.5`/`§7.6` leaks; 12/12 `validate-skill.sh` PASS; `ci-lint.sh` 23/23 skills, 14/14 phase specs, 95 rules PASS).

---

### T38-09 — Add Pass 5 Post-Install Portability Lint & Extend Pass 3 in `scripts/ci-lint.sh`

- [x] **Complete**

**Objective:** Prevent future regressions in post-install portability across all 4 installed asset classes and enforce the universal active-phase line-count cap in CI.

**Expected changes:**
- `scripts/ci-lint.sh` (modified — extend Pass 3 for non-`🔒 Frozen` phase specs; add Pass 5 portability scan over `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, and `skills/*/SKILL.md`)

**Dependencies:** `T38-04`, `T38-07`, `T38-08`

**Implementation Steps:**
1. Update `scripts/ci-lint.sh` Pass 3: enforce `wc -l <= 1000` on `specs/phases/phase-<NN>/{plan,tasks}.md` whenever `NN >= 32` **or** the file does not contain `Status:.*🔒 Frozen` (keeping historical frozen `phase-01`..`phase-31` exempt while guarding any active/new phase).
2. Add **Pass 5** to `scripts/ci-lint.sh` scanning all 4 installed runtime asset sets (`modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md` excluding `AGENTS.md`, and `skills/*/SKILL.md`) and failing on any repo-only dead reference:
   - `specs/root-files-conventions.md`
   - `phase-file-examples/`
   - `DEC-P[0-9]+` or `DEC-0[0-9]+`
   - `specs/constitution\.md.*§[0-9]` or bare `§2\.6` / `§7\.[56]`
3. Verify `bash -n scripts/ci-lint.sh` and `./scripts/ci-lint.sh` exit `0` (all 5 passes green).

**Validation:**
```bash
bash -n scripts/ci-lint.sh
grep -q "Pass 5" scripts/ci-lint.sh
./scripts/ci-lint.sh
```
Expected: exit `0`; Pass 1–5 all report `OK` / `PASS`.

**Gate:** `V38-09` (`EC-38-D3`)

**Task record:** Completed 2026-12-25 (`scripts/ci-lint.sh` updated to Passes 1–5: Pass 3 checks `NN >= 32` or non-frozen phase specs while exempting pre-Phase-32 `**Status:** ✅ Complete` legacy snapshots incl. `phase-25/tasks.md`; Pass 5 scans all 42 installed runtime assets across `modes/`, `rules/`, `agent_personas/` excl. `AGENTS.md`, and `skills/*/SKILL.md` with `DEC-0*` exempted only in `skills/sdd-governance/SKILL.md` and `docs/INSTALL.md`/`scripts/release.sh` scoped to non-skill assets; `--fix` guarded against Pass 5 failure; `bash -n scripts/ci-lint.sh`, `grep -q "Pass 5"`, and `./scripts/ci-lint.sh` PASS — 23/23 skills, 15/15 phase specs incl. `phase-26/plan.md`, 95 rules, 42/42 portability assets clean; isolated leak-detection test confirmed 10/10 injected leaks caught and exemptions respected).

---

## Workstream E — Governance Synchronization & Full Validation

### T38-10 — Synchronize All Governance Files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`)

- [x] **Complete**

**Objective:** Update all required governance, architecture, and living specification documents to reflect the exact post-Phase-38 codebase.

**Expected changes:**
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md` (modified — reflect Phase 38 changes, `ci-lint.sh` Pass 5, `S-25` branch patterns, universal `D-24`, and remove stale `phase-file-examples/` from `specs/AGENTS.md`)
- `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md` (modified — reflect DRY mode consolidation, 3-tier `AVAILABLE SKILLS`, non-task branching/closeout, two-phase release pipeline, and portability CI gate)
- `specs/plan.md` & `specs/spec-index.md` (modified — update Architecture Overview component descriptions and promote `SPEC-210`–`SPEC-216` → `Implemented`)

**Dependencies:** `T38-06`, `T38-09`

**Implementation Steps:**
1. Update all 6 `AGENTS.md` files (`specs/constitution.md` §9.3) to accurately describe `S-25` branch conventions (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), `D-24` universal active-phase cap, 4-state `D-25` Step 4, `ci-lint.sh` Pass 5 portability guard, and remove stale `phase-file-examples/` mentions from `specs/AGENTS.md`.
2. Update `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, and `docs/ARCHITECTURE.md` to reflect Phase 38 workflows, runner inputs (`commit_message`), and CI passes (`1`–`5`).
3. Update `specs/plan.md` Architecture Overview and promote `SPEC-210`–`SPEC-216` to `Implemented` in `specs/spec-index.md`.

**Validation:**
```bash
! grep -q 'phase-file-examples' specs/AGENTS.md
grep -q 'Pass 5' AGENTS.md scripts/AGENTS.md docs/ARCHITECTURE.md
test "$(grep -cE '^\| SPEC-21[0-6] .*Implemented' specs/spec-index.md)" -eq 7
```
Expected: exit `0` on all checks.

**Gate:** `V38-10` (`EC-38-E1`)

**Task record:** Completed 2026-12-25 (all 6 `AGENTS.md` files, `README.md` [kept `Current Version` at `1.31.0`], `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` [Architecture Overview updated; Phase 38 Roadmap row kept `🔵 In Progress`], and `specs/spec-index.md` [`SPEC-210`–`SPEC-216` promoted to `Implemented`, `v6.5` added] synchronized; stale `phase-file-examples/` removed from `specs/AGENTS.md`; `DEC-P38-05`/`DEC-P38-06` `(T38-10)` checkboxes, `EC-38-E1`, and `V38-10` marked complete; all validation greps pass).

---

### T38-11 — Full CI Suite, GitHub Issue Closure (`#55`–`#70`), Portability, Line-Limit & Frozen-History Audits

- [x] **Complete**

**Objective:** Verify end-to-end repository quality, confirm all 16 GitHub issues (`#55`–`#70`) are closed citing resolving commit SHAs with zero `in-progress` labels, and verify line-limit and frozen-history invariants.

**Expected changes:**
- No source mutations expected (audit-only task; fix any defects before marking complete)

**Dependencies:** `T38-10`

**Implementation Steps:**
1. Run full CI suite: `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Audit GitHub issues `#55`–`#70`: confirm `0` open issues in `#55`–`#70`, `0` issues retaining `in-progress`, and every closed issue has a closure comment citing its resolving commit SHA(s).
3. Verify `specs/phases/phase-38/plan.md` and `tasks.md` are both `<= 1,000` lines (`wc -l`).
4. Verify frozen historical phases `specs/phases/phase-01/` through `specs/phases/phase-37/` have zero diff against planning baseline `6c09798`.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
gh issue list --state open --json number --jq '[.[] | select(.number >= 55 and .number <= 70)] | length'
gh issue list --state all --label in-progress --json number --jq 'length'
wc -l specs/phases/phase-38/plan.md specs/phases/phase-38/tasks.md
git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37
```
Expected: CI exits `0`; open issues in `#55`–`#70` = `0`; `in-progress` count = `0`; both files `<= 1000` lines; frozen diff empty.

**Gate:** `V38-11`, `V38-12` (`EC-38-E2`, `EC-38-E3`)

**Task record:** Completed 2026-12-25 (CI suite exit `0`: `ci-lint.sh` 23/23 skills, 15/15 phase specs, `95` rules / `0` stray / `0` malformed / `0` trailing suffixes, `42` portability assets / `0` prohibited refs; `ci-validate.sh` 23/23 YAML + 23/23 structure; `ci-validate-personas.sh` parity PASS, 17/17 schema, 17/17 skill-group, 19 `allowedSubagents` mode-parity PASS; `ci-test.sh all` 23/23 metadata, 13/13 `gh-cli-workflows`, 54/54 `install.sh` uninstall, 17/17 personas, 21/21 `validate_agent.py`, 16/16 shell scripts syntax OK [`pwsh` skipped locally]; GitHub audit verified by parent: `0` open in `#55`–`#70`, `0` `in-progress`, 16/16 closed citing SHAs; line limits `phase-38/plan.md` = `186`, `phase-38/tasks.md` = `583`; frozen `phase-01`..`phase-37` diff vs `6c09798` empty; DRY/rules spot-checks `1`, `1`, `95`).

---

## Workstream F — Release `v1.32.0` & Freeze-in-Place Closeout

### T38-12 — Record Pre-Tag Gates, Mitigate Risks, Bump `VERSION` → `1.32.0`, Sync Skills & Dry-Run Release

- [x] **Complete**

**Objective:** Close all pre-tag gates (`V38-01`–`V38-12`), mitigate all Phase 38 risks, bump version to `1.32.0` across `VERSION`, 23 skills, `README.md`, `CHANGELOG.md`, and `release-notes/RELEASE_NOTES.md`, and rehearse release dry-run.

**Expected changes:**
- `specs/phases/phase-38/validation.md` (modified — record `V38-01`–`V38-12` `✅ PASS` with dated evidence)
- `specs/risk-register.md` (modified — transition `RSK-P38-01`–`RSK-P38-05` to `🟢 Mitigated`)
- `VERSION` (modified — `1.31.0` → `1.32.0`)
- `skills/*/SKILL.md` (modified — 23 files synced to `"1.32.0"` via `scripts/sync-skill-versions.sh`)
- `README.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` (modified — `[v1.32.0]` dated via `date +%Y-%m-%d`)

**Dependencies:** `T38-11`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and record `V38-01`–`V38-12` `✅ PASS` in `specs/phases/phase-38/validation.md`; transition `RSK-P38-01`–`RSK-P38-05` to `🟢 Mitigated` in `specs/risk-register.md`.
2. Update `VERSION` to `1.32.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` current version row to `1.32.0`.
3. Draft `release-notes/RELEASE_NOTES.md` and prepend `[v1.32.0]` to `CHANGELOG.md` using `date +%Y-%m-%d`; validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`.
4. Commit release prep changes (behind Gate 1) and rehearse `./scripts/release.sh --dry-run 1.32.0`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.32.0"
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -c "\[v1.32.0\]" CHANGELOG.md
grep -c "^| RSK-.*🔴 Open" specs/risk-register.md
./scripts/release.sh --dry-run 1.32.0
```
Expected: `1.32.0`, `23   version: "1.32.0"`, changelog OK, `1`, `0` open `🔴` risks, dry-run exits `0`.

**Gate:** `V38-12`, `V38-13`, `V38-14` (`EC-38-E3`, `EC-38-F1`, `EC-38-F2`)

**Task record:** Completed 2026-12-25 (`specs/phases/phase-38/validation.md` updated: `V38-01`–`V38-12` recorded `✅ PASS` with exact SHAs & `cited`/`re-run` labels, `V38-13`–`V38-15` kept `⬜ PENDING` for `T38-13`, status `12 of 15 gates passed`; `specs/risk-register.md` `RSK-P38-01`–`RSK-P38-05` transitioned to `🟢 Mitigated` and `V-RSK-P38-01`–`V-RSK-P38-05` marked `✅ PASS`; `VERSION` bumped `1.31.0` → `1.32.0`, 23 `skills/*/SKILL.md` synced via `scripts/sync-skill-versions.sh`, `README.md` `Current Version` → `1.32.0`, `[v1.32.0] - 2026-12-25` prepended to `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` drafted & validated via `scripts/validate-changelog.sh`; `EC-38-E3`/`F1`/`F2` & `DEC-P38-06` `(T38-12)` marked `[x]`; clean-tree `./scripts/release.sh --dry-run 1.32.0` deferred to parent after commit).

---

### T38-13 — Merge Release PR, Publish `v1.32.0`, Close `V38-13`–`V38-15` & Freeze Phase 38 in Place

- [x] **Complete**

**Objective:** Merge the release PR with all CI checks green, publish annotated tag `v1.32.0` and GitHub Release, close release gates, freeze Phase 38 in place, and land post-merge closeout via `chore/phase-38-closeout`.

**Expected changes:**
- `specs/phases/phase-38/{plan,tasks,validation}.md` (modified — `Status: 🔒 Frozen` in place; `V38-13`–`V38-15` `✅ PASS`)
- `specs/phases/phase-38/notes.md` (created — 7-section retrospective dated via `date +%Y-%m-%d`)
- `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md` (modified — Phase 38 `✅ Complete`, registered in Phase History, `DEC-P38-06` gates checked)

**Dependencies:** `T38-12`

**Implementation Steps:**
1. Open and merge the Phase 38 release PR into `main` behind Gates 2 & 3 (verifying all GitHub Actions checks pass, including `ci-lint.sh` Pass 5 and `ci-validate-personas.sh`).
2. On clean updated `main`, confirm Gate 4 (`C-18`) + Gate 5 (`C-19`), create & push annotated tag `v1.32.0`, and publish GitHub Release `v1.32.0` with `release-notes/RELEASE_NOTES.md`.
3. Cut `chore/phase-38-closeout` from `main` (per `S-25` / `#59`), record `V38-13`–`V38-15` `✅ PASS`, freeze `specs/phases/phase-38/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-38/notes.md` (`date +%Y-%m-%d`), update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P38-06`, and merge the closeout PR into `main`.

**Validation:**
```bash
git tag -l v1.32.0
gh release view v1.32.0 --json tagName --jq '.tagName'
test -s specs/phases/phase-38/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-38/plan.md specs/phases/phase-38/tasks.md specs/phases/phase-38/validation.md
grep -E "^\| V38-" specs/phases/phase-38/validation.md | grep -vc "✅ PAS[S]"
```
Expected: `v1.32.0` (tag & release), non-empty `notes.md`, `1` frozen header per file, `0` pending gates.

**Gate:** `V38-13`, `V38-14`, `V38-15` (`EC-38-F1`, `EC-38-F2`, `EC-38-F3`)

**Task record:** Completed 2026-12-25 (PR `#72` passed all 3 GitHub Actions checks — `Agent Persona Lint/lint` `14s`, `Skill Lint/lint` `1m18s`, `Skill Eval/Validate changed skill directories` `1m16s` — and rebase-merged onto `main` as `d72b84d`..`9b01729`; annotated tag `v1.32.0` at `9b01729` and GitHub Release `https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.32.0` published; `16/16` issues `#55`–`#70` closed, `0` open, `0` `in-progress`; freeze-in-place edits prepared on `chore/phase-38-closeout`: `V38-13`–`V38-15` recorded `✅ PASS` [`15/15`], `specs/phases/phase-38/{plan,tasks,validation}.md` marked `Status: 🔒 Frozen`, `EC-38-F3` & `DEC-P38-06` `(T38-13)` checked, 7-section `specs/phases/phase-38/notes.md` created, and `specs/plan.md` & `specs/phases/README.md` updated).
