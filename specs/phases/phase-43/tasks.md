# Current Tasks — sdd-assistant-agent

**Phase:** 43 — `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment

**Version:** 1.36.0 → 1.37.0

**Target Release:** `v1.37.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-43/tasks.md` and is never moved on phase rotation. At Phase 43 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-42/tasks.md`](../phase-42/tasks.md). Never modify frozen phase directories.

---

## Phase 43 — `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment

### Overview

Phase 43 resolves all 13 open GitHub issues (`#124`–`#136`) discovered after Phase 42 — strictly
preserving DRYness, post-install portability (`ci-lint.sh` Pass 5 across `227` files and Pass 4
across `95` rules), and cross-platform OS-awareness (macOS/Linux Bash + Windows PowerShell).
Every issue `#124`–`#136` is moved to active (`in-progress` + `@me`) before work starts and closed
highlighting every resolving commit SHA once verified and pushed. All required governance files
(`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`) are synchronized at phase end,
and release **`v1.37.0`** (`1.36.0` → `1.37.0`, MINOR) is published. Net repository totals remain
**23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19`
`allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1
custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline & Rules Remediation:** 2 tasks (`T43-01`–`T43-02`)
- **B — Mode Orchestration Remediation:** 2 tasks (`T43-03`, `T43-05`)
- **C — Agent Personas Remediation:** 1 task (`T43-04`)
- **D — Skills Remediation:** 2 tasks (`T43-06`–`T43-07`)
- **E — Governance Synchronization & Full Validation:** 2 tasks (`T43-08`–`T43-09`)
- **F — Release `v1.37.0` & Freeze-in-Place Closeout:** 2 tasks (`T43-10`–`T43-11`)

### Task Index

Tasks are ordered strictly by leveled-BFS dependency tier (no task depends on a task appearing
below it). Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T43-01 | Record `DEC-P43-01`–`DEC-P43-06`, `RSK-P43-01`–`RSK-P43-05`, `SPEC-248`–`SPEC-253`, verify `specs/plan.md`, `in-progress` label & `#124`–`#136` baseline | A | — | — | [x] |
| T43-02 | Remediate `rules/sdd-rules.md` for `#124`* (`C-20`), `#125`* (`D-25` Step 1.5), `#126`* (`T<NN>-<XX>` / `D-03`), and `#136` (Pass-4-safe lookup table, boundary & `###` sub-headings) | A | `#124`*, `#125`*, `#126`*, `#136` | T43-01 | [x] |
| T43-03 | Remediate `modes/sdd-assistant.yaml` Task Execution pipeline & `C-20` delegation (`#124`, `#126`*, `#127`, `#132`, `#133`) | B | `#124`, `#126`*, `#127`, `#132`, `#133` | T43-02 | [x] |
| T43-04 | Remediate `agent_personas/{sdd-snapshot-agent,sdd-spec-validator,task-verifier}.md` (`#125`*, `#126`*) | C | `#125`*, `#126`* | T43-02 | [x] |
| T43-05 | Remediate `modes/sdd-assistant.yaml` Release Pipeline, Purpose wording, Standalone Operations table, Knowledge Capture ownership & Complete Flow Examples (`#128`–`#131`, `#134`, `#135`) | B | `#128`, `#129`, `#130`, `#131`, `#134`, `#135` | T43-03 | [x] |
| T43-06 | Add `D-25` Step 1 explicit `--phase <NN>` cross-reference in `skills/{sdd-rotate-phase,sdd-plan}/SKILL.md` (`#125`) | D | `#125` | T43-02, T43-04 | [x] |
| T43-07 | Unify canonical numeric `T<NN>-<XX>` task-ID grammar across all 6 remaining skills (`19` files) for `#126` | D | `#126` | T43-02, T43-03, T43-04 | [x] |
| T43-08 | Synchronize all required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` `SPEC-248`–`SPEC-253` → `Implemented`) | E | — | T43-05, T43-06, T43-07 | [x] |
| T43-09 | Run full CI suite (`ci-lint.sh` Passes 1–5 incl. `95` rules & `227` portable files), `#124`–`#136` (`13/13`) lifecycle audit, DRY/portability/OS-awareness, line-limit & frozen-history audits | E | `#124`–`#136` (audit) | T43-08 | [x] |
| T43-10 | Record pre-tag gates `V43-01`–`V43-10`, mitigate `RSK-P43-01`–`RSK-P43-05`, bump `VERSION` → `1.37.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T43-09 | [x] |
| T43-11 | Merge release PR, publish tag `v1.37.0` & GitHub Release, close `V43-11`–`V43-13`, freeze Phase 43 in place & write 7-section `notes.md` via `chore/phase-43-closeout` | F | — | T43-10 | [x] |

*\*Multi-task issue work: `#124` spans `T43-02` → `T43-03`; `#125` spans `T43-02` → `T43-04` → `T43-06`; `#126` spans `T43-02` → `T43-03` + `T43-04` → `T43-07`. Move each issue to active (`in-progress` + `@me`) on its first task, and close it only once its final task is verified, committed, and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** After `T43-02`, `T43-03` (`modes/`) and `T43-04` (`agent_personas/`) own disjoint files and can run in parallel. At Tier 3, `T43-05` (`modes/`), `T43-06` (`skills/{sdd-rotate-phase,sdd-plan}/`), and `T43-07` (6 remaining skills) own disjoint files and can run in parallel.

**Conventions for every task:**
- Branch: `phase/43-issue-remediation-124-136` from `main` baseline `0c5428c` (or per-task `feature/t43-<NN>`).
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
  Once resolved, verified, committed, and pushed to the branch, close it removing `in-progress` and highlighting every resolving commit SHA:
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-43/plan.md` and `tasks.md` `<= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-42/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (Rule `C-05`).
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline & Rules Remediation

### T43-01 — Record Phase 43 Decisions, Risks, Spec Index & Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 43 architectural decisions (`#124`–`#136` refined DRY/portable/OS-aware resolutions), risks, and capability specs in governance registers, verify `specs/plan.md`, and confirm the `in-progress` label and `#124`–`#136` open baseline.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P43-01` through `DEC-P43-06`)
- `specs/risk-register.md` (modified — add `RSK-P43-01` through `RSK-P43-05` + `V-RSK-P43-01..05`)
- `specs/spec-index.md` (modified — add `SPEC-248` through `SPEC-253` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P43-01`–`DEC-P43-06` to `specs/decisions.md` (append-only):
   - `DEC-P43-01`: `rules/sdd-rules.md` updates — `#124` bounded `C-20` small-edit exception (Stage 3 `[x]` + `**Task record:**`), `#125` `D-25` Step 1.5 explicit `--phase <NN>` for `chore/`/`docs/` branches, `#126` purely numeric zero-padded `T<NN>-<XX>` grammar + `D-03` `T02-01`, `#136` Pass-4-safe Markdown lookup table, `D-08`/`D-09` vs. `D-01`/`D-02` boundary, and `###` conditional sub-headings.
   - `DEC-P43-02`: `modes/sdd-assistant.yaml` Task Execution pipeline contracts — `#124` `C-20` parity, `#127` `--no-pr`/`--base` Inputs + Stage 5 `diff_range` / deferred merge, `#132` Stage 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL` Gate 1 block, `#133` Stage 2 `run_full_suite: false` with `qa-runner-*` `scope: "all"` and `run_full_suite: true` fallback (zero `qa-runner-*` persona churn).
   - `DEC-P43-03`: `modes/sdd-assistant.yaml` Release Pipeline & Purpose alignment — `#130` Stage 2 conditional Gate 5 (`C-19`) with Gate 3 (`C-17`) for `--strategy rebase`, `#131` optional `phase` input, active/frozen/no-`specs/` prerequisites & conflict-free release/rotation orderings, `#135` Bootstrap & Release five-stage/two-phase Purpose wording.
   - `DEC-P43-04`: `modes/sdd-assistant.yaml` Standalone Operations, Knowledge Capture & Examples — `#128` compact 5-row Standalone Operations dispatch table, `#129` explicit owners for skills (`D-08`), personas (`D-09`), constitution (`sdd-spec-author` + `D-21`), and OS-aware portable `sdd-rules.md` sync, `#134` authoritative banner + Stage 0 / `D-06` / OS-aware `date` / prerequisite fixes in Examples 1, 2, 4.
   - `DEC-P43-05`: Cross-persona & cross-skill alignment — `#125` minimal 4-file `D-25` Step 1 cross-references preserving `task-review`/`task-merge` phase-PR gate regex; `#126` full 21-file `T<NN>-<XX>` cleanup.
   - `DEC-P43-06`: `MINOR` release `v1.37.0` (`1.36.0` → `1.37.0`; `23` skills, `17` custom personas + `2` built-in `explore`/`general` = `19` `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P43-01`–`RSK-P43-05` (and `V-RSK-P43-01`–`V-RSK-P43-05`) to `specs/risk-register.md` (`rules/sdd-rules.md` Pass 4/Pass 5 violation; accidental widening of Step 1.5 regex breaking phase-PR gates; missed `T<N><Letter>-XX` hits or invalid eval JSON; mode workflow/example drift; incomplete `#124`–`#136` lifecycle or frozen-phase edits).
3. Register `SPEC-248`–`SPEC-253` as `Planned` in `specs/spec-index.md`.
4. Confirm `specs/plan.md` lists Phase 43 (`🔵 In Progress`), `gh label list` contains `in-progress`, and `#124`–`#136` (`13` issues) are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P43-" specs/decisions.md
grep -c "^| RSK-P43-" specs/risk-register.md
grep -cE '^\| SPEC-2(4[8-9]|5[0-3]) ' specs/spec-index.md
gh label list | grep -q "in-progress"
```

**Gate:** `V43-01`

**Task record:** 2026-12-29 — `grep -c "^## DEC-P43-" specs/decisions.md` (`6`), `grep -c "^| RSK-P43-" specs/risk-register.md` (`5`), `grep -cE '^\| SPEC-2(4[8-9]|5[0-3]) ' specs/spec-index.md` (`6`); `specs/plan.md` Phase 43 `🔵 In Progress`; `gh label list` contains `in-progress`; `13` issues (`#124`–`#136`) confirmed open (`V43-01` PASS).

---

### T43-02 — Remediate `rules/sdd-rules.md` (`#124`*, `#125`*, `#126`*, `#136`)

- [x] **Complete**

**Objective:** Update canonical `rules/sdd-rules.md` for `#136` (Pass-4-safe header lookup table, conditional boundary, and `###` sub-headings), `#124`* (`C-20` bounded small-edit exception), `#125`* (`D-25` Step 1.5 explicit `--phase <NN>` for `chore/`/`docs/`), and `#126`* (canonical `T<NN>-<XX>` grammar and `D-03` `T02-01`).

**Expected changes:**
- `rules/sdd-rules.md` (modified — header, `C-20`, `D-03`, `D-25`, conditional trigger & `###` sub-headings; rule count stays `95`)

**Dependencies:** `T43-01`

**Implementation Steps:**
1. Move `#124`, `#125`, `#126`, and `#136` to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`).
2. **`#136` (Header & Conditional structure — Pass 4 safe):**
   - Update lines 1–11 to note that `S-`, `T-`, and `D-` prefixes span both general and conditional sections, and add a 4-row **Markdown table** (`| Prefix | General SDD Section | Conditional Skills-Repository Section |`) — do **not** use `- ` bullets outside rule lines (`ci-lint.sh` Pass 4).
   - Add one OS-aware sentence to the `## Skills-Repository Rules (Conditional)` trigger clarifying the boundary: general rules `D-08` and `D-09` always apply whenever `.bob/skills/` or `.bob/agents/` (or global `~/.bob/` / `$HOME\.bob\` fallbacks) are edited; `D-01`, `D-02`, `D-05`, `D-19`, and `D-20` apply only under this skills-repository trigger.
   - Group the 45 conditional rules under three concise `###` sub-headings: `### Skill Frontmatter, Scripts & Markdown`, `### Skill Scripts & CI Testing`, and `### Skills-Repository Documentation & Script Output`.
3. **`#124`* (`C-20`):** Update `C-20`'s exception clause to `"with a scoped exception for trivial single-tool reads, searches, or small single-file orchestration bookkeeping edits directly integrated into ongoing parent orchestration (specifically Task Execution Stage 3 single-task [x] + dated **Task record:** sync in tasks.md)"`.
4. **`#125`* (`D-25` Step 1.5):** Keep `^(feature/)?phase[-/]?0*([0-9]+)` unchanged for phase branches and append a concise note that non-phase `S-25` branches (`chore/phase-<NN>-closeout`, `docs/phase-<NN>-plan`) do not match Step 1.5 (and `post-merge` phases are already `Status: 🔒 Frozen`) and therefore require explicit Step 1 `--phase <NN>`.
5. **`#126`* (`D-25` Step 1 & `D-03`):** Define canonical zero-padded numeric `T<NN>-<XX>` (single global sequence per phase, tolerating legacy single-digit `<N>` by zero-padding) in `D-25` Step 1; update `D-03` example `T2-01` → `T02-01`.
6. Validate `./scripts/ci-lint.sh` (Passes 4 & 5), commit & push, then close `#136` citing the commit SHA and removing `in-progress` (keep `#124`, `#125`, `#126` `in-progress` until their downstream tasks finish).

**Validation:**
```bash
grep -q 'single-file orchestration bookkeeping' rules/sdd-rules.md
grep -q 'docs/phase-<NN>-plan' rules/sdd-rules.md
grep -q 'T02-01' rules/sdd-rules.md
! grep -q 'T2-01' rules/sdd-rules.md
grep -q '### Skills-Repository Documentation' rules/sdd-rules.md
./scripts/ci-lint.sh
```

**Gate:** `V43-02`

**Task record:** 2026-12-29 — Updated `rules/sdd-rules.md` (`136` → `155` lines, `+25/-6`): `#136` header 4-row Markdown lookup table, OS-aware `D-08`/`D-09` vs. `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary sentence, and 3 `###` conditional sub-headings; `#124`* bounded `C-20` small-edit clause; `#125`* `D-25` Step 1.5 note for `chore/`/`docs/` branches; `#126`* canonical numeric `T<NN>-<XX>` & `D-03` `T02-01`; all 5 grep assertions exit `0`, `./scripts/ci-lint.sh` exit `0` (`95` rules, `0` malformed bullets, `0` trailing suffixes, `227/227` portable files) (`V43-02` PASS).

---

## Workstream B — Mode Orchestration Remediation (Part 1)

### T43-03 — Remediate `modes/sdd-assistant.yaml` Task Execution Pipeline & `C-20` (`#124`, `#126`*, `#127`, `#132`, `#133`)

- [x] **Complete**

**Objective:** Align `modes/sdd-assistant.yaml` for bounded `C-20` small-edit wording (`#124`), numeric `T03-01` trigger (`#126`*), Task Execution `--no-pr`/`--base` inputs & Stage 5 `diff_range` review (`#127`), Stage 3 `scope: "commit-lint"` with explicit Gate 1 block condition (`#132`), and Stage 2 test-suite ownership split (`#133`).

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — `SUBAGENT DELEGATION`, `whenToUse`, Task Execution Workflow Inputs/Stage 2/Stage 3/Stage 5/Completion Criteria, Example 3)

**Dependencies:** `T43-02`

**Implementation Steps:**
1. Move `#127`, `#132`, and `#133` to active (`in-progress` + `@me`; `#124` and `#126` already active from `T43-02`).
2. **`#124`:** Mirror the exact bounded `C-20` small-edit clause (`small single-file orchestration bookkeeping edits directly integrated into ongoing parent orchestration — specifically Task Execution Stage 3 single-task [x] + dated **Task record:** sync in tasks.md`) in `SUBAGENT DELEGATION`.
3. **`#126`*:** Replace `"run T3A-01 end to end"` → `"run T03-01 end to end"` in `whenToUse`.
4. **`#127`:** Add optional `--no-pr` and `--base <branch>` to Task Execution **Inputs**; in Stage 5 and Example 3, specify that when `--no-pr` is used, `task-reviewer` receives `diff_range: "<resolved-base-branch>...HEAD"` (instead of `pr_number`) and `task-merge` is skipped/deferred until a PR exists (e.g., the phase PR); update Completion Criteria (`PR URL or none (--no-pr)` per `D-15`).
5. **`#132`:** Change Stage 3 and Example 3 `git-workflows-runner` spawn from `scope: "pre-merge"` (with `base_branch`) to `scope: "commit-lint"` (with `repository_path: "."` and `commit_message`), and state explicitly: *"Do not present Gate 1 if `blocking_issues` is non-`null` or `commit_lint_results` reports `FAIL` (`C-13`)."*
6. **`#133`:** Update Stage 2 and Example 3 so when one or more `qa-runner-*` personas match the discovered language(s) (`D-22`), `task-verifier` runs with `run_full_suite: false` (Validation block + expected-files check only) in parallel with `qa-runner-*` (`scope: "all"`, sole owner of unit tests, lint, types, format, syntax); when no `qa-runner-*` matches, `task-verifier` runs with `run_full_suite: true`.
7. Validate `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`, commit & push, then close `#124` (citing `T43-02` + `T43-03` SHAs), `#127`, `#132`, and `#133` (citing `T43-03` SHA) and remove `in-progress` (leave `#126` `in-progress`).

**Validation:**
```bash
grep -q 'single-file orchestration bookkeeping' modes/sdd-assistant.yaml
! grep -q 'T3A-01' modes/sdd-assistant.yaml
grep -q 'diff_range' modes/sdd-assistant.yaml
grep -q 'scope: \\"commit-lint\\"' modes/sdd-assistant.yaml
grep -q 'run_full_suite: false' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```

**Gate:** `V43-03`

**Task record:** 2026-12-29 — Updated `modes/sdd-assistant.yaml` (`842` lines, `+19/-15`): `#124` bounded `C-20` small-edit clause; `#126`* `T3A-01` → `T03-01`; `#127` `--no-pr`/`--base` Inputs, Stage 5 `diff_range` & deferred merge; `#132` Stage 3 & Example 3 `scope: \"commit-lint\"` + `blocking_issues`/`FAIL` Gate 1 block; `#133` Stage 2 & Example 3 `run_full_suite: false` with `qa-runner-*` (`scope: \"all\"`) / `run_full_suite: true` fallback; all 5 grep assertions, `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `ci-lint.sh` (`227/227`) exit `0` (`V43-03` PASS).

---

## Workstream C — Agent Personas Remediation

### T43-04 — Remediate `sdd-snapshot-agent.md`, `sdd-spec-validator.md`, and `task-verifier.md` (`#125`*, `#126`*)

- [x] **Complete**

**Objective:** Add the concise `D-25` Step 1 explicit `--phase <NN>` cross-reference for non-phase branches in `sdd-snapshot-agent.md` and `sdd-spec-validator.md` (`#125`*), and replace `T3A-01` examples with numeric `T03-01` in `task-verifier.md` (`#126`*).

**Expected changes:**
- `agent_personas/sdd-snapshot-agent.md` (modified — `#125`* Step 1.5 note for `chore/phase-<NN>-closeout` & `post-merge`)
- `agent_personas/sdd-spec-validator.md` (modified — `#125`* Step 1.5 note for non-phase branches)
- `agent_personas/task-verifier.md` (modified — `#126`* remove `T3A-01` examples)

**Dependencies:** `T43-02`

**Implementation Steps:**
1. Activate `subagent-creator` (`D-09`) before editing persona files (`#125` and `#126` already active from `T43-02`).
2. **`sdd-snapshot-agent.md` (`#125`*):** Add a concise 1-line note under Step 1.5 referencing `D-25`: non-phase branches (`chore/phase-<NN>-closeout`) do not match Step 1.5 (and `post-merge` phases are already `Status: 🔒 Frozen`), so callers must pass explicit Step 1 `phase: "<NN>"`.
3. **`sdd-spec-validator.md` (`#125`*):** Add a concise 1-line note under Step 1.5 referencing `D-25`: non-phase branches (`chore/phase-<NN>-closeout`, `docs/phase-<NN>-plan`) require explicit Step 1 `phase` / `--phase <NN>`.
4. **`task-verifier.md` (`#126`*):** Replace `T3A-01` examples on lines 19 and 38 with purely numeric zero-padded `T03-01` / `T34-06` (`T<NN>-<XX>`).
5. Validate `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`, commit & push (leave `#125` and `#126` `in-progress` for `T43-06` / `T43-07`).

**Validation:**
```bash
grep -q 'chore/phase-<NN>-closeout' agent_personas/sdd-snapshot-agent.md
grep -q 'docs/phase-<NN>-plan' agent_personas/sdd-spec-validator.md
! grep -rnE 'T[0-9]+[A-Z]-[0-9]+' agent_personas/
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```

**Gate:** `V43-05`

**Task record:** 2026-12-29 — Activated `subagent-creator` (`D-09`); updated `agent_personas/sdd-snapshot-agent.md` (`101L`, `+1`: `#125`* `chore/phase-<NN>-closeout` & `post-merge` note), `agent_personas/sdd-spec-validator.md` (`115L`, `+1`: `#125`* `chore/phase-<NN>-closeout` / `docs/phase-<NN>-plan` note), and `agent_personas/task-verifier.md` (`85L`, `+2/-2`: `#126`* `T3A-01` → `T03-01` / `T<NN>-<XX>`); all 3 grep assertions, `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `ci-lint.sh` (`227/227`) exit `0` (`V43-05` PASS).

---

## Workstream B — Mode Orchestration Remediation (Part 2)

### T43-05 — Remediate `modes/sdd-assistant.yaml` Release Pipeline, Purpose Wording, Standalone Operations, Knowledge Capture & Examples (`#128`–`#131`, `#134`, `#135`)

- [x] **Complete**

**Objective:** Add the compact 5-row Standalone Operations dispatch table (`#128`), assign explicit Knowledge Capture owners and OS-aware portable `sdd-rules.md` sync (`#129`), add Release Stage 2 conditional Gate 5 (`#130`), define Release phase resolution & rotation orderings (`#131`), align Examples 1, 2, and 4 with a DRY authoritative banner (`#134`), and fix Bootstrap/Release Purpose wording (`#135`).

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — Knowledge Capture Workflow, Bootstrap Purpose, Release Pipeline Purpose/Inputs/Prerequisites/Stage 2/Error Recovery, new `⚡ STANDALONE OPERATIONS` table, Generic Complete Flow Examples banner & Examples 1, 2, 4)

**Dependencies:** `T43-03`

**Implementation Steps:**
1. Move `#128`, `#129`, `#130`, `#131`, `#134`, and `#135` to active (`in-progress` + `@me`).
2. **`#128`:** Add the compact 5-row `⚡ **STANDALONE OPERATIONS (Quick Dispatch)**` Markdown table right after the 5 Structured SDD Workflows covering: (1) ad-hoc / phase-branch commits (`--no-pr`), (2) standalone PR review/merge, (3) authoring tests / QA tooling (`qa-*`), (4) governance / ADR edits (`sdd-governance`), and (5) standalone release prep / version checks (`release-prepare`) — each with exact Owner, Stage 0 branch policy, Confirmation Gates, and `D-15` report.
3. **`#129`:** Update Knowledge Capture STEP 1 & STEP 2 so every artifact has an explicit owner: skills (`D-08`) & personas (`D-09`) → `task-implementer` (or ad-hoc parent inline per `AVAILABLE SKILLS`); `specs/constitution.md` → `sdd-spec-author` (with caller-supplied OS-aware `date` and parent pre-spawn `D-21` approval for §7/§8); `sdd-rules.md` → `task-implementer` (or ad-hoc parent inline per `C-20`) with OS-aware portable sync (in the `sdd-assistant-agent` source repository, edit canonical `rules/sdd-rules.md` and re-run `./install.sh` / `./install.ps1`; in a consumer workspace, edit `.bob/rules-sdd-assistant/sdd-rules.md` and sync global `~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` only on explicit user confirmation). Pass caller-supplied `date` for `sdd-spec-author` and `sdd-snapshot-agent`.
4. **`#130`:** Update Release Pipeline Stage 2, Example 4, and Stage 2 Error Recovery to pair Gate 5 (`C-19`, naming `release/v<X.Y.Z>` for `--force-with-lease`) alongside Gate 3 (`C-17`) when `--strategy rebase` (default) rewrites history (not required for `merge`/`squash`), passing both payloads verbatim per **Gate Pre-Approval Handoff**.
5. **`#131`:** Add optional `phase` (`--phase <NN>` or phase list) to Release Pipeline **Inputs**; rewrite **Prerequisites** to cover active phases (pre-release tasks `[x]`, pre-tag gates `✅ PASS`), already-frozen phases (all gates `✅ PASS`), and no-`specs/` repos (skip SDD gates per `D-25` Step 4), replacing the stretched `D-07` citation; document that both release-before-rotation (default when post-publish gates exist) and rotate-before-release (multi-phase/decoupled) are conflict-free.
6. **`#134`:** Add 1-line authoritative banner under `💡 **GENERIC COMPLETE FLOW EXAMPLES**` (`"Abbreviated walkthroughs of key spawns and gates; always follow the corresponding Structured SDD Workflow's full stage list (including Shared Stage 0 and Landing) as authoritative."`); add compact Stage 0, separate Stages 1–2 with OS-aware `date`, and Landing in Example 1; add Stage 0 (`D-06` concurrency pre-check), per-stage spawns (`plan.md`, `tasks.md`, `validation.md`) with conditional `sdd-spec-author` + `date`, and Landing in Example 2; add pre-Stage-0 prerequisite check in Example 4.
7. **`#135`:** Update Bootstrap Purpose to `"Initialize the SDD document lifecycle (`sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, and optional `sdd-governance`), audited by `sdd-spec-validator`, across living root `specs/` documents and the initial permanent phase directory."` and Release Pipeline Purpose to `"Prepare, preflight-audit, land, tag, package, publish, and post-publish QA a project release using a repo-agnostic five-stage pipeline (Stages 0–2: baseline preflight, prepare, and land on `<base-branch>`; Stages 3–4: final preflight, tag, publish, and post-publish QA)."`
8. Validate `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`, commit & push, then close `#128`, `#129`, `#130`, `#131`, `#134`, and `#135` citing the commit SHA and removing `in-progress`.

**Validation:**
```bash
grep -q 'STANDALONE OPERATIONS' modes/sdd-assistant.yaml
grep -q 'D-21' modes/sdd-assistant.yaml
grep -q 'five-stage pipeline' modes/sdd-assistant.yaml
grep -q 'audited by `sdd-spec-validator`' modes/sdd-assistant.yaml
grep -q 'Abbreviated walkthroughs' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```

**Gate:** `V43-04`

**Task record:** 2026-12-29 — Updated `modes/sdd-assistant.yaml` (`874` lines, `+86/-54`): `#128` 5-row `STANDALONE OPERATIONS` quick-dispatch table; `#129` explicit Knowledge Capture owners + `D-21` + OS-aware portable `sdd-rules.md` sync; `#130` Release Stage 2/Example 4/Error Recovery Gate 5 (`C-19`) paired with Gate 3 (`C-17`) for `--strategy rebase`; `#131` optional `phase` input, active/frozen/no-`specs/` prerequisites & conflict-free release/rotation orderings; `#134` authoritative `Abbreviated walkthroughs` banner + Examples 1/2/4 updates; `#135` Bootstrap (`audited by \`sdd-spec-validator\``) & Release (`five-stage pipeline`) Purpose wording; all 5 grep assertions, `ci-validate-personas.sh` (`17/17` + `19`), `ci-lint.sh` (`227/227`), and YAML sanity check exit `0` (`V43-04` PASS).

---

## Workstream D — Skills Remediation

### T43-06 — Align `sdd-rotate-phase` & `sdd-plan` with `D-25` Step 1 (`#125`)

- [x] **Complete**

**Objective:** Add a concise 1-line `D-25` Step 1 explicit `--phase <NN>` cross-reference for `chore/phase-<NN>-closeout` and `docs/phase-<NN>-plan` in `skills/sdd-rotate-phase/SKILL.md` and `skills/sdd-plan/SKILL.md` without widening `^(feature/)?phase[-/]?0*([0-9]+)`.

**Expected changes:**
- `skills/sdd-rotate-phase/SKILL.md` (modified — Step 1.5 / `post-merge` explicit `--phase <NN>` note, `<= 500` lines)
- `skills/sdd-plan/SKILL.md` (modified — Step 1.5 explicit `--phase <NN>` note for `docs/phase-<NN>-plan`, `<= 500` lines)

**Dependencies:** `T43-02`, `T43-04`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing skill files (`#125` already active from `T43-02`).
2. Add a concise 1-line cross-reference to `D-25` Step 1 under Step 1.5 in `skills/sdd-rotate-phase/SKILL.md` (`chore/phase-<NN>-closeout` and `post-merge` frozen phases require explicit `--phase <NN>`) and `skills/sdd-plan/SKILL.md` (`docs/phase-<NN>-plan` requires explicit `--phase <NN>`).
3. Confirm `skills/task-review/` and `skills/task-merge/` phase-PR gate regex remains strictly `^(feature/)?phase[-/]?0*([0-9]+)`.
4. Validate `./scripts/validate-skill.sh skills/sdd-rotate-phase && ./scripts/validate-skill.sh skills/sdd-plan && ./scripts/ci-lint.sh`, commit & push, then close `#125` citing `T43-02`, `T43-04`, and `T43-06` SHAs and removing `in-progress`.

**Validation:**
```bash
grep -q 'chore/phase-<NN>-closeout' skills/sdd-rotate-phase/SKILL.md
grep -q 'docs/phase-<NN>-plan' skills/sdd-plan/SKILL.md
grep -q '\^(feature/)?phase\[-/\]?0\*(\[0-9\]+)' skills/task-review/SKILL.md
grep -q '\^(feature/)?phase\[-/\]?0\*(\[0-9\]+)' skills/task-merge/SKILL.md
! grep -rn 'phase\[-/\]' skills/task-review/ skills/task-merge/ | grep -qE 'chore|docs'
for d in sdd-rotate-phase sdd-plan; do ./scripts/validate-skill.sh "skills/${d}"; done
./scripts/ci-lint.sh
```

**Gate:** `V43-06`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); added 1-line `D-25` Step 1 explicit `--phase <NN>` cross-reference under Step 1.5 in `skills/sdd-rotate-phase/SKILL.md` (`329L`, `+1`: `chore/phase-<NN>-closeout` & `post-merge`) and `skills/sdd-plan/SKILL.md` (`267L`, `+1`: `docs/phase-<NN>-plan`) without widening `^(feature/)?phase[-/]?0*([0-9]+)`; all 5 grep assertions (incl. `task-review`/`task-merge` regex checks), `validate-skill.sh` `2/2`, and `ci-lint.sh` (`227/227`) exit `0` (`V43-06` PASS).

---

### T43-07 — Unify Canonical `T<NN>-<XX>` Task-ID Grammar Across All 6 Remaining Skills (`#126`)

- [x] **Complete**

**Objective:** Replace all remaining workstream-suffixed task IDs (`T<N><Letter>-XX`, e.g. `T3A-01`, `T4B-02`, `T5B-02`, `T7C-04`, plus lowercase branch names like `feature/t8a-06`) with purely numeric zero-padded `T<NN>-<XX>` across all 6 skills (`19` files) so the entire repository uses one canonical grammar.

**Expected changes:**
- `skills/git-workflows/{SKILL.md,evals/train.json}` (modified)
- `skills/sdd-status/{references/eval-schemas.md,evals/train.json}` (modified)
- `skills/task-implement/{SKILL.md,README.md,evals/evals.json,evals/train.json}` (modified)
- `skills/task-merge/{SKILL.md,README.md,templates/final-report.md,evals/evals.json,evals/train.json}` (modified)
- `skills/task-review/{evals/evals.json,evals/train.json}` (modified)
- `skills/task-verify/{SKILL.md,README.md,evals/evals.json,evals/train.json}` (modified)

**Dependencies:** `T43-02`, `T43-03`, `T43-04`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing skill files (`#126` already active from `T43-02`).
2. Replace every `T<N><Letter>-XX` occurrence across the 19 files above with zero-padded numeric `T<NN>-<XX>` (and matching lowercase branch names, e.g. `T8A-06` / `feature/t8a-06` → `T08-06` / `feature/t08-06`, `T3A-01` → `T03-01`, `T4B-02` → `T04-02`), preserving every `SKILL.md <= 500` lines (`S-23`) and valid JSON in every `evals/*.json`.
3. Verify zero `t[0-9]+[a-z]-[0-9]+` (case-insensitive) hits remain anywhere across `rules/`, `modes/`, `agent_personas/`, and `skills/`.
4. Validate all JSON files, run `validate-skill.sh` on all 6 skills, and run `./scripts/ci-lint.sh`; commit & push; close `#126` citing `T43-02`, `T43-03`, `T43-04`, and `T43-07` SHAs and removing `in-progress`.

**Validation:**
```bash
! grep -rniE 't[0-9]+[a-z]-[0-9]+' rules/ modes/ agent_personas/ skills/
for f in skills/{git-workflows,sdd-status,task-implement,task-merge,task-review,task-verify}/evals/*.json; do python3 -m json.tool "$f" >/dev/null; done
for d in git-workflows sdd-status task-implement task-merge task-review task-verify; do ./scripts/validate-skill.sh "skills/${d}"; done
./scripts/ci-lint.sh
```

**Gate:** `V43-07`

**Task record:** 2026-12-29 — Activated `skill-creator` (`D-08`); replaced `96` workstream-suffixed task IDs / branch names (`t[0-9]+[a-z]-[0-9]+` → zero-padded numeric `T<NN>-<XX>` / `t<NN>-<XX>`) + `3` companion `T<N>-XX` → `T<NN>-<XX>` grammar updates across all `19` assigned files in 6 skills (`git-workflows`, `sdd-status`, `task-implement`, `task-merge`, `task-review`, `task-verify`; `+89/-89`); `0` `t[0-9]+[a-z]-[0-9]+` hits across `rules/`, `modes/`, `agent_personas/`, `skills/`; all `evals/*.json` valid (`python3 -m json.tool`); `validate-skill.sh` `6/6`; `ci-lint.sh` (`227/227`) exit `0` (`V43-07` PASS).

---

## Workstream E — Governance Synchronization & Full Validation

### T43-08 — Synchronize All Required Governance Files & `specs/spec-index.md`

- [x] **Complete**

**Objective:** Synchronize all required governance files (`AGENTS.md` root + scoped, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) with the post-Phase-43 codebase state.

**Expected changes:**
- Relevant `AGENTS.md` files (root, `rules/`, `skills/`, `agent_personas/`, `scripts/`, `specs/` as affected)
- `README.md` (keeping `Current Version` at `1.36.0` until `T43-10`)
- `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md` (as affected)
- `specs/plan.md` (`Architecture Overview` only; keep Phase 43 row `🔵 In Progress` until `T43-11`)
- `specs/spec-index.md` (promote `SPEC-248`–`SPEC-253` → `Implemented`)

**Dependencies:** `T43-05`, `T43-06`, `T43-07`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`).
2. Audit and update affected `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and `specs/plan.md` (`Architecture Overview`) so every documented rule layout (`rules/sdd-rules.md` lookup table, conditional sub-headings, bounded `C-20`, numeric `T<NN>-<XX>`), mode workflow (five-stage/two-phase Release Pipeline, Standalone Operations table, `commit-lint` Stage 3, `run_full_suite` split, `--no-pr` `diff_range`, Knowledge Capture owners), persona note, and skill contract matches code.
3. Promote `SPEC-248`–`SPEC-253` from `Planned` to `Implemented` in `specs/spec-index.md`.
4. Commit & push.

**Validation:**
```bash
test "$(grep -cE '^\| SPEC-2(4[8-9]|5[0-3]) .*Implemented' specs/spec-index.md)" -eq 6
./scripts/ci-lint.sh
```

**Gate:** `V43-08`

**Task record:** 2026-12-29 — Synchronized `9` governance/docs files (`AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md` keeping `Current Version` at `1.36.0` until `T43-10`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview` only keeping Phase 43 `🔵 In Progress` until `T43-11`, and `specs/spec-index.md` `v6.15` promoting `SPEC-248`–`SPEC-253` `6/6 Implemented`); audited `scripts/AGENTS.md`, `specs/AGENTS.md`, and `docs/INSTALL.md` (clean); `ci-lint.sh` (`227/227`) exit `0` (`V43-08` PASS).

---

### T43-09 — Full CI Suite, Issue Lifecycle, DRY/Portability/OS-Awareness & History Audits

- [x] **Complete**

**Objective:** Verify the entire repository passes CI, all 13 GitHub issues (`#124`–`#136`) are closed citing resolving commit SHAs with zero lingering `in-progress` labels, line limits hold, and frozen phases `phase-01`–`phase-42` remain unmodified.

**Expected changes:** None (read-only verification + `**Task record:**` update)

**Dependencies:** `T43-08`

**Implementation Steps:**
1. Run full CI: `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Verify via `gh issue view <N> --json state,labels,comments` for `#124`–`#136` that `13/13` are `CLOSED`, `0` carry `in-progress`, and each closing comment cites every resolving commit SHA.
3. Verify DRYness, Pass 4 (`95` rules, `0` malformed bullets/trailing suffixes), Pass 5 portability (`227` files), OS-awareness (Bash + PowerShell parity), zero `t[0-9]+[a-z]-[0-9]+` (case-insensitive) hits, `SKILL.md <= 500L`, `phase-43/{plan,tasks}.md <= 1,000L`, and `git diff --name-status 0c5428c -- specs/phases/ ':!specs/phases/phase-43' ':!specs/phases/README.md'` is empty.
4. Record results in `**Task record:**`, commit & push.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
! grep -rniE 't[0-9]+[a-z]-[0-9]+' rules/ modes/ agent_personas/ skills/
git diff --name-status 0c5428c -- specs/phases/ ':!specs/phases/phase-43' ':!specs/phases/README.md'
```

**Gate:** `V43-09`, `V43-10`

**Task record:** 2026-12-29 — Full CI exit `0`: `ci-lint.sh` Passes 1–5 (`23/23` skills, `25/25` phase specs, `95` rules, `227/227` portable files = `42` primary + `185` support), `ci-validate.sh` (`23/23`), `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), `ci-test.sh all` (`13/13` gh, `24/24` commit, `14/14` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `.sh` syntax pass; `pwsh` skipped locally); GitHub audit `13/13` issues (`#124`–`#136`) `CLOSED` citing resolving SHAs with `0` `in-progress`; `0` `t[0-9]+[a-z]-[0-9]+` hits; `phase-43/plan.md` `130L`, `tasks.md` `472L`, `validation.md` `86L`, max `SKILL.md` `420L` (`subagent-creator`); `rules/sdd-rules.md` `155L`, `modes/sdd-assistant.yaml` `874L`; empty frozen diff vs `0c5428c` (`V43-09` PASS; `V43-10` closes in `T43-10` after risk mitigation).

---

## Workstream F — Release `v1.37.0` & Freeze-in-Place Closeout

### T43-10 — Record Pre-Tag Gates, Bump `VERSION` to `1.37.0`, Validate Changelog & Dry-Run Release

- [x] **Complete**

**Objective:** Close `V43-01`–`V43-10`, transition `RSK-P43-01`–`RSK-P43-05` to `🟢 Mitigated`, bump `VERSION` → `1.37.0`, sync all 23 skills, update `README.md`, `CHANGELOG.md` & `release-notes/RELEASE_NOTES.md`, validate, and dry-run release.

**Expected changes:**
- `VERSION`, 23 `skills/*/SKILL.md` (`metadata.version: "1.37.0"`), `README.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`
- `specs/risk-register.md` (`RSK-P43-01`–`RSK-P43-05` → `🟢 Mitigated`)
- `specs/phases/phase-43/validation.md` (`V43-01`–`V43-10` → `✅ PASS`)

**Dependencies:** `T43-09`

**Implementation Steps:**
1. Record evidence for `V43-01`–`V43-10` in `specs/phases/phase-43/validation.md` and mitigate `RSK-P43-01`–`RSK-P43-05` in `specs/risk-register.md`.
2. Bump `VERSION` to `1.37.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` `Current Version` to `1.37.0`.
3. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`), update `CHANGELOG.md` (`[v1.37.0]`, sole writer `release-prepare`) and `release-notes/RELEASE_NOTES.md`.
4. Validate `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` and run `./scripts/release.sh --dry-run 1.37.0`.
5. Commit & push.

**Validation:**
```bash
cat VERSION
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
./scripts/release.sh --dry-run 1.37.0
```

**Gate:** `V43-10`, `V43-11`, `V43-12`

**Task record:** 2026-12-29 — Recorded evidence for `V43-01`–`V43-10` (`10/13` PASS) in `specs/phases/phase-43/validation.md`; transitioned `RSK-P43-01`–`RSK-P43-05` to `🟢 Mitigated` and `V-RSK-P43-01`–`05` to `✅ PASS` (`0` open `🔴` risks); bumped `VERSION` and `README.md` `Current Version` to `1.37.0`; synced `23/23` `SKILL.md` via `sync-skill-versions.sh`; drafted `release-notes/RELEASE_NOTES.md` (`[v1.37.0] - 2026-12-29`), validated via `validate-changelog.sh` (exit `0`), prepended into `CHANGELOG.md` via `cleanup.sh` (normalized `---` separator); `phase-43/plan.md` `130L`, `tasks.md` `474L`, max `SKILL.md` `420L`, empty frozen diff vs `0c5428c`; `release.sh --dry-run 1.37.0` and full CI re-verified on clean tree (`V43-10` PASS; `V43-11`/`V43-12` pre-tag checks ready for `T43-11`).

---

### T43-11 — Merge Release PR, Publish `v1.37.0` & Freeze Phase 43 in Place

- [x] **Complete**

**Objective:** Land the Phase 43 PR with all GitHub Actions green, publish annotated tag `v1.37.0` and GitHub Release, close `V43-11`–`V43-13`, and freeze Phase 43 in place with 7-section `notes.md` via `chore/phase-43-closeout`.

**Expected changes:**
- Release tag `v1.37.0` and GitHub Release `v1.37.0`
- `specs/phases/phase-43/{plan,tasks,validation}.md` (`Status: 🔒 Frozen`), `specs/phases/phase-43/notes.md` (7 sections)
- `specs/plan.md`, `specs/phases/README.md` (via `chore/phase-43-closeout`)

**Dependencies:** `T43-10`

**Implementation Steps:**
1. Open and merge the Phase 43 PR (behind Gates 1/5/2/3 — pairing Gate 5 `C-19` with Gate 3 `C-17` when `--strategy rebase` is used; `C-15`, `C-19`, `C-16`, `C-17`) once all CI checks pass.
2. Publish annotated tag `v1.37.0` and GitHub Release `v1.37.0` (behind Gates 4 & 5; `C-18`, `C-19`); run `release-qa-reviewer` post-publish verification.
3. On `chore/phase-43-closeout` cut from `main`: freeze `specs/phases/phase-43/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-43/notes.md`, close `V43-11`–`V43-13`, update `specs/plan.md` Roadmap row to `✅ Complete` and `specs/phases/README.md`, and land via PR.

**Validation:**
```bash
git tag -l v1.37.0
gh release view v1.37.0 --json tagName,url
test -s specs/phases/phase-43/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-43/plan.md specs/phases/phase-43/tasks.md specs/phases/phase-43/validation.md
```

**Gate:** `V43-13`

**Task record:** 2026-12-29 — Release PR `#144` passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint` `13s`, `Skill Lint/lint` `1m1s`, `Skill Eval/Validate changed skill directories` `1m27s`) and rebase-merged onto `main` (`2139126`..`6ebd5f3`); published annotated tag `v1.37.0` (`23eba09` → `6ebd5f3`, reachable at `refs/tags/v1.37.0`) and GitHub Release (`publishedAt: "2026-12-30T04:35:26Z"`); post-publish QA passed (`install.sh:0`, `install.ps1:0`, `CHANGELOG.md` head `## [v1.37.0] - 2026-12-29`, `13/13` issues `#124`–`#136` `CLOSED` citing SHAs with `0` `in-progress`); froze `specs/phases/phase-43/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), closed `V43-11`–`V43-13` (`13/13`), authored 7-section `specs/phases/phase-43/notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P43-06` via `chore/phase-43-closeout` (`V43-11`, `V43-12`, `V43-13` PASS).
