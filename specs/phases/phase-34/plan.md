# Phase 34 Plan — Agent Persona Consolidation, Task Personas, `allowedSubagents` & Mode-Rule Consolidation (v1.28.0)

**Project:** `sdd-workflower-agent`  
**Phase:** 34 — Agent Persona Consolidation, Task Execution Personas, `allowedSubagents` Mode Configuration & Rule Consolidation  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.28.0` (`1.27.0` → `1.28.0`, MINOR)  
**Planned On:** 2026-12-24  
**Baseline:** `VERSION` `1.27.0`; planning baseline commit `b2db00c96605475524650b32f5ec0f1eebf7a8cc` (`b2db00c`); prior frozen phase `specs/phases/phase-33/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-34/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 34 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 34 — Agent Persona Consolidation, Task Personas, `allowedSubagents` & Rule Consolidation

### Objectives

1. **Goal 1 — Eliminate SDD Persona Overlap & Drift:**
   - Narrow `agent_personas/sdd-phase-planner.md` to `create | update` operations for `plan.md`, `tasks.md`, and `validation.md` only — removing `freeze`, `notes.md`, and `use_skill("sdd-rotate-phase")` so `sdd-snapshot-agent.md` is the sole owner of phase closeout.
   - Merge `agent_personas/sdd-status-analyzer.md` into `agent_personas/sdd-spec-validator.md` (adding a `scope: "status-only"` mode supporting per-task workstream breakdown and plain-text progress summary, plus Step 1.5 branch-name phase inference) and retire `agent_personas/sdd-status-analyzer.md`.

2. **Goal 2 — Consolidate Release Preflight Personas:**
   - Merge the three single-command preflight wrappers (`release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md`) into a single language-agnostic `agent_personas/release-preflight-checker.md` persona accepting `version`, optional `scope` (`clean-tree | tag-check | test-suite | all`), and optional `test_command` (with dynamic manifest/test-runner discovery per `D-22` rather than a hardcoded `go test ./...` fallback).
   - Retire the three legacy `release-preflight-*.md` files.

3. **Goal 3 — Fill the Task Execution & Review Persona Gap (`task-*`):**
   - Create `agent_personas/task-reviewer.md`: read-only PR/branch 5-dimension code reviewer aligned with `task-merge`, `specs/constitution.md`, and `rules/sdd-rules.md` (`groups: read, execute, skill`).
   - Create `agent_personas/task-verifier.md`: language-agnostic task Verification block and test-suite runner aligned with `task-verify` and dynamic project discovery (`groups: read, execute, skill`).
   - Create `agent_personas/task-implementer.md`: full single-task implementation persona aligned with `task-implement` with `groups:` (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`) covering code, tests, scripts, docs, skills, personas, MCP-backed tasks, and multi-step todo tracking while excluding `mode`, `subagent`, `subtask`, and `workflow` and forbidding unconfirmed git commits/pushes/PRs/tags.
   - Net repository totals remain **20 skills**, **15 agent personas** (`15 − 4 + 4 = 15`), and **1 rule file**.

4. **Goal 4 — Consolidate Non-Critical Mode Rules into `rules/sdd-rules.md` & Standardize Prefix Format (`- (Letter-##)`):**
   - Audit every rule embedded in `modes/sdd-workflower.yaml` (`OPERATING MODEL`, `ORCHESTRATOR OPERATING RULES` 0–11, `DOCUMENTATION SEARCH WORKFLOW` Rules, etc.): retain **only the most critical orchestrator rules** inline in `modes/sdd-workflower.yaml` (mandatory confirmation gates, mandatory subagent delegation + opener, mandatory rule-file loading, mandatory timestamp & no-fabrication guard) and consolidate all remaining non-critical rules into `rules/sdd-rules.md` (deduplicating against existing IDs and appending new IDs `C-20` and `D-24`–`D-26` without renumbering any existing rule ID per `specs/constitution.md` §2.5).
   - Reformat every rule bullet in `rules/sdd-rules.md` from trailing suffix `- <Rule-definition> (Letter-##)` to leading prefix format **`- (Letter-##) <Rule-definition>`** (all 95 rules across `C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) and align `rules/AGENTS.md` and `specs/constitution.md` §2.5.

5. **Goal 5 — Adopt Official IBM Bob `allowedSubagents` & Mandatory Per-Workflow Subagent Delegation in `modes/sdd-workflower.yaml`, then Release `v1.28.0`:**
   - Remove the prose `**SDD LIFECYCLE AGENT PERSONAS (15):**` inventory from `roleDefinition` in `modes/sdd-workflower.yaml` and replace it with the official IBM Bob `allowedSubagents:` mode-level YAML key (flat multi-line block-list syntax listing all 15 active personas).
   - Adopt the mandatory subagent delegation contract from `templates/modes/mode-template.yaml` (`**SUBAGENT DELEGATION — MANDATORY:**`, mandatory `spawn_subagent` offload with inline execution permitted only as a reported failure fallback, scoped exception for trivial single-tool reads/searches, mandatory opener sentence, and closing reminder — anchored to `allowedSubagents:` and workflow definitions rather than retired `uses_subagents` skill metadata per `DEC-P31-01`).
   - Explicitly specify the mandatory subagent persona(s) to invoke in **every defined workflow in `customInstructions`** (Code & Configuration Review plus all 5 Structured SDD Workflows and their Complete Flow Examples), ensuring all 15 personas in `allowedSubagents:` are explicitly wired into their owning workflow stages.
   - Update `install.sh --clean` and `install.ps1 -Clean` to detect and remove the 4 retired personas with replacement hints, synchronize all docs and scoped `AGENTS.md` files, verify CI, and publish `v1.28.0`.

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| `DEC-P34-01`–`DEC-P34-06`, `RSK-P34-01`–`RSK-P34-06`, `SPEC-182`–`SPEC-187` recorded | A | T34-01 | governance |
| `specs/constitution.md` amended (§2.5 prefix rule format & updated ID ranges; §7.6 updated 15-persona roster & `allowedSubagents`; v1.18 → v1.19) | A | T34-02 | governance |
| `sdd-phase-planner.md` narrowed (`create \| update` only); `sdd-spec-validator.md` absorbs `sdd-status-analyzer` (`scope: "status-only"` + Step 1.5); `sdd-status-analyzer.md` removed | B | T34-03 | refactor |
| `release-preflight-checker.md` created (consolidated, language-agnostic); 3 legacy `release-preflight-*.md` files removed | B | T34-04 | refactor |
| `agent_personas/task-reviewer.md` created (read-only 5-dimension PR/diff reviewer) | C | T34-05 | authoring |
| `agent_personas/task-verifier.md` created (language-agnostic task verification runner) | C | T34-06 | authoring |
| `agent_personas/task-implementer.md` created (`read`, `edit`, `execute`, `mcp`, `skill`, `todo` groups; confirmation-gate safe) | C | T34-07 | authoring |
| `rules/sdd-rules.md` absorbs non-critical mode rules (`C-20`, `D-24`–`D-26`) & reformats all 95 rules to `- (Letter-##) <Rule-definition>`; `rules/AGENTS.md` updated | D | T34-08 | refactor |
| `modes/sdd-workflower.yaml` updated (trimmed to critical rules referencing `sdd-rules.md`, `allowedSubagents:`, mandatory delegation & per-workflow subagents); `install.sh` / `install.ps1` `--clean` removes 4 retired personas | D | T34-09 | authoring |
| `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` synchronized (zero dangling refs) | D | T34-10 | governance |
| Full CI suite (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`), rules format & mode `allowedSubagents` checks, installer `--dry-run`/`--clean`, line-count & frozen-history audit | E | T34-11 | validation |
| Pre-tag gates `V34-01`–`V34-11` recorded in `specs/phases/phase-34/validation.md`; `RSK-P34-*` mitigated | E | T34-12 | validation |
| `VERSION` → `1.28.0`, 20 skills synced, `CHANGELOG.md` (`[v1.28.0]`) & `RELEASE_NOTES.md` validated, `DRY_RUN=true ./scripts/release.sh 1.28.0` | F | T34-13 | release |
| Release PR merged, tag `v1.28.0` & GitHub release published, `V34-12`–`V34-14` closed, Phase 34 frozen in place + 7-section `notes.md` | F | T34-14 | release |

---

### Workstreams

#### Workstream A — Governance Decisions & Constitution (`T34-01`–`T34-02`)
- Record `DEC-P34-01` (`sdd-phase-planner` narrowing), `DEC-P34-02` (`sdd-status-analyzer` → `sdd-spec-validator` consolidation + Step 1.5), `DEC-P34-03` (`release-preflight-checker` consolidation), `DEC-P34-04` (`task-reviewer`, `task-verifier`, `task-implementer` creation & `task-implementer` tool-group scoping), `DEC-P34-05` (`allowedSubagents:` + mandatory per-workflow delegation in `modes/sdd-workflower.yaml` & `MINOR` release `v1.28.0`), and `DEC-P34-06` (consolidating non-critical mode rules into `rules/sdd-rules.md` and standardizing `- (Letter-##) <Rule-definition>` prefix format).
- Record risks `RSK-P34-01`–`RSK-P34-06` in `specs/risk-register.md` and register `SPEC-182`–`SPEC-187` in `specs/spec-index.md`.
- Amend `specs/constitution.md` (v1.18 → v1.19) §2.5 (prefix rule-ID format & updated ID ranges `C-00`–`C-20`, `D-01`–`D-26`) and §7.6 (updated 15-persona inventory and `allowedSubagents` mode governance).

#### Workstream B — SDD & Release Persona Consolidation (`T34-03`–`T34-04`)
- Consult `subagent-creator` (§7.6) before any edit in `agent_personas/`.
- Refactor `sdd-phase-planner.md` to own only `create | update` for `plan.md`, `tasks.md`, and `validation.md` (removing `freeze`, `notes.md`, and `use_skill("sdd-rotate-phase")`).
- Enhance `sdd-spec-validator.md` with `scope: "full" | "phase-only" | "root-only" | "status-only"` (absorbing `sdd-status-analyzer`'s per-task workstream breakdown and plain-text summary) and Step 1.5 branch-name phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`), then delete `sdd-status-analyzer.md`.
- Create `release-preflight-checker.md` replacing `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md`, with optional `scope` (`clean-tree | tag-check | test-suite | all`) and optional `test_command` (falling back to dynamic project discovery per `D-22` rather than hardcoded `go test ./...`), then delete the 3 legacy files.

#### Workstream C — New Task Execution & Review Personas (`T34-05`–`T34-07`)
- Consult `subagent-creator` (§7.6) for all three new personas and ensure each passes `scripts/validate_agent.py` and `scripts/ci-validate-personas.sh` (single-line frontmatter strings, multi-line `groups:` block list, `skill` group paired with `use_skill(...)`, final `## Output Constraints` heading).
- `task-reviewer.md`: `groups: [read, execute, skill]`; loads `use_skill("task-merge")`; strictly read-only on source files (`execute` limited to `git diff`, `git log`, `gh pr view`/`gh pr diff`); audits 5 review dimensions against `specs/constitution.md`, `rules/sdd-rules.md`, and active `tasks.md`; returns structured JSON verdict + findings.
- `task-verifier.md`: `groups: [read, execute, skill]`; loads `use_skill("task-verify")`; resolves active `specs/phases/phase-<NN>/tasks.md` via Step 1 / Step 1.5 / Step 2 / Step 3; discovers project test toolchain dynamically per `D-22`; runs the task's `**Validation:**` block + relevant test suite without modifying files; returns structured JSON evidence ready for `**Task record:**` and `validation.md`.
- `task-implementer.md`: `groups: [read, edit, execute, mcp, skill, todo]`; loads `use_skill("task-implement")` (and any skill mandated by the task, e.g., `skill-creator`, `subagent-creator`, `qa-*`, `sdd-*`); supports all single-task implementation scenarios (source code, tests, scripts, docs, skills, personas, MCP-assisted lookups, multi-step todo tracking) while omitting `mode`, `subagent`, `subtask`, and `workflow` and strictly prohibiting unconfirmed `git commit`, `git push`, `git tag`, or PR creation/merge.

#### Workstream D — Rules Consolidation, Mode `allowedSubagents`, Installers & Docs Sync (`T34-08`–`T34-10`)
- Consolidate all non-critical rules from `modes/sdd-workflower.yaml` into `rules/sdd-rules.md` (preserving all 91 existing rule IDs without renumbering and appending `C-20` and `D-24`–`D-26` → 95 rules), rewrite every rule bullet to **`- (Letter-##) <Rule-definition>`**, and update `rules/AGENTS.md` (counts, ranges, and prefix-format policy).
- Update `modes/sdd-workflower.yaml`:
  - Trim inline rules to **only the most critical orchestrator rules** (mandatory confirmation gates, mandatory subagent delegation & opener, mandatory rule-file loading pointing to `~/.bob/rules-sdd-workflower/sdd-rules.md`, timestamp & no-fabrication guard) and remove duplicated non-critical operating/search rules now consolidated in `rules/sdd-rules.md`.
  - Remove `**SDD LIFECYCLE AGENT PERSONAS (15):**` prose block from `roleDefinition` and add top-level mode key `allowedSubagents:` as a flat multi-line YAML block-list listing all 15 active personas.
  - Adopt the mandatory subagent delegation blocks from `templates/modes/mode-template.yaml` (`**SUBAGENT DELEGATION — MANDATORY:**` in `roleDefinition`, reinforced in `customInstructions` and closing reminder — anchored to `allowedSubagents:` without re-introducing retired `uses_subagents` skill metadata per `DEC-P31-01`).
  - Explicitly declare the required subagent persona(s) in **every defined workflow in `customInstructions`** (and Complete Flow Examples), covering all 15 active personas:
    - **Code & Configuration Review:** `task-reviewer` (+ `qa-runner-go` / `qa-runner-python` / `qa-runner-rust` when applicable).
    - **1. SDD Setup & Bootstrap:** `sdd-spec-author` (Stages 1–2), `sdd-phase-planner` (Stage 3), `sdd-spec-validator` (Stage 4).
    - **2. Task Planning & Population:** `sdd-phase-planner` (Stages 1–3) + `sdd-spec-author` (root `specs/plan.md`/governance), `sdd-spec-validator` (Stage 4).
    - **3. Task Execution Pipeline:** `task-implementer` (Stage 1), `task-verifier` + applicable `qa-runner-{go,python,rust}` (Stage 2), `git-workflows-runner` & `gh-workflows-runner` (Stage 4 pre-commit/PR checks), `task-reviewer` (Stage 5 pre-merge review).
    - **4. Release Pipeline:** `release-preflight-checker`, `release-changelog-validator`, and `gh-workflows-runner` (Stage 1); `release-qa-reviewer` (Stage 3 post-publish QA).
    - **5. Phase Cadence & Freeze-in-Place Rotation:** `sdd-spec-validator` (`full` / `status-only`, Stage 1), `sdd-snapshot-agent` (`full` / `phase-branch` / `post-merge`, Stage 2).
- Update `install.sh` (`--clean`) and `install.ps1` (`-Clean`) to add the 4 retired personas (`sdd-status-analyzer.md`, `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md`) to the deprecated-agent cleanup list with replacement hints.
- Synchronize `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` with zero dangling active references to retired personas.

#### Workstream E — Validation & Quality Gates (`T34-11`–`T34-12`)
- Execute full CI validation (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`), verify `rules/sdd-rules.md` prefix-ID format (`95` rules matching `^- \([CSTD]-[0-9]{2}\) `), verify `modes/sdd-workflower.yaml` PyYAML parse + `allowedSubagents` 15/15 parity + `customInstructions` coverage, run `install.sh --dry-run` / seeded `--clean --dry-run`, verify line counts (`phase-34/{plan,tasks}.md <= 1000`), and verify frozen history (`phase-01`..`phase-33` untouched).
- Record pre-tag gates `V34-01`–`V34-11` in `specs/phases/phase-34/validation.md` and mitigate `RSK-P34-01`–`RSK-P34-06`.

#### Workstream F — Release `v1.28.0` & Freeze-in-Place Closeout (`T34-13`–`T34-14`)
- Bump `VERSION` to `1.28.0`, sync all 20 skills via `scripts/sync-skill-versions.sh`, update `CHANGELOG.md` (`[v1.28.0]`) and `release-notes/RELEASE_NOTES.md` (documenting `--clean` removal of the 4 retired personas, `allowedSubagents` mode update, and consolidated prefix-formatted `rules/sdd-rules.md`), validate with `scripts/validate-changelog.sh`, and rehearse `DRY_RUN=true ./scripts/release.sh 1.28.0`.
- Merge release PR, publish tag `v1.28.0` and GitHub release, close `V34-12`–`V34-14`, freeze `specs/phases/phase-34/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-34/notes.md`, and mark Phase 34 `✅ Complete` in `specs/plan.md` and `specs/phases/README.md`.

---

## Phase 34 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 34

- **No modification to historical frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-33/`) or `phase-file-examples/`.**
- **No renumbering or deletion of any existing rule ID (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) in `rules/sdd-rules.md`** (format changes from suffix to prefix only; new rules append at the end of their sections).
- **No addition or removal of skills under `skills/`** (20 skills remain unchanged beyond `metadata.version` sync in `T34-13`).
- **No re-introduction of subagent delegation inside `SKILL.md` files** (`DEC-P31-01` remains strictly enforced; personas invoke skills via `use_skill(...)`, never the reverse).
- **No mutating `release-publisher` or `task-merger` personas** — commits, PR creation, PR merges, and release tagging remain behind mandatory `ask_followup_question` confirmation gates in `sdd-workflower`.
- **No changes to `qa-runner-go.md`, `qa-runner-python.md`, `qa-runner-rust.md`, `gh-workflows-runner.md`, `git-workflows-runner.md`, `release-changelog-validator.md`, `release-qa-reviewer.md`, `sdd-snapshot-agent.md`, or `sdd-spec-author.md`** (outside listing them in `allowedSubagents` and `customInstructions` workflows).
- **No `scripts/release.sh` host-default overhaul** (Phase 33 carryover remains deferred to a future release-tooling phase).

### Specs and Phase-Notes Update Tracker

| Document | Phase 34 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §2.5 prefix rule format & ID ranges; §7.6 updated 15-persona roster & `allowedSubagents` | T34-02 | Version 1.18 → 1.19 |
| `specs/plan.md` | Roadmap row Phase 34 `🔵 In Progress` → `✅ Complete` | planning, T34-14 | Root roadmap only |
| `specs/phases/phase-34/plan.md` | This file (`🔵 Active` → `🔒 Frozen` in place) | planning, T34-14 | `wc -l <= 1000` |
| `specs/phases/phase-34/tasks.md` | `T34-01`–`T34-14` (`🔵 Active` → `🔒 Frozen` in place) | planning, T34-14 | `wc -l <= 1000` |
| `specs/phases/phase-34/validation.md` | `V34-01`–`V34-14` (`🔵 Active` → `🔒 Frozen` in place) | planning, T34-12, T34-14 | Pre-tag vs. release |
| `specs/phases/phase-34/notes.md` | 7-section retrospective created at closeout | T34-14 | Matches `phase-file-examples/notes.md` |
| `specs/decisions.md` | `DEC-P34-01`–`DEC-P34-06` appended | T34-01 | Append-only |
| `specs/risk-register.md` | `RSK-P34-01`–`RSK-P34-06` added and mitigated | T34-01, T34-12 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-182`–`SPEC-187` added; retired persona specs marked Superseded | T34-01, T34-10 | |
| `rules/sdd-rules.md`, `rules/AGENTS.md` | Consolidated mode rules (`C-20`, `D-24`–`D-26`) & `- (Letter-##)` prefix format | T34-08 | 95 rules total |
| `AGENTS.md`, `agent_personas/AGENTS.md` | Updated in same PR as structural changes (§9.3) | T34-10 | Mandatory §9.3 |
| `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `CHANGELOG.md` | Synced to updated 15 personas, `allowedSubagents`, rules format, `[v1.28.0]` | T34-10, T34-13 | |

### Dependencies

- **Phase 33 complete (`v1.27.0`):** Single `rules/sdd-rules.md`, unified `skills/git-workflows/`, Step 1.5 branch-name inference, two-stage `sdd-rotate-phase`, and `--clean` installer support are stable baselines.
- **Inter-workstream ordering:** `T34-01` unlocks `T34-02`–`T34-08`; `T34-03`–`T34-08` unlock `T34-09`; `T34-02` + `T34-09` unlock `T34-10`; `T34-10` unlocks `T34-11`; `T34-11` unlocks `T34-12`; all 11 pre-tag gates (`T34-12`) must pass before `T34-13`–`T34-14`.
- **Parallel opportunities:** `T34-02`, `T34-03`, `T34-04`, `T34-05`, `T34-06`, `T34-07`, and `T34-08` touch disjoint files and can execute in parallel after `T34-01`.
- **Governance tools:** `subagent-creator` (§7.6) mandatory before any `agent_personas/` edit; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` for all dates (`C-05`).

### Exit Criteria

- [ ] **EC-34-A1:** `DEC-P34-01`–`DEC-P34-06`, `RSK-P34-01`–`RSK-P34-06`, and `SPEC-182`–`SPEC-187` recorded in `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.
- [ ] **EC-34-A2:** `specs/constitution.md` amended to v1.19 (§2.5 prefix rule-ID format & updated ID ranges; §7.6 updated 15-persona roster and `allowedSubagents` mode governance).
- [ ] **EC-34-B1:** `sdd-phase-planner.md` narrowed to `create | update` (`plan.md`, `tasks.md`, `validation.md`, zero `freeze`/`notes.md`/`sdd-rotate-phase`); `sdd-spec-validator.md` implements `scope: "status-only"` + Step 1.5 branch-name inference; `sdd-status-analyzer.md` removed.
- [ ] **EC-34-B2:** `release-preflight-checker.md` created (accepting `version`, optional `scope` and `test_command`, language-agnostic discovery); `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md` removed.
- [ ] **EC-34-C1:** `task-reviewer.md` (read-only 5-dimension reviewer) and `task-verifier.md` (language-agnostic verification runner) created and pass `scripts/validate_agent.py`.
- [ ] **EC-34-C2:** `task-implementer.md` created with `groups:` (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`), excluding `mode`/`subagent`/`subtask`/`workflow`, enforcing confirmation-gate safety, and passing `scripts/validate_agent.py`.
- [ ] **EC-34-D1:** `rules/sdd-rules.md` consolidates all non-critical mode rules (`C-20`, `D-24`–`D-26`, preserving all 91 existing IDs → 95 total), formats 100% of rule bullets as `- (Letter-##) <Rule-definition>` (zero trailing suffix IDs), and `rules/AGENTS.md` is updated to match.
- [ ] **EC-34-D2:** `modes/sdd-workflower.yaml` retains only the most critical inline rules (deferring all other rules to `rules/sdd-rules.md`), removes `**SDD LIFECYCLE AGENT PERSONAS (15):**`, declares `allowedSubagents:` with all 15 active personas in flat block-list syntax, adopts `mode-template.yaml`'s mandatory delegation contract, explicitly specifies required subagent personas for every workflow in `customInstructions` (covering all 15 personas), and parses cleanly with PyYAML; `install.sh` / `install.ps1` `--clean` removes all 4 newly retired personas with replacement hints.
- [ ] **EC-34-D3:** `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` synchronized with zero dangling active references to the 4 retired personas.
- [ ] **EC-34-E1:** `scripts/ci-test.sh all`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-personas.sh` (15/15 personas) exit 0; `install.sh --dry-run` / seeded `--clean --dry-run` verified.
- [ ] **EC-34-E2:** `specs/phases/phase-34/plan.md` and `tasks.md` are both `<= 1000` lines; `specs/phases/phase-01`–`phase-33` and `phase-file-examples/` unmodified; zero open `🔴` risks.
- [ ] **EC-34-F1:** `VERSION` is `1.28.0` and all 20 `skills/*/SKILL.md` `metadata.version` values equal `"1.28.0"`.
- [ ] **EC-34-F2:** `release-notes/RELEASE_NOTES.md` passes `scripts/validate-changelog.sh` and `CHANGELOG.md` contains `[v1.28.0]`.
- [ ] **EC-34-F3:** Tag `v1.28.0` and GitHub release published; Phase 34 artifacts frozen in place with 7-section `specs/phases/phase-34/notes.md`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | SDD persona boundaries | Narrow `sdd-phase-planner` to `create \| update` (`plan.md`, `tasks.md`, `validation.md`); `sdd-snapshot-agent` is sole owner of phase closeout; merge `sdd-status-analyzer` into `sdd-spec-validator` (`scope: "status-only"` + Step 1.5). |
| D2 | Release preflight consolidation | Replace 3 single-command `release-preflight-*` personas with 1 language-agnostic `release-preflight-checker` persona (`version`, optional `scope`, optional `test_command`). |
| D3 | Task personas & `task-implementer` groups | Add `task-reviewer` (`read`, `execute`, `skill`), `task-verifier` (`read`, `execute`, `skill`), and `task-implementer` (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`; excludes `mode`, `subagent`, `subtask`, `workflow` to prevent recursive orchestration or mode switching). |
| D4 | Mode `allowedSubagents` & mandatory workflow delegation | Remove `**SDD LIFECYCLE AGENT PERSONAS (15):**` from `modes/sdd-workflower.yaml` `roleDefinition`; declare `allowedSubagents:` at the mode entry level as a flat multi-line YAML block-list of the 15 active persona names (`- personaA`, `- personaB`, …); adopt `templates/modes/mode-template.yaml`'s mandatory subagent delegation & failure-fallback rules and explicitly assign required subagent personas inside every defined workflow in `customInstructions` (preserving subagent-free `skills/` per `DEC-P31-01`). |
| D5 | Mode-to-rules consolidation & `- (Letter-##)` format | Keep only the most critical orchestrator rules in `modes/sdd-workflower.yaml` (confirmation gates, mandatory subagent delegation/opener, rule-file loading, timestamp & no-fabrication guard); consolidate all remaining rules into `rules/sdd-rules.md` (appending `C-20`, `D-24`–`D-26` without renumbering existing IDs) and reformat every rule bullet in `rules/sdd-rules.md` to `- (Letter-##) <Rule-definition>`. |
| D6 | Target release version | `v1.28.0` (MINOR bump from `1.27.0`, with `--clean` upgrade notes for the 4 retired personas). |
