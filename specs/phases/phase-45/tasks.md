# Current Tasks — sdd-assistant-agent

**Phase:** 45 — `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars

**Version:** 1.38.0 → 1.39.0

**Target Release:** `v1.39.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-45/tasks.md` and is never moved on phase rotation. At Phase 45 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-44/tasks.md`](../phase-44/tasks.md). Never modify frozen phase directories.

---

## Phase 45 — `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars

### Overview

Phase 45 resolves all **6 open GitHub issues (`#157`–`#162`)** end-to-end — replacing numbered
confirmation gates (`Gate 1`–`Gate 5`) with action-named gates (`GATE-COMMIT`, `GATE-PUSH`,
`GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`), eliminating YAML folded-scalar (`>-`) Markdown
corruption in `modes/sdd-assistant.yaml` (both `customInstructions` and `whenToUse` switched to
`|-`), aligning `sdd-plan` multi-persona delegation, implementing Option A for
`sdd-snapshot-agent` Step 1.5 branch inference, and aligning Code Review STEP 3 JSON field names
— while strictly enforcing DRYness, post-install portability (`scripts/ci-lint.sh` Pass 5 and
Pass 4 `95` rules), and cross-platform OS-awareness (macOS/Linux Bash + Windows PowerShell).
Every issue `#157`–`#162` is moved to active (`@me` + active status label) before work begins
and closed citing every resolving commit SHA once verified and pushed. All required governance
files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`) are synchronized at phase
end, and release **`v1.39.0`** (`1.38.0` → `1.39.0`, MINOR) is published. Net repository totals
remain **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general`
= `19` `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and
**1 custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline, Constitution (`D-21`) & Rules:** 2 tasks (`T45-01`–`T45-02`)
- **B — Mode & Agent Personas Remediation:** 2 tasks (`T45-03`–`T45-04`)
- **C — Skills Remediation & CI Regression Guards:** 2 tasks (`T45-05`–`T45-06`)
- **D — Governance Synchronization & Full Validation:** 2 tasks (`T45-07`–`T45-08`)
- **E — Release `v1.39.0` & Freeze-in-Place Closeout:** 2 tasks (`T45-09`–`T45-10`)

### Task Index

Tasks are ordered strictly by leveled-BFS dependency tier (no task depends on a task appearing
below it). Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---|---|---|---|---|---|
| T45-01 | Record `DEC-P45-01`–`DEC-P45-05`, `RSK-P45-01`–`RSK-P45-05`, `SPEC-261`–`SPEC-266`, verify `specs/plan.md`, label baseline & 6-issue open baseline (`#157`–`#162`) | A | — | — | [x] |
| T45-02 | Update `specs/constitution.md` (`v1.27` per `D-21`) & `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, `D-15`) to named gates (`#162`*) | A | `#162`* | T45-01 | [x] |
| T45-03 | Update `modes/sdd-assistant.yaml` for `#157`, `#158`*, `#159`*, `#160`*, `#161`, `#162`* (`whenToUse: \|-`, `customInstructions: \|-`, named gates, `sdd-plan`, `branch`, `blocking_findings`) | B | `#157`, `#158`*, `#159`*, `#160`*, `#161`, `#162`* | T45-02 | [x] |
| T45-04 | Update `agent_personas/{sdd-snapshot-agent,git-workflows-runner}.md` (`#158`* Option A + Mode A halt, `#162`* named gates) | B | `#158`*, `#162`* | T45-02 | [x] |
| T45-05 | Update `skills/{sdd-rotate-phase,git-workflows,task-merge,release-publish,sdd-status}/` (`11` files) for `#158` & `#162`* | C | `#158`, `#162`* | T45-02, T45-04 | [x] |
| T45-06 | Add installer multi-line round-trip tests in `scripts/tests/test_install_uninstall.sh` (`#159`, `#160`) & `\bgates?\s*[1-5]\b` guard in `scripts/ci-lint.sh` Pass 5 (`#162`*) | C | `#159`, `#160`, `#162`* | T45-03, T45-04, T45-05 | [x] |
| T45-07 | Synchronize all required governance files (`docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md`, `specs/plan.md`, `specs/spec-index.md` `6/6 Implemented`) (`#162`) | D | `#162` | T45-06 | [x] |
| T45-08 | Run full CI suite (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `6/6` issue closure audit (`#157`–`#162`), zero stale `gates? [1-5]`, DRY/portability/OS-awareness & frozen-history audits | D | `#157`–`#162` (audit) | T45-07 | [x] |
| T45-09 | Record pre-tag gates `V45-01`–`V45-08`, mitigate `RSK-P45-01`–`RSK-P45-05`, bump `VERSION` → `1.39.0`, sync `23` skills, update `README.md`, `CHANGELOG.md` (with gate mapping) & `RELEASE_NOTES.md`, dry-run release | E | — | T45-08 | [x] |
| T45-10 | Merge release PR, publish tag `v1.39.0` & GitHub Release, close `V45-09`–`V45-11`, freeze Phase 45 in place & write 7-section `notes.md` via `chore/phase-45-closeout` | E | — | T45-09 | [x] |

*\*Multi-task issue spans: `#158` (`T45-03` + `T45-04` → `T45-05`), `#159` (`T45-03` → `T45-06`), `#160` (`T45-03` → `T45-06`), `#162` (`T45-02` → `T45-03` + `T45-04` → `T45-05` → `T45-06` → `T45-07`). Single-task issues `#157` and `#161` close immediately after `T45-03` is verified, committed, and pushed. Move every issue to active on its first task and close it only once its final task is verified, committed, and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** Tier 2 (`T45-03` `modes/sdd-assistant.yaml` vs. `T45-04` `agent_personas/`) owns disjoint files and can execute in parallel after `T45-02`.

**Conventions for every task:**
- Branch: `phase/45-issue-remediation-named-gates` from `main` baseline `61ce4e3` (or per-task `feature/t45-<NN>`).
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  - Bash: `gh issue edit <N> --add-assignee @me --add-label in-progress` (or `status:in-progress` if configured on the repo)
  - PowerShell: `gh issue edit <N> --add-assignee "@me" --add-label in-progress`
  Once resolved, verified, committed, and pushed, close it highlighting every resolving commit SHA and strip active status labels:
  - Bash: `gh issue close <N> --comment "Resolved in commit <SHA(s)> (<summary>)." && gh issue edit <N> --remove-label in-progress`
  - PowerShell: `gh issue close <N> --comment "Resolved in commit <SHA(s)> (<summary>)."; if ($LASTEXITCODE -eq 0) { gh issue edit <N> --remove-label in-progress }`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-45/{plan,tasks}.md <= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-44/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Preserve strict DRYness, `scripts/ci-lint.sh` Pass 5 portability (no unguarded `agent_personas/`, `rules/sdd-rules.md`, literal `DEC-P<NN>` / `DEC-0<NN>` outside `sdd-governance/SKILL.md`, or numbered `Gate 1`–`Gate 5` mapping tables inside installed runtime assets), and paired Bash + Windows PowerShell OS-awareness.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (`C-05`).
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline, Constitution (`D-21`) & Rules

### T45-01 — Record Phase 45 Decisions, Risks, Spec Index & 6-Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 45 architectural decisions (`DEC-P45-01`–`DEC-P45-05`), risks (`RSK-P45-01`–`RSK-P45-05`), and capability specs (`SPEC-261`–`SPEC-266`) in living governance registers, and verify `specs/plan.md`, label baseline, and all 6 open issues (`#157`–`#162`).

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P45-01` through `DEC-P45-05`)
- `specs/risk-register.md` (modified — add `RSK-P45-01` through `RSK-P45-05` + `V-RSK-P45-01..05`)
- `specs/spec-index.md` (modified — add `SPEC-261` through `SPEC-266` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P45-01`–`DEC-P45-05` to `specs/decisions.md` (append-only; zero edits to prior ADRs):
   - `DEC-P45-01`: Replace numbered confirmation gates (`Gate 1`–`Gate 5`) with action-named gates (`GATE-COMMIT` / `C-15`, `GATE-PUSH` / `C-19`, `GATE-PR` / `C-16`, `GATE-MERGE` / `C-17`, `GATE-RELEASE` / `C-18`), preserving `C-15`–`C-19` rule IDs, recording the canonical old-to-new mapping table, recording `D-21` maintainer approval for `specs/constitution.md` §7.7 & §2.6 (`v1.27`), enforcing `\bgates?\s*[1-5]\b` in `ci-lint.sh` Pass 5, and keeping append-only/frozen history untouched (`#162`).
   - `DEC-P45-02`: Switch `whenToUse: >-` and `customInstructions: >-` to literal block scalars (`|-`) in `modes/sdd-assistant.yaml` (keeping `description: >-` folded) and add installer YAML round-trip multi-line assertions in `scripts/tests/test_install_uninstall.sh` (`#159`, `#160`).
   - `DEC-P45-03`: Adopt Option A for `sdd-snapshot-agent` Step 1.5 branch inference — keep least-privilege `[read, edit, skill]` (no `execute`), add cross-platform `branch` (`git branch --show-current`) to `Runner Input Derivation` for `phase/*` branches, mandate explicit `phase: "<NN>"` for `post-merge` / `chore/phase-<NN>-closeout` (`D-25`), add deterministic Mode A JSON halt contract, and sync `skills/sdd-rotate-phase/SKILL.md` (`#158`).
   - `DEC-P45-04`: Retain `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]` for `sdd-plan` (preserving `[dual: <persona> / parent]` for persona+parent skills per `C-20`, `#157`) and align Code Review STEP 3 to `` `blocking_findings` `` / `` `non_blocking_findings` `` (`#161`).
   - `DEC-P45-05`: `MINOR` release `v1.39.0` (`1.38.0` → `1.39.0`; `23` skills, `17` custom personas / `19` `allowedSubagents`, `1` rule file `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P45-01`–`RSK-P45-05` (and `V-RSK-P45-01`–`05`) to `specs/risk-register.md`: missed/partial `Gates?\s*[1-5]` rename or accidental edit to append-only/frozen history (`#162`); `SKILL.md > 500L` (`S-23`) or `phase-45/{plan,tasks}.md > 1,000L` (`D-24`) from longer `GATE-*` names; unintended line-wrap breakage when switching `modes/sdd-assistant.yaml` `whenToUse`/`customInstructions` from `>-` to `|-` (`#159`, `#160`); `sdd-snapshot-agent` Step 1.5 regression on `chore/phase-<NN>-closeout` or `post-merge` (`#158`); incomplete `6`-issue lifecycle or lingering active labels (`#157`–`#162`).
3. Register `SPEC-261`–`SPEC-266` as `Planned` in `specs/spec-index.md` covering `#162` (named gates + constitution `v1.27` + `ci-lint.sh` Pass 5 guard), `#159`/`#160` (`|-` scalars + installer round-trip tests), `#158` (`sdd-snapshot-agent` Option A + `sdd-rotate-phase`), `#157` (`sdd-plan` multi-persona `[delegated: ...]`), `#161` (Code Review STEP 3 `blocking_findings`/`non_blocking_findings`), and Phase 45 governance/docs sync & `v1.39.0` release.
4. Verify `specs/plan.md` lists Phase 45 (`🔵 In Progress`), `gh label list` contains `in-progress`, and all `6` issues (`#157`–`#162`) are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P45-" specs/decisions.md
grep -c "^| RSK-P45-" specs/risk-register.md
grep -cE '^\| SPEC-26[1-6] ' specs/spec-index.md
gh label list | grep -q "in-progress"
# Expected: 5, 5, 6, exit 0
```

**Gate:** `V45-01`

**Task record:** 2026-12-31 — Appended `DEC-P45-01`–`DEC-P45-05` to `specs/decisions.md` (`+206/-0`, zero edits to prior ADRs; `D-21` maintainer approval & canonical old-to-new gate mapping in `DEC-P45-01`), added `RSK-P45-01`–`RSK-P45-05` (`🔴 Open`) and `V-RSK-P45-01..05` (`⬜ PENDING`) to `specs/risk-register.md` (`v2.12`), registered `SPEC-261`–`SPEC-266` (`Planned`, `v6.18`) in `specs/spec-index.md`, and verified `specs/plan.md` Phase 45 `🔵 In Progress`, `in-progress` label, and `6` open issues (`#157`–`#162`). Validation passed (`5`, `5`, `6`, exit `0`).

---

### T45-02 — Update `specs/constitution.md` (`v1.27` per `D-21`) & `rules/sdd-rules.md` (`#162`*)

- [x] **Complete**

**Objective:** Update canonical normative policy in `specs/constitution.md` (`v1.27` under recorded `D-21` maintainer approval) and `rules/sdd-rules.md` to adopt action-named confirmation gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) while preserving all `95` rule IDs and Pass 4 compliance.

**Expected changes:**
- `specs/constitution.md` (modified — `v1.27`, §2.6 `L354`, §7.7 `L846`, §9.2 Version History row)
- `rules/sdd-rules.md` (modified — `C-02`, `C-14`, `C-15`–`C-19`, `D-15`)

**Dependencies:** `T45-01`

**Implementation Steps:**
1. Move `#162` to active: `gh issue edit 162 --add-assignee @me --add-label in-progress`.
2. **`specs/constitution.md` (`D-21` maintainer approval recorded 2026-12-31):**
   - Bump header version to `1.27 (Phase 45 — v1.39.0)`.
   - §2.6 (`L354`): replace `landing via Gates 1/5/2/3` with ``landing via `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR` / `GATE-MERGE` ``.
   - §7.7 (`L846`): replace `after explicit Gate 5 (C-19) approval` with ``after explicit `GATE-PUSH` (`C-19`) approval``.
   - §9.2 Version History: append `1.27` row (dated via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) documenting the `D-21`-approved named-gate alignment (`#162`) and `ci-lint.sh` Pass 5 regression guard.
3. **`rules/sdd-rules.md` (preserve `^- \([CSTD]-[0-9]{2}\) ` prefix format, zero trailing suffixes, `95` rules):**
   - `C-02`: replace `Gate 5 (C-19)` → `` `GATE-PUSH` (`C-19`) ``.
   - `C-03`: leave untouched (`"Gate"` is a verb, not a numbered gate).
   - `C-14`: replace `only after Gate 2` → ``only after `GATE-PR` (`C-16`)``.
   - `C-15`: `- (C-15) GATE-COMMIT — before committing: confirm proposed message and staged file list via ask_followup_question.` (using backticks on `` `GATE-COMMIT` `` and `` `ask_followup_question` ``).
   - `C-16`: `- (C-16) GATE-PR — before opening a PR: present title, target branch, and full body via ask_followup_question.`
   - `C-17`: `- (C-17) GATE-MERGE — before merging a PR: present merge strategy and diff summary via ask_followup_question.`
   - `C-18`: `- (C-18) GATE-RELEASE — before tagging or releasing: present version, release notes summary, and scripts via ask_followup_question.`
   - `C-19`: `- (C-19) GATE-PUSH — before pushing to a remote branch: confirm target remote and branch name via ask_followup_question.`
   - `D-15`: replace `none (stopped at Gate 1)` → ``none (stopped at GATE-COMMIT)``.
   - Do **not** embed a legacy `Gate 1`–`Gate 5` table in `rules/sdd-rules.md`.

**Validation:**
```bash
! grep -niE '\bgates?[[:space:]]*[1-5]\b' rules/sdd-rules.md
! grep -niE '\bgates?[[:space:]]*[1-5]\b' specs/constitution.md | grep -v '^|'
grep -q '`GATE-COMMIT`' rules/sdd-rules.md && grep -q '`GATE-PUSH`' rules/sdd-rules.md && grep -q '`GATE-PR`' rules/sdd-rules.md && grep -q '`GATE-MERGE`' rules/sdd-rules.md && grep -q '`GATE-RELEASE`' rules/sdd-rules.md
grep -q 'stopped at GATE-COMMIT' rules/sdd-rules.md
./scripts/ci-lint.sh
# Expected: exit 0 on all checks (Pass 4: 95 rules, Pass 5: 0 leaks)
```

**Gate:** `V45-02`

**Task record:** 2026-12-31 — Updated `specs/constitution.md` (`949L`, `+4/-3`: `v1.27` header, §2.6 L384, §7.7 L849, §9.2 row `1.27` under `D-21` approval; historical rows `1.23`/`1.24` untouched) and `rules/sdd-rules.md` (`155L`, `+8/-8`: `C-02`, `C-14`, `C-15`–`C-19`, `D-15` to named gates; `C-03` untouched; `95` rules preserved). Validated zero numbered-gate hits in `rules/sdd-rules.md` and non-table `specs/constitution.md`, 5 `GATE-*` checks, and `ci-lint.sh` exit `0` (Pass 4: `95` rules, Pass 5: `227/227` portable files). `#162` remains `in-progress`.

---

## Workstream B — Mode & Agent Personas Remediation

### T45-03 — Remediate `modes/sdd-assistant.yaml` (`#157`, `#158`*, `#159`*, `#160`*, `#161`, `#162`*)

- [x] **Complete**

**Objective:** Apply all 6 mode-level fixes in `modes/sdd-assistant.yaml` in one coherent, DRY pass: switch `whenToUse` and `customInstructions` to literal `|-` scalars (`#159`*, `#160`*), update `sdd-plan` multi-persona `[delegated: ...]` (`#157`), add `branch` to `Runner Input Derivation` (`#158`*), align Code Review STEP 3 JSON fields (`#161`), and replace all `50` numbered gate references + `1.`–`5.` list with named gates (`#162`*).

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified)

**Dependencies:** `T45-02`

**Implementation Steps:**
1. Move `#157`, `#158`, `#159`, `#160`, and `#161` to active:
   `for n in 157 158 159 160 161; do gh issue edit "$n" --add-assignee @me --add-label in-progress; done`.
2. **`#159`* & `#160`* (Literal Block Scalars):**
   - Switch `whenToUse: >-` (`L220`) → `whenToUse: |-` and `customInstructions: >-` (`L270`) → `customInstructions: |-` (keep `description: >-` at `L4` folded).
   - Inspect `yaml.safe_load` output across all `whenToUse` and `customInstructions` lines to confirm: Standalone Operations table renders as 7 clean newline-separated Markdown table rows; Knowledge Capture STEP 1 & STEP 2 render as clean multi-line bullet lists; all 5 Structured SDD Workflow metadata headers (`**Purpose:**`, `**Prerequisites:**`, `**Inputs:**`, `**Outputs:**`, `**Required Subagents:**`, `**Stage 0 & Landing:**`), Doc Search lists, Code Review STEP 1–3, Issue-to-Plan metadata, and `whenToUse` trigger groups render cleanly with zero collapsed lines and zero broken Markdown spans.
3. **`#157` (`sdd-plan` multi-persona delegation):**
   - In `AVAILABLE SKILLS` (`L165–167`), update `sdd-plan` to:
     `- sdd-plan [delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]: Own the living specs/plan.md roadmap overview and phase dependencies (sdd-spec-author) and create, update, draft next-phase, or validate specs/phases/phase-<NN>/plan.md (<= 1,000 lines; sdd-phase-planner).` (with backticks matching sibling entries; preserves `[dual: <persona> / parent]` semantics at `L155`).
4. **`#158`* (`branch` Runner Input Derivation — Option A):**
   - Under `**Runner Input Derivation:**` (`L103–112`), add:
     `- branch: derive via git branch --show-current (cross-platform; empty on detached HEAD) when spawning a headless non-execute persona supporting D-25 Step 1.5 (sdd-snapshot-agent on phase/<NN>-<slug> / feature/phase-<NN> when phase is omitted); always pass explicit phase: "<NN>" for stage: "post-merge" or non-phase branches (chore/phase-<NN>-closeout).`
   - In Workflow 5 Stage 2 `stage: "phase-branch"` (`L678`), note caller passes `phase: "<NN>"` (or `branch: "<current-branch>"` via `git branch --show-current` for Step 1.5 inference); keep explicit `phase: "<NN>"` on `stage: "full"` and `stage: "post-merge"`.
5. **`#161` (Code Review STEP 3 JSON fields):**
   - In `🔍 CODE AND CONFIGURATION REVIEW WORKFLOW` STEP 3 (`L368`), change `separate blocking issues from non-blocking recommendations` → ``separate `blocking_findings` from `non_blocking_findings` ``.
6. **`#162`* (Named Confirmation Gates):**
   - Replace the `1.`–`5.` numbered list in `CONFIRMATION GATES` (`L29–42`) with unordered bullets ordered by common flow (`GATE-COMMIT` `C-15`, `GATE-PUSH` `C-19`, `GATE-PR` `C-16`, `GATE-MERGE` `C-17`, `GATE-RELEASE` `C-18`), and match the same order in **Gate Pre-Approval Handoff** (`L49–53`).
   - Replace all remaining `Gate`/`Gates 1–5` references across `roleDefinition` and `customInstructions` (`Gates 1–5` / `confirmation gates 1–5` → named gates; `Gates 1/5/2` → `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR`; `Gates 1/5/2/3` → `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR` / `GATE-MERGE`; `Gates 4 & 5` → `GATE-RELEASE` + `GATE-PUSH`; `Gate 1`–`Gate 5` → matching `` `GATE-*` (`C-XX`) ``).
7. Once verified, committed, and pushed, close single-task issues **`#157`** and **`#161`** citing the resolving commit SHA and removing `in-progress`. Keep `#158`, `#159`, `#160`, `#162` active until their final tasks complete.

**Validation:**
```bash
! grep -niE '\bgates?[[:space:]]*[1-5]\b' modes/sdd-assistant.yaml
grep -q '^    whenToUse: |-$' modes/sdd-assistant.yaml
grep -q '^    customInstructions: |-$' modes/sdd-assistant.yaml
grep -q 'delegated: sdd-spec-author' modes/sdd-assistant.yaml
grep -q 'blocking_findings.*non_blocking_findings' modes/sdd-assistant.yaml
grep -q '`branch`:' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
# Expected: exit 0 on all checks
```

**Gate:** `V45-03`

**Task record:** 2026-12-31 — Updated `modes/sdd-assistant.yaml` (`897L`, `+71/-72`): switched `whenToUse`/`customInstructions` to `|-` keeping `description: >-` folded (`#159`*, `#160`*), updated `sdd-plan` to `[delegated: sdd-spec-author ... / sdd-phase-planner ...]` (`#157`), added cross-platform `branch` to `Runner Input Derivation` + Workflow 5 Stage 2 `phase-branch` (`#158`*), aligned Code Review STEP 3 to `` `blocking_findings` `` / `` `non_blocking_findings` `` (`#161`), and replaced all `51` numbered gate lines + `1.`–`5.` list with unordered named gates (`#162`*). PyYAML round-trip assertions (`7` table rows, standalone `STEP 1`/`STEP 2` bullets, `0` collapsed headers, `5` trigger groups), `ci-validate-personas.sh` (`17/17` + `19`), and `ci-lint.sh` (`227/227`) exited `0`. `#157`/`#161` close on push; `#158`/`#159`/`#160`/`#162` remain `in-progress`.

---

### T45-04 — Update Agent Personas (`sdd-snapshot-agent.md`, `git-workflows-runner.md`) (`#158`*, `#162`*)

- [x] **Complete**

**Objective:** Align `agent_personas/sdd-snapshot-agent.md` with Option A Step 1.5 branch inference + deterministic Mode A halt contract (`#158`*) and update `agent_personas/git-workflows-runner.md` from `Gate 1`/`Gate 5` to named gates (`#162`*).

**Expected changes:**
- `agent_personas/sdd-snapshot-agent.md` (modified — Option A Mode A contract + deterministic phase-resolution halt, keeping `[read, edit, skill]`)
- `agent_personas/git-workflows-runner.md` (modified — `L24`, `L38`, `L43` `Gate 1` → `` `GATE-COMMIT` ``, `Gate 5` → `` `GATE-PUSH` ``)

**Dependencies:** `T45-02`

**Implementation Steps:**
1. Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing `agent_personas/`.
2. **`agent_personas/sdd-snapshot-agent.md` (`#158`* — Option A):**
   - Keep frontmatter `groups: [read, edit, skill]` (zero `execute` permission).
   - Update `description` (`L3`) so it accurately states caller-supplied `phase` or Step 1.5 `branch` (no implied git execution).
   - Update Mode A (`L34`) to require caller-supplied `phase: "<NN>"` **or** (for `stage: "phase-branch"` / `phase/*` branches only) caller-supplied `branch: "<current-branch>"` (derived via `git branch --show-current` on macOS/Linux/Windows); explicitly state that `stage: "post-merge"` and non-phase branches (`chore/phase-<NN>-closeout`) **require explicit `phase: "<NN>"`** per `D-25`.
   - Add a deterministic Mode A halt rule under `## Behaviour rules` (alongside the existing `date` halt at `L73`): if neither `phase` nor a Step 1.5-matching `branch` is supplied and Step 2 fails to resolve a unique active phase (0 or >1 matches, or `stage: "post-merge"` where the phase is already frozen), halt **before** editing any file and return `status_updated: []`, `files_written: []`, `root_files_updated: []`, and a blocking entry in `warnings` requesting explicit `phase: "<NN>"` (or `branch: "<current-branch>"`). Preserve exact 7-key JSON output contract.
3. **`agent_personas/git-workflows-runner.md` (`#162`*):**
   - Replace `before Gate 1` (`L24`, `L38`) → ``before `GATE-COMMIT` (`C-15`)`` and `explicit Gate 5 (C-19)` (`L43`) → ``explicit `GATE-PUSH` (`C-19`)``.

**Validation:**
```bash
! grep -niE '\bgates?[[:space:]]*[1-5]\b' agent_personas/*.md
grep -q 'branch: "<current-branch>"' agent_personas/sdd-snapshot-agent.md
! grep -q '^  - execute$' agent_personas/sdd-snapshot-agent.md
grep -q '`GATE-COMMIT`' agent_personas/git-workflows-runner.md && grep -q '`GATE-PUSH`' agent_personas/git-workflows-runner.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
# Expected: exit 0 on all checks (17/17 personas + 19 allowedSubagents)
```

**Gate:** `V45-04`

**Task record:** 2026-12-31 — Activated `subagent-creator` (`D-09`); updated `agent_personas/sdd-snapshot-agent.md` (`102L`, `+1`: Option A least-privilege `[read, edit, skill]`, caller-supplied `branch: "<current-branch>"` for `phase/*` Step 1.5, mandatory explicit `phase: "<NN>"` for `post-merge`/`chore/phase-<NN>-closeout`, deterministic Mode A JSON halt preserving 7-key contract; `#158`*) and `agent_personas/git-workflows-runner.md` (`73L`: `GATE-COMMIT` / `GATE-PUSH`; `#162`*). Validated `0` numbered-gate hits across all 17 personas, `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `ci-lint.sh` (`227/227`) exit `0`. `#158`/`#162` remain `in-progress`.

---

## Workstream C — Skills Remediation & CI Regression Guards

### T45-05 — Update Affected Skills (`sdd-rotate-phase`, `git-workflows`, `task-merge`, `release-publish`, `sdd-status`) (`#158`, `#162`*)

- [x] **Complete**

**Objective:** Sync `sdd-rotate-phase` headless inputs (`#158`) and replace all numbered `Gate`/`Gates 1–5` references across all `11` active skill files (`5` skills) with named confirmation gates (`#162`*) while keeping every `SKILL.md <= 500` lines (`S-23`) and Pass 5 clean.

**Expected changes:**
- `skills/sdd-rotate-phase/SKILL.md` (modified — headless `phase`/`branch` parity `#158`, `L280` `Gates 1/5/2/3` → named gates `#162`*)
- `skills/git-workflows/{SKILL.md,references/{pull-requests,branching,commits}.md}` (modified — `#162`*)
- `skills/task-merge/{SKILL.md,README.md,references/merge-strategies.md,evals/evals.json}` (modified — `#162`*)
- `skills/release-publish/SKILL.md` (modified — `#162`*)
- `skills/sdd-status/SKILL.md` (modified — `#162`*)

**Dependencies:** `T45-02`, `T45-04`

**Implementation Steps:**
1. Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing `skills/`.
2. **`skills/sdd-rotate-phase/SKILL.md` (`#158` & `#162`*):**
   - Update Operating Assumptions headless bullet (`L73–76`) to list caller-supplied `phase` (or `branch` for Step 1.5 on `phase/*` branches; explicit `phase` mandatory for `post-merge` / `chore/phase-<NN>-closeout` per `D-25`) alongside `stage`, `date`, and `scaffold_next`.
   - Replace `Gates 1/5/2/3` (`L280`) → `` `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR` / `GATE-MERGE` ``.
3. **`skills/git-workflows/` (`#162`*):**
   - Update `SKILL.md` (`7` hits: `Gates 1/5/2`, `Gate 1`, `Gate 2`, `Gate 5`), `references/pull-requests.md` (`12` hits), `references/branching.md` (`2` hits), and `references/commits.md` (`1` hit) to canonical `` `GATE-COMMIT` (`C-15`) ``, `` `GATE-PUSH` (`C-19`) ``, `` `GATE-PR` (`C-16`) ``. Keep bare `(C-15)`/`(C-16)`/`(C-19)` rule citations intact.
4. **`skills/task-merge/` (`#162`*):**
   - Update `SKILL.md` (`6` hits: `Gate 3/5`, `Gate 5`, plus `## Phase 3 — Confirmation Gate (GATE-MERGE / GATE-PUSH, C-17 / C-19)`), `README.md` (`2` hits), `references/merge-strategies.md` (`3` hits), and `evals/evals.json` (`4` hits — validate JSON).
5. **`skills/release-publish/SKILL.md` (`#162`*):**
   - Update all `4` `Gates 4 & 5` hits (`L47`, `L54`, `L109`, `L221`) → `` `GATE-RELEASE` + `GATE-PUSH` `` (pairing `C-18` / `C-19` on primary mention).
6. **`skills/sdd-status/SKILL.md` (`#162`*):**
   - Update `L288` `Gate 1 (C-15) / Gate 5 (C-19)` → `` `GATE-COMMIT` (`C-15`) / `GATE-PUSH` (`C-19`) ``.
7. Confirm every modified `SKILL.md` remains `<= 500` lines (`S-23`) and zero `Gate [1-5]` / `Gates [1-5]` hits remain anywhere under `skills/`.
8. Once verified, committed, and pushed, close **`#158`** citing the resolving commit SHAs (`T45-03`, `T45-04`, `T45-05`) and removing `in-progress`.

**Validation:**
```bash
! grep -rniE '\bgates?[[:space:]]*[1-5]\b' skills/
for d in sdd-rotate-phase git-workflows task-merge release-publish sdd-status; do
  test "$(wc -l < "skills/${d}/SKILL.md")" -le 500
  ./scripts/validate-skill.sh "skills/${d}"
done
python3 -m json.tool skills/task-merge/evals/evals.json >/dev/null
./scripts/ci-lint.sh
# Expected: exit 0 on all checks
```

**Gate:** `V45-05`

**Task record:** 2026-12-31 — Activated `skill-creator` (`D-08`); updated `11` files across `5` skills (`sdd-rotate-phase/SKILL.md` `337L`, `git-workflows/{SKILL.md 328L, references/{pull-requests,branching,commits}.md}`, `task-merge/{SKILL.md 345L, README.md, references/merge-strategies.md, evals/evals.json}`, `release-publish/SKILL.md` `385L`, `sdd-status/SKILL.md` `319L`) for `#158` (headless `phase`/`branch` parity) and `#162`* (named confirmation gates). Validated `0` numbered-gate hits across skill files (`6` remaining in `skills/AGENTS.md` for `T45-07`), `validate-skill.sh` `5/5`, `SKILL.md <= 500L`, valid JSON, and `ci-lint.sh` (`227/227`) exit `0`. `#158` closes on push (`7860c32`, `0400205`, + `T45-05` SHA); `#162` remains `in-progress`.

---

### T45-06 — Add Installer Round-Trip Tests (`#159`, `#160`) & `ci-lint.sh` Pass 5 Gate Guard (`#162`*)

- [x] **Complete**

**Objective:** Lock in permanent automated regression guards: add multi-line `custom_modes.yaml` round-trip assertions to `scripts/tests/test_install_uninstall.sh` (`#159`, `#160`) and add a case-insensitive `\bgates?\s*[1-5]\b` guard to `scripts/ci-lint.sh` Pass 5 (`#162`*).

**Expected changes:**
- `scripts/tests/test_install_uninstall.sh` (modified — assert multi-line Standalone Operations table, Knowledge Capture STEP 1 & STEP 2 lists, workflow metadata headers, and `whenToUse` trigger groups survive `install.sh` merge)
- `scripts/ci-lint.sh` (modified — Pass 5 blocks `\bgates?\s*[1-5]\b` across all `227` primary runtime & skill support files)

**Dependencies:** `T45-03`, `T45-04`, `T45-05`

**Implementation Steps:**
1. **`scripts/tests/test_install_uninstall.sh` (`#159`, `#160`):**
   - In the existing install verification helper/scenario (where `install.sh` merges `modes/sdd-assistant.yaml` into `custom_modes.yaml`), add Python/PyYAML round-trip assertions verifying on `customModes[slug == "sdd-assistant"]`:
     - `customInstructions` contains a standalone `|---|---|---|---|---|` line (not concatenated with `| |---|---|---|---|---| |`).
     - `**STEP 1: Determine the Correct Artefact & Owner**` and `**STEP 2: Delegate, Register & Land**` each appear on their own line followed by newline-separated `- ` bullets.
     - No `**Purpose:**` line also contains `**Prerequisites:**`.
     - `whenToUse` contains `**Task execution triggers:**` on its own line (not concatenated with `"implement task"`).
2. **`scripts/ci-lint.sh` Pass 5 (`#162`*):**
   - Add `("numbered Gate 1-5", re.compile(r"\bgates?\s*[1-5]\b", re.IGNORECASE))` to both `common_patterns` and `support_file_patterns` so all `42` primary runtime + `185` skill support (`227`) files are guarded permanently against numbered-gate regressions (update header comments cleanly).
3. Verify `bash -n scripts/tests/test_install_uninstall.sh scripts/ci-lint.sh`, `./scripts/tests/test_install_uninstall.sh`, and `./scripts/ci-lint.sh` all exit `0`.
4. Once verified, committed, and pushed, close **`#159`** and **`#160`** citing the resolving commit SHAs (`T45-03` and `T45-06`) and removing `in-progress`.

**Validation:**
```bash
bash -n scripts/tests/test_install_uninstall.sh scripts/ci-lint.sh
./scripts/tests/test_install_uninstall.sh
./scripts/ci-lint.sh
./scripts/ci-test.sh syntax
# Expected: exit 0 on all checks (Pass 5: 227/227 files, 0 numbered Gate 1-5 hits)
```

**Gate:** `V45-06`

**Task record:** 2026-12-31 — Added `assert_mode_multiline_formatting` round-trip assertions (T1/T2 installs: standalone `|---|---|---|---|---|`, `STEP 1`/`STEP 2` bullet lists, no collapsed `**Purpose:**`/`**Prerequisites:**`, standalone `**Task execution triggers:**`) in `scripts/tests/test_install_uninstall.sh` (`600L`, `+84/-0`; `#159`, `#160`) and added `("numbered Gate 1-5", re.compile(r"\bgates?\s*[1-5]\b", re.IGNORECASE))` to both `common_patterns` and `support_file_patterns` + updated Pass 5 header comment (`227` files) in `scripts/ci-lint.sh` (`579L`, `+8/-4`; `#162`*). Validated `bash -n`, `test_install_uninstall.sh` (`76/76`), `ci-lint.sh` (`227/227`, `0` hits), and `ci-test.sh syntax` exit `0`. `#159`/`#160` close on push (`7860c32` + `T45-06` SHA); `#162` remains `in-progress`.

---

## Workstream D — Governance Synchronization & Full Validation

### T45-07 — Synchronize All Required Governance Files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`) (`#162`)

- [x] **Complete**

**Objective:** Synchronize all required governance, architecture, installation, contribution, and living specification documents with post-Phase-45 repo state, named confirmation gates, and consumer re-install instructions; close `#162`.

**Expected changes:**
- `docs/ARCHITECTURE.md` (modified — replace all active `Gate 1`–`Gate 5` prose & Mermaid node labels `L419–L426`, `L468–L470`; sync `modes/sdd-assistant.yaml` & `sdd-snapshot-agent` summaries; leave historical phase notes intact)
- `docs/INSTALL.md` (modified — replace active `Gate` refs + add single DRY consumer re-install migration note with old-to-new gate mapping and paired `./install.sh` / `.\install.ps1` commands)
- `CONTRIBUTING.md` (modified — `L47–50` named gates)
- `README.md` (modified — `L119` named gates; keep `Current Version` `1.38.0` until `T45-09`)
- `AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md` (modified as affected per `specs/constitution.md` §9.3)
- `specs/plan.md` (modified — `Architecture Overview` component table reflecting Phase 45; keep Phase 45 `🔵 In Progress` until `T45-10`)
- `specs/spec-index.md` (modified — promote `SPEC-261`–`SPEC-266` from `Planned` to `Implemented`)

**Dependencies:** `T45-06`

**Implementation Steps:**
1. Update `docs/ARCHITECTURE.md` (`19` active hits incl. Mermaid diagrams; sync `modes/sdd-assistant.yaml` line count/summary & `sdd-snapshot-agent` Option A summary). Leave historical Phase 38/39 summary bullets (`L652`, `L659`) clearly marked as historical or untouched.
2. Update `docs/INSTALL.md` (`6` active table/rule hits) and add one concise **Upgrading to Named Confirmation Gates (`v1.39.0`)** section containing the old-to-new mapping table (`Gate 1`→`GATE-COMMIT`, `Gate 5`→`GATE-PUSH`, `Gate 2`→`GATE-PR`, `Gate 3`→`GATE-MERGE`, `Gate 4`→`GATE-RELEASE`) and OS-aware re-install commands (`./install.sh` / `./install.sh --workspace <path>` on macOS/Linux; `.\install.ps1` / `.\install.ps1 -Workspace <path>` on Windows PowerShell).
3. Update `CONTRIBUTING.md`, `README.md` (`L119`, preserving `Current Version` `1.38.0` until `T45-09`), and all affected scoped `AGENTS.md` files (`AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md`).
4. Update `specs/plan.md` (`Architecture Overview`) and promote `SPEC-261`–`SPEC-266` to `Implemented` in `specs/spec-index.md` (dated via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`).
5. Once verified, committed, and pushed, close **`#162`** citing every resolving commit SHA (`T45-02`, `T45-03`, `T45-04`, `T45-05`, `T45-06`, `T45-07`) and removing `in-progress`.

**Validation:**
```bash
test "$(grep -cE '^\| SPEC-26[1-6] .*Implemented' specs/spec-index.md)" -eq 6
! grep -rniE '\bgates?[[:space:]]*[1-5]\b' rules/ modes/ agent_personas/ skills/ CONTRIBUTING.md README.md AGENTS.md rules/AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md scripts/AGENTS.md specs/AGENTS.md
./scripts/ci-lint.sh
# Expected: exit 0 on all checks
```

**Gate:** `V45-07`

**Task record:** 2026-12-31 — Synchronized `12` governance/docs files (`docs/ARCHITECTURE.md` `688L`, `docs/INSTALL.md` `666L` incl. `Upgrading to Named Confirmation Gates (v1.39.0)` mapping table + paired install commands, `CONTRIBUTING.md` `142L`, `README.md` `223L` keeping `Current Version` `1.38.0`, all `6` scoped `AGENTS.md` files, `specs/plan.md` `Architecture Overview` keeping Phase 45 `🔵 In Progress`, and `specs/spec-index.md` promoting `SPEC-261`–`SPEC-266` `6/6 Implemented` + `v6.19`). Validated `6/6`, `0` active `\bgates?[[:space:]]*[1-5]\b` hits (only `docs/INSTALL.md:441-445` migration table and `docs/ARCHITECTURE.md:652,659` historical Phase 38/39 bullets remain), and `ci-lint.sh` (`227/227`) exit `0`. `#162` closes on push (`f99a971`, `7860c32`, `0400205`, `9129c93`, `82956ae`, + `T45-07` SHA).

---

### T45-08 — Full CI Suite, `6/6` Issue Lifecycle, Named-Gate, Portability & Frozen-History Audits

- [x] **Complete**

**Objective:** Execute the entire CI validation suite and verify `6/6` GitHub issue closures (`#157`–`#162`), zero stale numbered gates across active runtime/docs, DRYness, post-install portability, OS-awareness, line limits, and frozen-history immutability.

**Expected changes:**
- None (read-only audit; fix any finding in its owning task before marking complete)

**Dependencies:** `T45-07`

**Implementation Steps:**
1. Run full CI suite:
   `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Run GitHub issue lifecycle audit confirming all `6/6` issues (`#157`–`#162`) are `CLOSED`, cite resolving commit SHA(s), and carry `0` `in-progress` / `status:in-progress` labels:
   `gh issue list --state all --search "157 158 159 160 161 162" --json number,state,labels`.
3. Run OS-aware zero-stale-gate audit across active runtime/docs (verify `0` matches outside historical bullets in `docs/ARCHITECTURE.md` and the single migration mapping section in `docs/INSTALL.md`):
   - Bash: `grep -rniE '\bgates?[[:space:]]*[1-5]\b' rules/ modes/ agent_personas/ skills/ CONTRIBUTING.md README.md AGENTS.md rules/AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md scripts/AGENTS.md specs/AGENTS.md`
   - PowerShell: `Get-ChildItem -Recurse -Path rules,modes,agent_personas,skills,CONTRIBUTING.md,README.md,AGENTS.md -File | Select-String -Pattern '\bgates?\s*[1-5]\b'`
4. Verify line limits (`specs/phases/phase-45/{plan,tasks}.md <= 1,000L`; all `23/23` `skills/*/SKILL.md <= 500L`) and frozen-history immutability (`git diff --name-status 61ce4e3 -- specs/phases/ ':!specs/phases/phase-45' ':!specs/phases/README.md'` returns empty; historical `CHANGELOG.md` and prior `specs/decisions.md` entries unmodified).

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
wc -l specs/phases/phase-45/plan.md specs/phases/phase-45/tasks.md
git diff --name-status 61ce4e3 -- specs/phases/ ':!specs/phases/phase-45' ':!specs/phases/README.md'
# Expected: all CI exit 0, both phase-45 specs <= 1000L, frozen diff empty, 6/6 issues CLOSED
```

**Gate:** `V45-08`

**Task record:** 2026-12-31 — Full CI exit `0` (`ci-lint.sh` Passes 1–5: `23/23` skills, `29/29` phase specs, `95` rules, `227/227` portable files = `42` + `185`; `ci-validate.sh` `23/23`; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`; `ci-test.sh all`: `37/37` evals, `21/21` gh, `24/24` commit, `14/14` branches, `76/76` install/uninstall, `21/21` `validate_agent.py`, `21` `.sh` + `py_compile`; `pwsh` skipped locally). GitHub audit: `6/6` issues (`#157`–`#162`) `CLOSED` citing resolving SHAs, `0` `in-progress` / active status labels. Zero-stale-gate audit: `0` hits across runtime/`AGENTS.md`/`README.md`/`CONTRIBUTING.md` (`docs/` strictly `INSTALL.md:441-445` migration table and `ARCHITECTURE.md:652,659` historical bullets). Line limits/hygiene/frozen-history clean: `phase-45/plan.md` `135L`, `tasks.md` `499L`, `validation.md` `85L`, `modes/sdd-assistant.yaml` `897L`, `rules/sdd-rules.md` `155L`, max `SKILL.md` `431L`, empty frozen diff vs `61ce4e3`, `0` real local user paths. (`V45-08` / `EC-45-D2` close with risk mitigation in `T45-09`.)

---

## Workstream E — Release `v1.39.0` & Freeze-in-Place Closeout

### T45-09 — Pre-Tag Gates `V45-01`–`V45-08`, Risk Mitigation & Release Preparation (`v1.39.0`)

- [x] **Complete**

**Objective:** Record `V45-01`–`V45-08` `✅ PASS`, mitigate `RSK-P45-01`–`RSK-P45-05`, bump `VERSION` → `1.39.0`, sync all `23` `SKILL.md` files, update `README.md`, `CHANGELOG.md` (with the DRY old-to-new gate mapping & consumer re-install callout), and `release-notes/RELEASE_NOTES.md`, and pass `./scripts/release.sh --dry-run 1.39.0`.

**Expected changes:**
- `specs/phases/phase-45/validation.md` (modified — mark `V45-01`–`V45-08` `✅ PASS` with dated evidence)
- `specs/risk-register.md` (modified — transition `RSK-P45-01`–`RSK-P45-05` → `🟢 Mitigated` and `V-RSK-P45-01..05` → `✅ PASS`)
- `VERSION` (`1.38.0` → `1.39.0`), `skills/*/SKILL.md` (`23` files → `"1.39.0"`), `README.md` (`Current Version` → `1.39.0`), `CHANGELOG.md` (`## [v1.39.0] - <YYYY-MM-DD>`), `release-notes/RELEASE_NOTES.md`

**Dependencies:** `T45-08`

**Implementation Steps:**
1. Obtain current date via `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`).
2. Record `V45-01`–`V45-08` `✅ PASS` with cited/re-run evidence in `specs/phases/phase-45/validation.md`, and mark `RSK-P45-01`–`RSK-P45-05` `🟢 Mitigated` (`0` open `🔴` risks) in `specs/risk-register.md`.
3. Update `VERSION` to `1.39.0`, run `./scripts/sync-skill-versions.sh` (`23/23` skills → `"1.39.0"`), and update `README.md` `Current Version` to `1.39.0`.
4. Draft `release-notes/RELEASE_NOTES.md` and prepend `## [v1.39.0] - <YYYY-MM-DD>` in `CHANGELOG.md` (sole writer `release-prepare`; include the DRY old-to-new gate mapping and consumer re-install callout for `./install.sh` / `.\install.ps1`).
5. Validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`, `./scripts/release.sh --dry-run 1.39.0`, and full CI.

**Validation:**
```bash
test "$(cat VERSION)" = "1.39.0"
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c | grep -q '23 .*1.39.0'
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
./scripts/release.sh --dry-run 1.39.0
test "$(grep -c '^| RSK-.*🔴 Open' specs/risk-register.md)" -eq 0
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
# Expected: exit 0 on all checks
```

**Gate:** `V45-08`, `V45-09`, `V45-10`

**Task record:** 2026-12-31 — Recorded `V45-01`–`V45-08` `✅ PASS` with Evidence Section in `specs/phases/phase-45/validation.md` (`8/11`: `8/8` pre-tag, `0/3` release); transitioned `RSK-P45-01`–`RSK-P45-05` to `🟢 Mitigated` and `V-RSK-P45-01..05` to `✅ PASS` (`0` open `🔴` risks) in `specs/risk-register.md`; bumped `VERSION` and `README.md` `Current Version` to `1.39.0` and synced `23/23` `skills/*/SKILL.md` to `"1.39.0"`; wrote `release-notes/RELEASE_NOTES.md` (`17L`, with DRY gate mapping & Bash/PowerShell re-install callout), validated via `validate-changelog.sh`, and prepended `## [v1.39.0] - 2026-12-31` into `CHANGELOG.md` via `cleanup.sh` (historical entries untouched). Full CI (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `VERSION`/23-skill checks, and frozen-history diff exit `0`; `release.sh --dry-run 1.39.0` executed on clean tree post-commit.

---

### T45-10 — Publish `v1.39.0` & Freeze Phase 45 in Place (`chore/phase-45-closeout`)

- [x] **Complete**

**Objective:** Merge the release PR (CI green), publish annotated tag `v1.39.0` & GitHub Release behind confirmation gates (`GATE-RELEASE` + `GATE-PUSH`), run post-publish QA, close `V45-09`–`V45-11`, freeze `specs/phases/phase-45/` in place, and write 7-section `specs/phases/phase-45/notes.md` via `chore/phase-45-closeout`.

**Expected changes:**
- `specs/phases/phase-45/{plan,tasks,validation}.md` (modified — `Status: 🔒 Frozen` in place; `V45-09`–`V45-11` `✅ PASS`; `EC-45-*` `[x]`)
- `specs/phases/phase-45/notes.md` (created — 7-section retrospective)
- `specs/plan.md` (modified — Phase 45 row `✅ Complete` with PR link)
- `specs/phases/README.md` (modified — Phase 45 history row + Frozen Snapshot entry)
- `specs/decisions.md` (modified — `DEC-P45-05` closeout checkboxes)

**Dependencies:** `T45-09`

**Implementation Steps:**
1. Open and merge the Phase 45 / `v1.39.0` release PR into `main` after all GitHub Actions checks pass (confirming `GATE-PR` / `GATE-MERGE` + conditional `GATE-PUSH` on `rebase`).
2. Switch to updated `main`, run final pre-tag preflight, obtain `GATE-RELEASE` (`C-18`) + `GATE-PUSH` (`C-19`) approval, publish annotated tag `v1.39.0` & GitHub Release, and run post-publish QA (`release-qa-reviewer`).
3. Cut `chore/phase-45-closeout` from updated `main`, obtain date via `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`), close `V45-09`–`V45-11`, freeze `specs/phases/phase-45/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-45/notes.md`, update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P45-05`, clean up ephemeral `release-notes/RELEASE_NOTES.md` if applicable, and land `chore/phase-45-closeout`.

**Validation:**
```bash
git tag -l v1.39.0 | grep -q '^v1.39.0$'
gh release view v1.39.0 >/dev/null
test -s specs/phases/phase-45/notes.md
test "$(grep -c 'Status:.*🔒 Frozen' specs/phases/phase-45/plan.md specs/phases/phase-45/tasks.md specs/phases/phase-45/validation.md | grep -c ':1$')" -eq 3
test "$(grep -c '✅ PAS[S]' specs/phases/phase-45/validation.md)" -ge 11
./scripts/ci-lint.sh
# Expected: exit 0 on all checks
```

**Gate:** `V45-09`, `V45-10`, `V45-11`

**Task record:** 2026-12-31 — PR `#164` (`https://github.com/jflopez08/sdd-assistant-agent/pull/164`) passed all 3 GitHub Actions checks on first run (`Agent Persona Lint/lint`: PASS `15s`, `Skill Eval/Validate changed skill directories`: PASS `1m20s`, `Skill Lint/lint`: PASS `1m36s`) and rebase-merged onto `main` (`f7425a0`..`e1bfde9`); published annotated tag `v1.39.0` (`63222a1` → `e1bfde9`) & GitHub Release (`https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.39.0`, `publishedAt: "2027-01-01T01:56:43Z"`); post-publish QA passed (remote tag reachable, GitHub Release visible, `CHANGELOG.md` head `## [v1.39.0] - 2026-12-31`, `install.sh:0`, `install.ps1:0`, `6/6` issues `#157`–`#162` `CLOSED` citing resolving SHAs, `0` lingering `in-progress` labels); closed `V45-09`–`V45-11` `✅ PASS` (`11/11`), froze Phase 45 in place (`EC-45-E3` `[x]`), created 7-section `specs/phases/phase-45/notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P45-05` via `chore/phase-45-closeout`.
