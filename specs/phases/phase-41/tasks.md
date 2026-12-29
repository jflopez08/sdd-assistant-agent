# Current Tasks — sdd-assistant-agent

**Phase:** 41 — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment

**Version:** 1.34.0 → 1.35.0

**Target Release:** `v1.35.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-41/tasks.md` and is never moved on phase rotation. At Phase 41 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-40/tasks.md`](../phase-40/tasks.md). Never modify frozen phase directories.

---

## Phase 41 — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment

### Overview

Phase 41 resolves all 13 open GitHub issues (`#98`–`#110`) and adds single/multi-issue GitHub
issue reading, ambiguity classification, and remediation planning to `skills/gh-cli-workflows`,
`agent_personas/gh-workflows-runner.md`, and `modes/sdd-assistant.yaml` — preserving strict
DRYness, post-install portability (`ci-lint.sh` Pass 5), and cross-platform OS-awareness
(macOS/Linux Bash + Windows PowerShell). Every issue `#98`–`#110` is tracked from `in-progress`
through closure citing resolving commit SHA(s), all governance files (`AGENTS.md`, `README.md`,
`CONTRIBUTING.md`, `docs/`, `specs/`) are synchronized at phase end, and release **`v1.35.0`**
(`1.34.0` → `1.35.0`, MINOR) is published. Net repository totals remain **23 skills**, **17
custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`),
**1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 custom mode**
(`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline, Constitution & Issue Setup:** 2 tasks (`T41-01`–`T41-02`)
- **B — Rules & Mode Remediation + Issue-to-Plan Orchestration:** 2 tasks (`T41-03`–`T41-04`)
- **C — Agent Personas Remediation:** 2 tasks (`T41-05`–`T41-06`)
- **D — Skills Remediation & `gh-cli-workflows` Issue-to-Plan Enhancement:** 5 tasks (`T41-07`–`T41-11`)
- **E — Governance Synchronization & Full Validation:** 2 tasks (`T41-12`–`T41-13`)
- **F — Release `v1.35.0` & Freeze-in-Place Closeout:** 2 tasks (`T41-14`–`T41-15`)

### Task Index

Tasks are ordered strictly by dependency tier (no task depends on a task appearing below it).
Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T41-01 | Record `DEC-P41-01`–`DEC-P41-07`, `RSK-P41-01`–`RSK-P41-06`, `SPEC-233`–`SPEC-242`, verify `specs/plan.md`, `in-progress` label & `#98`–`#110` baseline | A | — | — | [x] |
| T41-02 | Amend `specs/constitution.md` (`v1.25` → `v1.26` per `D-21`) and update `specs/requirements.md` (`50/45` conditional `S-20`–`S-24`, persona contracts, `gh-cli-workflows` issue-to-plan) | A | `#109`* | T41-01 | [x] |
| T41-03 | Update `rules/sdd-rules.md` (`95` exact IDs preserved): relocate `S-20`–`S-24` conditional (`50/45`), align `T-10` to `Validation` block (`#109`*), and align `D-03` to `D-22` (`#105`*) | B | `#105`*, `#109`* | T41-02 | [x] |
| T41-04 | Update `modes/sdd-assistant.yaml` DRYly for `#98`*–`#105`*, `#104`, `#107`*–`#108`* and add the **GitHub Issue-to-Plan** workflow/option & triggers | B | `#98`*–`#103`*, `#104`, `#105`*, `#107`*, `#108`* | T41-03 | [x] |
| T41-05 | Remediate `sdd-spec-author.md` (`#98`*, `#107`), `sdd-snapshot-agent.md` (`#98`*, `#99`*), and `gh-workflows-runner.md` (issue reading / `issue_numbers` for issue-to-plan) | C | `#98`*, `#99`*, `#107` | T41-03 | [x] |
| T41-06 | Remediate `task-reviewer.md` (`#102`*, `#103`*), `task-verifier.md` (`#109`*), and `git-workflows-runner.md` (`#106`*) | C | `#102`*, `#103`*, `#106`*, `#109`* | T41-03 | [x] |
| T41-07 | Enhance `skills/gh-cli-workflows/` (`SKILL.md`, `references/issues.md`, `templates/issue-remediation-plan.md`, `README.md`, `evals/evals.json`) with single/multi-issue reading, ambiguity triage, remediation plan generation & lifecycle | D | — | T41-04, T41-05 | [x] |
| T41-08 | Remediate `skills/{task-review,task-merge,git-workflows}/` for `#101`*, `#102`, `#103`, `#105`, `#106`, `#108`*, and `#110` | D | `#101`*, `#102`, `#103`, `#105`, `#106`, `#108`*, `#110` | T41-03, T41-04, T41-06 | [x] |
| T41-09 | Remediate `skills/release-{prepare,publish}/SKILL.md` for `#100` (remove publish-time commit/`--amend`, OS-aware verify, mode QA delegation) and `#101`* (Gates 4 & 5 pre-approval handoff) | D | `#100`, `#101`* | T41-04 | [x] |
| T41-10 | Remediate `skills/sdd-rotate-phase/`, `skills/sdd-status/`, and the 6 SDD authoring skills for `#98`, `#99`, `#101`, and `#108`* | D | `#98`, `#99`, `#101`, `#108`* | T41-04, T41-05 | [x] |
| T41-11 | Remediate `skills/{task-verify,task-implement}/` for `#108` (headless notes) and `#109` (`Validation` block, DRY `D-25` Step 1.5, standalone qualifier) | D | `#108`, `#109` | T41-03, T41-04, T41-06 | [x] |
| T41-12 | Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-233`–`SPEC-242` → `Implemented`) | E | — | T41-07, T41-08, T41-09, T41-10, T41-11 | [x] |
| T41-13 | Run full CI suite (`ci-lint.sh` Passes 1–5 incl. `227` portable files), `#98`–`#110` issue lifecycle audit (`13/13` closed with SHAs), DRY/portability/OS-awareness, line-limit & frozen-history audits | E | `#98`–`#110` (audit) | T41-12 | [x] |
| T41-14 | Record pre-tag gates `V41-01`–`V41-14`, mitigate `RSK-P41-*`, bump `VERSION` → `1.35.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T41-13 | [x] |
| T41-15 | Merge release PR, publish tag `v1.35.0` & GitHub Release, close `V41-15`–`V41-17`, freeze Phase 41 in place & write 7-section `notes.md` via `chore/phase-41-closeout` | F | — | T41-14 | [x] |

*\*Multi-task issue work: `#98`–`#103`, `#105`–`#109` span multiple tasks (`#104` closes after `T41-04`; `#110` closes after `T41-08`). Move each issue to active (`in-progress` + `@me`) on its first task, and close it only once its final task is committed and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** After `T41-03`, `T41-04` (`modes/`), `T41-05` (`sdd-spec-author`/`sdd-snapshot-agent`/`gh-workflows-runner`), and `T41-06` (`task-reviewer`/`task-verifier`/`git-workflows-runner`) have disjoint file ownership and can run in parallel. Once those complete, `T41-07`–`T41-11` own disjoint skill directories and can run in parallel.

**Conventions for every task:**
- Branch: `phase/41-issue-remediation-issue-planning` (or `feature/phase-41`) from `main` baseline `d20fb5b`, or per-task `feature/t41-<NN>`.
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
  Once resolved, verified, and committed (with commit pushed to the branch), close it removing `in-progress` and highlighting every resolving commit SHA:
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-41/plan.md` and `tasks.md` `<= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-40/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (Rule `C-05`); use `python3 -m venv --system-site-packages` (Windows: `py -3 -m venv`) for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline, Constitution & Issue Setup

### T41-01 — Record Phase 41 Decisions, Risks, Spec Index & Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 41 architectural decisions (`#98`–`#110` refined resolutions + `gh-cli-workflows` issue-to-plan capability), risks, and capability specs in governance registers, verify `specs/plan.md`, and confirm the `in-progress` label and `#98`–`#110` open baseline.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P41-01` through `DEC-P41-07`)
- `specs/risk-register.md` (modified — add `RSK-P41-01` through `RSK-P41-06`)
- `specs/spec-index.md` (modified — add `SPEC-233` through `SPEC-242` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P41-01`–`DEC-P41-07` to `specs/decisions.md` (append-only):
   - `DEC-P41-01`: `#98` caller-supplied `date` (keep `execute` omitted on `sdd-spec-author`/`sdd-snapshot-agent`), `#99` strict single `CHANGELOG.md` writer (`release-prepare` only), and `#100` publish-only `release-publish` (verify `VERSION`, no commit/`--amend`, delegate post-publish QA under mode).
   - `DEC-P41-02`: `#101` parent-owned Gates 1–5 with DRY exact-payload pre-approval handoff, `#104` DRY Runner Input Derivation + valid per-stage scopes (`pre-merge`/`all`, `run_full_suite: true`) & JSON failure fields, `#107` OS-aware `D-06` concurrency pre-check + `defer_root_edits` persona guard, and `#108` single canonical Headless Delegated Execution rule across all 10 delegated skills.
   - `DEC-P41-03`: `#102` unified 5 dimension titles & lossless verdict mapping (`approve`=all `pass`, `comment`=`NEEDS CHANGES`/incomplete halt, `request-changes`=`BLOCKED`), `#103` 5-input `task-reviewer`/`task-review` (`paths` & `diff_range` + full-file/no-`specs/` fallback), `#105`/`#110` DRY `D-22` alignment, and `#106` all-5 `S-25` Workflow 1/`task-merge` classification + dynamic protected `<base-branch> ∪ {main, master, develop}`.
   - `DEC-P41-04`: `#109` standardized `Validation` block, `sdd-tasks`-aligned `task-verifier` `suggested_task_record`, DRY `D-25` Step 1.5, and relocation of `S-20`–`S-24` into `## Skills-Repository Rules (Conditional)` (`50` always-on + `45` conditional = `95` unchanged IDs).
   - `DEC-P41-05`: `gh-cli-workflows` single/multi-issue reading, ambiguity classification & remediation-plan workflow (`templates/issue-remediation-plan.md`), `gh-workflows-runner` `issue_numbers` support, and `modes/sdd-assistant.yaml` **GitHub Issue-to-Plan** integration.
   - `DEC-P41-06`: `specs/constitution.md` amendment `v1.25` → `v1.26` (§2.5, §7.6 per `D-21`).
   - `DEC-P41-07`: `MINOR` release `v1.35.0` (`1.34.0` → `1.35.0`; `23` skills, `17` custom personas + `2` built-ins = `19` `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P41-01`–`RSK-P41-06` to `specs/risk-register.md` (`S-20`–`S-24` relocation / `D-21` Pass 4 format breakage; `gh-cli-workflows/SKILL.md` exceeding `500` lines or triggering Check 8 / Pass 5; `task-reviewer` verdict/5-input regressions; `git-workflows` Workflow 1/2 confusion or protected-branch gaps; headless notes violating `validate-skill.sh` Checks 8–9; incomplete `#98`–`#110` lifecycle or frozen-phase edits).
3. Register `SPEC-233`–`SPEC-242` as `Planned` in `specs/spec-index.md`.
4. Confirm `specs/plan.md` lists Phase 41 (`🔵 In Progress`), `gh label list` contains `in-progress`, and `#98`–`#110` are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P41-" specs/decisions.md
grep -c "^| RSK-P41-" specs/risk-register.md
grep -cE "^\| SPEC-2(3[3-9]|4[0-2]) " specs/spec-index.md
grep -q "Phase 41" specs/plan.md
gh label list | grep -q "in-progress"
```
Expected: `7`, `6`, `10`, exit `0` on `plan.md` and `in-progress` label checks (zero historical deletions).

**Gate:** `V41-01` (`EC-41-A1`)

**Task record:** Completed 2026-12-29 (`DEC-P41-01`–`DEC-P41-07` = `7`, `RSK-P41-01`–`RSK-P41-06` = `6` + `V-RSK-P41-01..06`, `SPEC-233`–`SPEC-242` = `10`, `specs/spec-index.md` `v6.10`, `specs/risk-register.md` `v2.8`; `specs/plan.md` lists Phase 41 `🔵 In Progress`; `in-progress` label verified; `#98`–`#110` open baseline confirmed; zero historical deletions).

---

### T41-02 — Amend `specs/constitution.md` (`v1.25` → `v1.26`) & Update `specs/requirements.md`

- [x] **Complete**

**Objective:** Codify the `S-20`–`S-24` conditional relocation (`50/45=95`), updated persona contracts (`task-reviewer`, `sdd-spec-author`, `sdd-snapshot-agent`, `gh-workflows-runner`), and the new `gh-cli-workflows` issue-to-plan capability in the constitution and requirements.

**Expected changes:**
- `specs/constitution.md` (modified — §2.5, §7.6, Version History `1.26`; §7 change approved per `D-21`)
- `specs/requirements.md` (modified — `#98`–`#110` invariants + GitHub issue reading & issue-to-plan workflow)

**Dependencies:** `T41-01`

**Implementation Steps:**
1. Move `#109` to active: `gh issue edit 109 --add-assignee @me --add-label in-progress`.
2. Read `specs/constitution.md` and update:
   - §2.5: record Phase 41 relocation of `S-20`–`S-24` into `## Skills-Repository Rules (Conditional)` (**50 always-on** + **45 conditional** = **95 unchanged rule IDs**; zero renumbering).
   - §7.6 (per `D-21`): document `task-reviewer.md` 5-input scope (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`) & lossless verdict contract (`approve`/`comment`/`request-changes`), `sdd-spec-author.md` caller-supplied `date` & `defer_root_edits` guard, `sdd-snapshot-agent.md` `CHANGELOG.md` removal & date halt, and `gh-workflows-runner.md` optional `issue_numbers` issue-audit support.
   - Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append Version History row `1.26` (`Phase 41 — v1.35.0`).
3. Update `specs/requirements.md` to record `#98`–`#110` runtime alignments and the `gh-cli-workflows` + `sdd-assistant` issue-to-plan requirement.

**Validation:**
```bash
grep -q "1.26" specs/constitution.md
grep -q "50 always-on" specs/constitution.md
grep -q "diff_range" specs/constitution.md specs/requirements.md
grep -q "issue-remediation-plan" specs/requirements.md
```
Expected: exit `0` on all checks.

**Gate:** `V41-02` (`EC-41-A2`)

**Task record:** Completed 2026-12-29 (`specs/constitution.md` v1.25 → v1.26, `948L` — §2.5 `S-20`–`S-24` conditional relocation `50 always-on + 45 conditional = 95` & `227` Pass-5 files, §7.6 per `D-21` updated persona contracts for `task-reviewer`, `sdd-spec-author`, `sdd-snapshot-agent`, and `gh-workflows-runner`, §9.2 row `1.26`; `specs/requirements.md`, `450L` — `#98`–`#110` alignments & `gh-cli-workflows` issue-to-plan requirement; `#109` moved to `in-progress`; validation greps `1.26`, `50 always-on`, `diff_range`, `issue-remediation-plan` all exited `0`).

---

## Workstream B — Rules & Mode Remediation + Issue-to-Plan Orchestration

### T41-03 — Update `rules/sdd-rules.md` (`95` Rules Preserved: `S-20`–`S-24` Conditional, `T-10`, `D-03`)

- [x] **Complete**

**Objective:** Relocate `S-20`–`S-24` into `## Skills-Repository Rules (Conditional)` (`50` always-on + `45` conditional = `95` exact IDs preserved), align `T-10` to `Validation` block (`#109`), and replace `(default: main)` in `D-03` with `(resolved per D-22)` (`#105`).

**Expected changes:**
- `rules/sdd-rules.md` (modified — `95` rules preserved in `- (Letter-##)` format)

**Dependencies:** `T41-02`

**Implementation Steps:**
1. Move `#105` to active: `gh issue edit 105 --add-assignee @me --add-label in-progress` (`#109` already active).
2. Read `rules/sdd-rules.md` and apply targeted edits:
   - Relocate `S-20`–`S-24` out of always-on `## Code Style Rules` into `## Skills-Repository Rules (Conditional)` (in numeric order between `S-19` and `S-28`, keeping `S-22` advisory `"where practical"`). Leave `S-25`, `S-26`, `S-27`, `S-30` in always-on `## Code Style Rules`.
   - Update `T-10` from `"Verification block"` to `"Validation block"`.
   - Update `D-03` from `"(default: main)"` to `"(resolved per D-22)"`.
3. Verify zero rule IDs added, deleted, or renumbered (`95` total), zero skill-style rules above `## Skills-Repository Rules (Conditional)`, and `./scripts/ci-lint.sh` passes Passes 1–5.

**Validation:**
```bash
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
awk '/^## Skills-Repository Rules/{exit} {print}' rules/sdd-rules.md | ! grep -qE '^- \(S-2[0-4]\) '
grep -q "Validation block" rules/sdd-rules.md
! grep -q '(default: `main`)' rules/sdd-rules.md
./scripts/ci-lint.sh
```
Expected: all checks exit `0` (`95` rules, `0` skill-style rules in always-on sections, `ci-lint.sh` PASS).

**Gate:** `V41-03` (`EC-41-B1`)

**Task record:** Completed 2026-12-29 (`rules/sdd-rules.md`, `136L`, `+7/-7` — relocated `S-20`–`S-24` into `## Skills-Repository Rules (Conditional)` between `S-19` and `S-28` keeping `S-22` advisory and `S-25`/`S-26`/`S-27`/`S-30` always-on [`50` always-on + `45` conditional = `95` unchanged IDs], aligned `T-10` to `Validation block` and `D-03` to `(resolved per D-22)`; `#105` moved to `in-progress`; `./scripts/ci-lint.sh` exited `0` [`23/23` skills, `21/21` phase specs, `95` rules, `226` portable files]).

---

### T41-04 — Update `modes/sdd-assistant.yaml` (`#98`–`#108` + GitHub Issue-to-Plan Workflow)

- [x] **Complete**

**Objective:** Remediate all mode-level findings across `#98`–`#108` DRYly and add the **GitHub Issue-to-Plan** workflow/option and triggers integrated with `gh-cli-workflows` and `gh-workflows-runner`.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — DRY mode alignment + GitHub Issue-to-Plan option)

**Dependencies:** `T41-03`

**Implementation Steps:**
1. Move `#98`, `#99`, `#100`, `#101`, `#102`, `#103`, `#104`, `#107`, `#108` to active:
   `gh issue edit 98 99 100 101 102 103 104 107 108 --add-assignee @me --add-label in-progress`.
2. Read `modes/sdd-assistant.yaml` and apply DRY, portable, OS-aware updates:
   - **`#98`:** Add caller-supplied date rule under `TIMESTAMP & NO-FABRICATION GUARD` (run `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd` once before spawning `sdd-spec-author` or `sdd-snapshot-agent`) and pass `date: "<YYYY-MM-DD>"` in every spawn/example of both personas.
   - **`#99`:** Remove `CHANGELOG.md` from Example 5's **YOU — Present** output list.
   - **`#100`:** Clarify Release Stage 4 parenthetical so `release-publish` tags, builds/packages if applicable, publishes GitHub Release, and runs OS-aware artifact cleanup (without editing `VERSION`/`CHANGELOG.md` or duplicating `release-qa-reviewer`).
   - **`#101`:** Add one DRY **Gate Pre-Approval Handoff** block under `CONFIRMATION GATES — MANDATORY` defining exact approved payloads per gate (Gates 1–5) and payload-change invalidation; reference concisely in Task Stages 4–5 and Release Stage 4.
   - **`#102` & `#103`:** In Code & Configuration Review Steps 1–2, align inputs 1:1 with `task-reviewer` (`paths`, `diff_range`, `pr_number`, `task_id`, `phase`); in Task Stage 5, note parent translates `task-reviewer` JSON verdict per `task-review/references/review-checklist.md` before Gate 3 (never treating `"comment"` as approval).
   - **`#104`:** Add one DRY **Runner Input Derivation** note (`repository` via `gh repo view` / `git remote get-url origin`; `repository_path: "."`; `module_root`/`workspace_root`/`project_root` per `D-22`); update all runner spawns & examples with named inputs (`task_id` + `run_full_suite: true` for `task-verifier`; `*_root` + `scope: "all"` for `qa-runner-*`; `repository_path` + `scope: "pre-merge"` + `commit_message` + `base_branch` for `git-workflows-runner`; `repository` + `scope: "all"` for `gh-workflows-runner`); replace `"non-zero exit"` with runner JSON failure fields (`overall_status != "pass"` / non-null `blocking_issues` / failing `test_results` or lint/syntax findings).
   - **`#105`:** Remove hardcoded `(default: main)` / `(default: \`main\`)` in Release Pipeline & Example 4; resolve `<base-branch>` once per `D-22` at Stage 0 and pass `base_branch: "<resolved-base-branch>"` to `release-preflight-checker` in Stages 0 & 3.
   - **`#107`:** In Task Planning Stage 0/1, add OS-aware unmerged phase-branch concurrency pre-check (`git branch -a --no-merged <base-branch> --list 'phase/*' 'feature/phase-*' 'origin/phase/*' 'origin/feature/phase-*'` + optional `gh pr list`); skip Stage 1 `sdd-spec-author` root edits when concurrent (record deferred updates in phase `plan.md`/`tasks.md`) and make completion criterion conditional per `D-06`.
   - **`#108`:** Add one canonical **Headless Delegated Execution** block under `SUBAGENT DELEGATION — MANDATORY` (parent owns pre-spawn approvals incl. `D-21`/scope/overwrite/`stage`/`date` and post-delegation git/PR/merge; delegated personas return unresolved questions as structured blockers).
   - **GitHub Issue-to-Plan Option:** Update `AVAILABLE SKILLS` (`gh-cli-workflows`), `whenToUse` triggers, and add a concise **GitHub Issue-to-Plan Workflow / Option** in `customInstructions` (and link from Task Planning): fetch one or multiple issues read-only via `gh-workflows-runner` (`scope: "issue-audit"`, optional `issue_numbers`) or `use_skill(skill_name: "gh-cli-workflows")`, ground against codebase, classify Clear vs. Ambiguous resolutions and resolve ambiguities via `ask_followup_question`, synthesize the remediation plan (`templates/issue-remediation-plan.md`), hand off into Task Planning (`sdd-phase-planner` + `sdd-spec-author` + `sdd-spec-validator`) when `specs/` exists (or standalone execution otherwise), and enforce the `in-progress` → closed-with-SHA issue lifecycle.
3. Validate YAML, `ci-validate-personas.sh`, and `ci-lint.sh`; commit, push, and close `#104` citing the resolving commit SHA:
   `gh issue close 104 --comment "Resolved in commit <SHA> (added DRY Runner Input Derivation, explicit named inputs/valid scopes, run_full_suite: true, and JSON failure fields in modes/sdd-assistant.yaml)." && gh issue edit 104 --remove-label in-progress`.

**Validation:**
```bash
! grep -nE 'default: (`)?main(`)?' modes/sdd-assistant.yaml
grep -q 'run_full_suite: true' modes/sdd-assistant.yaml
grep -q 'Gate Pre-Approval Handoff' modes/sdd-assistant.yaml
grep -q 'Headless Delegated Execution' modes/sdd-assistant.yaml
grep -q 'Issue-to-Plan' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: all checks exit `0` (`19` `allowedSubagents`, Pass 5 clean).

**Gate:** `V41-04` (`EC-41-B2`)

**Task record:** Completed 2026-12-29 (`modes/sdd-assistant.yaml`, `837L` — caller-supplied `date` across `9/9` `sdd-spec-author`/`sdd-snapshot-agent` spawns `#98`, Example 5 `CHANGELOG.md` removed `#99`, Stage 4 wording clarified `#100`, DRY Gate Pre-Approval Handoff `#101`, 5-input `task-reviewer` alignment & verdict note `#102`/`#103`, DRY Runner Input Derivation + valid scopes + `run_full_suite: true` + JSON failure fields `#104`, zero `default: main` `#105`, OS-aware `D-06` concurrency pre-check `#107`, Headless Delegated Execution `#108`, `Validation block` `#109`, and **GitHub Issue-to-Plan** workflow/triggers; `19` `allowedSubagents`; `ci-validate-personas.sh` & `ci-lint.sh` exit `0`).

---

## Workstream C — Agent Personas Remediation

### T41-05 — Remediate `sdd-spec-author.md`, `sdd-snapshot-agent.md` & `gh-workflows-runner.md`

- [x] **Complete**

**Objective:** Enforce caller-supplied `date` halts (`#98`), add `defer_root_edits` defense-in-depth (`#107`), remove `CHANGELOG.md` from `sdd-snapshot-agent` (`#99`), and extend `gh-workflows-runner` for single/multi-issue reading to feed issue-to-plan workflows.

**Expected changes:**
- `agent_personas/sdd-spec-author.md` (modified — `#98`, `#107`)
- `agent_personas/sdd-snapshot-agent.md` (modified — `#98`, `#99`)
- `agent_personas/gh-workflows-runner.md` (modified — optional `issue_numbers` + full issue metadata/comments in `issue-audit`)

**Dependencies:** `T41-03`

**Implementation Steps:**
1. Activate `subagent-creator` (`D-09` / `specs/constitution.md` §7.6) before editing `agent_personas/`.
2. Update `agent_personas/sdd-spec-author.md`:
   - Keep `groups: [read, edit, skill]` (no `execute`).
   - Add `date` (`YYYY-MM-DD`, obtained via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) and optional `defer_root_edits` (`true | false`, default `false`) to Mode A inputs.
   - Add Behaviour Rules: (a) if dated content is requested without `date`, halt without writing dated entries and record `"status": "fail"` in `validation_summary` + blocking note in `warnings`; (b) if `defer_root_edits: true`, touch zero `D-06` shared root files and record the deferred-edit notice in `warnings`.
3. Update `agent_personas/sdd-snapshot-agent.md`:
   - Keep `groups: [read, edit, skill]` (no `execute`).
   - Tighten date rule (`#98`): if `date` is omitted in Mode A (`full` or `phase-branch`), halt **before** writing `notes.md` (`files_written: []` + blocking warning).
   - Remove `CHANGELOG.md` from Step 6, Behaviour Rules write allow-list, and `root_files_updated` JSON example (`#99`).
4. Update `agent_personas/gh-workflows-runner.md`:
   - Add optional `issue_numbers` (array of issue numbers, optional) under `## Required inputs` (or `## Inputs`).
   - In `issue-audit`, when `issue_numbers` is supplied (or full issue context is requested for remediation planning), fetch full issue JSON including body and comments (`gh issue view <N> --repo <repository> --json number,title,state,labels,assignees,body,comments,url` or `gh issue list --repo <repository> --state open --limit 100 --json ...`) so the orchestrator can classify ambiguities and build remediation plans while preserving all 6 existing output fields.
5. Validate via `ci-validate-personas.sh` and `ci-lint.sh`; commit, push, and close `#107` (once `T41-04` is also pushed) citing both SHAs:
   `gh issue close 107 --comment "Resolved in commits <T41-04-SHA>, <T41-05-SHA> (added OS-aware D-06 concurrency pre-check in Task Planning and defense-in-depth defer_root_edits guard in sdd-spec-author.md)." && gh issue edit 107 --remove-label in-progress`.

**Validation:**
```bash
grep -q 'defer_root_edits' agent_personas/sdd-spec-author.md
! grep -q 'CHANGELOG.md' agent_personas/sdd-snapshot-agent.md
grep -q 'issue_numbers' agent_personas/gh-workflows-runner.md
! grep -q '^  - execute$' agent_personas/sdd-spec-author.md agent_personas/sdd-snapshot-agent.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-05` (`EC-41-C1`)

**Task record:** Completed 2026-12-29 (`agent_personas/sdd-spec-author.md` `65L` — caller-supplied `date` halt `#98`, `defer_root_edits` guard `#107`, no `execute`; `agent_personas/sdd-snapshot-agent.md` `98L` — pre-write `date` halt `#98`, zero `CHANGELOG.md` refs `#99`, no `execute`; `agent_personas/gh-workflows-runner.md` `68L` — optional `issue_numbers` & full issue JSON with body/comments; `validate_agent.py` `3/3`, `ci-validate-personas.sh` `17/17`, `ci-lint.sh` exit `0`).

---

### T41-06 — Remediate `task-reviewer.md`, `task-verifier.md` & `git-workflows-runner.md`

- [x] **Complete**

**Objective:** Implement lossless verdict rules (`#102`) and 5-input `paths`/`diff_range` scope (`#103`) in `task-reviewer.md`, align `task-verifier.md`'s `suggested_task_record` to `sdd-tasks` (`#109`), and make `git-workflows-runner.md`'s protected-branch check dynamic (`#106`).

**Expected changes:**
- `agent_personas/task-reviewer.md` (modified — `#102`, `#103`)
- `agent_personas/task-verifier.md` (modified — `#109`)
- `agent_personas/git-workflows-runner.md` (modified — `#106`)

**Dependencies:** `T41-03`

**Implementation Steps:**
1. Move `#106` to active: `gh issue edit 106 --add-assignee @me --add-label in-progress` (`#102`, `#103`, `#109` already active). Activate `subagent-creator` (`D-09`) before editing `agent_personas/`.
2. Update `agent_personas/task-reviewer.md`:
   - **`#102`:** Update Output construction rules so `"approve"` is returned **only** when all 5 dimensions are `"pass"` and `blocking_findings` is `[]`; `"comment"` when `0` `"block"` + `>= 1` `"warn"` (`blocking_findings: []`, mapping to `NEEDS CHANGES`) **or** when incomplete/unresolved (`blocking_findings` non-empty, halt); `"request-changes"` on any `"block"` or blocking diff/gate finding (`BLOCKED`). Cite `task-review/references/review-checklist.md` as the single mapping source.
   - **`#103`:** Expand required-at-least-one inputs from 3 to **5** (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`); define `diff_range` (`git diff <diff_range>`), `paths` (diff against `<base_branch>` limited to `-- <paths>`, or full-file `read_file` inspection when no diff exists), and standalone no-`specs/` review per `D-25` Step 4 (reporting `"N/A (no specs/ present)"` for spec/phase gates); expand `scope.review_type` to `"task | phase | pr | diff | files"` and include `paths` / `diff_range`.
3. Update `agent_personas/task-verifier.md` (`#109`): drop `"Verified "` from `suggested_task_record` (lines 33, 70, 84) so it matches `sdd-tasks` verbatim: `**Task record:** YYYY-MM-DD — <commands run, key outputs/counts, exit codes> (<gate> PASS).`.
4. Update `agent_personas/git-workflows-runner.md` (`#106`): replace fixed `main`, `master`, `develop` protected-branch check with resolved `<base-branch>` (`D-22`) plus `main`, `master`, `develop` as advisory defaults.
5. Validate via `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and `ci-lint.sh`.

**Validation:**
```bash
grep -q 'diff_range' agent_personas/task-reviewer.md
grep -q '"task | phase | pr | diff | files"' agent_personas/task-reviewer.md
! grep -q 'Task record:\*\* Verified ' agent_personas/task-verifier.md
grep -q 'D-22' agent_personas/git-workflows-runner.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-06` (`EC-41-C2`)

**Task record:** Completed 2026-12-29 (`agent_personas/task-reviewer.md` `135L` — lossless verdict mapping citing `review-checklist.md` `#102`, 5-input `paths`/`diff_range` + full-file & standalone no-`specs/` fallback `#103`; `agent_personas/task-verifier.md` `85L` — dropped `"Verified "` from `suggested_task_record` `#109`; `agent_personas/git-workflows-runner.md` `73L` — dynamic `<base-branch>` `D-22` protected-branch check `#106`; `#106` moved to `in-progress`; `validate_agent.py` `3/3`, `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`, `ci-lint.sh` exit `0`).

---

## Workstream D — Skills Remediation & `gh-cli-workflows` Issue-to-Plan Enhancement

### T41-07 — Enhance `skills/gh-cli-workflows/` with Issue Reading, Ambiguity Triage & Remediation Plan Generation

- [x] **Complete**

**Objective:** Add OS-aware single/multi-issue GitHub issue reading, codebase-grounded ambiguity classification, structured remediation plan generation (`templates/issue-remediation-plan.md`), and `in-progress` → close-with-SHA lifecycle workflows to `skills/gh-cli-workflows/` while keeping `SKILL.md <= 500` lines and passing `validate-skill.sh`, `test_gh_scripts.sh`, and `ci-lint.sh` Pass 5.

**Expected changes:**
- `skills/gh-cli-workflows/SKILL.md` (modified — `<= 500` lines; updated metadata, Workflow Selection, Workflow 2 issue-to-plan & lifecycle steps, Hand-off)
- `skills/gh-cli-workflows/references/issues.md` (modified — Issue Reading, Ambiguity Triage, Remediation Planning & Lifecycle sections with paired Bash/PowerShell commands)
- `skills/gh-cli-workflows/templates/issue-remediation-plan.md` (created — portable single/multi-issue remediation plan template)
- `skills/gh-cli-workflows/README.md` (modified — document issue-to-plan capability)
- `skills/gh-cli-workflows/evals/evals.json` (modified — add evals covering single/multi-issue reading, ambiguity classification, and remediation plan generation)

**Dependencies:** `T41-04`, `T41-05`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08` / `specs/constitution.md` §7.5) before editing `skills/gh-cli-workflows/`.
2. Create `skills/gh-cli-workflows/templates/issue-remediation-plan.md` (portable, zero source-repo leaks) containing:
   - Header metadata (`Repository`, `Issues Covered`, `Date` via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`, `Target Mode`: SDD Phase Plan vs. Standalone).
   - Issue Classification & Resolution Matrix (`Issue | Classification [Clear / Ambiguous] | Affected Files | Chosen Resolution | Target Task`).
   - Ambiguous Issue Decisions Resolved (DRYness, post-install portability, OS-awareness rationale).
   - Dependency-Ordered Remediation Steps & Verification Commands.
   - GitHub Issue Lifecycle Plan (`in-progress` + `@me` before starting → close citing resolving commit SHA + remove `in-progress` once pushed).
3. Update `skills/gh-cli-workflows/references/issues.md` (preserving `## Contents` TOC per Check 10) with paired Bash & PowerShell recipes for:
   - Reading single (`gh issue view <N> --json number,title,state,labels,assignees,body,comments,url`) and multiple/filtered issues (`gh issue list --state open --limit 100 --json ...` with `--jq` / PowerShell `ConvertFrom-Json`).
   - Grounding against local repo files, classifying Clear vs. Ambiguous proposals, and confirming open choices via `ask_followup_question`.
   - Synthesizing `templates/issue-remediation-plan.md` and handing off to `sdd-plan`/`sdd-tasks`/`sdd-validation` (when `specs/` exists per `D-25`) or standalone `git-workflows`.
   - Active-to-closed lifecycle (`gh issue edit <N> --add-assignee @me --add-label in-progress` → `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`).
4. Update `skills/gh-cli-workflows/SKILL.md` concisely (staying `<= 500` lines per `S-23`, Check-8 compliant):
   - Update `description`, `metadata.short_description`, `example_prompts`, Workflow Selection, Workflow 2 (add Step 1b / Issue-to-Plan & Lifecycle summary pointing to `references/issues.md` and `templates/issue-remediation-plan.md`), and Hand-off (`sdd-plan` / `sdd-tasks` when `specs/` present).
   - Add concise headless note for `gh-workflows-runner` (read-only issue fetching; no `ask_followup_question` or mutations).
5. Update `skills/gh-cli-workflows/README.md` and add 2 eval scenarios to `skills/gh-cli-workflows/evals/evals.json`; verify valid JSON, `validate-skill.sh`, `test_gh_scripts.sh`, and `ci-lint.sh`.

**Validation:**
```bash
test "$(wc -l < skills/gh-cli-workflows/SKILL.md)" -le 500
test -s skills/gh-cli-workflows/templates/issue-remediation-plan.md
python3 -m json.tool skills/gh-cli-workflows/evals/evals.json >/dev/null
./scripts/validate-skill.sh skills/gh-cli-workflows
bash skills/gh-cli-workflows/scripts/test_gh_scripts.sh
./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-07` (`EC-41-D1`)

**Task record:** Completed 2026-12-29 (`skills/gh-cli-workflows/SKILL.md` `353L`, created portable `templates/issue-remediation-plan.md` `82L`, updated `references/issues.md` `563L` with paired Bash/PowerShell issue-reading, ambiguity triage, remediation planning & `in-progress` → close-with-SHA lifecycle, updated `README.md` `132L` & `evals/evals.json` `110L` [+2 evals]; `validate-skill.sh` PASS, `validate_skill.py` PASS, `test_gh_scripts.sh` `13/13`, `ci-lint.sh` `227/227` exit `0`).

---

### T41-08 — Remediate `task-review`, `task-merge` & `git-workflows` (`#101`, `#102`, `#103`, `#105`, `#106`, `#108`, `#110`)

- [x] **Complete**

**Objective:** Align `task-review`, `task-merge`, and `git-workflows` on exact-payload pre-approval handoff (`#101`), lossless verdict/5-dimension alignment (`#102`), `--paths`/`--diff` (`#103`), dynamic `D-22` protected branches & all 5 `S-25` branches in Workflow 1/`task-merge` (`#105`, `#106`), headless `task-review` note (`#108`), and DRY 1-line `D-22` pointers (`#110`).

**Expected changes:**
- `skills/task-review/SKILL.md`, `skills/task-review/references/review-checklist.md`, `skills/task-review/templates/review-report.md` (modified)
- `skills/task-merge/SKILL.md` (modified)
- `skills/git-workflows/SKILL.md`, `skills/git-workflows/references/branching.md` (modified)

**Dependencies:** `T41-03`, `T41-04`, `T41-06`

**Implementation Steps:**
1. Move `#110` to active: `gh issue edit 110 --add-assignee @me --add-label in-progress`. Activate `skill-creator` (`D-08`) before editing `skills/`.
2. Update `skills/task-review/` (`SKILL.md`, `references/review-checklist.md`, `templates/review-report.md`):
   - **`#102`:** Unify all 5 dimension titles (`Correctness & Spec Adherence`, `Tests & Verification`, `Naming & Code Style`, `Security & Secrets`, `Architecture & Maintainability`) and replace the mapping table in `review-checklist.md` with the lossless 4-row table (`approve` = all `pass` → `APPROVED`; `comment` + warnings, `blocking_findings: []` → `NEEDS CHANGES`; `request-changes` → `BLOCKED`; `comment` + `blocking_findings` → `INCOMPLETE / NOT REVIEWED`); point `SKILL.md` line 56 to it.
   - **`#103`:** Add `--paths <path...>` and `--diff <range>` to Supported Flags and Phase 1.
   - **`#106`:** Replace hardcoded protected-branch list at line 77 with `<resolved-base-branch> (D-22) ∪ {main, master, develop}`.
   - **`#108`:** Extend Operating Assumptions bullet for `task-reviewer` (skip `ask_followup_question`; return missing/ambiguous inputs in `blocking_findings`).
   - **`#110`:** Replace line 54 with: ``Target `<base-branch>` resolves per the canonical 5-step `D-22` order in `.bob/rules-sdd-assistant/sdd-rules.md` (see Phase 1, Step 4).``
3. Update `skills/task-merge/SKILL.md`:
   - **`#101`:** Add the uniform DRY pre-approval handoff bullet in Operating Assumptions + 1-line pointer at Phase 3.
   - **`#102`:** Explicitly accept mapped verdicts from `review-checklist.md` in Phase 2.1 (`comment` never treated as approval: warnings-only → `NEEDS CHANGES` prompt; incomplete → halt).
   - **`#106`:** Add 3rd classification row in Phase 1 Step 2 for non-task `S-25` branches (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` — skip Phase 2.2 phase gate, keep Phase 2.1 review guardrail & Phase 3 confirmation, default strategy `rebase` unless `--strategy` or multi-commit divergence); replace hardcoded `main`/`master`/`develop` at line 92 with `<resolved-base-branch> (D-22) ∪ {main, master, develop}`.
   - **`#110`:** Replace line 71 with the identical DRY `D-22` pointer.
4. Update `skills/git-workflows/SKILL.md` & `references/branching.md`:
   - **`#101`:** Add uniform DRY pre-approval handoff bullet in Operating Assumptions + 1-line notes at Steps 4–6.
   - **`#106`:** Generalize Workflow 1 to **Tracked SDD Commit & PR (`S-25` Branches)** with 3-row Step 1 table (non-task `docs/`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` skip Step 2 `tasks.md` check while running Steps 3–6 commit/push/PR; Workflow 2 stays strictly ad-hoc no-PR); replace fixed `main`/`master`/`develop` lists in `SKILL.md` and `branching.md` with `<resolved-base-branch> (D-22) ∪ {main, master, develop}`.
   - **`#105`:** Replace `(default: main)` at `branching.md:74` with `(resolved per D-22)`.
5. Validate via `validate-skill.sh` (all 3 skills), `ci-lint.sh`; commit, push, and close `#102`, `#103`, `#105`, `#106`, `#110` citing every resolving commit SHA and removing `in-progress`.

**Validation:**
```bash
for d in task-review task-merge git-workflows; do ./scripts/validate-skill.sh "skills/${d}"; done
grep -q 'Architecture & Maintainability' skills/task-review/SKILL.md skills/task-review/references/review-checklist.md
grep -q 'D-22' skills/task-review/SKILL.md skills/task-merge/SKILL.md
grep -q 'release/v<X.Y.Z>' skills/task-merge/SKILL.md skills/git-workflows/SKILL.md
./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-08` (`EC-41-D2`)

**Task record:** Completed 2026-12-29 (`skills/task-review/SKILL.md` `213L`, `review-checklist.md` `111L`, `review-report.md` `66L`; `skills/task-merge/SKILL.md` `337L`; `skills/git-workflows/SKILL.md` `327L`, `branching.md` `503L` — pre-approval handoff `#101`, unified 5 dimensions & lossless 4-row verdict mapping `#102`, `--paths`/`--diff` + no-`specs/` `#103`, `(resolved per D-22)` `#105`, all-5 `S-25` Workflow 1/`task-merge` & dynamic protected branches `#106`, headless `task-reviewer` note `#108`, DRY `D-22` pointers `#110`; `#110` moved to `in-progress`; `validate-skill.sh` `3/3`, `ci-lint.sh` `227/227` exit `0`).

---

### T41-09 — Remediate `release-prepare` & `release-publish` (`#100`, `#101`)

- [x] **Complete**

**Objective:** Remove publish-time `VERSION`/`README.md` commits and `git commit --amend` from `release-publish`, delegate post-publish QA under `sdd-assistant` (inline standalone only), mark `README.md` version row optional in `release-prepare`, and add the uniform Gate 4 & 5 pre-approval handoff (`#100`, `#101`).

**Expected changes:**
- `skills/release-publish/SKILL.md` (modified — `#100`, `#101`)
- `skills/release-prepare/SKILL.md` (modified — `#100` optional `README.md` row)

**Dependencies:** `T41-04`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing `skills/`.
2. Update `skills/release-publish/SKILL.md`:
   - **`#100`:** Replace `## VERSION File Update` (lines 293–326) with `## VERSION & Clean-Tree Verification` (read-only OS-aware check: `cat VERSION` / `Get-Content VERSION` matches target `<VERSION_WITHOUT_V>` and `git status --short` is clean; if not, stop and return to Stage 1 `release-prepare`; zero `git commit`, zero `git commit --amend`, zero `sync-skill-versions.sh` execution).
   - **`#100`:** In Steps A5, B2, and B9 (and Operating Assumptions), state that under `sdd-assistant`, preflight delegates to `release-preflight-checker` and post-publish QA delegates to `release-qa-reviewer`; run those checks inline only when invoked standalone.
   - **`#101`:** Add uniform DRY pre-approval handoff bullet in Operating Assumptions and 1-line note at Steps A2 & B3 (Gates 4 & 5 exact-payload pre-approval).
3. Update `skills/release-prepare/SKILL.md` Step 6 (`#100`): mark updating `README.md`'s `| **Current Version** |` row explicitly as **optional (when present)** for consumer-repo portability, and note that Stage 1 commits `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, optional `README.md`, and synced `*/SKILL.md` together before Stage 2 PR landing.
4. Validate via `validate-skill.sh` and `ci-lint.sh`; commit, push, and close `#100` citing resolving SHAs (`T41-04`, `T41-09`) and removing `in-progress`.

**Validation:**
```bash
! grep -q 'git commit' skills/release-publish/SKILL.md
grep -q 'release-qa-reviewer' skills/release-publish/SKILL.md
grep -q 'Get-Content VERSION' skills/release-publish/SKILL.md
./scripts/validate-skill.sh skills/release-prepare && ./scripts/validate-skill.sh skills/release-publish && ./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-09` (`EC-41-D3`)

**Task record:** Completed 2026-12-29 (`skills/release-publish/SKILL.md` `385L` — replaced `VERSION File Update` with read-only OS-aware `VERSION & Clean-Tree Verification` [`cat`/`Get-Content`], zero `git commit`/`--amend`/`sync-skill-versions.sh`, mode delegation to `release-preflight-checker` & `release-qa-reviewer` `#100`, DRY Gate 4/5 pre-approval handoff `#101`; `skills/release-prepare/SKILL.md` `377L` — optional `README.md` row when present & Stage 1 combined commit note `#100`; `validate-skill.sh` `2/2`, `ci-lint.sh` `227/227` exit `0`).

---

### T41-10 — Remediate `sdd-rotate-phase`, `sdd-status` & 6 SDD Authoring Skills (`#98`, `#99`, `#101`, `#108`)

- [x] **Complete**

**Objective:** Remove `CHANGELOG.md` writes from `sdd-rotate-phase` and `sdd-status --sync` (`#99`), document caller-supplied `date` (`#98`), add `sdd-status --sync` pre-approval handoff (`#101`), and add compact Check-8-safe headless delegation notes across all 8 SDD lifecycle skills (`#108`).

**Expected changes:**
- `skills/sdd-rotate-phase/SKILL.md`, `references/rotation-checklist.md`, `references/phase-rotation-patterns.md` (modified — `#98`, `#99`, `#108`)
- `skills/sdd-status/SKILL.md`, `references/status-commit-guide.md`, `README.md` (modified — `#99`, `#101`)
- `skills/{sdd-governance,sdd-constitution,sdd-requirements,sdd-plan,sdd-tasks,sdd-validation}/SKILL.md` (modified — `#98`, `#108`)

**Dependencies:** `T41-04`, `T41-05`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing `skills/`.
2. Update `skills/sdd-rotate-phase/` (`SKILL.md` + `references/{rotation-checklist,phase-rotation-patterns}.md`):
   - **`#99`:** Remove `CHANGELOG.md` from Mandatory Rules, Closeout Modes table, Step 6.3, Step 7.2 staging list, and Hand-off; add 1-line pointer that `CHANGELOG.md` is owned solely by `release-prepare`.
   - **`#98` & `#108`:** Add compact headless Operating Assumptions bullet for `sdd-snapshot-agent` (caller supplies `stage`, `date`, `scaffold_next`, and rotation approval; skip Step 3 prompt & shell/git commands; return missing inputs as blocking warnings) and mark Step 7.2 as **standalone/parent-only** (under `sdd-assistant`, parent commits/pushes/opens PR via `git-workflows` behind Gates 1/5/2/3).
3. Update `skills/sdd-status/` (`SKILL.md`, `references/status-commit-guide.md`, `README.md`):
   - **`#99`:** Remove `CHANGELOG.md` updates from description, Operating Assumptions, Mandatory Rules, and `--sync` Step 2 (`--sync` checkpoints confirmed `tasks.md` markers + gated commit message only).
   - **`#101`:** Add uniform DRY pre-approval handoff bullet for `--sync` Gate 1 (`C-15`) / Gate 5 (`C-19`).
4. Add compact 2-line headless Operating Assumptions bullets (Check-8 safe, keeping every `SKILL.md <= 500` lines) to:
   - `sdd-governance`, `sdd-constitution`, `sdd-requirements` (delegated to `sdd-spec-author`: use caller-supplied `date` per `#98` and pre-approved `D-21`/scope/overwrite flags; skip shell commands and `ask_followup_question`; return missing inputs/approvals as blocking JSON warnings/fail status).
   - `sdd-plan`, `sdd-tasks`, `sdd-validation` (delegated to `sdd-phase-planner`: caller supplies phase/scope/approvals; skip `ask_followup_question` and mutating git commands; return ambiguities/cycles/`> 1,000L` as structured warnings).
5. Validate all 8 skills via `validate-skill.sh` and `ci-lint.sh`; commit, push, and close `#98`, `#99`, `#101` (once `T41-08` & `T41-09` are pushed) citing all resolving commit SHAs and removing `in-progress`.

**Validation:**
```bash
for d in sdd-rotate-phase sdd-status sdd-governance sdd-constitution sdd-requirements sdd-plan sdd-tasks sdd-validation; do
  ./scripts/validate-skill.sh "skills/${d}"
done
! grep -q 'Phase <NN> Complete' skills/sdd-rotate-phase/SKILL.md
! grep -q '### In Progress' skills/sdd-status/SKILL.md
grep -q 'parent-only' skills/sdd-rotate-phase/SKILL.md
./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-10` (`EC-41-D4`)

**Task record:** Completed 2026-12-29 (`skills/sdd-rotate-phase/` `SKILL.md` `328L` + 2 refs — removed `CHANGELOG.md` writes `#99`, caller-supplied `date` `#98`, headless `sdd-snapshot-agent` bullet & Step 7.2 `parent-only` `#108`; `skills/sdd-status/` `SKILL.md` `302L` + ref/README — removed `CHANGELOG.md` writes `#99`, Gate 1/5 handoff `#101`; 6 SDD authoring `SKILL.md` `196L`–`266L` — Check-8-safe headless bullets `#98`/`#108`; `validate-skill.sh` `8/8`, `ci-lint.sh` `227/227` exit `0`).

---

### T41-11 — Remediate `task-verify` & `task-implement` (`#108`, `#109`)

- [x] **Complete**

**Objective:** Standardize `Validation` block terminology (retaining legacy parse tolerance), add DRY `D-25` Step 1.5 branch-name inference, qualify `task-implement:117` as standalone, and add compact headless delegation notes for `task-verifier` and `task-implementer`.

**Expected changes:**
- `skills/task-verify/{SKILL.md,README.md,references/troubleshooting.md,templates/verification-report.md}` (modified — `#108`, `#109`)
- `skills/task-implement/{SKILL.md,README.md,evals/evals.json}` (modified — `#108`, `#109`)

**Dependencies:** `T41-03`, `T41-04`, `T41-06`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing `skills/`.
2. Update `skills/task-verify/` (`SKILL.md`, `README.md`, `references/troubleshooting.md`, `templates/verification-report.md`):
   - Replace `"Verification block"` with `"Validation block"` across frontmatter, headings, prose, README, troubleshooting, and template — keeping `(or legacy **Verification:**)` only at Step 1's parse line (`#109`).
   - Add concise **Step 1.5** (`git branch --show-current` matching `^(feature/)?phase[-/]?0*([0-9]+)`) to Step 1's `D-25` block (`#109`).
   - Add compact headless Operating Assumptions bullet for `task-verifier` (`#108`: skip `ask_followup_question`, return ambiguities/missing files in `blocking_issues`).
3. Update `skills/task-implement/` (`SKILL.md`, `README.md`, `evals/evals.json`):
   - Replace `"Verification block"` with `"Validation block"` (keeping `(or legacy **Verification:**)` only at Step 1's parse line) and add concise **Step 1.5** to Step 1's `D-25` block (`#109`).
   - Qualify line 117 (`#109`): *"In standalone use, do not run `task-verify` or `git-workflows` automatically — leave that to the user (under `sdd-assistant`, the parent advances to Stages 2–4)."*
   - Add compact headless Operating Assumptions bullet for `task-implementer` (`#108`: skip `ask_followup_question`, return ambiguities/unmet deps in `blocking_issues`).
4. Validate JSON, `validate-skill.sh`, `ci-lint.sh`; commit, push, and close `#108` and `#109` (once all dependent tasks are pushed) citing every resolving commit SHA and removing `in-progress`.

**Validation:**
```bash
! grep -rn 'Verification block' skills/ agent_personas/ rules/ modes/
grep -q 'Step 1.5' skills/task-verify/SKILL.md skills/task-implement/SKILL.md
grep -q 'standalone use' skills/task-implement/SKILL.md
python3 -m json.tool skills/task-implement/evals/evals.json >/dev/null
./scripts/validate-skill.sh skills/task-verify && ./scripts/validate-skill.sh skills/task-implement && ./scripts/ci-lint.sh
```
Expected: all checks exit `0`.

**Gate:** `V41-11` (`EC-41-D5`)

**Task record:** Completed 2026-12-29 (`skills/task-verify/` `SKILL.md` `133L` + README/troubleshooting/template; `skills/task-implement/` `SKILL.md` `132L` + README/evals — `Verification block` → `Validation block` keeping legacy parse tolerance only, DRY `D-25` Step 1.5, `task-implement` standalone qualifier `#109`, Check-8-safe headless bullets `#108`; zero `Verification block` across `skills/`, `agent_personas/`, `rules/`, `modes/`; `validate-skill.sh` `2/2`, `json.tool`, `ci-lint.sh` `227/227` exit `0`).

---

## Workstream E — Governance Synchronization & Full Validation

### T41-12 — Synchronize All Governance Files, Docs & Living Specs

- [x] **Complete**

**Objective:** Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md` (`Architecture Overview`), and `specs/spec-index.md` (`SPEC-233`–`SPEC-242` → `Implemented`) with the post-Phase-41 codebase state.

**Expected changes:**
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md` (modified)
- `README.md` (modified — keep `Current Version` at `1.34.0` until `T41-14`)
- `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md` (modified)
- `specs/plan.md` (modified — `Architecture Overview` updated; keep Phase 41 Roadmap row `🔵 In Progress` until `T41-15`)
- `specs/spec-index.md` (modified — promote `SPEC-233`–`SPEC-242` to `Implemented`)

**Dependencies:** `T41-07`, `T41-08`, `T41-09`, `T41-10`, `T41-11`

**Implementation Steps:**
1. Update all 6 `AGENTS.md` files (per `specs/constitution.md` §9.3) reflecting `50` always-on + `45` conditional rules (`95` total), `gh-cli-workflows` issue-reading & issue-to-plan workflow (`templates/issue-remediation-plan.md`), `modes/sdd-assistant.yaml` Gate Pre-Approval Handoff / Headless Delegated Execution / Runner Input Derivation / Issue-to-Plan workflow, updated persona contracts, and `227` Pass-5 scanned files.
2. Update `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` only).
3. Promote `SPEC-233`–`SPEC-242` from `Planned` to `Implemented` in `specs/spec-index.md` and append a dated Version History bullet (`date +%Y-%m-%d`).

**Validation:**
```bash
grep -q 'issue-remediation-plan' skills/AGENTS.md docs/ARCHITECTURE.md
grep -q '50 always-on' AGENTS.md rules/AGENTS.md docs/ARCHITECTURE.md
test "$(grep -cE '^\| SPEC-2(3[3-9]|4[0-2]) .*Implemented' specs/spec-index.md)" -eq 10
```
Expected: all checks exit `0`.

**Gate:** `V41-12` (`EC-41-E1`)

**Task record:** Completed 2026-12-29 (`12` governance/docs files synced — all 6 `AGENTS.md`, `README.md` [keeping `Current Version` at `1.34.0`], `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md` [`Architecture Overview` only; Phase 41 `🔵 In Progress`], `specs/spec-index.md` [`v6.11`, `SPEC-233`–`SPEC-242` `10/10 Implemented`]; validation greps `issue-remediation-plan`, `50 always-on`, and `10` `Implemented` specs all exit `0`).

---

### T41-13 — Full CI Suite, GitHub Issue Lifecycle, DRY/Portability/OS-Awareness & Line-Limit Audits

- [x] **Complete**

**Objective:** Verify the entire CI suite passes with zero errors, confirm all 13 GitHub issues (`#98`–`#110`) are closed citing resolving commit SHAs with zero lingering `in-progress` labels, and pass DRY, post-install portability, OS-awareness, line-limit, and frozen-history audits.

**Expected changes:**
- No source edits expected (verification-only task; fix any defects before completing)

**Dependencies:** `T41-12`

**Implementation Steps:**
1. Run full CI suite:
   `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Audit GitHub issue lifecycle for `#98`–`#110`: confirm `0` open in `#98`–`#110`, `0` issues with `in-progress` label, and all `13/13` closed with comments citing resolving commit SHA(s).
3. Run DRY, portability, and OS-awareness checks: zero `Verification block`, zero hardcoded `default: main` in Release Pipeline, zero `git commit` in `release-publish/SKILL.md`, paired Bash/PowerShell commands & `~/.bob/` ↔ `$HOME\.bob\` paths, and Pass 5 clean across all `227` files.
4. Verify line limits (`specs/phases/phase-41/{plan,tasks}.md <= 1,000` lines; all 23 `skills/*/SKILL.md <= 500` lines) and zero diff on frozen `specs/phases/phase-01` through `specs/phases/phase-40` vs `d20fb5b`.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
wc -l specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md
test -z "$(git diff --name-status d20fb5b -- specs/phases/phase-01 specs/phases/phase-40)"
gh issue list --state open --json number --jq '[.[] | select(.number >= 98 and .number <= 110)] | length'
gh issue list --label in-progress --state all --json number --jq 'length'
```
Expected: full CI exit `0`, both phase files `<= 1000`, frozen diff empty, `0` open in `#98`–`#110`, `0` `in-progress`.

**Gate:** `V41-13`, `V41-14` (`EC-41-E2`, `EC-41-E3`)

**Task record:** Completed 2026-12-29 (full CI suite exited `0` — `ci-lint.sh` Passes 1–5 [`23/23` skills, `21/21` phase specs, `95` rules `50/45`, `227` portable files = `42` primary + `185` support], `ci-validate.sh` `23/23`, `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`, `ci-test.sh all` [`13/13` gh, `24/24` commit, `10/10` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `21/21` `.sh` syntax, `pwsh` skipped locally]; GitHub audit: `0` open in `#98`–`#110`, `0` `in-progress`, `13/13` closed citing SHAs; DRY/portability/OS-awareness checks PASS; `phase-41/plan.md` `162L`, `phase-41/tasks.md` `688L`, max `SKILL.md` `420L`; empty frozen diff vs `d20fb5b`).

---

## Workstream F — Release `v1.35.0` & Freeze-in-Place Closeout

### T41-14 — Record Pre-Tag Gates, Mitigate Risks, Bump `VERSION` → `1.35.0` & Dry-Run Release

- [x] **Complete**

**Objective:** Close pre-tag gates `V41-01`–`V41-14`, transition `RSK-P41-01`–`RSK-P41-06` to `🟢 Mitigated`, bump `VERSION` and `README.md` to `1.35.0`, sync all 23 `SKILL.md` files, update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, and dry-run the release script.

**Expected changes:**
- `specs/phases/phase-41/validation.md` (modified — record `V41-01`–`V41-14` `✅ PASS`)
- `specs/risk-register.md` (modified — `RSK-P41-01`–`RSK-P41-06` → `🟢 Mitigated`)
- `VERSION`, `README.md`, `skills/*/SKILL.md` (`23` files), `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` (modified)

**Dependencies:** `T41-13`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`). Record evidence for `V41-01`–`V41-14` in `specs/phases/phase-41/validation.md` and mitigate `RSK-P41-01`–`RSK-P41-06` in `specs/risk-register.md` (`0` open `🔴` risks).
2. Bump `VERSION` to `1.35.0`, update `README.md` `Current Version` to `1.35.0`, and run `./scripts/sync-skill-versions.sh` (`23/23` `SKILL.md` → `"1.35.0"`).
3. Draft `release-notes/RELEASE_NOTES.md` (`## [v1.35.0] - YYYY-MM-DD`), validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`, and prepend into `CHANGELOG.md` via `./scripts/cleanup.sh`.
4. Run full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) and rehearse `./scripts/release.sh --dry-run 1.35.0`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.35.0"
test "$(grep -h '^  version:' skills/*/SKILL.md | grep -c '"1.35.0"')" -eq 23
grep -c "\[v1.35.0\]" CHANGELOG.md
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
./scripts/release.sh --dry-run 1.35.0
test "$(grep -c '^| RSK-.*🔴 Open' specs/risk-register.md)" -eq 0
```
Expected: `1.35.0`, `23`, `1`, validation OK, dry-run exit `0`, `0` open `🔴` risks.

**Gate:** `V41-14`, `V41-15`, `V41-16` (`EC-41-E3`, `EC-41-F1`, `EC-41-F2`)

**Task record:** Completed 2026-12-29 (recorded `V41-01`–`V41-14` `✅ PASS` in `validation.md` [`14/17`], mitigated `RSK-P41-01`–`RSK-P41-06` & `V-RSK-P41-01..06` [`0` open `🔴` risks], bumped `VERSION` & `README.md` → `1.35.0`, synced `23/23` `skills/*/SKILL.md` → `"1.35.0"`, drafted `release-notes/RELEASE_NOTES.md` & prepended `[v1.35.0]` into `CHANGELOG.md` [`validate-changelog.sh` OK, `cleanup.sh` idempotent]; full CI and clean-tree `./scripts/release.sh --dry-run 1.35.0` exit `0`).

---

### T41-15 — Merge Release PR, Publish `v1.35.0` & Freeze Phase 41 in Place

- [x] **Complete**

**Objective:** Land the Phase 41 PR onto `main` after all GitHub Actions checks pass, publish annotated tag `v1.35.0` and GitHub Release, close release gates `V41-15`–`V41-17`, and freeze Phase 41 in place with 7-section `notes.md` via `chore/phase-41-closeout`.

**Expected changes:**
- `specs/phases/phase-41/{plan,tasks,validation}.md` (modified — `Status: 🔒 Frozen`, `V41-15`–`V41-17` `✅ PASS`)
- `specs/phases/phase-41/notes.md` (created — 7-section retrospective)
- `specs/plan.md`, `specs/phases/README.md` (modified — Phase 41 `✅ Complete` / `🔒 Frozen`)

**Dependencies:** `T41-14`

**Implementation Steps:**
1. Open and merge the Phase 41 PR into `main` (behind Gates 2 & 3 after all GitHub Actions checks pass); fast-forward local `main`.
2. Behind Gates 4 & 5, create and push annotated tag `v1.35.0` and publish GitHub Release `v1.35.0` with `release-notes/RELEASE_NOTES.md`; verify via `git ls-remote --tags origin refs/tags/v1.35.0` and `gh release view v1.35.0`.
3. Cut `chore/phase-41-closeout` from `main`, record `V41-15`–`V41-17` `✅ PASS`, flip `specs/phases/phase-41/{plan,tasks,validation}.md` to `Status: 🔒 Frozen` in place, author 7-section `specs/phases/phase-41/notes.md` (`date +%Y-%m-%d`), update `specs/plan.md` (Phase 41 → `✅ Complete`) and `specs/phases/README.md`, and land via PR.

**Validation:**
```bash
git tag -l v1.35.0
gh release view v1.35.0 --json tagName --jq '.tagName'
test -s specs/phases/phase-41/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-41/plan.md specs/phases/phase-41/tasks.md specs/phases/phase-41/validation.md
grep -E "^\| V41-" specs/phases/phase-41/validation.md | grep -vc "✅ PAS[S]"
```
Expected: `v1.35.0`, `v1.35.0`, non-empty `notes.md`, `1` frozen header per file, `0` pending gates.

**Gate:** `V41-15`, `V41-16`, `V41-17` (`EC-41-F1`, `EC-41-F2`, `EC-41-F3`)

**Task record:** Completed 2026-12-29 (Release PR `#112` passed all 3 CI checks on first run [`Agent Persona Lint/lint` `14s`, `Skill Lint/lint` `1m21s`, `Skill Eval/Validate changed skill directories` `1m48s`] and rebase-merged onto `main` [`aeff40f`..`17d9386`]; annotated tag `v1.35.0` [tag object `529a5eb`, commit `17d9386`] & GitHub Release published; `13/13` issues [`#98`–`#110`] closed citing resolving SHAs [`0` open, `0` `in-progress`]; closed `V41-15`–`V41-17` [`17/17`], froze `specs/phases/phase-41/{plan,tasks,validation}.md` in place [`Status: 🔒 Frozen`], created 7-section `specs/phases/phase-41/notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P41-07` via `chore/phase-41-closeout`).
