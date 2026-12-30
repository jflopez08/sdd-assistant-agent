# Current Tasks — sdd-assistant-agent

**Phase:** 44 — End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`)

**Version:** 1.37.0 → 1.38.0

**Target Release:** `v1.38.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-44/tasks.md` and is never moved on phase rotation. At Phase 44 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-43/tasks.md`](../phase-43/tasks.md). Never modify frozen phase directories.

---

## Phase 44 — End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`)

### Overview

Phase 44 implements all **13 open GitHub enhancement issues** (`#138`–`#143` and `#146`–`#152`,
plus the `modes/sdd-assistant.yaml` `whenToUse` issue-create/label/assign triggers) to deliver
a complete, closed-loop GitHub ↔ SDD workflow — strictly preserving DRYness, post-install
portability (`ci-lint.sh` Pass 5 and Pass 4 `95` rules), and cross-platform OS-awareness
(macOS/Linux Bash + Windows PowerShell). Every issue `#138`–`#143` and `#146`–`#152` is moved to
active (`@me` + active status label) before work begins and closed citing every resolving commit
SHA once verified and pushed. All required governance files (`AGENTS.md`, `README.md`,
`CONTRIBUTING.md`, `docs/`, `specs/`) are synchronized at phase end, and release **`v1.38.0`**
(`1.37.0` → `1.38.0`, MINOR) is published. Net repository totals remain **23 skills**, **17
custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`),
**1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 custom mode**
(`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline & Agent Personas:** 2 tasks (`T44-01`–`T44-02`)
- **B — `gh-cli-workflows` Core, Templates & Portable Triage Helper:** 2 tasks (`T44-03`–`T44-04`)
- **C — Git PR Traceability, Pre-Merge Review & Post-Merge Reconciliation:** 2 tasks (`T44-05`–`T44-06`)
- **D — SDD Lifecycle Skills:** 2 tasks (`T44-07`–`T44-08`)
- **E — Mode Orchestration, Evals/CI, Governance Sync & Full Validation:** 4 tasks (`T44-09`–`T44-12`)
- **F — Release `v1.38.0` & Freeze-in-Place Closeout:** 2 tasks (`T44-13`–`T44-14`)

### Task Index

Tasks are ordered strictly by leveled-BFS dependency tier (no task depends on a task appearing
below it). Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---|---|---|---|---|---|
| T44-01 | Record `DEC-P44-01`–`DEC-P44-06`, `RSK-P44-01`–`RSK-P44-05`, `SPEC-254`–`SPEC-260`, verify `specs/plan.md`, label baseline & 13-issue open baseline | A | — | — | [x] |
| T44-02 | Update `agent_personas/{gh-workflows-runner,sdd-phase-planner,task-reviewer}.md` preserving read-only/JSON contracts (`#138`*, `#140`*, `#142`*, `#150`*, `#152`*) | A | `#138`*, `#140`*, `#142`*, `#150`*, `#152`* | T44-01 | [x] |
| T44-03 | Implement stdlib-only `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, offline fixture tests in `test_gh_scripts.sh` & `ci-test.sh` syntax (`#147`*) | B | `#147`* | T44-01 | [x] |
| T44-04 | Unify `skills/gh-cli-workflows/{SKILL.md,references/issues.md,templates/{issue-remediation-plan,pr-body}.md}` (`#138`*–`#143`*, `#147`, `#148`*, `#149`*) | B | `#138`*–`#143`*, `#147`, `#148`*, `#149`* | T44-02, T44-03 | [x] |
| T44-05 | Harmonize `skills/git-workflows/{SKILL.md,references/pull-requests.md,templates/{pr-body,pr-description}.md}` closing keywords & `--body-file` parity (`#141`) | C | `#141` | T44-04 | [x] |
| T44-06 | Add PR closing-keyword audit to `skills/task-review/` (`#152`, `#149`*) & post-merge issue reconciliation to `skills/task-merge/` (`#148`) | C | `#148`, `#149`*, `#152` | T44-02, T44-04 | [x] |
| T44-07 | Update `sdd-plan`, `sdd-tasks` (`Insert-Task`), `sdd-validation` (`V<NN>-<max+1>` + 6-col `VR-VAL-05`) & `sdd-governance` (`DEC-P<NN>-<XX>`) (`#138`*, `#139`, `#142`*, `#143`*) | D | `#138`*, `#139`, `#142`*, `#143`* | T44-02, T44-04 | [x] |
| T44-08 | Update `sdd-status` (`--with-issues`), `sdd-rotate-phase` (closeout audit + carryover pointer) & `release-prepare` (`D-25` Step 2) (`#149`*, `#150`*, `#151`*) | D | `#149`*, `#150`*, `#151`* | T44-02, T44-04 | [x] |
| T44-09 | Update `modes/sdd-assistant.yaml` orchestration (`#138`, `#140` + `whenToUse` issue triggers, `#142`, `#143`, `#149`, `#150`, `#151`) | E | `#138`, `#140`, `#142`, `#143`, `#149`, `#150`, `#151` | T44-04, T44-06, T44-07, T44-08 | [x] |
| T44-10 | Add eval scenarios across 5 `evals/evals.json` suites & automated `skills/*/evals/*.json` validation in `scripts/ci-test.sh` (`#146`) | E | `#146` | T44-05, T44-06, T44-07, T44-08 | [x] |
| T44-11 | Synchronize all required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` `SPEC-254`–`SPEC-260` → `Implemented`) | E | — | T44-09, T44-10 | [x] |
| T44-12 | Run full CI suite (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `13/13` issue lifecycle audit, DRY/portability/OS-awareness, line-limit & frozen-history audits | E | `#138`–`#143`, `#146`–`#152` (audit) | T44-11 | [x] |
| T44-13 | Record pre-tag gates `V44-01`–`V44-12`, mitigate `RSK-P44-01`–`RSK-P44-05`, bump `VERSION` → `1.38.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T44-12 | [x] |
| T44-14 | Merge release PR, publish tag `v1.38.0` & GitHub Release, close `V44-13`–`V44-15`, freeze Phase 44 in place & write 7-section `notes.md` via `chore/phase-44-closeout` | F | — | T44-13 | [x] |

*\*Multi-task issue spans: `#138` (`T44-02`→`T44-04`→`T44-07`→`T44-09`), `#139` (`T44-04`→`T44-07`), `#140` (`T44-02`→`T44-04`→`T44-09`), `#141` (`T44-04`→`T44-05`), `#142` (`T44-02`→`T44-04`→`T44-07`→`T44-09`), `#143` (`T44-04`→`T44-07`→`T44-09`), `#147` (`T44-03`→`T44-04`), `#148` (`T44-04`→`T44-06`), `#149` (`T44-04`→`T44-06`+`T44-08`→`T44-09`), `#150` (`T44-02`→`T44-08`→`T44-09`), `#151` (`T44-08`→`T44-09`), `#152` (`T44-02`→`T44-06`). Move each issue to active on its first task and close it only once its final task is verified, committed, and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** Tier 1 (`T44-02` personas vs. `T44-03` Python helper), Tier 3 (`T44-05` `git-workflows`, `T44-06` `task-review`/`task-merge`, `T44-07` planning/governance skills, `T44-08` status/rotation/release skills), and Tier 4 (`T44-09` `modes/sdd-assistant.yaml` vs. `T44-10` evals & `ci-test.sh`) own disjoint files and can execute in parallel.

**Conventions for every task:**
- Branch: `phase/44-github-issue-lifecycle` from `main` baseline `164a32e` (or per-task `feature/t44-<NN>`).
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress` (or `status:in-progress` once bootstrapped on the repo).
  Once resolved, verified, committed, and pushed, close it highlighting every resolving commit SHA and strip active status labels:
  Bash: `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
  PowerShell: `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)."; if ($LASTEXITCODE -eq 0) { gh issue edit <N> --remove-label in-progress }`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-44/{plan,tasks}.md <= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-43/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Preserve strict DRYness, `ci-lint.sh` Pass 5 portability (no unguarded `agent_personas/`, `rules/sdd-rules.md`, literal `DEC-P<NN>` / `DEC-0<NN>` outside `sdd-governance/SKILL.md`, or hardcoded source-repo URLs), and paired Bash + Windows PowerShell OS-awareness.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (`C-05`).
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline & Agent Personas

### T44-01 — Record Phase 44 Decisions, Risks, Spec Index & 13-Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 44 architectural decisions (`DEC-P44-01`–`DEC-P44-06`), risks (`RSK-P44-01`–`RSK-P44-05`), and capability specs (`SPEC-254`–`SPEC-260`) in living governance registers, and verify `specs/plan.md`, label baseline, and all 13 open enhancement issues (`#138`–`#143`, `#146`–`#152`).

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P44-01` through `DEC-P44-06`)
- `specs/risk-register.md` (modified — add `RSK-P44-01` through `RSK-P44-05` + `V-RSK-P44-01..05`)
- `specs/spec-index.md` (modified — add `SPEC-254` through `SPEC-260` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P44-01`–`DEC-P44-06` to `specs/decisions.md` (append-only):
   - `DEC-P44-01`: Milestone ingestion, umbrella vs. blocker DAG direction, canonical pre-creation `D-24` line-budget formula, and stdlib-only `issue_triage_summary.py` (`#138`, `#147`).
   - `DEC-P44-02`: Safe Issue Form extraction & untrusted-input sanitization, 6-column `VR-VAL-05` preservation with Pass-5-portable `#<N>` links, and `status:*`/`type:*` taxonomy with legacy fallback & parent-only mutations (`#139`, `#140`).
   - `DEC-P44-03`: Harmonized `## Related Issues` PR closing keywords (`Fixes`/`Closes` vs. `Refs` multi-task safety, `--base` default-branch caveat, `--body-file` parity), read-only `task-review` audit, and confirmation-gated `task-merge` reconciliation (`#141`, `#148`, `#152`).
   - `DEC-P44-04`: Active-phase incremental `Insert-Task` via `sdd-phase-planner` (`[x]` prefix freeze, `T<NN>-<max+1>`, append-only `V<NN>-<max+1>` Pre-tag gate) and `specs/requirements.md` + `DEC-P<NN>-<XX>` sync via `sdd-spec-author` (`C-05`, `D-06`, Pass-5-safe placeholders) (`#142`, `#143`).
   - `DEC-P44-05`: Opt-in `--with-issues` parallel drift audit (preserving offline `sdd-spec-validator`), `release-prepare` `D-25` alignment + parent-side `sdd-rotate-phase` closeout audit, reverse carryover promotion, `whenToUse` issue triggers, and 5-skill evals/`ci-test.sh` guardrails (`#146`, `#149`–`#151`).
   - `DEC-P44-06`: `MINOR` release `v1.38.0` (`1.37.0` → `1.38.0`; `23` skills, `17` custom personas / `19` `allowedSubagents`, `1` rule file `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P44-01`–`RSK-P44-05` (and `V-RSK-P44-01`–`05`) to `specs/risk-register.md`: Pass 5 portability leaks (literal `DEC-P44`/`DEC-004`, unguarded `agent_personas/` or source-repo URLs); premature issue closures or split-brain `in-progress` vs. `status:in-progress` labels; headless persona boundary violations (`execute`/remote mutations); `SKILL.md > 500L` or `phase-44/{plan,tasks}.md > 1,000L` / invalid eval JSON; incomplete 13-issue closure or frozen-phase edits.
3. Register `SPEC-254`–`SPEC-260` as `Planned` in `specs/spec-index.md`.
4. Confirm `specs/plan.md` lists Phase 44 (`🔵 In Progress`), `gh label list` contains `in-progress`, and all 13 issues (`#138`–`#143`, `#146`–`#152`) are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P44-" specs/decisions.md
grep -c "^| RSK-P44-" specs/risk-register.md
grep -cE '^\| SPEC-2(5[4-9]|60) ' specs/spec-index.md
gh label list | grep -q "in-progress"
# Expected: 6, 5, 7, exit 0
```

**Gate:** `V44-01`

**Task record:** 2026-12-29 — Appended `DEC-P44-01`–`DEC-P44-06` (`6`), added `RSK-P44-01`–`RSK-P44-05` (`5` + `V-RSK-P44-01..05`), and registered `SPEC-254`–`SPEC-260` (`7`, `Planned`, `v6.16`) with zero historical deletions; verified `specs/plan.md` Phase 44 `🔵 In Progress`, `in-progress` label exists, and `13` issues (`138,139,140,141,142,143,146,147,148,149,150,151,152`) open.

---

### T44-02 — Update Agent Personas (`gh-workflows-runner`, `sdd-phase-planner`, `task-reviewer`) (`#138`*, `#140`*, `#142`*, `#150`*, `#152`*)

- [x] **Complete**

**Objective:** Extend `gh-workflows-runner.md`, `sdd-phase-planner.md`, and `task-reviewer.md` for milestone/label/drift inputs, incremental active-phase intake, and read-only PR closing-keyword auditing while preserving every existing JSON schema and headless safety boundary.

**Expected changes:**
- `agent_personas/gh-workflows-runner.md` (modified — optional `milestone` input, `milestone`/`updatedAt` JSON fields, `issue_numbers`/`milestone` precedence, `status:*`/`type:*` + legacy label summarization)
- `agent_personas/sdd-phase-planner.md` (modified — incremental 3-file active-phase update hand-off for `Insert-Task` honoring `D-24` & `D-06`)
- `agent_personas/task-reviewer.md` (modified — concise Dimension 1 read-only PR `body` closing-keyword & multi-task safety note)

**Dependencies:** `T44-01`

**Implementation Steps:**
1. Move `#138`, `#140`, `#142`, `#150`, and `#152` to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) and activate `subagent-creator` (`D-09`).
2. **`gh-workflows-runner.md` (`#138`*, `#140`*, `#150`*):** Add optional `milestone` (string) to description & `### Optional inputs`; include `milestone,updatedAt` in fetched `--json` fields; specify precedence when both `issue_numbers` and `milestone` are supplied (fetch `issue_numbers` and flag milestone mismatches in `issue_backlog_health`); summarize both `status:*`/`type:*` and legacy flat labels (`bug`, `critical`, `enhancement`, `in-progress`) inside `issue_backlog_health`. Preserve exact 6-field JSON output and read-only rules.
3. **`sdd-phase-planner.md` (`#142`*):** Document incremental active-phase intake under `operation: "update"` (atomic `sdd-plan` Update → `sdd-tasks` `Insert-Task` preserving `[x]` records → `sdd-validation` `V<NN>-<max+1>` Pre-tag gate update, enforcing `D-24 <= 1,000L` and `D-06` deferral, zero mutating git/`gh` commands).
4. **`task-reviewer.md` (`#152`*):** Add a concise read-only Dimension 1 check note aligning with `task-review` PR `body` closing-keyword / multi-task safety checks without adding JSON keys or breaking offline/no-`specs/` mode.
5. Validate `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`, commit & push (leave `#138`, `#140`, `#142`, `#150`, `#152` active for downstream tasks).

**Validation:**
```bash
grep -q 'milestone' agent_personas/gh-workflows-runner.md
grep -q 'updatedAt' agent_personas/gh-workflows-runner.md
grep -q 'status:' agent_personas/gh-workflows-runner.md
grep -q 'Insert-Task' agent_personas/sdd-phase-planner.md
grep -q 'closing keyword' agent_personas/task-reviewer.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
# Expected: all exit 0, 17/17 personas + 19 allowedSubagents
```

**Gate:** `V44-02`

**Task record:** 2026-12-29 — Activated `subagent-creator` (`D-09`); updated `gh-workflows-runner.md` (`69L`, `+5/-4`: `milestone`, `updatedAt`, precedence, `status:*`/`type:*` + legacy labels), `sdd-phase-planner.md` (`84L`, `+14/-2`: incremental `Insert-Task`, `D-24`/`D-06`), and `task-reviewer.md` (`135L`, `+2/-2`: `,body` + Dimension 1 closing-keyword audit); `5/5` greps, `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `ci-lint.sh` (`227/227` portable files) exited `0`.

---

## Workstream B — `gh-cli-workflows` Core, Templates & Portable Triage Helper

### T44-03 — Implement Portable Stdlib Python Helper `issue_triage_summary.py` & Offline Unit Tests (`#147`*)

- [x] **Complete**

**Objective:** Build a stdlib-only, strictly read-only, cross-platform Python CLI (`skills/gh-cli-workflows/scripts/issue_triage_summary.py`) for deterministic issue triage, hierarchy/cycle detection, safe Issue Form extraction, and `D-24` line-budget projection, backed by offline unit tests in `test_gh_scripts.sh` and syntax checking in `scripts/ci-test.sh`.

**Expected changes:**
- `skills/gh-cli-workflows/scripts/issue_triage_summary.py` (new file — stdlib-only Python CLI)
- `skills/gh-cli-workflows/scripts/test_gh_scripts.sh` (modified — add offline JSON-fixture unit tests)
- `scripts/ci-test.sh` (modified — add `python3 -m py_compile` syntax check for `issue_triage_summary.py`)

**Dependencies:** `T44-01`

**Implementation Steps:**
1. Move `#147` to active (`@me` + `in-progress`) and activate `skill-creator` (`D-08`).
2. Create `skills/gh-cli-workflows/scripts/issue_triage_summary.py` (`chmod +x` per `S-16`) using Python stdlib only (`argparse`, `json`, `re`, `subprocess`, `sys`; exit codes `0` = OK, `1` = CLI/config error, `2` = cycle/validation error per `S-19`):
   - Support `--input -|<file.json>` (offline piping/fixtures) and read-only `gh issue list` (`--repo`, `--milestone`, `--label`, `--state`, `--limit`), plus `--format markdown|json` and `--help`.
   - Bucket labels into `status:*`/`type:*` with transparent fallback mapping for legacy `in-progress`/`bug`/`enhancement`/`critical`.
   - Parse umbrella tasklists (`- [ ] #<N>` → parent depends on children; ignore `- [x] #<N>`) separately from explicit blockers (`Blocked by`/`Depends on`/`Requires #<N>` → issue depends on `#<N>`), flag missing referenced issues, and run cycle detection (exit `2` on cycle).
   - Extract `##`/`###` `Steps to Reproduce`, `Expected Behavior`, and `Acceptance Criteria` sections + non-sub-issue `- [ ]` checklists; flag destructive/unsafe shell snippets (`rm -rf`, `curl | sh`, `sudo`, `/home/`, `/Users/`, `C:\Users\`) as `unsafe_manual_review`.
   - Compute projected `plan.md` (`110 + 6*N`) and `tasks.md` (`90 + 30*N`) line budgets (`<= 850` PASS, `851–1000` WARN, `> 1000` SPLIT).
3. Add offline fixture unit tests in `skills/gh-cli-workflows/scripts/test_gh_scripts.sh` covering all branches above and add `py_compile` syntax verification in `scripts/ci-test.sh`.
4. Run tests & lint, commit & push (leave `#147` active for `T44-04` docs integration).

**Validation:**
```bash
python3 -m py_compile skills/gh-cli-workflows/scripts/issue_triage_summary.py
python3 skills/gh-cli-workflows/scripts/issue_triage_summary.py --help
bash skills/gh-cli-workflows/scripts/test_gh_scripts.sh
./scripts/ci-test.sh syntax && ./scripts/ci-lint.sh
# Expected: all exit 0, offline unit tests pass 100%
```

**Gate:** `V44-03`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); created executable stdlib-only `skills/gh-cli-workflows/scripts/issue_triage_summary.py` (`907L`: `--input`/`gh issue list`, `status:*`/`type:*` + legacy labels, umbrella/blocker DAG + cycle exit `2`, Issue Form extraction + `unsafe_manual_review`, `D-24` budget projection, JSON/Markdown), added tests 14–21 in `test_gh_scripts.sh` (`632L`, `21/21` pass), and added `py_compile` in `scripts/ci-test.sh` (`279L`); `py_compile`, `--help`, `test_gh_scripts.sh`, `ci-test.sh syntax`, and `ci-lint.sh` (`227/227`) exited `0`.

---

### T44-04 — Unify `skills/gh-cli-workflows/` References, Templates & `SKILL.md` (`#138`*–`#143`*, `#147`, `#148`*, `#149`*)

- [x] **Complete**

**Objective:** Consolidate all GitHub issue ingestion, Issue Form extraction, `status:*`/`type:*` taxonomy, post-merge reconciliation commands, reverse SDD-to-GitHub promotion, `issue_triage_summary.py` usage, and harmonized PR template updates once in `skills/gh-cli-workflows/` (DRY single source, Bash + PowerShell parity, `SKILL.md <= 500` lines, Pass 5 clean).

**Expected changes:**
- `skills/gh-cli-workflows/references/issues.md` (modified — canonical recipes for `#138`*, `#139`*, `#140`*, `#142`*, `#143`*, `#147`, `#148`*, `#149`*)
- `skills/gh-cli-workflows/templates/issue-remediation-plan.md` (modified — Milestone, relationships, `**Source Criteria:**`, expanded lifecycle table, `**Requirements Impact:**` & `**Governance Decision ID:**`)
- `skills/gh-cli-workflows/templates/pr-body.md` (modified — promote closing keywords into `## Related Issues` for `#141`*)
- `skills/gh-cli-workflows/SKILL.md` (modified — concise Workflow 1 Step 3 & Workflow 2 Step 1b/2 pointers + `issue_triage_summary.py` in `scripts/` inventory, `<= 500` lines)

**Dependencies:** `T44-02`, `T44-03`

**Implementation Steps:**
1. Move `#139`, `#141`, `#143`, `#148`, and `#149` to active (`@me` + `in-progress`; `#138`, `#140`, `#142`, `#147` already active) and activate `skill-creator` (`D-08`).
2. Update `skills/gh-cli-workflows/references/issues.md` as the single canonical reference (paired Bash + Windows PowerShell throughout):
   - `#138`*: `--milestone` queries, optional `gh project item-list` note (`read:project` caveat), umbrella `- [ ] #<N>` vs. explicit blocker dependency rules.
   - `#139`*: `##`/`###` Issue Form extraction, checklist disambiguation vs. `#138`, untrusted-input sanitization (`# Manual:` fallback).
   - `#140`* & `#148`*: canonical `status:{backlog,planned,in-progress,in-review,blocked}` + `type:{bug,feature,enhancement,refactor,spec,qa}` table (no `phase:<NN>` labels), idempotent `gh label create --force` bootstrap, legacy `in-progress`/`bug`/`enhancement` fallback, and paired Bash/PowerShell planning/start/review/post-merge cleanup & non-default-base close commands.
   - `#142`* & `#143`*: single-issue hand-off to active-phase `Insert-Task`, and hand-off triggers to `sdd-requirements` / `sdd-governance` (`DEC-P<NN>-<XX>` via `sdd-spec-author`, skipped in no-`specs/` repos).
   - `#147`: paired `python3` / `py -3` usage for `scripts/issue_triage_summary.py`.
   - `#149`*: confirmation-gated reverse SDD-to-GitHub promotion recipe (open-issue dedup, `issue-{feature,bug}.md` reuse, `#140` label fallback, Bash/PowerShell `--body-file`).
3. Update `templates/issue-remediation-plan.md` (Milestone metadata, relationship annotation, `**Source Criteria:**`, 4-stage lifecycle table, `**Requirements Impact:**` & `**Governance Decision ID:**` using Pass-5-safe `DEC-P<NN>-<XX>` placeholder) and `templates/pr-body.md` (`## Related Issues` with `Fixes`/`Closes`/`Refs` one per line).
4. Update `skills/gh-cli-workflows/SKILL.md` with terse pointers to `references/issues.md` and `issue_triage_summary.py` (`wc -l <= 500`).
5. Validate `./scripts/validate-skill.sh skills/gh-cli-workflows && ./scripts/ci-lint.sh`, commit & push, then close `#147` citing `T44-03` + `T44-04` SHAs and removing `in-progress`.

**Validation:**
```bash
test "$(wc -l < skills/gh-cli-workflows/SKILL.md)" -le 500
grep -q 'issue_triage_summary.py' skills/gh-cli-workflows/SKILL.md
grep -q 'status:in-review' skills/gh-cli-workflows/references/issues.md
grep -q '## Related Issues' skills/gh-cli-workflows/templates/pr-body.md
grep -q 'Governance Decision ID' skills/gh-cli-workflows/templates/issue-remediation-plan.md
./scripts/validate-skill.sh skills/gh-cli-workflows && ./scripts/ci-lint.sh
# Expected: all exit 0
```

**Gate:** `V44-04`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); unified `references/issues.md` (`813L`, `+327/-77`: `#138`*–`#143`*, `#147`, `#148`*, `#149`* with Bash/PowerShell parity), `templates/issue-remediation-plan.md` (`100L`, `+41/-23`), `templates/pr-body.md` (`47L`, `+12/-2`: `## Related Issues`), and `SKILL.md` (`357L`, `+9/-5`, `<= 500L`); `5/5` checks, `validate-skill.sh`, and `ci-lint.sh` (`227/227` portable files) exited `0`.

---

## Workstream C — Git PR Traceability, Pre-Merge Review & Post-Merge Reconciliation

### T44-05 — Harmonize `skills/git-workflows/` PR Closing Keywords & `--body-file` Parity (`#141`)

- [x] **Complete**

**Objective:** Establish canonical `## Related Issues` closing-keyword rules (`Fixes`/`Closes` vs. `Refs` multi-task safety, one keyword per line, default-branch auto-close caveat, deterministic `C-04` task-to-issue resolution) and paired Bash/PowerShell `--body-file` PR creation across `skills/git-workflows/`.

**Expected changes:**
- `skills/git-workflows/templates/pr-body.md` (modified — add `## Related Issues` section)
- `skills/git-workflows/templates/pr-description.md` (modified — add harmonized `## Related Issues` section)
- `skills/git-workflows/references/pull-requests.md` (modified — single canonical keyword/multi-task/`--base`/lookup policy + paired Bash/PowerShell `--body-file` replacing Bash-only heredoc)
- `skills/git-workflows/SKILL.md` (modified — concise Workflow 1 Step 6 pointer to `references/pull-requests.md`, `<= 500` lines)

**Dependencies:** `T44-04`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) (`#141` already active from `T44-04`).
2. Add the canonical `## Related Issues` policy once in `skills/git-workflows/references/pull-requests.md`: one keyword per line (`Fixes #<N>` bugs, `Closes #<N>` features/chores, `Refs #<N>` mandatory for partial multi-task PRs), GitHub default-branch-only auto-close caveat (`--base` non-default / `--no-pr` keeps manual `gh issue close` fallback), 4-step `C-04` task-to-issue resolution ladder, and paired Bash + Windows PowerShell `--body-file` `gh pr create` commands.
3. Update `templates/pr-body.md`, `templates/pr-description.md`, and `SKILL.md` Workflow 1 Step 6 (1-line pointer; `<= 500L`).
4. Validate `./scripts/validate-skill.sh skills/git-workflows && ./scripts/ci-lint.sh`, commit & push, then close `#141` citing `T44-04` + `T44-05` SHAs and removing `in-progress`.

**Validation:**
```bash
test "$(wc -l < skills/git-workflows/SKILL.md)" -le 500
grep -q '## Related Issues' skills/git-workflows/templates/pr-body.md
grep -q '## Related Issues' skills/git-workflows/templates/pr-description.md
grep -q 'Refs #<N>' skills/git-workflows/references/pull-requests.md
grep -q '\--body-file' skills/git-workflows/references/pull-requests.md
./scripts/validate-skill.sh skills/git-workflows && ./scripts/ci-lint.sh
# Expected: all exit 0
```

**Gate:** `V44-05`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); added canonical `## Related Issues` policy (`Fixes`/`Closes`/`Refs`, non-default `--base` caveat, `C-04` lookup ladder, paired Bash/PowerShell `--body-file`) in `references/pull-requests.md` (`736L`), harmonized `templates/pr-body.md` (`36L`) & `templates/pr-description.md` (`112L`), and added 1-line pointer in `SKILL.md` (`328L`, `<= 500L`); `5/5` greps, `validate-skill.sh git-workflows`, and `ci-lint.sh` (`227/227`) exited `0`.

---

### T44-06 — Add Pre-Merge PR Keyword Audit (`task-review`) & Post-Merge Issue Reconciliation (`task-merge`) (`#148`, `#149`*, `#152`)

- [x] **Complete**

**Objective:** Extend `skills/task-review/` with read-only Dimension 1 PR closing-keyword / multi-task safety auditing (`#152`) and optional accepted-warning promotion hand-off (`#149`*), and extend `skills/task-merge/` with confirmation-gated post-merge issue label cleanup and non-default `--base` closeout fallback (`#148`).

**Expected changes:**
- `skills/task-review/{SKILL.md,references/review-checklist.md,templates/review-report.md}` (modified — read-only `body` inspection, multi-task premature-close `❌ BLOCKED`, syntax/`D-03`/non-default-base `⚠️`, optional `#149` hand-off note)
- `skills/task-merge/{SKILL.md,references/merge-strategies.md,templates/final-report.md}` (modified — confirmation-gated post-merge label cleanup & non-default `--base` close fallback reusing `gh-cli-workflows/references/issues.md`, `Linked Issues Reconciled` in `final-report.md`)

**Dependencies:** `T44-02`, `T44-04`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) (`#148`, `#149`, `#152` already active).
2. **`skills/task-review/` (`#152`, `#149`*):** Add `body` to Phase 1 Step 3 `gh pr view --json` (paired Bash/PowerShell fallback); document Dimension 1 multi-task premature-close `❌ BLOCKED` and syntax/`D-03`/non-default-base `⚠️` rules in `references/review-checklist.md` (offline-safe & no-`specs/`-safe); link concisely from `SKILL.md` (`<= 500L`) and `templates/review-report.md`; add 1-line optional accepted-warning promotion pointer (`#149`*) for parent/`gh-cli-workflows`.
3. **`skills/task-merge/` (`#148`):** Add confirmation-gated post-merge linked-issue reconciliation in `SKILL.md` (`<= 500L`) and `references/merge-strategies.md` pointing DRYly to `gh-cli-workflows/references/issues.md` (strip active `status:*`/`in-progress` on auto-closed issues; offer `gh issue close` citing merge SHA on non-default `--base`; never close `Refs #<N>`); add `Linked Issues Reconciled` line to `templates/final-report.md`.
4. Validate `./scripts/validate-skill.sh skills/task-review && ./scripts/validate-skill.sh skills/task-merge && ./scripts/ci-lint.sh`, commit & push, then close `#148` (citing `T44-04` + `T44-06` SHAs) and `#152` (citing `T44-02` + `T44-06` SHAs) removing `in-progress`.

**Validation:**
```bash
test "$(wc -l < skills/task-review/SKILL.md)" -le 500
test "$(wc -l < skills/task-merge/SKILL.md)" -le 500
grep -q ',body' skills/task-review/SKILL.md
grep -q 'Refs #<N>' skills/task-review/references/review-checklist.md
grep -q 'Linked Issues Reconciled' skills/task-merge/templates/final-report.md
for d in task-review task-merge; do ./scripts/validate-skill.sh "skills/${d}"; done
./scripts/ci-lint.sh
# Expected: all exit 0
```

**Gate:** `V44-06`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); updated `task-review/{SKILL.md,references/review-checklist.md,templates/review-report.md}` (`214L`/`118L`/`67L`: `,body`, Dimension 1 audit, `#149`* pointer) and `task-merge/{SKILL.md,references/merge-strategies.md,templates/final-report.md}` (`345L`/`118L`/`73L`: post-merge reconciliation, `Linked Issues Reconciled`); `5/5` greps, `validate-skill.sh` `2/2`, and `ci-lint.sh` (`227/227`) exited `0`.

---

## Workstream D — SDD Lifecycle Skills

### T44-07 — Update `sdd-plan`, `sdd-tasks`, `sdd-validation` & `sdd-governance` (`#138`*, `#139`, `#142`*, `#143`*)

- [x] **Complete**

**Objective:** Add pre-creation `D-24` line-budget estimation (`sdd-plan`), safe Issue Form → `**Validation:**` / 6-column `VR-VAL-05` traceability (`sdd-plan`/`sdd-tasks`/`sdd-validation`), `[x]`-preserving incremental `Insert-Task` (`sdd-tasks` + `sdd-validation` `V<NN>-<max+1>`), and `DEC-P<NN>-<XX>` issue-triage ADR seeding (`sdd-governance` + `sdd-plan`).

**Expected changes:**
- `skills/sdd-plan/{SKILL.md,references/schema-and-validation.md,references/phase-plan-format.md,templates/phase-plan.md.template}` (modified — `#138`* line-budget formula, `#139`* `(#<N>)` EC tags, `#143`* inline `DEC-P<NN>-<XX>` / `requirements.md` links)
- `skills/sdd-tasks/{SKILL.md,references/schema-and-validation.md}` (modified — `#139`* `**Validation:**` mapping, `#142`* Workflow 2b `Insert-Task`)
- `skills/sdd-validation/{SKILL.md,references/gate-schema-and-evidence.md}` (modified — `#139` Pass-5-portable `#<N>` in 6-col `Description`, `#142`* append-only `V<NN>-<max+1>` Pre-tag gate rule)
- `skills/sdd-governance/SKILL.md` (modified — `#143`* seeding `DEC-P<NN>-<XX>` / `DEC-<NNN>` from confirmed issue decisions)

**Dependencies:** `T44-02`, `T44-04`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) (`#138`, `#139`, `#142`, `#143` already active).
2. **`sdd-plan`:** Add canonical pre-creation line-budget formula (`90 + 30*N_tasks`, `110 + 6*N_deliverables`, `<= 850` / `851–1000` / `> 1000` split halt) to `references/schema-and-validation.md` with 1-line pointer in `SKILL.md`; add optional `(#<N>)` EC annotation and inline `[DEC-P<NN>-<XX>](../../decisions.md)` / `[requirements.md](../../requirements.md)` links in `references/phase-plan-format.md` and `templates/phase-plan.md.template`.
3. **`sdd-tasks`:** Map `issue-remediation-plan.md` `Verification:`/`Source Criteria:` into canonical `**Validation:**` blocks (`# Manual:` for prose/unsafe items); add **Workflow 2b — Insert-Task** in `SKILL.md` and canonical rules in `references/schema-and-validation.md` (`Status: 🔵 Active` only, `[x]` prefix immutability, reject `[x]`-depends-on-new, leveled-BFS over pending subgraph + cycle halt, `T<NN>-<max+1>`, `D-24 <= 1,000L` without trimming `[x]`, parent-only labels).
4. **`sdd-validation`:** Preserve 6-column `VR-VAL-05` table (`Gate | Description | Evidence command | Status | Owner | EC`), documenting Pass-5-portable `#<N>` or dynamically derived `[#<N>](https://github.com/<owner>/<repo>/issues/<N>)` in `Description`; document append-only `V<NN>-<max+1>` Pre-tag gate insertion without renumbering Release gates (`VR-VAL-07`/`VR-VAL-13` lockstep).
5. **`sdd-governance`:** Add concise Step 3 `decisions.md` bullet for seeding `DEC-P<NN>-<XX>` / `DEC-<NNN>` from confirmed ambiguous issue decisions (append-only, `D-06` deferral, Pass-5-safe placeholders).
6. Validate `validate-skill.sh` on all 4 skills + `./scripts/ci-lint.sh`, commit & push, then close `#139` citing `T44-04` + `T44-07` SHAs and removing `in-progress`.

**Validation:**
```bash
for d in sdd-plan sdd-tasks sdd-validation sdd-governance; do
  test "$(wc -l < "skills/${d}/SKILL.md")" -le 500
  ./scripts/validate-skill.sh "skills/${d}"
done
grep -q 'Insert-Task' skills/sdd-tasks/SKILL.md
grep -q '90 + ' skills/sdd-plan/references/schema-and-validation.md
grep -q 'max+1' skills/sdd-validation/references/gate-schema-and-evidence.md
./scripts/ci-lint.sh
# Expected: all exit 0
```

**Gate:** `V44-07`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); updated `sdd-plan` (`SKILL.md` `267L`, line-budget formula, `(#<N>)` & `DEC-P<NN>-<XX>` links), `sdd-tasks` (`SKILL.md` `285L`, Workflow 2b `Insert-Task`, `# Manual:` mapping), `sdd-validation` (`SKILL.md` `261L`, 6-col `VR-VAL-05` `#<N>` & `V<NN>-<max+1>`), and `sdd-governance` (`SKILL.md` `254L`, `DEC-P<NN>-<XX>` seeding); `validate-skill.sh` `4/4`, `3/3` greps, and `ci-lint.sh` (`227/227`) exited `0`.

---

### T44-08 — Update `sdd-status`, `sdd-rotate-phase` & `release-prepare` (`#149`*, `#150`*, `#151`*)

- [x] **Complete**

**Objective:** Add opt-in `--with-issues` 3-class drift reconciliation to `sdd-status` (keeping default local/offline), add offline-safe parent-side issue/milestone closeout auditing and carryover promotion pointer to `sdd-rotate-phase`, and align `release-prepare` Step 2 with `D-25` phase paths and optional closed-issue enrichment.

**Expected changes:**
- `skills/sdd-status/{SKILL.md,references/cross-doc-validation.md,templates/status-validation-report.md}` (modified — `#150`* `--with-issues` opt-in drift audit)
- `skills/sdd-rotate-phase/{SKILL.md,references/rotation-checklist.md,templates/phase-notes.md}` (modified — `#151`* parent-side closeout checklist + `Resolved Issues` in `phase-notes.md`, `#149`* carryover promotion pointer)
- `skills/release-prepare/SKILL.md` (modified — `#151`* replace legacy `specs/tasks.md` Step 2 with `D-25` phase resolution + optional closed-issue/milestone enrichment)

**Dependencies:** `T44-02`, `T44-04`

**Implementation Steps:**
1. Move `#151` to active (`@me` + `in-progress`; `#149`, `#150` already active) and activate `skill-creator` (`D-08`).
2. **`sdd-status` (`#150`*):** Add `--with-issues` to `argument-hint` and concise opt-in drift step in `SKILL.md` (`<= 500L`); define canonical 3-class drift rules (`local-ahead`, `remote-ahead`, `unplanned-milestone` → `#142`) with paired Bash/PowerShell checks in `references/cross-doc-validation.md`; add optional drift table section in `templates/status-validation-report.md` (offline-safe `N/A` fallback).
3. **`sdd-rotate-phase` (`#151`*, `#149`*):** Add paired Bash/PowerShell issue-closure & lingering-label audit + confirmation-gated milestone closeout checklist in `references/rotation-checklist.md`; link concisely from `SKILL.md` Step 2 (strictly parent/`gh-workflows-runner`, preserving `sdd-snapshot-agent` no-`execute` contract) plus optional Section 7 carryover promotion pointer (`#149`*); add optional `Resolved Issues` line in `templates/phase-notes.md` Section 2.
4. **`release-prepare` (`#151`*):** Update `SKILL.md` Step 2 to resolve `specs/phases/phase-<NN>/{plan,tasks}.md` via `D-25` (keeping root `specs/tasks.md` strictly as Step 3 legacy fallback and git-log fallback in no-`specs/` repos) and document optional `gh issue list --state closed --milestone "<milestone>"` enrichment (paired Bash/PowerShell, `<= 500L`).
5. Validate `validate-skill.sh` on all 3 skills + `./scripts/ci-lint.sh`, commit & push (leave `#149`, `#150`, `#151` active for `T44-09`).

**Validation:**
```bash
for d in sdd-status sdd-rotate-phase release-prepare; do
  test "$(wc -l < "skills/${d}/SKILL.md")" -le 500
  ./scripts/validate-skill.sh "skills/${d}"
done
grep -q '\--with-issues' skills/sdd-status/SKILL.md
grep -q 'D-25' skills/release-prepare/SKILL.md
grep -q 'Resolved Issues' skills/sdd-rotate-phase/templates/phase-notes.md
./scripts/ci-lint.sh
# Expected: all exit 0
```

**Gate:** `V44-08`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); updated `sdd-status` (`SKILL.md` `319L`, `cross-doc-validation.md` `341L`, `status-validation-report.md` `143L`: `--with-issues` 3-class drift audit), `sdd-rotate-phase` (`SKILL.md` `335L`, `rotation-checklist.md` `253L`, `phase-notes.md` `73L`: closeout audit, `Resolved Issues`, `#149`* pointer), and `release-prepare` (`SKILL.md` `431L`: `D-25` Step 2 + closed-issue enrichment); `validate-skill.sh` `3/3`, `3/3` greps, and `ci-lint.sh` (`227/227`) exited `0`.

---

## Workstream E — Mode Orchestration, Evals/CI, Governance Sync & Full Validation

### T44-09 — Update `modes/sdd-assistant.yaml` Orchestration & `whenToUse` Triggers (`#138`, `#140`, `#142`, `#143`, `#149`, `#150`, `#151`)

- [x] **Complete**

**Objective:** Wire all Phase 44 multi-skill GitHub ↔ SDD orchestration flows and explicit issue-creation/labeling/assignment `whenToUse` triggers into `modes/sdd-assistant.yaml` DRYly and Pass-5-cleanly.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — `whenToUse`, GitHub Issue-to-Plan Workflow Steps 1/3b/5b/6, Workflow 5 Stage 1/2, Standalone Operations)

**Dependencies:** `T44-04`, `T44-06`, `T44-07`, `T44-08`

**Implementation Steps:**
1. Update `whenToUse` issue triggers to include `"create a GitHub issue"` and `"label and assign issue"` alongside existing issue-to-plan triggers (`#140` / `#149` user-confirmed nuance).
2. Update **GitHub Issue-to-Plan Workflow**:
   - Step 1 (`#138`): pass optional `milestone` alongside `issue_numbers` to `gh-workflows-runner`.
   - Step 3b (`#143`): when `specs/` exists, check `specs/requirements.md` for Mode 2 scope changes and offer opt-in `DEC-P<NN>-<XX>` ADR export in the same triage `ask_followup_question`; delegate via `sdd-spec-author` (`C-20`) with caller-supplied OS-aware `date` (`C-05`) and `D-06` concurrency deferral (`defer_root_edits: true` records drafts in `phase-<NN>/plan.md` instead of shared root files). Use Pass-5-safe placeholders only (`DEC-P<NN>-<XX>`, never literal `DEC-P44`/`DEC-004`).
   - Step 5b (`#142`): document active-phase incremental single-issue intake delegating atomic 3-file update to `sdd-phase-planner` → `sdd-spec-validator` (`scope: "full"`) + parent label transition.
   - Step 6 (`#140`): reference `gh-cli-workflows` multi-state transitions (`status:planned` → `status:in-progress` + `@me` → `status:in-review` → closed + label cleanup, with legacy `in-progress` fallback), parent-only behind `ask_followup_question`.
3. Update **Workflow 5 (Phase Cadence & Freeze-in-Place Rotation)** and **Standalone Operations**:
   - Stage 1 (`#150`): document optional `--with-issues` parallel pairing (`sdd-spec-validator` + `gh-workflows-runner`, `T-07`), keeping `sdd-spec-validator` strictly local/offline.
   - Stage 2 / Completion (`#151`, `#149`): add optional parent-side `gh-workflows-runner` issue/milestone closeout audit before `sdd-snapshot-agent`, and 1-line optional carryover/accepted-warning promotion hand-off.
4. Validate YAML syntax, `./scripts/ci-validate-personas.sh`, and `./scripts/ci-lint.sh` (Pass 5), commit & push, then close `#138`, `#140`, `#142`, `#143`, `#149`, `#150`, and `#151` citing all resolving commit SHAs and removing `in-progress`.

**Validation:**
```bash
grep -q 'create a GitHub issue' modes/sdd-assistant.yaml
grep -q 'label and assign issue' modes/sdd-assistant.yaml
grep -q 'milestone' modes/sdd-assistant.yaml
grep -q 'DEC-P<NN>-<XX>' modes/sdd-assistant.yaml
grep -q '\--with-issues' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
# Expected: all exit 0, 0 Pass 5 violations
```

**Gate:** `V44-09`

**Task record:** 2026-12-29 — Updated `modes/sdd-assistant.yaml` (`874L` → `898L`, `+34/-10`): `whenToUse` (`create a GitHub issue`, `label and assign issue`), GitHub Issue-to-Plan Step 1 (`milestone`), Step 3b (`requirements.md` Mode 2 + `DEC-P<NN>-<XX>` via `sdd-spec-author` with `C-05`/`D-06`), Step 5b (`Insert-Task` via `sdd-phase-planner` → `sdd-spec-validator`), Step 6 (`status:*`/legacy fallback), Workflow 5 Stage 1 (`--with-issues`), Stage 2 (`gh-workflows-runner` closeout audit), Completion (`#149` promotion), and Standalone Ops note; `5/5` greps, `ci-validate-personas.sh` (`17/17` + `19`), and `ci-lint.sh` (`227/227`) exited `0`.

---

### T44-10 — Add Eval Scenarios Across 5 Skills & Automated Eval JSON Validation in `ci-test.sh` (`#146`)

- [x] **Complete**

**Objective:** Add PII-free (`D-18`), Pass-5-portable eval scenarios covering `#138`–`#143` and reverse promotion across 5 `evals/evals.json` suites, and add automated `skills/*/evals/*.json` JSON parse & schema validation to `scripts/ci-test.sh`.

**Expected changes:**
- `skills/{gh-cli-workflows,git-workflows,sdd-plan,sdd-tasks,sdd-governance}/evals/evals.json` (modified — add targeted `#138`–`#143` + `#149` scenarios matching each file's existing schema)
- `scripts/ci-test.sh` (modified — add stdlib Python `skills/*/evals/*.json` JSON parse & required-key validation)

**Dependencies:** `T44-05`, `T44-06`, `T44-07`, `T44-08`

**Implementation Steps:**
1. Move `#146` to active (`@me` + `in-progress`) and activate `skill-creator` (`D-08`).
2. Inspect each of the 5 `evals/evals.json` schemas and append concise, realistic, PII-free (`D-18`), numeric-`T<NN>-<XX>` scenarios covering:
   - `gh-cli-workflows`: milestone + umbrella vs. blocker DAG (`#138`), untrusted repro sanitization (`#139`), `status:*`/legacy fallback (`#140`), reverse carryover promotion (`#149`).
   - `git-workflows`: multi-task `Refs #<N>` vs. final `Closes #<N>` and non-default `--base` manual close fallback (`#141`).
   - `sdd-plan`: pre-creation `> 1,000L` budget triggering sequential two-phase split proposal (`#138`).
   - `sdd-tasks`: incremental `Insert-Task` preserving `[x]` records, rejecting `[x]`-depends-on-new, acyclic BFS, and `<= 1,000L` (`#142`).
   - `sdd-governance`: seeding `DEC-P<NN>-<XX>` from confirmed ambiguous issue decisions with `D-06` concurrent-branch deferral (`#143`).
3. Add stdlib Python `skills/*/evals/*.json` parse & schema check in `scripts/ci-test.sh` (offline, zero new dependencies).
4. Validate `./scripts/ci-test.sh all && ./scripts/ci-lint.sh`, commit & push, then close `#146` citing `T44-10` SHA and removing `in-progress`.

**Validation:**
```bash
for f in skills/{gh-cli-workflows,git-workflows,sdd-plan,sdd-tasks,sdd-governance}/evals/evals.json; do
  python3 -m json.tool "$f" >/dev/null
done
./scripts/ci-test.sh all && ./scripts/ci-lint.sh
# Expected: all exit 0
```

**Gate:** `V44-10`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); added `9` PII-free, Pass-5-portable scenarios across 5 `evals/evals.json` suites (`gh-cli-workflows` +4, `git-workflows` +2, `sdd-plan` +1, `sdd-tasks` +1, `sdd-governance` +1) and added stdlib Python `skills/*/evals/*.json` validation (`37/37` files, supporting list + dict `evals.json` & `trigger`/`should_trigger` `train.json`) in `scripts/ci-test.sh` (`387L`); `json.tool` `5/5`, `ci-test.sh all` (`21/21` gh, `37/37` evals), and `ci-lint.sh` (`227/227`) exited `0`.

---

### T44-11 — Synchronize All Required Governance Files & `specs/spec-index.md`

- [x] **Complete**

**Objective:** Synchronize all required governance files (`AGENTS.md` root + scoped, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) with the post-Phase-44 codebase state.

**Expected changes:**
- Affected `AGENTS.md` files (root, `skills/`, `agent_personas/`, `scripts/`, `specs/`, `rules/` as affected)
- `README.md` (keeping `Current Version` at `1.37.0` until `T44-13`), `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`
- `specs/plan.md` (`Architecture Overview` only; keep Phase 44 row `🔵 In Progress` until `T44-14`)
- `specs/spec-index.md` (promote `SPEC-254`–`SPEC-260` → `Implemented`)

**Dependencies:** `T44-09`, `T44-10`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`).
2. Audit and update affected `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and `specs/plan.md` (`Architecture Overview`) to reflect `issue_triage_summary.py`, the expanded GitHub ↔ SDD lifecycle (`#138`–`#143`, `#146`–`#152`), `modes/sdd-assistant.yaml` line count/triggers, and updated `ci-test.sh` checks.
3. Promote `SPEC-254`–`SPEC-260` from `Planned` to `Implemented` in `specs/spec-index.md`.
4. Validate `./scripts/ci-lint.sh`, commit & push.

**Validation:**
```bash
test "$(grep -cE '^\| SPEC-2(5[4-9]|60) .*Implemented' specs/spec-index.md)" -eq 7
./scripts/ci-lint.sh
# Expected: exit 0
```

**Gate:** `V44-11`

**Task record:** 2026-12-29 — Synchronized `9` governance/docs files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md` keeping `Current Version` `1.37.0`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview` keeping Phase 44 `🔵 In Progress`, and `specs/spec-index.md` `v6.17` promoting `SPEC-254`–`SPEC-260` `7/7 Implemented`); audited `specs/AGENTS.md`, `rules/AGENTS.md`, `docs/INSTALL.md` (clean); `7/7` check and `ci-lint.sh` (`227/227`) exited `0`.

---

### T44-12 — Full CI Suite, 13-Issue Lifecycle, DRY/Portability/OS-Awareness & History Audits

- [x] **Complete**

**Objective:** Verify the entire repository passes CI, all 13 GitHub issues (`#138`–`#143`, `#146`–`#152`) are closed citing resolving commit SHAs with zero lingering active status labels, line limits hold, and frozen phases `phase-01`–`phase-43` remain unmodified.

**Expected changes:** None (read-only verification + `**Task record:**` update)

**Dependencies:** `T44-11`

**Implementation Steps:**
1. Run full CI: `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Verify via `gh issue view <N> --json state,labels,comments` for `#138`–`#143` and `#146`–`#152` that `13/13` are `CLOSED`, `0` carry `in-progress` or `status:in-progress` / `status:in-review`, and each closing comment cites every resolving commit SHA.
3. Verify DRYness, Pass 4 (`95` rules), Pass 5 portability (`0` violations), Bash + PowerShell OS-awareness across edited files, every `SKILL.md <= 500L`, `phase-44/{plan,tasks}.md <= 1,000L`, and `git diff --name-status 164a32e -- specs/phases/ ':!specs/phases/phase-44' ':!specs/phases/README.md'` is empty.
4. Record results in `**Task record:**`, commit & push.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
wc -l specs/phases/phase-44/plan.md specs/phases/phase-44/tasks.md
git diff --name-status 164a32e -- specs/phases/ ':!specs/phases/phase-44' ':!specs/phases/README.md'
# Expected: CI exit 0, plan/tasks <= 1000, empty frozen diff
```

**Gate:** `V44-12`

**Task record:** 2026-12-29 — Full CI exited `0` (`ci-lint.sh`: `23/23` skills, `27/27` phase specs, `95` rules, `227/227` portable files = `42` + `185`; `ci-validate.sh`: `23/23`; `ci-validate-personas.sh`: `17/17` + `19` `allowedSubagents`; `ci-test.sh all`: `37/37` evals, `21/21` gh, `24/24` commit, `14/14` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `21` `.sh` + `issue_triage_summary.py` `py_compile`; `pwsh` skipped locally); GitHub audit verified `13/13` issues (`#138`–`#143`, `#146`–`#152`) `CLOSED` citing resolving SHAs with `0` active status/`in-progress` labels; `plan.md` `160L`, `tasks.md` `616L`, `validation.md` `98L`, `modes/sdd-assistant.yaml` `898L`, `rules/sdd-rules.md` `155L`, max `SKILL.md` `431L`; empty frozen diff vs `164a32e`; `0` real local user paths. (`V44-12` / `EC-44-E4` closed with risk mitigation in `T44-13`.)

---

## Workstream F — Release `v1.38.0` & Freeze-in-Place Closeout

### T44-13 — Record Pre-Tag Gates, Bump `VERSION` to `1.38.0`, Validate Changelog & Dry-Run Release

- [x] **Complete**

**Objective:** Close `V44-01`–`V44-12`, transition `RSK-P44-01`–`RSK-P44-05` to `🟢 Mitigated`, bump `VERSION` → `1.38.0`, sync all 23 skills, update `README.md`, `CHANGELOG.md` & `release-notes/RELEASE_NOTES.md`, validate, and dry-run release.

**Expected changes:**
- `VERSION`, 23 `skills/*/SKILL.md` (`metadata.version: "1.38.0"`), `README.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`
- `specs/risk-register.md` (`RSK-P44-01`–`RSK-P44-05` → `🟢 Mitigated`)
- `specs/phases/phase-44/validation.md` (`V44-01`–`V44-12` → `✅ PASS`)

**Dependencies:** `T44-12`

**Implementation Steps:**
1. Record evidence for `V44-01`–`V44-12` in `specs/phases/phase-44/validation.md` and mitigate `RSK-P44-01`–`RSK-P44-05` in `specs/risk-register.md` (`0` open `🔴` risks).
2. Bump `VERSION` to `1.38.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` `Current Version` to `1.38.0`.
3. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`), draft `release-notes/RELEASE_NOTES.md`, and update `CHANGELOG.md` (`[v1.38.0]`, sole writer `release-prepare`).
4. Validate `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` and run `./scripts/release.sh --dry-run 1.38.0`.
5. Commit & push.

**Validation:**
```bash
cat VERSION
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
./scripts/release.sh --dry-run 1.38.0
# Expected: 1.38.0, 23 matching SKILL.md, exit 0
```

**Gate:** `V44-12`, `V44-13`, `V44-14`

**Task record:** 2026-12-29 — Recorded `V44-01`–`V44-12` `✅ PASS` (`12/15`) in `validation.md` (`109L`); transitioned `RSK-P44-01`–`05` & `V-RSK-P44-01`–`05` to `🟢 Mitigated` / `✅ PASS` (`0` open `🔴` risks); bumped `VERSION` & `README.md` to `1.38.0`, synced `23/23` `skills/*/SKILL.md`; drafted & validated `release-notes/RELEASE_NOTES.md` (`18L`), prepended `[v1.38.0]` into `CHANGELOG.md` (`1110L`); full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) and `release.sh --dry-run 1.38.0` exited `0`.

---

### T44-14 — Merge Release PR, Publish `v1.38.0` & Freeze Phase 44 in Place

- [x] **Complete**

**Objective:** Land the Phase 44 PR with all GitHub Actions green, publish annotated tag `v1.38.0` and GitHub Release, close `V44-13`–`V44-15`, and freeze Phase 44 in place with 7-section `notes.md` via `chore/phase-44-closeout`.

**Expected changes:**
- Release tag `v1.38.0` and GitHub Release `v1.38.0`
- `specs/phases/phase-44/{plan,tasks,validation}.md` (`Status: 🔒 Frozen`), `specs/phases/phase-44/notes.md` (7 sections incl. resolved issues `#138`–`#143`, `#146`–`#152`)
- `specs/plan.md`, `specs/phases/README.md` (via `chore/phase-44-closeout`)

**Dependencies:** `T44-13`

**Implementation Steps:**
1. Open and merge the Phase 44 PR (behind Gates 1/5/2/3 — pairing Gate 5 `C-19` with Gate 3 `C-17` when `--strategy rebase` is used; `C-15`, `C-19`, `C-16`, `C-17`) once all CI checks pass.
2. Publish annotated tag `v1.38.0` and GitHub Release `v1.38.0` (behind Gates 4 & 5; `C-18`, `C-19`); run `release-qa-reviewer` post-publish verification.
3. On `chore/phase-44-closeout` cut from `main`: freeze `specs/phases/phase-44/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-44/notes.md`, close `V44-13`–`V44-15`, update `specs/plan.md` Roadmap row to `✅ Complete` and `specs/phases/README.md`, and land via PR.

**Validation:**
```bash
git tag -l v1.38.0
gh release view v1.38.0 --json tagName,url
test -s specs/phases/phase-44/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-44/plan.md specs/phases/phase-44/tasks.md specs/phases/phase-44/validation.md
# Expected: v1.38.0, release JSON, non-empty notes.md, 1 per file
```

**Gate:** `V44-15`

**Task record:** 2026-12-29 — PR `#154` passed all 3 GitHub Actions checks on first run (`16s`, `1m29s`, `1m48s`) and rebase-merged onto `main` (`d399279`..`648f61a`); published annotated tag `v1.38.0` (`cb194a1` → `648f61a`) & GitHub Release (`publishedAt: 2026-12-30T05:49:54Z`); post-publish QA passed (`install.sh:0`, `install.ps1:0`, `13/13` issues `CLOSED`, `0` lingering active status labels); closed `V44-13`–`V44-15` (`15/15`), froze Phase 44 in place (`Status: 🔒 Frozen`, `EC-44-F3` `[x]`), created 7-section `specs/phases/phase-44/notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P44-06` via `chore/phase-44-closeout`.
