# Phase 43 Plan — `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment (`v1.37.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 43 — `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.37.0` (`1.36.0` → `1.37.0`, MINOR)  
**Planned On:** 2026-12-29  
**Baseline:** `VERSION` `1.36.0`; planning baseline commit `0c5428c` (`main`); prior frozen phase `specs/phases/phase-42/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-43/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 43 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 43 — `sdd-assistant` Issue Remediation (`#124`–`#136`) & Post-Phase-42 Contract Alignment

### Objectives

1. **Goal 1 — Remediate Normative Rules Contract (`#124`*, `#125`*, `#126`*, `#136`):**
   - **`#136` (`rules/sdd-rules.md` header lookup & conditional sub-headings, Pass 4 safe):** Update the header of canonical `rules/sdd-rules.md` to state that `S-`, `T-`, and `D-` prefixes span both general and conditional sections, add a 4-row Markdown lookup table (not `- ` bullets, preserving `ci-lint.sh` Pass 4 `^- \([CSTD]-[0-9]{2}\) `), clarify the `D-08`/`D-09` (all repos) vs. `D-01`/`D-02`/`D-05`/`D-19`/`D-20` (skills-repository trigger) boundary in one sentence, and group the 45 conditional rules under three `###` sub-headings (DRY, zero per-bullet repetition).
   - **`#124`* (`C-20` bounded small-edit exception):** Align `C-20` in `rules/sdd-rules.md` with `modes/sdd-assistant.yaml` by explicitly permitting `"small single-file orchestration bookkeeping edits directly integrated into ongoing parent orchestration (specifically Task Execution Stage 3 single-task [x] + dated **Task record:** sync in tasks.md)"`.
   - **`#125`* (`D-25` Step 1.5 explicit `--phase <NN>` for non-phase branches):** Keep `^(feature/)?phase[-/]?0*([0-9]+)` strictly for phase execution branches (`phase/<NN>-<slug>`, `feature/phase-<NN>`) so `task-review`/`task-merge` phase-PR completion gates are never falsely triggered on planning/closeout PRs; document in `D-25` Step 1.5 that `chore/phase-<NN>-closeout` and `docs/phase-<NN>-plan` require explicit Step 1 `--phase <NN>` (and `post-merge` phases are already `Status: 🔒 Frozen`).
   - **`#126`* (canonical numeric `T<NN>-<XX>` task-ID grammar):** Define zero-padded purely numeric `T<NN>-<XX>` (single global sequence per phase across all workstreams; tolerating legacy single-digit `<N>` by zero-padding) in `D-25` Step 1 and align `D-03` (`T2-01` → `T02-01`).

2. **Goal 2 — Remediate Mode Orchestration, Workflows & Examples (`#124`, `#126`*, `#127`–`#135`):**
   - **Task Execution pipeline (`#124`, `#126`*, `#127`, `#132`, `#133`):** Mirror bounded `C-20` small-edit wording (`#124`); replace `T3A-01` → `T03-01` in `whenToUse` (`#126`*); declare optional `--no-pr` and `--base <branch>` in Task Execution **Inputs**, pass `diff_range: "<resolved-base-branch>...HEAD"` to `task-reviewer` and defer `task-merge` when `--no-pr` is used, and mirror in Example 3 + Completion Criteria (`#127`); switch Stage 3 & Example 3 `git-workflows-runner` to `scope: "commit-lint"` blocking Gate 1 when `blocking_issues` is non-`null` or `commit_lint_results` reports `FAIL` (`#132`); split Stage 2 & Example 3 test ownership so `task-verifier` runs `run_full_suite: false` when a matching `qa-runner-*` (`scope: "all"`) runs in parallel and `run_full_suite: true` when no `qa-runner-*` matches (`#133`).
   - **Release Pipeline, Purpose wording, Standalone Operations, Knowledge Capture & Examples (`#128`–`#131`, `#134`, `#135`):** Add compact 5-row `⚡ STANDALONE OPERATIONS (Quick Dispatch)` table covering all uncovered `whenToUse` trigger groups (`#128`); name explicit owners in Knowledge Capture Step 1/2 for skills (`D-08`), personas (`D-09`), constitution (`sdd-spec-author` + `D-21`), and OS-aware portable `sdd-rules.md` sync (`#129`); pair Gate 5 (`C-19`, naming `release/v<X.Y.Z>`) with Gate 3 (`C-17`) in Release Stage 2, Example 4, and Stage 2 Error Recovery for `--strategy rebase` (`#130`); add optional `phase` input, active/frozen/no-`specs/` gate prerequisites, and conflict-free release/rotation orderings in Release Pipeline (`#131`); add an authoritative banner + compact Stage 0 / `D-06` / OS-aware `date` / prerequisite fixes in Examples 1, 2, and 4 (`#134`); align Bootstrap and Release Pipeline Purpose statements (`#135`).

3. **Goal 3 — Align Agent Personas & Skills (`#125`, `#126`):**
   - **Agent Personas (`subagent-creator` per `D-09`):** Add 1-line `D-25` Step 1 explicit `--phase <NN>` cross-reference in `sdd-snapshot-agent.md` and `sdd-spec-validator.md` (`#125`*); remove `T3A-01` examples from `task-verifier.md` (`#126`*).
   - **Skills (`skill-creator` per `D-08`):** Add 1-line `D-25` Step 1 cross-reference in `sdd-rotate-phase/SKILL.md` and `sdd-plan/SKILL.md` (`#125`; preserving `task-review`/`task-merge` phase-PR gate regex unchanged); replace all workstream-suffixed task IDs (`T<N><Letter>-XX`) with purely numeric `T<NN>-<XX>` across all 6 remaining skills (`git-workflows`, `sdd-status`, `task-implement`, `task-merge`, `task-review`, `task-verify` — 19 files incl. `SKILL.md`, `README.md`, `templates/`, `references/`, `evals/evals.json`, `evals/train.json`) (`#126`).

4. **Goal 4 — Enforce Issue Lifecycle, DRY / Portability / OS-Awareness, Governance Sync & Release `v1.37.0`:**
   - Move every GitHub issue (`#124`–`#136`, `13` issues) to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) before starting work, and close each issue once verified, committed, and pushed, removing `in-progress` and citing every resolving commit SHA.
   - Maintain strict DRYness, post-install portability (`ci-lint.sh` Pass 5 across all `227` files, Pass 4 across `95` rules), and OS-awareness (paired Bash + PowerShell commands and `~/.bob/` + `$HOME\.bob\` paths) throughout.
   - Synchronize all required governance files at phase end: all affected `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and living `specs/` (`plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, `specs/phases/phase-43/{plan,tasks,validation,notes}.md`), pass full CI, and publish **`v1.37.0`** (`1.36.0` → `1.37.0`, MINOR).

---

### GitHub Issues Resolution Matrix (`#124`–`#136`)

Every issue follows the mandatory lifecycle: **open** → **`in-progress` + assigned `@me`** when work begins → **closed (remove `in-progress`) citing every resolving commit SHA** once verified and pushed.

| Issue | Workstream | Task(s) | Primary Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|-------|-----------|---------|------------------------|-----------------------------------------------|
| `#124` | A, B | T43-02, T43-03 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml` | Align `C-20` & mode exception wording: bounded small single-file orchestration bookkeeping incl. Stage 3 single-task `[x]` + dated `**Task record:**` sync |
| `#125` | A, C, D | T43-02, T43-04, T43-06 | `rules/sdd-rules.md`, `agent_personas/{sdd-snapshot-agent,sdd-spec-validator}.md`, `skills/{sdd-rotate-phase,sdd-plan}/SKILL.md` | Keep `^(feature/)?phase[-/]?0*([0-9]+)` for phase branches only (protects `task-review`/`task-merge` gates); document Step 1 `--phase <NN>` requirement for `chore/` & `docs/` branches |
| `#126` | A, B, C, D | T43-02, T43-03, T43-04, T43-07 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/task-verifier.md`, 6 skills (`19` files) | Standardize purely numeric zero-padded `T<NN>-<XX>` in `D-25`/`D-03` and eliminate all `T<N><Letter>-XX` occurrences across all 21 repo files |
| `#127` | B | T43-03 | `modes/sdd-assistant.yaml` | Declare optional `--no-pr` & `--base <branch>` in Task Execution Inputs; use `diff_range: "<resolved-base-branch>...HEAD"` & defer merge on `--no-pr` in Stage 5, Example 3 & Completion Criteria |
| `#128` | B | T43-05 | `modes/sdd-assistant.yaml` | Add compact 5-row `⚡ STANDALONE OPERATIONS (Quick Dispatch)` table mapping all uncovered `whenToUse` trigger groups to owners, Stage 0 branches, gates & `D-15` reports |
| `#129` | B | T43-05 | `modes/sdd-assistant.yaml` | Name explicit owners in Knowledge Capture Step 1/2 for skills (`D-08`), personas (`D-09`), constitution (`sdd-spec-author` + `D-21`), and OS-aware portable `sdd-rules.md` sync |
| `#130` | B | T43-05 | `modes/sdd-assistant.yaml` | Pair Gate 5 (`C-19`, naming `release/v<X.Y.Z>`) with Gate 3 (`C-17`) in Release Stage 2, Example 4 & Stage 2 Error Recovery for `--strategy rebase` |
| `#131` | B | T43-05 | `modes/sdd-assistant.yaml` | Add optional `phase` input, active/frozen/no-`specs/` gate prerequisites (replacing stretched `D-07` citation), and conflict-free release/rotation orderings |
| `#132` | B | T43-03 | `modes/sdd-assistant.yaml` | Switch Stage 3 & Example 3 `git-workflows-runner` to `scope: "commit-lint"`; block Gate 1 on `blocking_issues` non-`null` or `commit_lint_results` `FAIL` |
| `#133` | B | T43-03 | `modes/sdd-assistant.yaml` | Split Stage 2 & Example 3 test ownership: `task-verifier` `run_full_suite: false` with `qa-runner-*` `scope: "all"`, falling back to `run_full_suite: true` when no QA runner matches |
| `#134` | B | T43-05 | `modes/sdd-assistant.yaml` | Add authoritative banner + compact Stage 0, `D-06` concurrency pre-check, OS-aware `date`, and prerequisite fixes in Examples 1, 2 & 4 |
| `#135` | B | T43-05 | `modes/sdd-assistant.yaml` | Align Bootstrap Purpose (6 authoring skills + `sdd-spec-validator`) and Release Pipeline Purpose (five-stage / two-phase breakdown) |
| `#136` | A | T43-02 | `rules/sdd-rules.md` | Add Pass-4-safe 4-row Markdown prefix lookup table in header, `D-08`/`D-09` vs. `D-01`/`D-02` boundary sentence, and three `###` conditional sub-headings |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 43 governance baseline (`DEC-P43-01`–`DEC-P43-06`, `RSK-P43-01`–`RSK-P43-05`, `SPEC-248`–`SPEC-253` `Planned`), `specs/plan.md`, `in-progress` label & `#124`–`#136` baseline | A | T43-01 | governance |
| `rules/sdd-rules.md` updated DRYly for `#124`* (`C-20`), `#125`* (`D-25` Step 1.5), `#126`* (`T<NN>-<XX>` / `D-03`), and `#136` (Pass-4-safe header table, boundary & `###` sub-headings) | A | T43-02 | fix |
| `modes/sdd-assistant.yaml` Task Execution pipeline & `C-20` delegation remediated (`#124`, `#126`*, `#127`, `#132`, `#133`) | B | T43-03 | fix |
| `agent_personas/{sdd-snapshot-agent,sdd-spec-validator,task-verifier}.md` aligned (`#125`*, `#126`*) | C | T43-04 | fix |
| `modes/sdd-assistant.yaml` Release Pipeline, Purpose wording, Standalone Operations table, Knowledge Capture ownership & Complete Flow Examples remediated (`#128`–`#131`, `#134`, `#135`) | B | T43-05 | fix |
| `skills/{sdd-rotate-phase,sdd-plan}/SKILL.md` updated with `D-25` Step 1 explicit `--phase <NN>` note (`#125`) | D | T43-06 | fix |
| 6 skills (`git-workflows`, `sdd-status`, `task-implement`, `task-merge`, `task-review`, `task-verify` — 19 files) cleaned of `T<N><Letter>-XX` IDs (`#126`) | D | T43-07 | fix |
| All required governance files synchronized: affected `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` (`SPEC-248`–`SPEC-253` → `Implemented`) | E | T43-08 | governance |
| Full CI suite (`ci-lint.sh` Passes 1–5 incl. `95` rules & `227` portable files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `#124`–`#136` (`13/13`) lifecycle audit, DRY/portability/OS-awareness, line-limit & frozen-history audits | E | T43-09 | validation |
| Pre-tag gates `V43-01`–`V43-10` recorded, `RSK-P43-01`–`RSK-P43-05` mitigated, `VERSION` → `1.37.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.37.0` | F | T43-10 | release |
| Release PR merged (all CI green), tag `v1.37.0` & GitHub Release published, `V43-11`–`V43-13` closed, Phase 43 frozen in place + 7-section `notes.md` via `chore/phase-43-closeout` | F | T43-11 | release |

---

### Workstreams

- **Workstream A — Governance Baseline & Rules Remediation (`T43-01`–`T43-02`):** Record `DEC-P43-01`–`DEC-P43-06`, `RSK-P43-01`–`RSK-P43-05`, `SPEC-248`–`SPEC-253`; update canonical `rules/sdd-rules.md` (`#124`*, `#125`*, `#126`*, `#136`) while preserving Pass 4 (`95` rules) & Pass 5.
- **Workstream B — Mode Orchestration Remediation (`T43-03`, `T43-05`):** Remediate `modes/sdd-assistant.yaml` in two cohesive passes — Task Execution & `C-20` (`T43-03`) followed by Release Pipeline, Purpose wording, Standalone Operations, Knowledge Capture & Examples (`T43-05`).
- **Workstream C — Agent Personas Remediation (`T43-04`, `subagent-creator` per `D-09`):** Update `sdd-snapshot-agent.md`, `sdd-spec-validator.md` (`#125`*), and `task-verifier.md` (`#126`*); runs in parallel with `T43-03`.
- **Workstream D — Skills Remediation (`T43-06`–`T43-07`, `skill-creator` per `D-08`):** Align `sdd-rotate-phase`/`sdd-plan` (`#125`) and unify `T<NN>-<XX>` across the 6 remaining skills (`#126`) while preserving `SKILL.md <= 500L`, valid JSON evals, and Pass 5.
- **Workstream E — Governance Synchronization & Full Validation (`T43-08`–`T43-09`):** Sync all required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`); pass full CI, `13/13` issue closure audit (`#124`–`#136`), DRY/portability/OS-awareness, line-limit, and frozen-history audits.
- **Workstream F — Release `v1.37.0` & Freeze-in-Place Closeout (`T43-10`–`T43-11`):** Close `V43-01`–`V43-10`, mitigate risks, bump `VERSION` → `1.37.0`, sync 23 skills, validate changelog/dry-run, merge release PR, publish `v1.37.0`, and freeze Phase 43 in place via `chore/phase-43-closeout`.

---

## Phase 43 Exit Criteria (`EC-43-*`)

| ID | Criterion | Gate | Done |
|----|-----------|------|------|
| `EC-43-A1` | `DEC-P43-01`–`DEC-P43-06`, `RSK-P43-01`–`RSK-P43-05`, and `SPEC-248`–`SPEC-253` recorded; `in-progress` label and `#124`–`#136` open baseline verified | `V43-01` | [x] |
| `EC-43-A2` | `rules/sdd-rules.md` updated for `#124`* (`C-20`), `#125`* (`D-25` Step 1.5), `#126`* (`T<NN>-<XX>` / `D-03`), and `#136` (Markdown lookup table, boundary, `###` sub-headings) and passes `ci-lint.sh` Pass 4 (`95` rules) & Pass 5 | `V43-02` | [x] |
| `EC-43-B1` | `modes/sdd-assistant.yaml` remediates `#124` (`C-20` parity), `#126`* (`T03-01`), `#127` (`--no-pr`/`--base` & `diff_range`), `#132` (`scope: "commit-lint"` + `FAIL`/`blocking_issues` gate), and `#133` (`run_full_suite` split) | `V43-03` | [x] |
| `EC-43-B2` | `modes/sdd-assistant.yaml` remediates `#128` (Standalone Operations table), `#129` (Knowledge Capture owners & OS-aware sync), `#130` (Release Stage 2 Gate 5), `#131` (Release phase/rotation order), `#134` (Examples 1/2/4 + banner), and `#135` (Purpose wording) | `V43-04` | [x] |
| `EC-43-C1` | `sdd-snapshot-agent.md`, `sdd-spec-validator.md` (`#125`*), and `task-verifier.md` (`#126`*) updated and pass `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) | `V43-05` | [x] |
| `EC-43-D1` | `skills/sdd-rotate-phase/SKILL.md` and `skills/sdd-plan/SKILL.md` document `D-25` Step 1 `--phase <NN>` for `chore/`/`docs/` branches (`#125`) while preserving `task-review`/`task-merge` phase-PR gate regex untouched | `V43-06` | [x] |
| `EC-43-D2` | All 6 remaining skills (`19` files) cleaned of `T<N><Letter>-XX` IDs (`#126`); zero `t[0-9]+[a-z]-[0-9]+` (case-insensitive) hits across `rules/`, `modes/`, `agent_personas/`, `skills/`; all JSON evals valid | `V43-07` | [x] |
| `EC-43-E1` | All required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized; `SPEC-248`–`SPEC-253` `6/6 Implemented` | `V43-08` | [x] |
| `EC-43-E2` | Full CI (`ci-lint.sh` Passes 1–5 across `227` files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) green; `13/13` issues (`#124`–`#136`) closed citing SHAs (`0` `in-progress`) | `V43-09` | [x] |
| `EC-43-E3` | Phase 43 `plan.md` & `tasks.md <= 1,000L`, all `23` `SKILL.md <= 500L`, frozen `phase-01`–`phase-42` unmodified vs `0c5428c`, zero open `🔴` risks | `V43-10` | [ ] |
| `EC-43-F1` | `VERSION` is `1.37.0` and all `23` `skills/*/SKILL.md` `metadata.version` equal `"1.37.0"` | `V43-11` | [ ] |
| `EC-43-F2` | `RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.37.0]`, and `release.sh --dry-run 1.37.0` exits `0` | `V43-12` | [ ] |
| `EC-43-F3` | Release PR passes CI & merges; tag `v1.37.0` & GitHub Release published; Phase 43 frozen in place with 7-section `notes.md` via `chore/phase-43-closeout` | `V43-13` | [ ] |

---

## Non-Goals for Phase 43

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-42/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No widening of `^(feature/)?phase[-/]?0*([0-9]+)`** (`#125` keeps the regex scoped strictly to phase execution branches so `task-review`/`task-merge` phase-PR completion gates remain accurate).
- **No changes to the 5 `qa-runner-*.md` personas** (`#133` resolves strictly in `modes/sdd-assistant.yaml` via `task-verifier` `run_full_suite`).
- **No changes to `agent_personas/git-workflows-runner.md`** (`#132` switches `modes/sdd-assistant.yaml` to its existing `commit-lint` scope).
- **No new skills, custom agent persona `.md` files, or rule IDs** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 custom mode** (`sdd-assistant`).

---

## Specs and Governance Update Tracker

| Document | Phase 43 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/plan.md` | Roadmap row Phase 43 `🔵 In Progress` → `✅ Complete`; Phase 43 dependency bullet; `Architecture Overview` | planning, T43-08, T43-11 | Root roadmap |
| `specs/decisions.md` | Append `DEC-P43-01`–`DEC-P43-06` | T43-01 | Append-only |
| `specs/risk-register.md` | Add & mitigate `RSK-P43-01`–`RSK-P43-05` | T43-01, T43-10 | Living register |
| `specs/spec-index.md` | Register `SPEC-248`–`SPEC-253` (`Planned` → `Implemented`) | T43-01, T43-08 | Living index |
| `specs/phases/phase-43/{plan,tasks,validation}.md` | Phase 43 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T43-10, T43-11 | `plan`/`tasks <= 1000` lines |
| `specs/phases/phase-43/notes.md` | 7-section retrospective created at closeout | T43-11 | Freeze-in-place |
| `AGENTS.md` (root + scoped as affected), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md` | Sync post-Phase-43 repo state & `Current Version` (`1.37.0` at `T43-10`) | T43-08, T43-10 | Governance sync |
