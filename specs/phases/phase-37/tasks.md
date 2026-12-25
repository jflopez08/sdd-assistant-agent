# Current Tasks — sdd-assistant-agent

**Phase:** 37 — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall

**Version:** 1.30.0 → 1.31.0

**Target Release:** `v1.31.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-37/tasks.md` and is never moved on phase rotation. At Phase 37 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-36/tasks.md`](../phase-36/tasks.md). Never modify frozen phase directories.

---

## Phase 37 — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall

### Overview

Phase 37 resolves all 13 open GitHub issues (`#38`–`#50`), adds IBM Bob's built-in `explore` and
`general` agents to `allowedSubagents` (updating CI parity Check 4), adds surgical `-u` /
`--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`) support with automated
integration tests, tracks every issue through `in-progress` → closed with resolving commit SHA,
synchronizes all required governance files (`AGENTS.md` + 5 scoped `AGENTS.md`, `README.md`,
`CONTRIBUTING.md`, `docs/`, `specs/`), and targets **`v1.31.0`** (`1.30.0` → `1.31.0`, MINOR).
Net repository totals remain **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents
in `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline, Constitution & Issue Setup:** 2 tasks (`T37-01`–`T37-02`)
- **B — Subagent & Skill Tool-Contract Fixes (`#38`, `#39`, `#40`):** 2 tasks (`T37-03`–`T37-04`)
- **C — Path Resolution, Release Alignment, Rule Scoping & Missing-`specs/` Handling (`#41`–`#50`):** 3 tasks (`T37-05`–`T37-07`)
- **D — Surgical Installer Uninstall (`-u`/`--uninstall`, `-Uninstall`/`-u`) & Tests:** 3 tasks (`T37-08`–`T37-10`)
- **E — Governance Synchronization & Full Validation:** 2 tasks (`T37-11`–`T37-12`)
- **F — Release `v1.31.0` & Freeze-in-Place Closeout:** 2 tasks (`T37-13`–`T37-14`)

### Task Index

Tasks are ordered strictly by dependency tier (no task depends on a task appearing below it).
Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T37-01 | Record `DEC-P37-01`–`DEC-P37-06`, `RSK-P37-01`–`RSK-P37-05`, `SPEC-203`–`SPEC-209`, register Phase 37 in `specs/plan.md`, and verify `in-progress` label & `#38` AC | A | `#38` (prep) | — | [x] |
| T37-02 | Amend `specs/constitution.md` (v1.21 → v1.22) and update `specs/requirements.md` | A | — | T37-01 | [x] |
| T37-03 | Resolve `#38` & `#39`: add built-in `explore`/`general` to `allowedSubagents`, switch named stages & `C-20`/`T-07` to `name: "<persona>"`, add precedence, update `ci-validate-personas.sh` Check 4 | B | `#38`, `#39` | T37-01 | [x] |
| T37-04 | Resolve `#40`: replace `use_skill` `skill:`/`input:` objects with `skill_name` + prose parameters in `modes/sdd-assistant.yaml` | B | `#40` | T37-03 | [x] |
| T37-05 | Resolve `#41`, `#43`, `#44`, `#47`, `#49` (and mode parts of `#42`, `#46`, `#50`) in `modes/sdd-assistant.yaml` | C | `#41`, `#42`*, `#43`, `#44`, `#46`*, `#47`, `#49`, `#50`* | T37-04 | [x] |
| T37-06 | Resolve `#42` & `#46` in `skills/task-review/`, `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md` | C | `#42`*, `#46`* | T37-02 | [x] |
| T37-07 | Resolve `#45`, `#48`, `#50` (and rules parts of `#42`, `#46`) in `rules/sdd-rules.md` (`95` rules preserved, conditional 5th section) | C | `#42`, `#45`, `#46`, `#48`, `#50` | T37-02, T37-03 | [x] |
| T37-08 | Implement surgical `-u` / `--uninstall` in `install.sh` (`--workspace`/`-w`, `--dry-run`, `--clean`, offline/piped, idempotent) | D | — | T37-01 | [x] |
| T37-09 | Implement surgical `-Uninstall` (`-u` alias) in `install.ps1` with full parity to `install.sh` | D | — | T37-01 | [x] |
| T37-10 | Add & execute automated uninstall integration test suite (`scripts/tests/test_install_uninstall.sh`) and wire into `scripts/ci-test.sh` | D | — | T37-08, T37-09 | [x] |
| T37-11 | Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` | E | — | T37-02, T37-05, T37-06, T37-07, T37-10 | [x] |
| T37-12 | Run full CI suite, uninstall smoke tests, GitHub issue closure audit (`#38`–`#50`), line-limit & frozen-history audits | E | `#38`–`#50` (audit) | T37-11 | [x] |
| T37-13 | Record pre-tag gates `V37-01`–`V37-12`, mitigate `RSK-P37-*`, bump `VERSION` → `1.31.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T37-12 | [x] |
| T37-14 | Merge release PR, publish tag `v1.31.0` & GitHub release, close `V37-13`–`V37-15`, freeze Phase 37 in place & write 7-section `notes.md` | F | — | T37-13 | [x] |

*\*Partial issue work: `#42`, `#46`, and `#50` span `modes/sdd-assistant.yaml`, `skills/`/`agent_personas/`, and `rules/sdd-rules.md`; close each multi-task issue once its final task (`T37-07`) is committed and pushed, citing all resolving commit SHAs.*

**Parallel opportunities:** `T37-02`, `T37-03`, `T37-08`, and `T37-09` can run in parallel after `T37-01`; `T37-06`, `T37-07`, and `T37-10` can run in parallel with `T37-05` once their direct prerequisites complete.

**Conventions for every task:**
- Branch: `phase/37-issue-remediation-uninstall` (from `main` baseline `35a7597`) or per-task `feature/t37-<NN>`.
- **GitHub issue lifecycle:** Before starting work on any issue `#<N>`, move it to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`). Once resolved, verified, and committed (with commit pushed to branch), close it removing `in-progress` and citing the resolving commit SHA (`gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`).
- Activate `skill-creator` (`specs/constitution.md` §7.5) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-37/plan.md` and `tasks.md` ≤ 1,000 lines (§2.6); never modify frozen `specs/phases/phase-01/`–`phase-36/`, `phase-file-examples/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` before writing any dated content (Rule `C-05`); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline, Constitution & Issue Setup

### T37-01 — Record Phase 37 Decisions, Risks, Spec Index & Issue Setup

- [x] **Complete**

**Objective:** Lock Phase 37 decisions, risks, and capability specs in governance registers, register Phase 37 in `specs/plan.md`, and verify GitHub `in-progress` label and `#38` acceptance criteria.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P37-01` through `DEC-P37-06`)
- `specs/risk-register.md` (modified — add `RSK-P37-01` through `RSK-P37-05`)
- `specs/spec-index.md` (modified — add `SPEC-203` through `SPEC-209` as `Planned`)
- `specs/plan.md` (modified — add Phase 37 `🔵 In Progress` row in Roadmap Overview and Phase 37 dependency bullet)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and append `DEC-P37-01`–`DEC-P37-06` to `specs/decisions.md` (append-only):
   - `DEC-P37-01`: Add Bob built-in agents `explore` and `general` to `modes/sdd-assistant.yaml` `allowedSubagents` for ad-hoc/exploration delegation while switching all named workflow stages and `C-20`/`T-07` to `name: "<persona>"`, and allow-list both built-ins in `scripts/ci-validate-personas.sh` Check 4 (`#38`, `#39`).
   - `DEC-P37-02`: Standardize release notes path canonically on `release-notes/RELEASE_NOTES.md` across mode, skills, and validator personas (`#43`).
   - `DEC-P37-03`: Retain single consolidated `rules/sdd-rules.md` (`95` unchanged rule IDs) with a conditional 5th section for skills-repo-only rules (`SKILL.md` presence per `D-22`) and cleaned-up undefined references (`#45`).
   - `DEC-P37-04`: Canonical 3-step `<base-branch>` resolution in `D-22`, `none (<reason>)` reporting in `D-15`, and Step 4 missing-`specs/` offer-bootstrap fallback in `D-25` (`#46`, `#48`, `#50`).
   - `DEC-P37-05`: Surgical `-u` / `--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`) removing only `sdd-assistant-agent`-owned items with workspace, dry-run, offline/piped, and idempotent support.
   - `DEC-P37-06`: `MINOR` release `v1.31.0` (`1.30.0` → `1.31.0`; `23` skills, `17` custom personas + `2` built-ins in `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P37-01`–`RSK-P37-05` to `specs/risk-register.md` (CI Check 4 regression from built-in subagents; accidental deletion of user skills/personas/modes during `--uninstall`; `ci-lint.sh` Pass 4 breakage from `rules/sdd-rules.md` reorganization; missed `rules/sdd-rules.md` or `name: "general"` references in mode/skills/personas; incomplete GitHub issue lifecycle or frozen-phase edits).
3. Register `SPEC-203`–`SPEC-209` as `Planned` in `specs/spec-index.md`.
4. Add Phase 37 (`v1.30.0 → v1.31.0`, `🔵 In Progress`) to `specs/plan.md` Roadmap Overview and Phase Dependencies.
5. Verify via `gh` that the `in-progress` label exists and issue `#38` documents the adjusted acceptance criteria for built-in `explore` and `general`.

**Validation:**
```bash
grep -c "^## DEC-P37-" specs/decisions.md
grep -c "^| RSK-P37-" specs/risk-register.md
grep -cE "^\| SPEC-20[3-9] " specs/spec-index.md
grep -q "Phase 37" specs/plan.md
gh label list | grep -q "in-progress"
```
Expected: `6`, `5`, `7`, exit 0 on `plan.md` and `in-progress` label checks (zero historical deletions).

**Gate:** `V37-01` (`EC-37-A1`)

**Task record:** 2026-12-25 — Appended `DEC-P37-01`–`DEC-P37-06` (`6`), `RSK-P37-01`–`RSK-P37-05` (`5`, `V-RSK-P37-01`–`05`), `SPEC-203`–`SPEC-209` (`7` `Planned`, v6.2), and Phase 37 roadmap/dependency entries in `specs/plan.md`; verified `in-progress` label and `#38` updated AC on GitHub (`git diff --stat`: `+345/-2`).

---

### T37-02 — Amend `specs/constitution.md` (v1.21 → v1.22) & Update `specs/requirements.md`

- [x] **Complete**

**Objective:** Codify Phase 37's architectural and tooling updates in the normative constitution and living requirements specification.

**Expected changes:**
- `specs/constitution.md` (modified — §1.4, §2.5, §2.6, §7.6, Version History `1.22`)
- `specs/requirements.md` (modified — uninstall requirement, built-in subagents, conditional rules section, missing-`specs/` fallback)

**Dependencies:** `T37-01`

**Implementation Steps:**
1. Read `specs/constitution.md` and update:
   - §1.4 Install Scripts: document surgical `-u` / `--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`) flags across global and workspace scopes with `--dry-run` and idempotency.
   - §2.5 Rule File Naming Convention: document the 5th conditional section (*Skills-Repository Rules*, active only when `SKILL.md` files exist per `D-22`) inside single-file `rules/sdd-rules.md`, preserving all 95 rule IDs (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`).
   - §2.6 Phase Specification Layout: add Step 4 missing-`specs/` fallback (stop, report missing paths, offer Setup & Bootstrap) to deterministic phase resolution.
   - §7.6 Agent Personas Directory: update `allowedSubagents:` rule to require 1:1 parity with all 17 custom personas in `agent_personas/` plus IBM Bob's two built-in agents (`explore`, `general`) for ad-hoc/exploration delegation (`DEC-P37-01`), enforced by `scripts/ci-validate-personas.sh` Check 4.
   - Run `date +%Y-%m-%d` and append Version History entry `1.22` (`Phase 37 — v1.31.0`).
2. Update `specs/requirements.md` with surgical uninstall requirements, built-in `explore`/`general` delegation support, conditional skills-repo rule scoping, and missing-`specs/` behaviour.

**Validation:**
```bash
grep -q "1.22" specs/constitution.md
grep -q -- "--uninstall" specs/constitution.md
grep -q "explore" specs/constitution.md && grep -q "general" specs/constitution.md
grep -q "Skills-Repository Rules" specs/constitution.md
grep -q -- "--uninstall" specs/requirements.md
```
Expected: exit 0 on all checks.

**Gate:** `V37-02` (`EC-37-A2`)

**Task record:** 2026-12-25 — Amended `specs/constitution.md` (v1.21 → v1.22: §1.4 `-u`/`--uninstall` & `-Uninstall`/`-u`, §2.5 conditional `Skills-Repository Rules` 5th section, §2.6 Step 4 missing-`specs/` fallback, §7.6 `17` custom personas + `2` built-ins `explore`/`general` = `19` `allowedSubagents`) and updated `specs/requirements.md`; all 5 grep checks passed.

---

## Workstream B — Subagent & Skill Tool-Contract Fixes (`#38`, `#39`, `#40`)

### T37-03 — Resolve `#38` & `#39`: Built-In `explore`/`general`, Persona-Named `spawn_subagent`, Delegation Precedence & CI Check 4

- [x] **Complete**

**Objective:** Fix invalid `name: "general"` subagent invocations across named workflow stages, add built-in `explore` and `general` to `allowedSubagents`, clarify delegation precedence over the generic default, and update CI Check 4.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — add `explore` & `general` to `allowedSubagents:`, rewrite all ~40 `spawn_subagent` examples & rule prose to `name: "<persona>"`, clarify built-in `explore`/`general` ad-hoc usage, add `#39` precedence sentence)
- `rules/sdd-rules.md` (modified — update `C-20` with `name: "<persona>"` + `#39` precedence sentence; update `T-07` to each persona's `name`)
- `scripts/ci-validate-personas.sh` (modified — Check 4 allows built-in `{"explore", "general"}` alongside exact 1:1 parity with `agent_personas/*.md`)

**Dependencies:** `T37-01`

**Implementation Steps:**
1. Move `#38` and `#39` to active: `gh issue edit 38 39 --add-assignee @me --add-label in-progress`.
2. In `modes/sdd-assistant.yaml`:
   - Add `explore` and `general` to `allowedSubagents:` (19 entries total, sorted, 0 duplicates).
   - Rewrite rule prose (`roleDefinition`, `CRITICAL ORCHESTRATOR RULES` #3, `GENERAL REQUEST WORKFLOW` Step 5, `STRUCTURED SDD WORKFLOWS` intro, closing reminder) to state: pass `name: "<persona>"` matching the designated persona (e.g., `name: "task-reviewer"`), keep the `Act as the <agent_persona_name> agent persona.` opener in `description`, and reserve built-in `explore` / `general` for ad-hoc/non-persona exploration or general delegation only (removing the obsolete "never `name: \"explore\"`" clause).
   - Replace `name: "general"` with the matching persona name in every workflow and flow-example `spawn_subagent(...)` call.
   - Add explicit `#39` precedence sentence in `roleDefinition` and `CRITICAL ORCHESTRATOR RULES` #3: *"This mode's mandatory delegation overrides the generic `spawn_subagent` default of doing the work yourself for named-persona workflow stages."*
3. In `rules/sdd-rules.md`:
   - Update `C-20` to use `name: "<persona>"` and include the `#39` precedence clause.
   - Update `T-07` to replace `(`name: "general"`)` with `(each with its own persona `name`)`.
4. In `scripts/ci-validate-personas.sh` Check 4:
   - Define `BUILTIN_ALLOWED_SUBAGENTS = {"explore", "general"}`; enforce `expected_set = set(persona_stems) | BUILTIN_ALLOWED_SUBAGENTS` (so all 17 personas + both built-ins are required with zero duplicates or unknown entries), while `customInstructions` coverage checks the 17 persona stems.
5. Validate with `ci-validate-personas.sh`, `ci-lint.sh`, and grep assertions; commit, push branch, and close `#38` and `#39` citing the commit SHA (removing `in-progress`).

**Validation:**
```bash
! grep -n 'name: "general"' modes/sdd-assistant.yaml rules/sdd-rules.md
grep -qE '^      - explore$' modes/sdd-assistant.yaml
grep -qE '^      - general$' modes/sdd-assistant.yaml
grep -q "overrides the generic" modes/sdd-assistant.yaml rules/sdd-rules.md
./scripts/ci-validate-personas.sh
./scripts/ci-lint.sh
```
Expected: exit 0 on all checks; `ci-validate-personas.sh` reports `Mode-parity: PASS` with 19 `allowedSubagents` (`17` custom personas + `2` built-ins).

**Gate:** `V37-03` (`EC-37-B1`)

**Task record:** 2026-12-25 — Added `explore`/`general` to `allowedSubagents` (`19` total = `17` custom + `2` built-in), switched all `43` `spawn_subagent` calls & `C-20`/`T-07` to persona `name`, added `#39` precedence clause, and updated `ci-validate-personas.sh` Check 4 allow-list; `ci-validate-personas.sh` (`Mode-parity: PASS`, `19` entries) and `ci-lint.sh` (`95` rules) exit `0`.

---

### T37-04 — Resolve `#40`: Fix `use_skill` Invocations in `modes/sdd-assistant.yaml`

- [x] **Complete**

**Objective:** Replace unsupported `use_skill: { skill: ..., input: ... }` examples with valid `use_skill` calls using `skill_name` and conversational prose for parameters.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — Task Execution Stages 4–5, Release Pipeline Stages 1 & 3, Phase Cadence Stage 1, Examples 3 & 4, and parameter-passing note)

**Dependencies:** `T37-03`

**Implementation Steps:**
1. Move `#40` to active: `gh issue edit 40 --add-assignee @me --add-label in-progress`.
2. In `modes/sdd-assistant.yaml`, add a concise note in `GENERAL REQUEST WORKFLOW` Step 5 stating that `use_skill` accepts only `skill_name` and that skill parameters (such as task ID, base branch, strategy, version, or `--no-pr`) are conveyed in conversation after activation, not as tool arguments.
3. Replace every `use_skill: { skill: "...", input: { ... } }` call across Task Execution (Stages 4, 5), Release Pipeline (Stages 1, 3), Phase Cadence (Stage 1), and Flow Examples 3 & 4 with `use_skill(skill_name: "<skill>")` followed by clear prose conveying every parameter previously in `input`.
4. Validate YAML parsing and grep checks; commit, push branch, and close `#40` citing the commit SHA (removing `in-progress`).

**Validation:**
```bash
! grep -nE 'use_skill:.*(skill:|input:)' modes/sdd-assistant.yaml
grep -q 'skill_name:' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh
```
Expected: exit 0 on all checks; zero `skill:` / `input:` object examples remain.

**Gate:** `V37-04` (`EC-37-B2`)

**Task record:** 2026-12-25 — Converted all `use_skill` object examples across Task Execution, Release Pipeline, Phase Cadence, and Flow Examples 3 & 4 to `use_skill(skill_name: "<skill>")` with prose parameters and added Step 5 parameter-passing note; zero `skill:`/`input:` matches, YAML OK, `ci-validate-personas.sh` exit `0`.

---

## Workstream C — Path Resolution, Release Alignment, Rule Scoping & Missing-`specs/` Handling (`#41`–`#50`)

### T37-05 — Resolve `#41`, `#43`, `#44`, `#47`, `#49` (and Mode Portions of `#42`, `#46`, `#50`) in `modes/sdd-assistant.yaml`

- [x] **Complete**

**Objective:** Fix all remaining path, release, skill-taxonomy, workflow-precedence, and missing-`specs/` defects in `modes/sdd-assistant.yaml`.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — rules lookup, runtime paths, release notes path, `release-prepare` alignment, `<base-branch>`, skill grouping, workflow-scope precedence + optional-stage labels, missing-`specs/` precondition + standalone read-only exceptions)

**Dependencies:** `T37-04`

**Implementation Steps:**
1. Move `#41`, `#42`, `#43`, `#44`, `#46`, `#47`, `#49`, `#50` to active via `gh issue edit ... --add-assignee @me --add-label in-progress`.
2. Apply targeted edits to `modes/sdd-assistant.yaml`:
   - **`#41`:** Define canonical rules loading **once** in `NORMATIVE RULES — MANDATORY LOADING` (`.bob/rules-sdd-assistant/sdd-rules.md` workspace-first, `~/.bob/rules-sdd-assistant/sdd-rules.md` global fallback; if neither exists, stop and instruct the user to run `install.sh` or `install.ps1`). Reference this canonical rule concisely elsewhere instead of repeating the full fallback boilerplate.
   - **`#42` (mode portion):** Replace all `rules/sdd-rules.md` references (Code Review Step 2, Knowledge Capture Step 1, Task Execution Stage 1, `task-review` description) with the installed `.bob/rules-sdd-assistant/sdd-rules.md` (+ global fallback); remove runtime `agent_personas/` wording in `roleDefinition` (keep `.bob/agents/` workspace-first / `~/.bob/agents/` global fallback, noting `agent_personas/` only if referencing the `sdd-assistant-agent` source repo).
   - **`#43`:** Replace stray root `RELEASE_NOTES.md` mentions (Timestamp Guard, Release Pipeline Outputs & Completion Criteria) with `release-notes/RELEASE_NOTES.md`.
   - **`#44`:** Align Release Pipeline Stage 1 and Example 4 to the same `release-prepare` prose invocation matching `skills/release-prepare/SKILL.md` (analyze git history since last tag, propose next SemVer bump unless the user explicitly supplies a version, confirm bump, draft `release-notes/RELEASE_NOTES.md`; remove invented `mode: "audit"`).
   - **`#46` (mode portion):** Change Release Pipeline Prerequisites from `clean on main` to `working tree clean on <base-branch> (default: main; resolved per D-22)` and pass `<base-branch>` in the `release-preflight-checker` spawn description.
   - **`#47`:** Reword Setup & Bootstrap Purpose to name the 8 spec-authoring skills explicitly (`sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-status`, `sdd-governance`, `sdd-rotate-phase`); rename `SDD LIFECYCLE SKILLS (23)` to `AVAILABLE SKILLS` (drop hard-coded `(23)`) and group into logical sub-categories.
   - **`#49`:** Add workflow-scope precedence rule in `CRITICAL ORCHESTRATOR RULES` (defined workflow stages are in scope; base "stop and report" applies only outside those stages); require announcing the workflow and stages up front in `GENERAL REQUEST WORKFLOW` Step 4; label optional/user-gated stages explicitly (Workflow 1 optional governance registers; Workflow 3 Stage 4 `--no-pr` & Stage 5 merge; Workflow 5 Stage 1 `--sync` & Stage 2 `scaffold_next`).
   - **`#50` (mode portion):** Add a missing-`specs/` precondition step to `GENERAL REQUEST WORKFLOW` (if `specs/constitution.md` and legacy `specs/tasks.md` are missing, stop, report missing paths, and offer Setup & Bootstrap via `ask_followup_question`) and list the standalone/read-only workflows allowed without `specs/` with caveats (Code & Configuration Review, Documentation Search, ad-hoc Git/GitHub/QA, standalone `release-prepare`).
   - Also update wording referencing "95 normative rules" to note general SDD rules + conditional skills-repository rules (`#45`), and align Present Results wording with `D-15` (`#48`).
3. Validate YAML parsing and `./scripts/ci-validate-personas.sh`; commit, push branch, and close `#41`, `#43`, `#44`, `#47`, `#49` citing the commit SHA (removing `in-progress`). Keep `#42`, `#46`, `#50` `in-progress` until `T37-06` and `T37-07` complete.

**Validation:**
```bash
! grep -n 'rules/sdd-rules.md' modes/sdd-assistant.yaml
! grep -n 'mode.*audit' modes/sdd-assistant.yaml
! grep -n 'clean on `main`' modes/sdd-assistant.yaml
! grep -n 'SDD LIFECYCLE SKILLS (23)' modes/sdd-assistant.yaml
grep -q 'AVAILABLE SKILLS' modes/sdd-assistant.yaml
grep -q 'release-notes/RELEASE_NOTES.md' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh
```
Expected: exit 0 on all checks; zero root-only `RELEASE_NOTES.md` mentions in Release Pipeline Outputs/Criteria.

**Gate:** `V37-05` (`EC-37-C1`)

**Task record:** 2026-12-25 — Applied `#41` (canonical rules lookup + missing-rules error), `#42` (installed `.bob/` paths), `#43` (`release-notes/RELEASE_NOTES.md`), `#44` (aligned `release-prepare` prose), `#46` (`<base-branch>`), `#47` (8-skill subset + grouped `AVAILABLE SKILLS`), `#49` (workflow-scope precedence + stage announcement + optional labels), `#50` (missing-`specs/` precondition + 4 standalone exceptions), and `#45`/`#48` wording in `modes/sdd-assistant.yaml`; all grep assertions, YAML/43-call checks, and `ci-validate-personas.sh` (`19` entries) exit `0`.

---

### T37-06 — Resolve `#42` & `#46` in `skills/task-review/` & `agent_personas/`

- [x] **Complete**

**Objective:** Update `skills/task-review/`, `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md` so runtime rule paths point to installed `.bob/` paths (`#42`) and release preflight accepts configurable `<base-branch>` (`#46`).

**Expected changes:**
- `skills/task-review/{SKILL.md,README.md,references/review-checklist.md}` (modified — replace `rules/sdd-rules.md` with `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`)
- `agent_personas/task-reviewer.md` (modified — replace `rules/sdd-rules.md` with installed `.bob/rules-sdd-assistant/sdd-rules.md` + global fallback)
- `agent_personas/release-preflight-checker.md` (modified — add optional `base_branch` input defaulting to `main`, verify current branch against `base_branch` in `clean-tree` or branch check without mutating git state)

**Dependencies:** `T37-02`

**Implementation Steps:**
1. Consult `skill-creator` (`specs/constitution.md` §7.5) before modifying `skills/task-review/`; update `SKILL.md` (keeping `<= 500` lines, inline `description` without colons, subagent-free), `README.md`, and `references/review-checklist.md` to reference `.bob/rules-sdd-assistant/sdd-rules.md` (workspace-first, fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`).
2. Consult `subagent-creator` (`specs/constitution.md` §7.6) before modifying `agent_personas/task-reviewer.md` and `agent_personas/release-preflight-checker.md`:
   - In `task-reviewer.md`: update description and steps 3 & 6 to reference `.bob/rules-sdd-assistant/sdd-rules.md` (or global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`).
   - In `release-preflight-checker.md`: add optional `base_branch` input (default: `main`, received from parent per `D-22`), inspect `git branch --show-current` during preflight, and report a mismatch if the checked-out branch does not match `base_branch` (while preserving the strict JSON output contract).
3. Validate with `./scripts/validate-skill.sh skills/task-review` and `./scripts/ci-validate-personas.sh`; commit and push branch.

**Validation:**
```bash
! grep -rn 'rules/sdd-rules.md' skills/task-review/ agent_personas/task-reviewer.md
grep -q 'base_branch' agent_personas/release-preflight-checker.md
./scripts/validate-skill.sh skills/task-review
./scripts/ci-validate-personas.sh
```
Expected: exit 0 on all checks.

**Gate:** `V37-06` (`EC-37-C2`)

**Task record:** 2026-12-25 — Pre-read `skill-creator` & `subagent-creator`; replaced `rules/sdd-rules.md` with `.bob/rules-sdd-assistant/sdd-rules.md` (+ global fallback) across `skills/task-review/{SKILL.md,README.md,references/review-checklist.md,evals/evals.json}` and `agent_personas/task-reviewer.md`; added optional `base_branch` check in `agent_personas/release-preflight-checker.md`; `validate-skill.sh skills/task-review` & `ci-validate-personas.sh` PASS.

---

### T37-07 — Resolve `#45`, `#48`, `#50` (and Rules Portions of `#42`, `#46`) in `rules/sdd-rules.md`

- [x] **Complete**

**Objective:** Reorganize skills-repo-only rules into a conditional 5th section in `rules/sdd-rules.md`, clean up undefined references, and update `D-09`, `D-15`, `D-22`, and `D-25` while preserving all 95 rule IDs and `ci-lint.sh` Pass 4 compliance.

**Expected changes:**
- `rules/sdd-rules.md` (modified — add conditional 5th section `## Skills-Repository Rules (Conditional — applies only when SKILL.md files exist per D-22)`, clean up `C-09`, `T-04`, `S-31`–`S-33`, `T-05`–`T-06`, update `D-09`, `D-15`, `D-22`, `D-25`)

**Dependencies:** `T37-02`, `T37-03`

**Implementation Steps:**
1. Move `#45` and `#48` to active: `gh issue edit 45 48 --add-assignee @me --add-label in-progress` (`#42`, `#46`, `#50` are already `in-progress`).
2. Update `rules/sdd-rules.md` preserving all 95 IDs (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) and canonical `- (Letter-##)` leading prefix format (zero trailing suffix IDs):
   - **`#45`:** Update top intro + `C-00` to describe five ordered sections (4 general SDD sections + 1 conditional **Skills-Repository Rules** section applying *only* when dynamic discovery `D-22` detects `SKILL.md` files in the target repository). Move `S-01`–`S-13`, `S-28`–`S-29`, `S-31`–`S-33`, `T-03`–`T-06`, and `D-08` into that conditional section (preserving every ID). Generalize undefined references: `C-09` (remove `§3.1`), `T-04` (replace `Gate V-03` with `scripts/validate-skill.sh` / YAML validity check), and `S-31`–`S-33` / `T-05`–`T-06` (replace legacy `Workstream A/B` labels with skill-metadata / version-sync commits).
   - **`#42` (`D-09`):** Point `D-09` to `.bob/agents/` (or `agent_personas/` when working in the `sdd-assistant-agent` source repository).
   - **`#46` (`D-22`):** Add canonical 3-step `<base-branch>` resolution to `D-22`: (1) explicit `--base <branch>` / user instruction → (2) `specs/constitution.md` → (3) repository default branch (`git symbolic-ref refs/remotes/origin/HEAD`, falling back to `main`).
   - **`#48` (`D-15`):** Amend `D-15` to state: report each item that exists; when no commit SHA or PR URL was produced, write `none (<reason>)` (e.g., `none (read-only audit)` or `none (stopped at Gate 1)`), cross-referencing `C-04`.
   - **`#50` (`D-25`):** Add Step 4 to `D-25`: when no phase directory and no legacy `specs/tasks.md` exist, stop, report the missing paths, and offer the SDD Setup & Bootstrap workflow (noting standalone read-only workflows allowed without `specs/`).
3. Validate with `./scripts/ci-lint.sh`; commit, push branch, and close `#42`, `#45`, `#46`, `#48`, `#50` citing the resolving commit SHA(s) (removing `in-progress`).

**Validation:**
```bash
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
grep -q '^## Skills-Repository Rules' rules/sdd-rules.md
! grep -qE 'Gate V-03|Workstream A|Workstream B|§3\.1' rules/sdd-rules.md
grep -q 'none (<reason>)' rules/sdd-rules.md
grep -q 'Step 4' rules/sdd-rules.md
./scripts/ci-lint.sh
```
Expected: exit 0 on all checks; `ci-lint.sh` Pass 4 passes with 95 rules, 0 malformed bullets, 0 trailing suffixes.

**Gate:** `V37-07` (`EC-37-C3`)

**Task record:** 2026-12-25 — Added conditional 5th section `## Skills-Repository Rules` (moved `23` skills-only rules), generalized `C-09`/`T-04`/`S-31`–`S-33`/`T-05`–`T-06`, updated `D-09`, `D-15` (`none (<reason>)`), `D-22` (3-step `<base-branch>`), and `D-25` (`Step 4`); `ci-lint.sh` PASS (`95/95` unique rules, `0` malformed bullets, `0` trailing suffixes).

---

## Workstream D — Surgical Installer Uninstall (`-u`/`--uninstall`, `-Uninstall`/`-u`) & Tests

### T37-08 — Implement Surgical `-u` / `--uninstall` in `install.sh`

- [x] **Complete**

**Objective:** Add `-u` / `--uninstall` support to `install.sh` for safe, surgical, idempotent removal of `sdd-assistant-agent` components across global and workspace targets.

**Expected changes:**
- `install.sh` (modified — `FLAG_UNINSTALL`, `parse_args`, `print_help`, `run_uninstall`, `print_uninstall_summary`, `main`)

**Dependencies:** `T37-01`

**Implementation Steps:**
1. Add `FLAG_UNINSTALL=false` and parse `-u|--uninstall` in `parse_args`, updating header usage comments and `print_help`.
2. Define embedded canonical arrays `MANAGED_SKILLS` (all 23 active skills) and `MANAGED_AGENTS` (all 17 active persona `.md` files) so `curl ... | bash -s -- --uninstall` works offline with zero tarball download; when running from a local checkout (`REPO_DIR` has `skills/` and `agent_personas/`), merge discovered items with the embedded lists.
3. Implement `run_uninstall`:
   - Remove only managed skill directories from `${SKILLS_DIR}` (leaving all other user skills untouched).
   - Remove only managed persona `.md` files from `${AGENTS_DIR}` (leaving all other user personas untouched).
   - Remove `${RULES_DIR}/sdd-rules.md`, and remove `${RULES_DIR}` only if empty and its basename is `rules-sdd-assistant`.
   - Remove only `slug: sdd-assistant` from `${MODES_DIR}/custom_modes.yaml` using the existing temporary-venv PyYAML pattern with timestamped backup (`.bak.<ts>`) and round-trip YAML validation, leaving all other custom modes intact.
   - Honor `--workspace` / `-w`, `--dry-run` (zero file mutations), explicit `SKILLS_DIR`/`AGENTS_DIR`/`RULES_DIR`/`MODES_DIR` env overrides, and optional `--clean` (also removes legacy retired artifacts).
   - Exit 0 cleanly and idempotently if already uninstalled.
4. Update `main` to branch cleanly into `run_uninstall` + `print_uninstall_summary` when `FLAG_UNINSTALL=true`.
5. Validate `bash -n install.sh` and `bash install.sh --help`.

**Validation:**
```bash
bash -n install.sh
bash install.sh --help | grep -q -- '--uninstall'
bash install.sh --help | grep -q -- '-u'
```
Expected: exit 0 on all checks.

**Gate:** `V37-08` (`EC-37-D1`)

**Task record:** 2026-12-25 — Implemented `-u`/`--uninstall` in `install.sh` with embedded `MANAGED_SKILLS` (`23`) & `MANAGED_AGENTS` (`17`), surgical YAML mode-entry removal (`.bak.*` + round-trip check), `--workspace`/`-w`, `--dry-run`, `--clean` (`REPO_DIR=""`-safe), offline/piped support, and idempotency; `bash -n`, `--help`, and temp-dir uninstall tests exit `0`.

---

### T37-09 — Implement Surgical `-Uninstall` (`-u` Alias) in `install.ps1`

- [x] **Complete**

**Objective:** Add `[Alias("u")] [switch] $Uninstall` to `install.ps1` with full behavioural parity to `install.sh`.

**Expected changes:**
- `install.ps1` (modified — `[Alias("u")] [switch] $Uninstall`, header/help docs, `Invoke-Uninstall`, `Show-UninstallSummary`, `Main`)

**Dependencies:** `T37-01`

**Implementation Steps:**
1. Add `[Alias("u")] [switch] $Uninstall` to the `param(...)` block and update header comments and `Show-Help`.
2. Embed canonical `$script:ManagedSkills` (23 skills) and `$script:ManagedAgents` (17 persona `.md` files) merged with local repo discovery when available so piped/offline `-Uninstall` requires no network download.
3. Implement `Invoke-Uninstall` mirroring `install.sh` `run_uninstall`:
   - Surgically remove only managed skills, managed personas, `sdd-rules.md` (and empty `rules-sdd-assistant` dir), and only `slug: sdd-assistant` from `custom_modes.yaml` (with timestamped backup & PyYAML round-trip validation).
   - Honor `-Workspace`, `-DryRun`, `-Clean`, and env-var overrides; exit 0 idempotently when already absent.
4. Update `Main` to execute `Invoke-Uninstall` + `Show-UninstallSummary` when `$Uninstall` is set.
5. Validate with `./scripts/ci-test.sh syntax` (runs `pwsh` AST parse check when `pwsh` is installed; enforced on GitHub Actions).

**Validation:**
```bash
grep -q '\[Alias("u")\]' install.ps1
grep -q '\$Uninstall' install.ps1
./scripts/ci-test.sh syntax
```
Expected: exit 0 on all checks.

**Gate:** `V37-08` (`EC-37-D1`)

**Task record:** 2026-12-25 — Implemented `[Alias("u")] [switch] $Uninstall` in `install.ps1` with embedded `$script:ManagedSkills` (`23`) & `$script:ManagedAgents` (`17`), `Get-UninstallTargets`, `Invoke-Uninstall`, `Show-UninstallSummary`, StrictMode `$script:RepoDir` guards in `Invoke-Clean`, and YAML round-trip removal; grep, `ci-test.sh syntax`, and static lexer/Python tests pass (`pwsh` AST enforced in CI).

---

### T37-10 — Add & Run Automated Uninstall Integration Tests

- [x] **Complete**

**Objective:** Add an offline automated integration test suite covering global & workspace install/uninstall, `--dry-run`, surgical preservation of user assets, and idempotency, and wire it into `scripts/ci-test.sh`.

**Expected changes:**
- `scripts/tests/test_install_uninstall.sh` (created — executable Bash test script with `#!/usr/bin/env bash` & `set -euo pipefail`)
- `scripts/ci-test.sh` (modified — execute `test_install_uninstall.sh` in `validate` / `syntax` or dedicated step under `all`, plus syntax-check it)

**Dependencies:** `T37-08`, `T37-09`

**Implementation Steps:**
1. Create `scripts/tests/test_install_uninstall.sh` (`chmod +x`) testing in isolated `mktemp -d` directories:
   - Seed an unrelated user skill (`custom-user-skill`), user persona (`custom-user-agent.md`), and user custom mode (`slug: my-custom-mode`) in `custom_modes.yaml`.
   - Run `install.sh` (both custom-env global simulation and `--workspace <tmp-ws>`).
   - Run `install.sh --uninstall --dry-run` and assert zero files were removed.
   - Run `install.sh -u` (and `--workspace <tmp-ws> --uninstall`) and assert: all 23 managed skills, 17 managed personas, `rules-sdd-assistant/`, and `slug: sdd-assistant` are removed; `custom-user-skill`, `custom-user-agent.md`, and `slug: my-custom-mode` survive untouched; `custom_modes.yaml` parses as valid YAML.
   - Re-run `install.sh --uninstall` a second time and assert idempotent exit 0 with zero errors.
   - Verify piped stdin simulation (`cat install.sh | bash -s -- --workspace <tmp-ws> --uninstall --dry-run`) runs offline without attempting network download.
2. Wire `scripts/tests/test_install_uninstall.sh` into `scripts/ci-test.sh` (syntax check + execution in `all`).
3. Run `bash scripts/tests/test_install_uninstall.sh` and `./scripts/ci-test.sh all`.

**Validation:**
```bash
test -x scripts/tests/test_install_uninstall.sh
bash -n scripts/tests/test_install_uninstall.sh
bash scripts/tests/test_install_uninstall.sh
./scripts/ci-test.sh all
```
Expected: all assertions pass and `ci-test.sh all` exits 0.

**Gate:** `V37-09` (`EC-37-D2`)

**Task record:** 2026-12-25 — Added offline 4-scenario `scripts/tests/test_install_uninstall.sh` (`T1` global/dry-run/surgical/idempotent, `T2` workspace, `T3` piped offline dry-run, `T4` piped offline `--uninstall --clean`), wired into `scripts/ci-test.sh` (`run_validate` + `run_syntax`), and fixed post-clean empty `rules-sdd-assistant/` removal caught by `T4` in `install.sh` & `install.ps1`; `test_install_uninstall.sh` (`54/54`) and `ci-test.sh all` exit `0`.

---

## Workstream E — Governance Synchronization & Full Validation

### T37-11 — Synchronize All Governance Files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`)

- [x] **Complete**

**Objective:** Synchronize every governance and user-facing document in the repository with the final Phase 37 codebase state (`§9.3` mandatory policy).

**Expected changes:**
- All 6 `AGENTS.md` files: `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md`
- `README.md` (document `-u`/`--uninstall` & `-Uninstall`/`-u`, updated mode/rules status; keep `Current Version` at `1.30.0` until `T37-13`)
- `CONTRIBUTING.md` (sync validation/governance notes)
- `docs/INSTALL.md` (document global & workspace `-u`/`--uninstall`, `-Uninstall`/`-u`, `--dry-run`, surgical removal guarantee, backup notes)
- `docs/ARCHITECTURE.md` (document built-in `explore`/`general` in `allowedSubagents`, 5-section conditional `rules/sdd-rules.md` layout, updated workflow/delegation references)
- `specs/plan.md` (sync Architecture Overview) & `specs/spec-index.md` (promote `SPEC-203`–`SPEC-209` to `Implemented`)

**Dependencies:** `T37-02`, `T37-05`, `T37-06`, `T37-07`, `T37-10`

**Implementation Steps:**
1. Update root `AGENTS.md` and the 5 scoped `AGENTS.md` files (`skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/`) to reflect: `allowedSubagents:` (`17` custom personas + `2` built-in agents `explore`, `general`), 5-section conditional `rules/sdd-rules.md` (`95` rules), `-u`/`--uninstall` & `-Uninstall`/`-u` in installers, and `scripts/tests/test_install_uninstall.sh`.
2. Update `README.md` and `CONTRIBUTING.md` with uninstall usage and updated rule/persona/CI descriptions.
3. Update `docs/INSTALL.md` (dedicated Uninstall section for macOS/Linux and Windows, global + workspace + dry-run) and `docs/ARCHITECTURE.md` (built-in subagents, conditional rules section, missing-`specs/` & workflow precedence notes).
4. Update `specs/plan.md` Architecture Overview and promote `SPEC-203`–`SPEC-209` to `Implemented` in `specs/spec-index.md`.

**Validation:**
```bash
grep -q -- '--uninstall' AGENTS.md README.md docs/INSTALL.md
grep -q 'explore' AGENTS.md agent_personas/AGENTS.md docs/ARCHITECTURE.md
grep -q 'Skills-Repository Rules' rules/AGENTS.md docs/ARCHITECTURE.md
grep -cE '^\| SPEC-20[3-9] .*Implemented' specs/spec-index.md
```
Expected: exit 0 on all grep checks; `7` `Implemented` rows for `SPEC-203`–`SPEC-209`.

**Gate:** `V37-10` (`EC-37-E1`)

**Task record:** 2026-12-25 — Synchronized all 6 `AGENTS.md` files, `README.md` (`Current Version` kept at `1.30.0`), `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md` (Architecture Overview), and `specs/spec-index.md` (`SPEC-203`–`SPEC-209` → `Implemented`, v6.3); all grep checks exit `0`.

---

### T37-12 — Full CI Suite, Issue-Closure Audit, Line-Limit & Frozen-History Audits

- [x] **Complete**

**Objective:** Verify the entire repository passes every CI check, all 13 GitHub issues (`#38`–`#50`) are closed citing resolving commit SHAs, line ceilings are respected, and frozen history is untouched.

**Expected changes:**
- Any final verification fixes if needed (none expected); `**Task record:**` evidence recorded.

**Dependencies:** `T37-11`

**Implementation Steps:**
1. Run the full CI validation suite: `./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, and `./scripts/ci-validate-personas.sh`.
2. Verify all 13 GitHub issues (`#38`–`#50`) are `CLOSED` with zero remaining `in-progress` labels and each has a closing comment citing its resolving commit SHA.
3. Verify line-count ceilings (`wc -l specs/phases/phase-37/plan.md specs/phases/phase-37/tasks.md` both `<= 1000`).
4. Verify frozen historical directories (`specs/phases/phase-01`..`phase-36`, `phase-file-examples/`) have zero diff against baseline `35a7597`.

**Validation:**
```bash
./scripts/ci-test.sh all
./scripts/ci-lint.sh
./scripts/ci-validate.sh
./scripts/ci-validate-personas.sh
test "$(wc -l < specs/phases/phase-37/plan.md)" -le 1000
test "$(wc -l < specs/phases/phase-37/tasks.md)" -le 1000
git diff --name-status 35a7597 -- specs/phases/phase-01 specs/phases/phase-36 phase-file-examples
gh issue list --state open --json number --jq '[.[] | select(.number >= 38 and .number <= 50)] | length'
```
Expected: all CI scripts exit 0; both line counts `<= 1000`; frozen diff empty; open count for `#38`–`#50` is `0`.

**Gate:** `V37-11`, `V37-12` (`EC-37-E2`, `EC-37-E3`)

**Task record:** 2026-12-25 — `ci-test.sh all` (`23/23` skills, `13/13` `gh-cli-workflows`, `54/54` uninstall tests, `17/17` personas, `19` `allowedSubagents`, `21/21` `validate_agent.py`, `16/16` shell syntax), `ci-lint.sh` (`23/23`, `12/12` phase specs, `95` rules), `ci-validate.sh`, and `ci-validate-personas.sh` exit `0`; `plan.md` `200L` / `tasks.md` `612L`; empty frozen diff vs `35a7597`; `#38`–`#50` `13` closed / `0` open / `0` `in-progress`.

---

## Workstream F — Release `v1.31.0` & Freeze-in-Place Closeout

### T37-13 — Record Pre-Tag Gates `V37-01`–`V37-12`, Mitigate Risks & Prepare Release `1.31.0`

- [x] **Complete**

**Objective:** Sign off all 12 pre-tag gates, mitigate all Phase 37 risks, bump `VERSION` to `1.31.0`, sync all 23 skills, update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, and rehearse `./scripts/release.sh --dry-run 1.31.0`.

**Expected changes:**
- `specs/phases/phase-37/validation.md` (modified — mark `V37-01`–`V37-12` `✅ PASS`, populate Evidence Section)
- `specs/risk-register.md` (modified — transition `RSK-P37-01`–`RSK-P37-05` to `🟢 Mitigated`)
- `VERSION` (`1.30.0` → `1.31.0`), all 23 `skills/*/SKILL.md` (`version: "1.31.0"`), `README.md` (`Current Version` → `1.31.0`)
- `CHANGELOG.md` (prepend `## [v1.31.0] - YYYY-MM-DD`) & `release-notes/RELEASE_NOTES.md` (drafted for `v1.31.0`)

**Dependencies:** `T37-12`

**Implementation Steps:**
1. Run `date +%Y-%m-%d`; mark `V37-01`–`V37-12` `✅ PASS (YYYY-MM-DD)` in `specs/phases/phase-37/validation.md` with labelled (`cited`/`re-run`) evidence and transition `RSK-P37-01`–`RSK-P37-05` to `🟢 Mitigated` in `specs/risk-register.md`.
2. Set `VERSION` to `1.31.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` `Current Version` to `1.31.0`.
3. Prepend `## [v1.31.0] - YYYY-MM-DD` to `CHANGELOG.md` and draft `release-notes/RELEASE_NOTES.md` summarizing issues `#38`–`#50`, built-in `explore`/`general` subagents, and `-u`/`--uninstall` (`-Uninstall`/`-u`).
4. Run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`, full CI scripts, and `./scripts/release.sh --dry-run 1.31.0`.

**Validation:**
```bash
grep -E "^\| V37-" specs/phases/phase-37/validation.md | grep -c "✅ PAS[S]"
grep -c "^| RSK-.*🔴 Open" specs/risk-register.md
test "$(cat VERSION)" = "1.31.0"
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -c "\[v1.31.0\]" CHANGELOG.md
./scripts/release.sh --dry-run 1.31.0
```
Expected: `12`, `0`, `23   version: "1.31.0"`, `validate-changelog.sh` OK, `[v1.31.0]` count `1`, `release.sh --dry-run` exits 0.

**Gate:** `V37-12`, `V37-13`, `V37-14` (`EC-37-E3`, `EC-37-F1`, `EC-37-F2`)

**Task record:** 2026-12-25 — Recorded `V37-01`–`V37-12` `✅ PASS` (`12/15`) + Evidence Section, mitigated `RSK-P37-01`–`05` (`0` open `🔴`), bumped `VERSION` & `README.md` to `1.31.0`, synced `23/23` `SKILL.md`, prepended `[v1.31.0]` to `CHANGELOG.md`, drafted `release-notes/RELEASE_NOTES.md` (`validate-changelog.sh` OK), full CI & `release.sh --dry-run 1.31.0` exit `0`.

---

### T37-14 — Merge Release PR, Publish `v1.31.0`, Close `V37-13`–`V37-15`, Freeze Phase 37 & Write `notes.md`

- [x] **Complete**

**Objective:** Merge the Phase 37 release PR with green CI, publish annotated tag `v1.31.0` & GitHub release, close release gates, freeze Phase 37 in place, and write its 7-section retrospective.

**Expected changes:**
- `specs/phases/phase-37/{plan.md,tasks.md,validation.md}` (frozen in place — `Status: 🔒 Frozen`, `V37-13`–`V37-15` `✅ PASS`, `15/15`)
- `specs/phases/phase-37/notes.md` (created — 7-section retrospective)
- `specs/plan.md` (Phase 37 row → `✅ Complete`)
- `specs/phases/README.md` (Phase 37 registered for `v1.31.0`)
- `specs/decisions.md` (`DEC-P37-06` final verification checkbox marked `[x]`)

**Dependencies:** `T37-13`

**Implementation Steps:**
1. Open release PR behind Confirmation Gate 2 (`C-16`), verify all GitHub Actions checks pass (`Skill Lint` incl. `pwsh` AST check on `install.ps1`, `Agent Persona Lint` verifying `modes/sdd-assistant.yaml` `19` `allowedSubagents`, `Skill Eval`), and merge behind Confirmation Gate 3 (`C-17`).
2. Behind Confirmation Gate 4 (`C-18`), publish annotated tag `v1.31.0` and GitHub release via `./scripts/release.sh 1.31.0`.
3. Run `date +%Y-%m-%d`, mark `V37-13`–`V37-15` `✅ PASS` (`15 of 15 gates passed`), check off `EC-37-*` in `plan.md`, freeze `specs/phases/phase-37/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-37/notes.md`, and update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P37-06`.

**Validation:**
```bash
git tag -l v1.31.0 | grep -qx "v1.31.0"
test -s specs/phases/phase-37/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-37/plan.md specs/phases/phase-37/tasks.md specs/phases/phase-37/validation.md
grep -E "^\| V37-" specs/phases/phase-37/validation.md | grep -vc "✅ PAS[S]"
```
Expected: `v1.31.0`, non-empty `notes.md`, `1` frozen header per file, `0` pending gates.

**Gate:** `V37-15` (`EC-37-F3`)

**Task record:** 2026-12-25 — PR `#52` (`https://github.com/jflopez08/sdd-assistant-agent/pull/52`) passed all 3 CI checks (`Agent Persona Lint` `15s`, `Skill Lint` `1m3s` incl. `pwsh` AST, `Skill Eval` `1m42s`) and rebase-merged onto `main` (`eb596d7`..`cc6c5a8`); tag `v1.31.0` (`cc6c5a8`) & GitHub Release published; `V37-13`–`V37-15` marked `✅ PASS` (`15/15`), `EC-37-F3` checked, `specs/phases/phase-37/{plan,tasks,validation}.md` frozen in place, 7-section `notes.md` written, and `specs/plan.md`, `specs/phases/README.md`, and `DEC-P37-06` updated.
