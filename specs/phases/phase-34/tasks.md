# Current Tasks — sdd-workflower-agent

**Phase:** 34 — Agent Persona Consolidation, Task Execution Personas, `allowedSubagents` Mode Configuration & Rule Consolidation

**Version:** 1.27.0 → 1.28.0

**Target Release:** `v1.28.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-34/tasks.md` and is never moved on phase rotation. At Phase 34 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-33/tasks.md`](../phase-33/tasks.md). Never modify frozen phase directories.

---

## Phase 34 — Agent Persona Consolidation, Task Personas, `allowedSubagents` & Rule Consolidation

### Overview

Phase 34 eliminates responsibility overlap and over-fragmentation in `agent_personas/` (narrowing
`sdd-phase-planner`, merging `sdd-status-analyzer` into `sdd-spec-validator` with Step 1.5
inference, and consolidating the 3 `release-preflight-*` wrappers into `release-preflight-checker`),
adds three task-lifecycle personas (`task-reviewer`, `task-verifier`, and `task-implementer` with
full single-task `groups:` scoping), consolidates all non-critical rules out of
`modes/sdd-workflower.yaml` into `rules/sdd-rules.md` while reformatting every rule bullet to
`- (Letter-##) <Rule-definition>`, replaces the prose persona list in `modes/sdd-workflower.yaml`
with IBM Bob's native `allowedSubagents:` flat YAML list plus mandatory per-workflow subagent
delegation (`templates/modes/mode-template.yaml`), updates installer `--clean` / `-Clean` for the
4 retired personas, and publishes `v1.28.0` (`1.27.0` → `1.28.0`, MINOR). Net repository totals
remain **20 skills**, **15 agent personas**, and **1 rule file**.

**Workstreams:**
- **A — Governance Decisions & Constitution:** 2 tasks (`T34-01`–`T34-02`)
- **B — SDD & Release Persona Consolidation:** 2 tasks (`T34-03`–`T34-04`)
- **C — New Task Execution & Review Personas:** 3 tasks (`T34-05`–`T34-07`)
- **D — Rules Consolidation, Mode `allowedSubagents`, Installers & Docs Sync:** 3 tasks (`T34-08`–`T34-10`)
- **E — Validation & Quality Gates:** 2 tasks (`T34-11`–`T34-12`)
- **F — Release `v1.28.0` & Freeze-in-Place Closeout:** 2 tasks (`T34-13`–`T34-14`)

### Task Index

Tasks are ordered strictly by dependency tier (Tier 0 first, ascending; ties sorted by task ID).
No task depends on a task appearing below it. Mark `[x]` only after implementation and the
task's Validation block pass (Rule C-12).

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T34-01 | Record `DEC-P34-01`–`DEC-P34-06`, `RSK-P34-01`–`RSK-P34-06`, and `SPEC-182`–`SPEC-187` | A | — | [x] |
| T34-02 | Amend `specs/constitution.md` (§2.5 prefix rule format & ID ranges; §7.6 updated 15-persona roster & `allowedSubagents`) | A | T34-01 | [x] |
| T34-03 | Narrow `sdd-phase-planner.md`, merge `sdd-status-analyzer` into `sdd-spec-validator.md` (+ Step 1.5), and remove `sdd-status-analyzer.md` | B | T34-01 | [x] |
| T34-04 | Consolidate 3 `release-preflight-*.md` personas into `release-preflight-checker.md` and remove legacy files | B | T34-01 | [x] |
| T34-05 | Create `agent_personas/task-reviewer.md` (read-only 5-dimension PR/diff reviewer) | C | T34-01 | [x] |
| T34-06 | Create `agent_personas/task-verifier.md` (language-agnostic task verification runner) | C | T34-01 | [x] |
| T34-07 | Create `agent_personas/task-implementer.md` (full single-task implementation persona with scoped `groups:`) | C | T34-01 | [x] |
| T34-08 | Consolidate non-critical mode rules into `rules/sdd-rules.md` (`C-20`, `D-24`–`D-26`), reformat all rules to `- (Letter-##) <Rule-definition>`, and update `rules/AGENTS.md` | D | T34-01 | [x] |
| T34-09 | Update `modes/sdd-workflower.yaml` (critical rules only, `allowedSubagents:`, mandatory delegation & per-workflow subagents) and `install.sh` / `install.ps1` (`--clean`) | D | T34-03, T34-04, T34-05, T34-06, T34-07, T34-08 | [x] |
| T34-10 | Synchronize `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` | D | T34-02, T34-09 | [x] |
| T34-11 | Run full CI suite, rules format & mode `allowedSubagents` checks, installer dry runs (`--dry-run` & `--clean`), line-count & frozen-history audit | E | T34-10 | [x] |
| T34-12 | Record pre-tag gates `V34-01`–`V34-11` in `specs/phases/phase-34/validation.md` and mitigate `RSK-P34-*` | E | T34-11 | [x] |
| T34-13 | Bump `VERSION` to `1.28.0`, sync 20 skills, update `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | T34-12 | [x] |
| T34-14 | Merge release PR, tag & publish `v1.28.0`, close `V34-12`–`V34-14`, freeze Phase 34 & write `notes.md` | F | T34-13 | [x] |

**Parallel opportunities:** `T34-02`, `T34-03`, `T34-04`, `T34-05`, `T34-06`, `T34-07`, and `T34-08`
operate on disjoint files and can run in parallel once `T34-01` completes.

**Conventions for every task:**
- Branch per task (`feature/<task-id-lowercase>`) or branch-per-phase (`phase/34-persona-consolidation-allowed-subagents`). Baseline commit: `b2db00c`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6) before creating or modifying any file under `agent_personas/`.
- Keep `specs/phases/phase-34/plan.md` and `tasks.md` ≤ 1,000 lines (§2.6); never modify frozen `specs/phases/phase-01/`–`phase-33/`.
- Run `date +%Y-%m-%d` before writing any dated content (Rule C-05); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Decisions & Constitution

### T34-01 — Record `DEC-P34-01`–`DEC-P34-06`, `RSK-P34-01`–`RSK-P34-06`, and `SPEC-182`–`SPEC-187`

- [x] **Complete**

**Objective:** Lock all Phase 34 architectural decisions, risks, and capability spec entries in the repo-wide governance registers before modifying personas, rules, mode config, or installers.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P34-01` through `DEC-P34-06`)
- `specs/risk-register.md` (modified — add `RSK-P34-01` through `RSK-P34-06`)
- `specs/spec-index.md` (modified — add `SPEC-182` through `SPEC-187` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and append to `specs/decisions.md` (strictly append-only):
   - `DEC-P34-01`: Narrow `sdd-phase-planner` to `create | update` (`plan.md`, `tasks.md`, `validation.md`); make `sdd-snapshot-agent` sole owner of phase closeout.
   - `DEC-P34-02`: Merge `sdd-status-analyzer` into `sdd-spec-validator` (`scope: "status-only"` + Step 1.5 branch-name inference) and retire `sdd-status-analyzer.md`.
   - `DEC-P34-03`: Consolidate `release-preflight-clean-tree`, `release-preflight-tag-check`, and `release-preflight-test-suite` into a single language-agnostic `release-preflight-checker`.
   - `DEC-P34-04`: Introduce `task-reviewer`, `task-verifier`, and `task-implementer` personas with least-privilege `groups:` (`task-implementer`: `read`, `edit`, `execute`, `mcp`, `skill`, `todo`; excludes `mode`, `subagent`, `subtask`, `workflow`).
   - `DEC-P34-05`: Replace prose persona list in `modes/sdd-workflower.yaml` with IBM Bob `allowedSubagents:` flat block-list, adopt `templates/modes/mode-template.yaml`'s mandatory subagent delegation contract with explicit per-workflow subagent assignments in `customInstructions` (keeping `skills/` subagent-free per `DEC-P31-01`), and `MINOR` release `v1.28.0` with `--clean` upgrade guidance for 4 retired personas.
   - `DEC-P34-06`: Trim inline rules in `modes/sdd-workflower.yaml` to the most critical orchestrator rules only, consolidate all remaining rules into `rules/sdd-rules.md` (appending `C-20` and `D-24`–`D-26` without renumbering existing IDs), and standardize every rule bullet to `- (Letter-##) <Rule-definition>`.
2. Add `RSK-P34-01`–`RSK-P34-06` to `specs/risk-register.md` (stale retired personas on user machines; `task-implementer` over-broad tool/git mutation risk; `allowedSubagents` YAML schema mismatch with IBM Bob; loss of per-task status output after retiring `sdd-status-analyzer`; dangling references to retired personas in docs/mode; rule omission or ID drift during mode-to-rules consolidation and `- (Letter-##)` reformatting).
3. Register `SPEC-182`–`SPEC-187` as `Planned` in `specs/spec-index.md`.

**Validation:**
```bash
grep -c "^## DEC-P34-" specs/decisions.md
grep -c "^| RSK-P34-" specs/risk-register.md
grep -cE "^\| SPEC-18[2-7] " specs/spec-index.md
```
Expected: `6`, `6`, `6` (zero historical entries deleted).

**Gate:** `V34-01` (`EC-34-A1`)
**Task record:** Verified 2026-12-24 — `DEC-P34-*` (`6`), `RSK-P34-*` (`6`), `SPEC-182`–`SPEC-187` (`6`) appended with zero historical deletions (`V34-01` PASS).

---

### T34-02 — Amend `specs/constitution.md` (§2.5 Prefix Rule Format & §7.6 Updated 15-Persona Roster)

- [x] **Complete**

**Objective:** Update `specs/constitution.md` (v1.18 → v1.19) to reflect the consolidated `rules/sdd-rules.md` prefix format and ID ranges (§2.5) and the updated 15-persona inventory + `allowedSubagents` mode governance (§7.6).

**Expected changes:**
- `specs/constitution.md` (modified — §2.5, §7.6, and Version History)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Read `specs/constitution.md` §2.5, §7.6, and the Version History table.
2. Update §2.5: update ID ranges (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`), document the canonical prefix bullet format `- (<PREFIX>-<NN>) <Rule-definition>`, and note that `modes/sdd-workflower.yaml` keeps only critical orchestrator rules inline while deferring all other rules to `rules/sdd-rules.md`.
3. Update §7.6: document the 4 retired personas, 4 new personas, `allowedSubagents:` flat block-list requirement, and explicit per-workflow subagent assignments in `modes/sdd-workflower.yaml`.
4. Run `date +%Y-%m-%d` and append Version History entry `1.19` (`Phase 34 — v1.28.0`).

**Validation:**
```bash
grep -q "1.19" specs/constitution.md && grep -q "allowedSubagents" specs/constitution.md && grep -q "C-20" specs/constitution.md && grep -q "D-26" specs/constitution.md
```
Expected: exit 0.

**Gate:** `V34-02` (`EC-34-A2`)
**Task record:** Verified 2026-12-24 — `specs/constitution.md` amended v1.18 → v1.19 (§2.5 prefix rule format & `C-00`–`C-20`/`D-01`–`D-26`; §7.6 updated 15-persona roster & `allowedSubagents`; `V34-02` PASS).

---

## Workstream B — SDD & Release Persona Consolidation

### T34-03 — Narrow `sdd-phase-planner.md`, Merge `sdd-status-analyzer` into `sdd-spec-validator.md` (+ Step 1.5), and Remove `sdd-status-analyzer.md`

- [x] **Complete**

**Objective:** Eliminate SDD persona overlap by making `sdd-snapshot-agent` the sole owner of phase closeout and unifying read-only status/validation into `sdd-spec-validator`.

**Expected changes:**
- `agent_personas/sdd-phase-planner.md` (modified)
- `agent_personas/sdd-spec-validator.md` (modified)
- `agent_personas/sdd-status-analyzer.md` (deleted)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Consult `use_skill("subagent-creator")` per `specs/constitution.md` §7.6.
2. Edit `agent_personas/sdd-phase-planner.md`:
   - Narrow `description`, identity, Mode A/B, and `operation` contract to `create | update` for `plan.md`, `tasks.md`, and `validation.md` only.
   - Remove all `freeze`, `notes.md`, and `use_skill("sdd-rotate-phase")` instructions; note that phase freeze and `notes.md` belong exclusively to `sdd-snapshot-agent`.
   - Remove `"notes.md"` from `line_counts` in `## Output Constraints`.
3. Edit `agent_personas/sdd-spec-validator.md`:
   - Add **Step 1.5 — Branch-name inference** (`^(feature/)?phase[-/]?0*([0-9]+)`) to its deterministic phase resolution (using caller-supplied branch name or read-only `.git/HEAD` since it omits `execute`).
   - Add `scope: "status-only"` alongside `full`, `phase-only`, and `root-only` so callers can request a fast `tasks.md` checkbox breakdown without running full 5-spec validation.
   - Extend `## Output Constraints` with a `tasks` array (`id`, `title`, `status`, `workstream`), `in_progress_ids`, and `next_pending_id` so no capability from `sdd-status-analyzer` is lost.
4. Delete `agent_personas/sdd-status-analyzer.md`.
5. Validate both modified personas with `scripts/validate_agent.py`.

**Validation:**
```bash
test ! -f agent_personas/sdd-status-analyzer.md
! grep -qi "sdd-rotate-phase\|notes\.md" agent_personas/sdd-phase-planner.md
grep -q "status-only" agent_personas/sdd-spec-validator.md
grep -q "Step 1.5" agent_personas/sdd-spec-validator.md
./scripts/ci-validate-personas.sh
```
Expected: all checks pass, exit 0.

**Gate:** `V34-03` (`EC-34-B1`)
**Task record:** Verified 2026-12-24 — `sdd-phase-planner.md` narrowed to `create | update` (0 `sdd-rotate-phase`/`notes.md` refs); `sdd-spec-validator.md` adds `scope: "status-only"`, Step 1.5, & full status schema; `sdd-status-analyzer.md` deleted; `ci-validate-personas.sh` 15/15 PASS (`V34-03` PASS).

---

### T34-04 — Consolidate 3 `release-preflight-*.md` Personas into `release-preflight-checker.md` and Remove Legacy Files

- [x] **Complete**

**Objective:** Replace the 3 single-command release preflight personas with one consolidated, language-agnostic `release-preflight-checker.md`.

**Expected changes:**
- `agent_personas/release-preflight-checker.md` (created)
- `agent_personas/release-preflight-clean-tree.md` (deleted)
- `agent_personas/release-preflight-tag-check.md` (deleted)
- `agent_personas/release-preflight-test-suite.md` (deleted)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Consult `use_skill("subagent-creator")` per `specs/constitution.md` §7.6.
2. Author `agent_personas/release-preflight-checker.md`:
   - Frontmatter: `name: release-preflight-checker`, single-line `description`, multi-line `groups:` (`read`, `execute`).
   - Inputs: `version` (required for `tag-check`/`all`), optional `scope` (`clean-tree | tag-check | test-suite | all`, default `all`), optional `test_command`.
   - Checks: `clean-tree` (`git status --short`), `tag-check` (`git tag --list "<VERSION>"`), and `test-suite` (explicit `test_command` or dynamic manifest discovery per `D-22` — never hardcode `go test ./...`).
   - Behaviour rules: strictly read-only on repo files and git refs; truncate test output to last 20 lines.
   - Final section `## Output Constraints`: structured JSON contract with `overall_status`, `version`, `checks`, `blocking_issues`, and `summary`.
3. Delete `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md`.
4. Validate with `scripts/ci-validate-personas.sh`.

**Validation:**
```bash
test -f agent_personas/release-preflight-checker.md
test ! -f agent_personas/release-preflight-clean-tree.md
test ! -f agent_personas/release-preflight-tag-check.md
test ! -f agent_personas/release-preflight-test-suite.md
! grep -q "go test \./\.\.\." agent_personas/release-preflight-checker.md
./scripts/ci-validate-personas.sh
```
Expected: all checks pass, exit 0.

**Gate:** `V34-04` (`EC-34-B2`)
**Task record:** Verified 2026-12-24 — `release-preflight-checker.md` created (language-agnostic, 0 `go test ./...`); 3 legacy `release-preflight-*.md` deleted; `ci-validate-personas.sh` 15/15 PASS (`V34-04` PASS).

---

## Workstream C — New Task Execution & Review Personas

### T34-05 — Create `agent_personas/task-reviewer.md` (Read-Only 5-Dimension PR/Diff Reviewer)

- [x] **Complete**

**Objective:** Add an independent, strictly read-only code review persona aligned with `task-merge` to review task or phase diffs without author bias.

**Expected changes:**
- `agent_personas/task-reviewer.md` (created)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Consult `use_skill("subagent-creator")` per `specs/constitution.md` §7.6.
2. Author `agent_personas/task-reviewer.md`:
   - Frontmatter: `name: task-reviewer`, single-line `description`, multi-line `groups:` (`read`, `execute`, `skill`).
   - Inputs: `task_id` or `phase` / `pr_number`, optional `base_branch`.
   - Task workflow: call `use_skill("task-merge")` for the 5 review dimensions against `specs/constitution.md`, `rules/sdd-rules.md`, and active `tasks.md`; inspect diff via read-only `git diff <base>...HEAD` or `gh pr diff <pr>`; verify phase-PR completion criteria on phase branches.
   - Behaviour rules: strictly read-only — never modify files, never run `git commit`/`git push`/`gh pr merge`; never approve when blocking spec/rule violations exist.
   - Final section `## Output Constraints`: structured JSON object (`verdict: "approve | request-changes | comment"`, `scope`, `dimensions`, `blocking_findings`, `non_blocking_findings`, `summary`).
3. Validate with `scripts/ci-validate-personas.sh`.

**Validation:**
```bash
test -f agent_personas/task-reviewer.md && grep -q 'use_skill("task-merge")' agent_personas/task-reviewer.md && ./scripts/ci-validate-personas.sh
```
Expected: exit 0.

**Gate:** `V34-05` (`EC-34-C1`)
**Task record:** Verified 2026-12-24 — `agent_personas/task-reviewer.md` created (`read`, `execute`, `skill`; `use_skill("task-merge")`; 5-dimension read-only reviewer); `ci-validate-personas.sh` 15/15 PASS (`V34-05` part 1/2).

---

### T34-06 — Create `agent_personas/task-verifier.md` (Language-Agnostic Task Verification Runner)

- [x] **Complete**

**Objective:** Add a language-agnostic, headless task verification persona aligned with `task-verify` and `D-22` that produces structured evidence for `tasks.md` and `validation.md`.

**Expected changes:**
- `agent_personas/task-verifier.md` (created)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Consult `use_skill("subagent-creator")` per `specs/constitution.md` §7.6.
2. Author `agent_personas/task-verifier.md`:
   - Frontmatter: `name: task-verifier`, single-line `description`, multi-line `groups:` (`read`, `execute`, `skill`).
   - Inputs: `task_id` (required), optional `phase`, optional `run_full_suite` (boolean).
   - Task workflow: call `use_skill("task-verify")`; resolve active `specs/phases/phase-<NN>/tasks.md` via Step 1 / Step 1.5 / Step 2 / Step 3 (`D-25`); discover project toolchain dynamically per `D-22`; run `date +%Y-%m-%d`; execute every command in the task's `**Validation:**` block (and optional project test suite); never modify source files or flip checkboxes.
   - Behaviour rules: strictly read-only on repo files and git state; never invent command outputs or exit codes; report exact exit codes and concise stdout/stderr excerpts.
   - Final section `## Output Constraints`: structured JSON object (`task_id`, `phase`, `date`, `overall_status: "pass | fail | blocked"`, `commands_run`, `suggested_task_record`, `blocking_issues`).
3. Validate with `scripts/ci-validate-personas.sh`.

**Validation:**
```bash
test -f agent_personas/task-verifier.md && grep -q 'use_skill("task-verify")' agent_personas/task-verifier.md && ./scripts/ci-validate-personas.sh
```
Expected: exit 0.

**Gate:** `V34-05` (`EC-34-C1`)
**Task record:** Verified 2026-12-24 — `agent_personas/task-verifier.md` created (`read`, `execute`, `skill`; `use_skill("task-verify")`; language-agnostic verification runner); `ci-validate-personas.sh` 15/15 PASS (`V34-05` PASS).

---

### T34-07 — Create `agent_personas/task-implementer.md` (Full Single-Task Implementation Persona)

- [x] **Complete**

**Objective:** Add a dedicated single-task implementation persona aligned with `task-implement` whose `groups:` cover every legitimate single-task scenario while preserving orchestrator confirmation gates.

**Expected changes:**
- `agent_personas/task-implementer.md` (created)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Consult `use_skill("subagent-creator")` per `specs/constitution.md` §7.6.
2. Author `agent_personas/task-implementer.md`:
   - Frontmatter: `name: task-implementer`, single-line `description`, multi-line `groups:` containing:
     - `read` (specs, rules, manifests, codebase)
     - `edit` (code, tests, configs, docs, skills, personas, task checkboxes when instructed)
     - `execute` (build, lint, test, format, `date +%Y-%m-%d`, read-only `git status`/`git diff`/`git branch --show-current`)
     - `mcp` (MCP-backed docs, trackers, schemas, external project tools)
     - `skill` (`use_skill("task-implement")` plus any task-required skill such as `skill-creator`, `subagent-creator`, `qa-*`, `sdd-*`, `task-verify`)
     - `todo` (`update_todo_list` for multi-step task execution tracking)
   - Explicitly omit `mode`, `subagent`, `subtask`, and `workflow` so the persona cannot switch IDE modes or spawn uncontrolled recursive subagents.
   - Task workflow: call `use_skill("task-implement")`; read `rules/sdd-rules.md` and `specs/constitution.md`; resolve active `specs/phases/phase-<NN>/tasks.md` via `D-25`; confirm unmet dependencies halt execution; discover project toolchain dynamically per `D-22`; execute all Implementation Steps and Validation commands; report modified files and verification outputs.
   - Behaviour rules: never run irreversible git/release commands (`git commit`, `git push`, `git tag`, `gh pr create`, `gh pr merge`, force-push); never modify frozen `specs/phases/phase-*/` directories; never mark `- [x] **Complete**` unless all Validation commands pass.
   - Final section `## Output Constraints`: structured JSON object (`task_id`, `phase`, `status: "complete | blocked | failed"`, `files_modified`, `skills_invoked`, `verification_results`, `ready_for_commit_gate`, `blocking_issues`, `notes`).
3. Validate with `scripts/ci-validate-personas.sh`.

**Validation:**
```bash
test -f agent_personas/task-implementer.md
grep -q 'use_skill("task-implement")' agent_personas/task-implementer.md
for g in read edit execute mcp skill todo; do grep -q "^  - ${g}$" agent_personas/task-implementer.md; done
for g in mode subagent subtask workflow; do ! grep -q "^  - ${g}$" agent_personas/task-implementer.md; done
./scripts/ci-validate-personas.sh
```
Expected: exit 0.

**Gate:** `V34-06` (`EC-34-C2`)
**Task record:** Verified 2026-12-24 — `agent_personas/task-implementer.md` created (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`; excludes `mode`/`subagent`/`subtask`/`workflow`; confirmation-gate safe); `ci-validate-personas.sh` 15/15 PASS (`V34-06` PASS).

---

## Workstream D — Rules Consolidation, Mode `allowedSubagents`, Installers & Docs Sync

### T34-08 — Consolidate Non-Critical Mode Rules into `rules/sdd-rules.md` & Reformat to `- (Letter-##) <Rule-definition>`

- [x] **Complete**

**Objective:** Consolidate every non-critical rule from `modes/sdd-workflower.yaml` into `rules/sdd-rules.md` (zero renumbering), reformat all rule bullets from trailing suffix to leading prefix `- (Letter-##) <Rule-definition>`, and update `rules/AGENTS.md`.

**Expected changes:**
- `rules/sdd-rules.md` (modified — all 95 rules formatted as `- (Letter-##) <Rule-definition>`; `C-20` and `D-24`–`D-26` appended)
- `rules/AGENTS.md` (modified — updated rule count `95`, ID ranges `C-00`–`C-20` / `D-01`–`D-26`, and prefix-format policy)

**Dependencies:** `T34-01`

**Implementation Steps:**
1. Audit every rule in `modes/sdd-workflower.yaml` (`OPERATING MODEL`, `ORCHESTRATOR OPERATING RULES` 0–11, `DOCUMENTATION SEARCH WORKFLOW` Rules) against `rules/sdd-rules.md` to confirm zero rule loss:
   - Already covered by existing IDs: `C-02`, `C-03`, `C-04`, `C-05`, `C-12`–`C-19`, `S-25`, `S-26`, `T-07`–`T-10`, `D-03`, `D-06`, `D-11`, `D-13`–`D-16`, `D-22`, `D-23`.
   - Append missing mode rules without renumbering any existing ID:
     - `- (C-20)` Mandatory subagent delegation & opener when a workflow designates an `allowedSubagents` persona (inline work permitted only as a reported failure fallback; scoped exception for trivial single-tool reads/searches).
     - `- (D-24)` Permanent phase layout (`specs/phases/phase-<NN>/`) with freeze-in-place rotation (`Status: 🔒 Frozen`) and hard ≤ 1,000-line ceiling (`wc -l <= 1000`) on Phase 32+ `plan.md` and `tasks.md`; never modify frozen phase directories.
     - `- (D-25)` Deterministic 3-step + Step 1.5 branch-name phase resolution (`--phase`/`T<N>-XX` → `git branch --show-current` matching `^(feature/)?phase[-/]?0*([0-9]+)` → active status header scan → legacy root fallback).
     - `- (D-26)` Documentation conflict & freeze-distinction rule: distinguish active specs from `Status: 🔒 Frozen` phases; when documentation conflicts, state the conflict and escalate to the authoritative owner rather than guessing.
2. Rewrite every rule bullet in `rules/sdd-rules.md` across all 4 sections to exact prefix format:
   `- (Letter-##) <Rule-definition>` (e.g., `- (C-00) Intra-file section precedence: ...`, `- (S-01) SKILL.md frontmatter ...`, `- (T-01) Every script ...`, `- (D-01) docs/ARCHITECTURE.md ...`), removing all trailing ` (Letter-##)` suffixes.
3. Update the header prose in `rules/sdd-rules.md` and `rules/AGENTS.md` (95 rules total, updated ranges `C-00`–`C-20` & `D-01`–`D-26`, and Rule-ID Maintenance Policy #3 changed from suffix format to prefix format `- (<PREFIX>-<NN>) <Rule-definition>`).

**Validation:**
```bash
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
! grep -qE ' \([CSTD]-[0-9]{2}\)$' rules/sdd-rules.md
grep -q '^- (C-00) ' rules/sdd-rules.md && grep -q '^- (C-20) ' rules/sdd-rules.md && grep -q '^- (D-26) ' rules/sdd-rules.md
grep -q "95 rules" rules/AGENTS.md && grep -q "prefix format" rules/AGENTS.md
```
Expected: exit 0 (`95` prefix-formatted rules, `0` trailing suffix IDs).

**Gate:** `V34-07` (`EC-34-D1`)
**Task record:** Verified 2026-12-24 — `rules/sdd-rules.md` consolidated to 95 prefix-formatted rules (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`; 0 trailing suffix IDs); `rules/AGENTS.md` updated (`95 rules`, `prefix format`; `V34-07` PASS).

---

### T34-09 — Update `modes/sdd-workflower.yaml` (Critical Rules Only, `allowedSubagents:`, Mandatory Delegation & Per-Workflow Subagents) and `install.sh` / `install.ps1` (`--clean`)

- [x] **Complete**

**Objective:** Trim inline rules in `modes/sdd-workflower.yaml` to the most critical orchestrator rules (deferring all other rules to `rules/sdd-rules.md`), replace the prose persona inventory with `allowedSubagents:`, adopt `mode-template.yaml`'s mandatory subagent delegation with explicit per-workflow subagents, and update installer `--clean` / `-Clean` for the 4 retired personas.

**Expected changes:**
- `modes/sdd-workflower.yaml` (modified)
- `install.sh` (modified)
- `install.ps1` (modified)

**Dependencies:** `T34-03`, `T34-04`, `T34-05`, `T34-06`, `T34-07`, `T34-08`

**Implementation Steps:**
1. Read `templates/modes/mode-template.yaml` mandatory subagent delegation blocks (`**SUBAGENT DELEGATION — MANDATORY:**`, `SUBAGENT OPENER — MANDATORY`, critical rules 21–23, structured workflow delegation lines, and closing reminder) as reference, adapting away from retired `uses_subagents: true` skill metadata (`DEC-P31-01`) to explicit workflow-level subagent assignments backed by `allowedSubagents:`.
2. Edit `modes/sdd-workflower.yaml`:
   - **Trim inline rules to critical rules only:** Retain only the most critical orchestrator rules in `modes/sdd-workflower.yaml` (mandatory confirmation gates 1–5, mandatory subagent delegation & opener, mandatory rule-file loading `~/.bob/rules-sdd-workflower/sdd-rules.md` with `sdd-rules.md` precedence, mandatory `date +%Y-%m-%d` & no-fabrication guard). Remove the duplicated non-critical operating/documentation rules (`ORCHESTRATOR OPERATING RULES` 0–10, verbose `OPERATING MODEL` bullets, and `DOCUMENTATION SEARCH WORKFLOW` Rules) and replace them with a concise pointer to `rules/sdd-rules.md` (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`).
   - Remove the `**SDD LIFECYCLE AGENT PERSONAS (15):**` section from `roleDefinition`.
   - Add `**SUBAGENT DELEGATION — MANDATORY:**` in `roleDefinition` (and reinforce in `customInstructions` + closing reminder): when a workflow stage specifies a required persona from `allowedSubagents:`, the mode MUST ALWAYS offload and delegate via `spawn_subagent` with the mandatory opener (`Act as the <agent_persona_name> agent persona.`); inline execution is permitted only as a reported failure fallback (with the scoped exception for trivial single-tool reads/searches).
   - Explicitly specify the mandatory subagent persona(s) inside **every defined workflow in `customInstructions`** (and update Complete Flow Examples to match):
     - **Code & Configuration Review Workflow:** `task-reviewer` (+ `qa-runner-go` / `qa-runner-python` / `qa-runner-rust` when applicable).
     - **1. SDD Setup & Bootstrap:** `sdd-spec-author` (Stages 1–2), `sdd-phase-planner` (Stage 3), `sdd-spec-validator` (`scope: "full"`, Stage 4).
     - **2. Task Planning & Population:** `sdd-phase-planner` (Stages 1–3) + `sdd-spec-author` (root `specs/plan.md`/governance), `sdd-spec-validator` (Stage 4).
     - **3. Task Execution Pipeline:** `task-implementer` (Stage 1), `task-verifier` + applicable `qa-runner-{go,python,rust}` (Stage 2), `git-workflows-runner` & `gh-workflows-runner` (Stage 4 pre-commit/PR checks), `task-reviewer` (Stage 5 pre-merge review); confirmation gates and mutating commit/PR/merge steps remain in parent mode.
     - **4. Release Pipeline:** `release-preflight-checker`, `release-changelog-validator`, and `gh-workflows-runner` (Stage 1); `release-qa-reviewer` (Stage 3 post-publish QA); confirmation gates and tagging/publishing remain in parent mode.
     - **5. Phase Cadence & Freeze-in-Place Rotation:** `sdd-spec-validator` (`full` / `status-only`, Stage 1), `sdd-snapshot-agent` (`full` / `phase-branch` / `post-merge`, Stage 2).
   - Add `allowedSubagents:` at the mode entry level (alongside `groups:`, as a flat multi-line YAML block-list of persona names) listing all 15 active personas in alphabetical order:
     `gh-workflows-runner`, `git-workflows-runner`, `qa-runner-go`, `qa-runner-python`, `qa-runner-rust`, `release-changelog-validator`, `release-preflight-checker`, `release-qa-reviewer`, `sdd-phase-planner`, `sdd-snapshot-agent`, `sdd-spec-author`, `sdd-spec-validator`, `task-implementer`, `task-reviewer`, `task-verifier`.
3. Edit `install.sh` and `install.ps1`:
   - Add `sdd-status-analyzer.md`, `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md` to `deprecated_agents` / `$deprecatedAgents` with replacement hints (`sdd-spec-validator.md` and `release-preflight-checker.md`) guarded for pinned older tags.
4. Validate `modes/sdd-workflower.yaml` via PyYAML and run `bash -n install.sh`.

**Validation:**
```bash
! grep -q "SDD LIFECYCLE AGENT PERSONAS" modes/sdd-workflower.yaml
grep -q "SUBAGENT DELEGATION — MANDATORY" modes/sdd-workflower.yaml
grep -q "^    allowedSubagents:" modes/sdd-workflower.yaml
! grep -qE "sdd-status-analyzer|release-preflight-(clean-tree|tag-check|test-suite)" modes/sdd-workflower.yaml
VENV=$(mktemp -d) && python3 -m venv --system-site-packages "$VENV" && "$VENV/bin/python3" -c '
import glob, os, yaml
doc = yaml.safe_load(open("modes/sdd-workflower.yaml"))
mode = doc["customModes"][0]
allowed = sorted(mode["allowedSubagents"])
disk = sorted(os.path.basename(p)[:-3] for p in glob.glob("agent_personas/*.md") if not p.endswith("AGENTS.md"))
assert len(allowed) == 15 and allowed == disk, (allowed, disk)
ci = mode["customInstructions"]
missing = [p for p in allowed if p not in ci]
assert not missing, f"Personas missing from customInstructions workflows: {missing}"
print("OK: allowedSubagents matches all 15 personas and all 15 are assigned in customInstructions")
' && rm -rf "$VENV"
bash -n install.sh
```
Expected: `OK: allowedSubagents matches all 15 personas and all 15 are assigned in customInstructions` and exit 0.

**Gate:** `V34-08` (`EC-34-D2`)
**Task record:** Verified 2026-12-24 — `modes/sdd-workflower.yaml` trimmed to critical rules, `allowedSubagents:` 15/15 exact match, all 15 personas wired in `customInstructions`, mandatory delegation added, 0 retired refs; `install.sh`/`install.ps1` `--clean` removes all 4 retired personas with replacement hints (`bash -n install.sh` OK; `V34-08` PASS).

---

### T34-10 — Synchronize `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md`

- [x] **Complete**

**Objective:** Keep all repository documentation, scoped `AGENTS.md` files (§9.3), and `specs/spec-index.md` synchronized with the updated 15-persona roster, `allowedSubagents:` mode schema, and consolidated `rules/sdd-rules.md` prefix format.

**Expected changes:**
- `agent_personas/AGENTS.md` (modified — updated 15-persona table + Phase 34 retirement note)
- `AGENTS.md` (modified — updated Critical Rules range `C-00`–`C-20` / `D-01`–`D-26` & mode notes)
- `README.md` (modified — Agent Personas table synced to 15 active personas; keep Current Version at `1.27.0` until `T34-13`)
- `docs/ARCHITECTURE.md` (modified — tree, persona table, `allowedSubagents`, and rules summary synced)
- `docs/INSTALL.md` (modified — `--clean` table includes the 4 retired Phase 34 personas)
- `specs/spec-index.md` (modified — `SPEC-182`–`SPEC-187` → `Implemented`; retired persona specs marked `Superseded`)

**Dependencies:** `T34-02`, `T34-09`

**Implementation Steps:**
1. Update the persona inventory tables and retirement notes across `agent_personas/AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md`.
2. Update rule ID range references in `AGENTS.md` and `docs/ARCHITECTURE.md` (`C-00`–`C-20`, `D-01`–`D-26`).
3. Update `docs/INSTALL.md` to document `--clean` / `-Clean` removal of `sdd-status-analyzer.md` and `release-preflight-{clean-tree,tag-check,test-suite}.md`.
4. Update `specs/spec-index.md` to promote `SPEC-182`–`SPEC-187` to `Implemented` and annotate retired persona specs as `Superseded (Phase 34, DEC-P34-02/03)`.
5. Grep active docs and mode config to verify zero dangling references to the 4 retired personas (outside explicit retirement/migration notes).

**Validation:**
```bash
for p in release-preflight-checker task-reviewer task-verifier task-implementer; do
  grep -q "$p" agent_personas/AGENTS.md README.md docs/ARCHITECTURE.md
done
grep -q "allowedSubagents" docs/ARCHITECTURE.md
grep -q "C-20" AGENTS.md && grep -q "D-26" AGENTS.md
```
Expected: exit 0.

**Gate:** `V34-09` (`EC-34-D3`)
**Task record:** Verified 2026-12-24 — `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md` (keeping version `1.27.0`), `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` (`SPEC-182`–`SPEC-187` Implemented; `SPEC-026`/`033`/`147` Superseded) synced with 0 dangling active refs (`V34-09` PASS).

---

## Workstream E — Validation & Quality Gates

### T34-11 — Run Full CI Suite, Rules Format & Mode `allowedSubagents` Checks, Installer Dry Runs, Line-Count & Frozen-History Audit

- [x] **Complete**

**Objective:** Execute the complete repository validation suite, rules format check, mode `allowedSubagents` check, installer `--dry-run` and seeded `--clean --dry-run`, line-limit checks, and frozen-history integrity audit before signing off pre-tag gates.

**Expected changes:**
- None (read-only verification; fix any failures before proceeding)

**Dependencies:** `T34-10`

**Implementation Steps:**
1. Run `./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, and `./scripts/ci-validate-personas.sh`.
2. Verify `rules/sdd-rules.md` has 95 prefix-formatted bullets (`^- \([CSTD]-[0-9]{2}\) `) and zero trailing suffix IDs.
3. Run `HOME=$(mktemp -d) bash install.sh --dry-run` (confirm 20 skills, 15 personas, 1 rule file) and a seeded `--clean --dry-run` with the 4 newly retired personas pre-created in `~/.bob/agents/` (confirm all 4 detected with replacement hints).
4. Check `wc -l specs/phases/phase-34/plan.md specs/phases/phase-34/tasks.md` (both `<= 1000`) and verify `git diff --name-status b2db00c -- specs/phases/phase-01 specs/phases/phase-33 phase-file-examples` is empty.

**Validation:**
```bash
./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
wc -l specs/phases/phase-34/plan.md specs/phases/phase-34/tasks.md
```
Expected: all CI scripts exit 0; 95 prefix-formatted rules; both line counts `<= 1000`.

**Gate:** `V34-10`, `V34-11` (`EC-34-E1`, `EC-34-E2`)
**Task record:** Verified 2026-12-24 — `ci-test.sh all` (21/21 unit tests, 11/11 shell syntax), `ci-lint.sh` (20/20 skills, 6/6 phase specs), `ci-validate.sh` (20/20), `ci-validate-personas.sh` (15/15), `rules/sdd-rules.md` (95 prefix / 0 suffix), `allowedSubagents` (15/15 + 15/15 `customInstructions`), `install.sh --dry-run` (20/15/1) & seeded `--clean --dry-run` (4/4 retired personas detected), `plan.md` 172L / `tasks.md` 607L (`<= 1000`), frozen diff empty (`V34-10` PASS; `V34-11` line-count & frozen audit PASS).

---

### T34-12 — Record Pre-Tag Gates `V34-01`–`V34-11` and Mitigate `RSK-P34-*`

- [x] **Complete**

**Objective:** Record dated, labelled (`re-run` / `cited`) evidence for all 11 pre-tag gates in `specs/phases/phase-34/validation.md` and transition `RSK-P34-01`–`RSK-P34-06` to `🟢 Mitigated`.

**Expected changes:**
- `specs/phases/phase-34/validation.md` (modified — `V34-01`–`V34-11` marked `✅ PASS`, Evidence Section & Gate Coverage Summary updated)
- `specs/risk-register.md` (modified — `RSK-P34-01`–`RSK-P34-06` → `🟢 Mitigated`)

**Dependencies:** `T34-11`

**Implementation Steps:**
1. Run `date +%Y-%m-%d`.
2. Update `specs/phases/phase-34/validation.md`: mark `V34-01`–`V34-11` as `✅ PASS (YYYY-MM-DD)`, populate `## Evidence Section` with `re-run` / `cited` entries, and update the top `**Status:**` counter (`11 of 14 gates passed (11 pre-tag passed, 3 release pending)`) and `## Gate Coverage Summary`.
3. Update `specs/risk-register.md` to transition `RSK-P34-01`–`RSK-P34-06` to `🟢 Mitigated`.
4. Verify gate counts using bracket-form grep (`"✅ PAS[S]"`).

**Validation:**
```bash
grep -E "^\| V34-" specs/phases/phase-34/validation.md | grep -c "✅ PAS[S]"
grep -E "^\| V34-" specs/phases/phase-34/validation.md | grep -vc "✅ PAS[S]"
grep -c "🔴 Open" specs/risk-register.md || true
```
Expected: `11`, `3`, `0`.

**Gate:** `V34-11` (`EC-34-E2`)
**Task record:** Verified 2026-12-24 — `V34-01`–`V34-11` recorded `✅ PASS` with dated cited/re-run evidence (`11` pass / `3` pending); `RSK-P34-01`–`RSK-P34-06` transitioned to `🟢 Mitigated` (`0` open `🔴` risk data rows); `plan.md` 172L & `tasks.md` 608L (`<= 1000`); frozen diff empty (`V34-11` PASS).

---

## Workstream F — Release `v1.28.0` & Freeze-in-Place Closeout

### T34-13 — Bump `VERSION` to `1.28.0`, Sync 20 Skills, Update `CHANGELOG.md` & `RELEASE_NOTES.md`, Dry-Run Release

- [x] **Complete**

**Objective:** Prepare release artifacts for `v1.28.0` after all 11 pre-tag gates pass.

**Expected changes:**
- `VERSION` (modified — `1.28.0`)
- `skills/*/SKILL.md` (20 files — `metadata.version: "1.28.0"`)
- `README.md` (modified — Current Version `1.28.0`)
- `CHANGELOG.md` (modified — `[v1.28.0]` section)
- `release-notes/RELEASE_NOTES.md` (created/updated with `--clean` upgrade guidance for the 4 retired personas)

**Dependencies:** `T34-12`

**Implementation Steps:**
1. Run `date +%Y-%m-%d`; set `VERSION` to `1.28.0` and run `./scripts/sync-skill-versions.sh`.
2. Update `README.md` Current Version to `1.28.0`.
3. Draft `release-notes/RELEASE_NOTES.md` and prepend `## [v1.28.0] - YYYY-MM-DD` to `CHANGELOG.md`, highlighting the persona consolidation, 3 new `task-*` personas, `allowedSubagents:` + mandatory per-workflow delegation in `modes/sdd-workflower.yaml`, consolidated prefix-formatted `rules/sdd-rules.md`, and recommended `install.sh --clean` / `install.ps1 -Clean` upgrade.
4. Validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` and rehearse `DRY_RUN=true ./scripts/release.sh 1.28.0`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.28.0"
grep -h "  version:" skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
DRY_RUN=true ./scripts/release.sh 1.28.0
```
Expected: `20   version: "1.28.0"`, changelog valid, dry-run exit 0.

**Gate:** `V34-12`, `V34-13` (`EC-34-F1`, `EC-34-F2`)
**Task record:** Verified 2026-12-24 — `VERSION` bumped to `1.28.0`, 20/20 `skills/*/SKILL.md` synced to `"1.28.0"`, `README.md` version `1.28.0`, `CHANGELOG.md` `[v1.28.0]` & `release-notes/RELEASE_NOTES.md` pass `validate-changelog.sh`, `DRY_RUN=true ./scripts/release.sh 1.28.0` exit 0, `ci-validate.sh` 20/20, `ci-lint.sh` 20/20 + 6/6 phase specs, `ci-validate-personas.sh` 15/15 PASS.

---

### T34-14 — Merge Release PR, Tag & Publish `v1.28.0`, Close `V34-12`–`V34-14`, Freeze Phase 34 & Write `notes.md`

- [x] **Complete**

**Objective:** Publish `v1.28.0`, close remaining release gates, freeze Phase 34 artifacts in place, and write the 7-section retrospective `notes.md`.

**Expected changes:**
- `specs/phases/phase-34/plan.md` (modified — `Status: 🔒 Frozen` + `[x]` exit criteria)
- `specs/phases/phase-34/tasks.md` (modified — `Status: 🔒 Frozen` + `[x]` `T34-14`)
- `specs/phases/phase-34/validation.md` (modified — `V34-12`–`V34-14` `✅ PASS`, `Status: 🔒 Frozen`)
- `specs/phases/phase-34/notes.md` (created — 7-section retrospective)
- `specs/plan.md` (modified — Phase 34 row `✅ Complete`)
- `specs/phases/README.md` (modified — Phase 34 entry added)

**Dependencies:** `T34-13`

**Implementation Steps:**
1. After explicit user approval, merge the Phase 34 PR into `main`, create and push annotated tag `v1.28.0`, and publish the GitHub release (setting `GH_HOST=github.com` if needed).
2. Run `date +%Y-%m-%d` and verify `V34-12`–`V34-14` (version sync, changelog, tag & GitHub release reachable).
3. Run `sdd-rotate-phase` (in place): flip `Status: 🔵 Active` → `Status: 🔒 Frozen` in `specs/phases/phase-34/{plan,tasks,validation}.md`, write 7-section `specs/phases/phase-34/notes.md`, and update `specs/plan.md` and `specs/phases/README.md`.

**Validation:**
```bash
git tag -l v1.28.0
test -s specs/phases/phase-34/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-34/plan.md specs/phases/phase-34/tasks.md specs/phases/phase-34/validation.md
grep -E "^\| V34-" specs/phases/phase-34/validation.md | grep -c "✅ PAS[S]"
```
Expected: `v1.28.0`, non-empty `notes.md`, `1` per frozen file, `14` gates passed.

**Gate:** `V34-14` (`EC-34-F3`)
**Task record:** Verified 2026-12-24 — PR #25 (`https://github.com/jflopez08/sdd-workflower-agent/pull/25`) passed all 3 GitHub Actions checks (`Agent Persona Lint`, `Skill Lint`, `Skill Eval`) and rebase-merged into `main` at `91673f7`; annotated tag `v1.28.0` pushed and non-draft GitHub release published at `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.28.0`; `V34-12`–`V34-14` verified (`14/14` gates `✅ PASS`, `0` pending); `specs/phases/phase-34/{plan,tasks,validation}.md` frozen in place (`Status: 🔒 Frozen`), 7-section `specs/phases/phase-34/notes.md` created, and `specs/plan.md`, `specs/phases/README.md`, and `DEC-P34-05` updated.
