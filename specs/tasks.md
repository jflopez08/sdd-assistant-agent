# Current Tasks — SDD Workflow Skills

**Phase:** 31 — Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills

**Version:** v1.24.0 → v1.25.0

**Target Release:** `v1.25.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 31 close, this file will be snapshotted to
> `specs/phases/phase-31/tasks.md` before root rotation.
>
> **Phase 30 tasks** are archived in [`specs/phases/phase-30/tasks.md`](phases/phase-30/tasks.md).

---

## Phase 31 — Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills

### Overview

Phase 31 decouples all 20 skills in `skills/` from subagent delegation and companion-skill boilerplate so that no skill references subagents, delegates to agent personas, or makes `spawn_subagent` calls — aligning with official IBM Bob Skills and Custom Agents documentation. It removes `metadata.uses_subagents`, `## Companion Skills and Agent Personas`, `## Subagent Delegation`, the bold mandatory subagent-offload row in `## ⚠️ Mandatory Rules`, all 14 `skills/*/references/subagent-guide.md` files, all 20 `skills/*/references/companion-skills.md` files, and their `templates/skills/` counterparts; adapts `scripts/validate-skill.sh`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/ci-test.sh`, and `.github/workflows/skill-lint.yml` while retiring `scripts/ci-validate-openers.sh`; refreshes `specs/`, `modes/sdd-workflower.yaml`, `README.md`, `docs/ARCHITECTURE.md`, and scoped `AGENTS.md` files; and cuts release `v1.25.0`.

**Workstreams:**
- **A**: Update `templates/skills/` (Remove Subagent & Companion Boilerplate) — 2 tasks
- **B**: Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files) — 5 tasks
- **C**: Adapt `scripts/` & `.github/workflows/` Validation Gates — 2 tasks
- **D**: Adapt `specs/`, Governance, Mode & Documentation — 2 tasks
- **E**: Pull Request, Release Rotation & `v1.25.0` Tag — 1 task

### Task Index

Tasks are ordered strictly to align with the alphabetical workstream order defined in the Phase 31 specification of `specs/plan.md` while preserving topological dependency ordering (no prerequisite appears after a dependent task).

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T31-01 | Delete obsolete template reference files and update all 4 `SKILL*.md` templates and `.doc.md` guides in `templates/skills/` | A | — | [x] |
| T31-02 | Update supporting template files (`skill-quality-checklist.md*`, `README.md`, `references/troubleshooting.md*`, `references/cross-skill-map.md*`) in `templates/skills/` | A | T31-01 | [x] |
| T31-03 | Resolve Phase 31 skill-contract decisions (`DEC-NEEDED-P31-01`–`03`) and record ADRs in `specs/decisions.md` | B | T31-02 | [x] |
| T31-04 | Delete all 14 `subagent-guide.md` and 20 `companion-skills.md` files under `skills/` and update `skills/skill-creator/` | B | T31-02, T31-03 | [x] |
| T31-05 | Clean the 6 SDD lifecycle skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`) | B | T31-04 | [x] |
| T31-06 | Clean the 7 QA, release, and verification skills (`go-qa`, `python-qa`, `rust-qa`, `quick-commit`, `release-prepare`, `release-publish`, `task-verify`) | B | T31-04 | [x] |
| T31-07 | Clean the 6 remaining skills (`github-cli`, `git-workflows`, `subagent-creator`, `task-commit`, `task-implement`, `task-merge`) | B | T31-03, T31-04 | [x] |
| T31-08 | Update `scripts/validate-skill.sh` to enforce the subagent-free skill contract and retire `scripts/ci-validate-openers.sh` | C | T31-03 | [x] |
| T31-09 | Update `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh` and run full local validation | C | T31-05, T31-06, T31-07, T31-08 | [x] |
| T31-10 | Update `specs/constitution.md`, `modes/sdd-workflower.yaml`, and scoped `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`) | D | T31-03, T31-08 | [x] |
| T31-11 | Refresh `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` for post-Phase-31 state | D | T31-09, T31-10 | [x] |
| T31-12 | Snapshot Phase 31, bump `VERSION` to `1.25.0`, update changelog/release notes, open/verify/merge PR, and tag `v1.25.0` | E | T31-09, T31-11 | [x] |

---

## Detailed Task Specifications

### Workstream A — Update `templates/skills/` (Remove Subagent & Companion Boilerplate)

---

#### T31-01 — Delete obsolete template reference files and update all 4 `SKILL*.md` templates and `.doc.md` guides in `templates/skills/`

- **Task ID:** `T31-01`
- **Workstream:** A (Update `templates/skills/` (Remove Subagent & Companion Boilerplate))
- **Dependencies:** None
- **Files:** `templates/skills/references/subagent-guide.md` (deleted), `templates/skills/references/subagent-guide.md.doc.md` (deleted), `templates/skills/references/companion-skills.md` (deleted), `templates/skills/references/companion-skills.md.doc.md` (deleted), `templates/skills/SKILL.md` (modified), `templates/skills/SKILL.md.doc.md` (modified), `templates/skills/SKILL.core.md` (modified), `templates/skills/SKILL.core.md.doc.md` (modified), `templates/skills/SKILL.specialized.md` (modified), `templates/skills/SKILL.specialized.md.doc.md` (modified), `templates/skills/SKILL.minimal.md` (modified), `templates/skills/SKILL.minimal.md.doc.md` (modified)
- **Goal:** Remove subagent-guide and companion-skills reference templates and strip `metadata.uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, and `spawn_subagent` boilerplate from all 4 `SKILL*.md` templates and their `.doc.md` guides.

**Steps:**
1. Delete the 4 obsolete reference template files via `git rm`:
   - `templates/skills/references/subagent-guide.md`
   - `templates/skills/references/subagent-guide.md.doc.md`
   - `templates/skills/references/companion-skills.md`
   - `templates/skills/references/companion-skills.md.doc.md`
2. Update `templates/skills/SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, and their `.doc.md` counterparts to remove `metadata.uses_subagents` from frontmatter and keep allowed optional fields (`argument-hint`, `user-invocable`, `disable-model-invocation`) strictly after `example_prompts`.
3. Remove the conditional bold subagent-delegation row from `## ⚠️ Mandatory Rules` in all 4 templates (retaining Row 1 `ask_followup_question`).
4. Remove the conditional `## Subagent Delegation` section, all `spawn_subagent` examples, the `## Companion Skills and Agent Personas` section, and all links to `references/subagent-guide.md` and `references/companion-skills.md` across all 8 files.

**Verification:**
```bash
test ! -e templates/skills/references/subagent-guide.md && \
  test ! -e templates/skills/references/subagent-guide.md.doc.md && \
  test ! -e templates/skills/references/companion-skills.md && \
  test ! -e templates/skills/references/companion-skills.md.doc.md && echo "DELETED OK"
grep -rn "uses_subagents\|subagent-guide\|companion-skills\|Companion Skills and Agent Personas\|Subagent Delegation\|spawn_subagent" \
  templates/skills/SKILL*.md
# Expected: DELETED OK and no output from grep
```

**Gate:** All 4 obsolete template reference files are deleted and all 4 `SKILL*.md` templates plus `.doc.md` guides contain zero subagent-delegation or companion-skills boilerplate.

---

#### T31-02 — Update supporting template files (`skill-quality-checklist.md*`, `README.md`, `references/troubleshooting.md*`, `references/cross-skill-map.md*`) in `templates/skills/`

- **Task ID:** `T31-02`
- **Workstream:** A (Update `templates/skills/` (Remove Subagent & Companion Boilerplate))
- **Dependencies:** T31-01
- **Files:** `templates/skills/skill-quality-checklist.md` (modified), `templates/skills/skill-quality-checklist.md.doc.md` (modified), `templates/skills/README.md` (modified), `templates/skills/references/troubleshooting.md` (modified), `templates/skills/references/troubleshooting.md.doc.md` (modified), `templates/skills/references/cross-skill-map.md` (modified), `templates/skills/references/cross-skill-map.md.doc.md` (modified)
- **Goal:** Align all remaining `templates/skills/` checklists, inventory tables, and reference templates with the Phase 31 subagent-free skill contract.

**Steps:**
1. Update `templates/skills/skill-quality-checklist.md` and `skill-quality-checklist.md.doc.md`: replace Section 5 (`uses_subagents` Consistency) with a subagent-free compliance check (no `uses_subagents`, no `spawn_subagent`, no `subagent-guide.md` / `companion-skills.md`), and update Sections 4 and 9 accordingly.
2. Update `templates/skills/README.md` to remove `references/subagent-guide.md` and `references/companion-skills.md` rows from inventory tables and prose.
3. Update `templates/skills/references/troubleshooting.md` (+ `.doc.md`) and `templates/skills/references/cross-skill-map.md` (+ `.doc.md`) to remove links and rules referencing `subagent-guide.md`, `companion-skills.md`, `uses_subagents`, and `spawn_subagent`.
4. Run a repo-wide grep over `templates/skills/` to confirm zero remaining references.

**Verification:**
```bash
test ! -e templates/skills/references/subagent-guide.md && \
  test ! -e templates/skills/references/companion-skills.md && echo "FILES OK"
grep -rn "uses_subagents\|subagent-guide\|companion-skills\|Companion Skills and Agent Personas\|Subagent Delegation\|spawn_subagent" templates/skills/
# Expected: FILES OK and no output from grep
```

**Gate:** All remaining files under `templates/skills/` contain zero references to `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, or `spawn_subagent`.

---

### Workstream B — Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files)

---

#### T31-03 — Resolve Phase 31 skill-contract decisions (`DEC-NEEDED-P31-01`–`03`) and record ADRs in `specs/decisions.md`

- **Task ID:** `T31-03`
- **Workstream:** B (Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files))
- **Dependencies:** T31-02
- **Files:** `specs/decisions.md` (modified — append `DEC-P31-01`, `DEC-P31-02`, `DEC-P31-03`, `DEC-P31-04`)
- **Goal:** Record durable ADRs in `specs/decisions.md` superseding `DEC-P29-01` / `DEC-P29-02` subagent-delegation rules and resolving `DEC-NEEDED-P31-01`, `DEC-NEEDED-P31-02`, and `DEC-NEEDED-P31-03` before editing skills, validators, and mode configuration.

**Steps:**
1. Record **DEC-P31-01 (Subagent-Free Skill Architecture)**: supersede `DEC-P29-01` / `DEC-P29-02` subagent-delegation and Phase 27–28 `subagent-guide.md` / `companion-skills.md` conventions, citing official IBM Bob Skills and Custom Agents documentation (`ASSUMPTION-P31-01` and `ASSUMPTION-P31-02`).
2. Resolve **DEC-NEEDED-P31-01 → DEC-P31-02 (`scripts/ci-validate-openers.sh` retirement)**: confirm deleting `scripts/ci-validate-openers.sh` and removing its steps from `.github/workflows/skill-lint.yml` and `scripts/AGENTS.md` (recommended default).
3. Resolve **DEC-NEEDED-P31-02 → DEC-P31-03 (`spawn_subagent` token in `skills/subagent-creator/`)**: confirm keeping Bob's tool-catalogue details (including `spawn_subagent`) exclusively in `skills/subagent-creator/references/tooling-and-evals.md` so the `spawn_subagent` prohibition in `scripts/validate-skill.sh` applies uniformly across all 20 `SKILL.md` files with zero exemptions (recommended default, per `ASSUMPTION-P31-03`).
4. Resolve **DEC-NEEDED-P31-03 → DEC-P31-04 (`modes/sdd-workflower.yaml` delegation wording)**: confirm removing the `uses_subagents` inspection clause from `modes/sdd-workflower.yaml` (line 64) while preserving mode-level awareness of `agent_personas/` (recommended default).

**Verification:**
```bash
test "$(grep -c 'DEC-P31-0[1-4]' specs/decisions.md)" -ge 4 && echo "ADRS OK"
# Expected: ADRS OK
```

**Gate:** All Phase 31 ADRs (`DEC-P31-01` through `DEC-P31-04`) are recorded in `specs/decisions.md`, locking the contract for Workstreams B, C, and D.

---

#### T31-04 — Delete all 14 `subagent-guide.md` and 20 `companion-skills.md` files under `skills/` and update `skills/skill-creator/`

- **Task ID:** `T31-04`
- **Workstream:** B (Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files))
- **Dependencies:** T31-02, T31-03
- **Files:** `skills/*/references/subagent-guide.md` (14 deleted), `skills/*/references/companion-skills.md` (20 deleted), `skills/skill-creator/SKILL.md` (modified), `skills/skill-creator/README.md` (modified), `skills/skill-creator/references/*.md` (modified), `skills/skill-creator/evals/*.json` (modified, if applicable)
- **Goal:** Delete all 34 obsolete reference files across `skills/` and update `skills/skill-creator/` first so authoring guidance matches the subagent-free contract before editing the remaining 19 skills.

**Steps:**
1. Delete all 14 `skills/*/references/subagent-guide.md` files (`git-workflows`, `go-qa`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-verify`) via `git rm`.
2. Delete all 20 `skills/*/references/companion-skills.md` files across all 20 skills via `git rm`.
3. Update `skills/skill-creator/SKILL.md` (using the `specs/constitution.md` §7.5 loop-prevention exception):
   - Remove `uses_subagents: false` from frontmatter.
   - Remove `## Companion Skills and Agent Personas` and links to `references/companion-skills.md`.
   - Update authoring instructions so `skill-creator` no longer directs authors to add `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, or `references/companion-skills.md`.
   - Keep `skills/skill-creator/SKILL.md` ≤ 500 lines.
4. Clean dangling references in `skills/skill-creator/README.md`, `skills/skill-creator/references/*.md`, and `skills/skill-creator/evals/` (validating JSON syntax if eval files are modified).

**Verification:**
```bash
test -z "$(find skills/ -name 'subagent-guide.md' -o -name 'companion-skills.md')" && echo "34 FILES DELETED OK"
test "$(wc -l < skills/skill-creator/SKILL.md)" -le 500 && echo "LINE BUDGET OK"
grep -rn "uses_subagents\|Companion Skills and Agent Personas\|Subagent Delegation\|subagent-guide\|companion-skills\|spawn_subagent" skills/skill-creator/SKILL.md skills/skill-creator/README.md
# Expected: 34 FILES DELETED OK, LINE BUDGET OK, and no output from grep
```

**Gate:** Zero `subagent-guide.md` or `companion-skills.md` files exist anywhere under `skills/`, and `skills/skill-creator/` reflects the Phase 31 subagent-free skill contract within ≤ 500 lines.

---

#### T31-05 — Clean the 6 SDD lifecycle skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`)

- **Task ID:** `T31-05`
- **Workstream:** B (Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files))
- **Dependencies:** T31-04
- **Files:** `skills/sdd-docs/{SKILL.md,README.md,references/*.md}` (modified), `skills/sdd-plan-next-phase/{SKILL.md,README.md,references/*.md}` (modified), `skills/sdd-populate-tasks/{SKILL.md,README.md,references/*.md}` (modified), `skills/sdd-rotate-phase/{SKILL.md,README.md,references/*.md}` (modified), `skills/sdd-status/{SKILL.md,README.md,references/*.md}` (modified), `skills/sdd-validate/{SKILL.md,README.md,references/*.md}` (modified)
- **Goal:** Remove all subagent delegation, `uses_subagents`, companion sections, and broken links from the 6 SDD lifecycle skills while keeping every workflow step self-contained inline and every `SKILL.md` ≤ 500 lines.

**Steps:**
1. Activate `skill-creator` via `use_skill("skill-creator")` (per `specs/constitution.md` §7.5).
2. For each of the 6 SDD skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`):
   - Remove `uses_subagents: true` from `SKILL.md` frontmatter.
   - Remove the bold mandatory subagent-offload row from `## ⚠️ Mandatory Rules` (retaining `ask_followup_question`).
   - Remove `## Subagent Delegation`, `## Companion Skills and Agent Personas`, any `> **Subagent tip:**` callouts, Operating Assumptions lines about `spawn_subagent` delegation, and all `spawn_subagent` / persona-delegation instructions in workflow steps.
   - Ensure every workflow step (e.g., snapshotting in `sdd-rotate-phase`, progress analysis in `sdd-status`, pre-commit checks) executes cleanly inline in the active context without referencing subagents (mitigating `R-30`).
   - Remove all links to `references/subagent-guide.md` and `references/companion-skills.md` from `SKILL.md`, `README.md`, and remaining `references/*.md`.
3. Verify line budgets (`≤ 500` lines) and zero remaining subagent/companion tokens across all 6 skill directories.

**Verification:**
```bash
for s in sdd-docs sdd-plan-next-phase sdd-populate-tasks sdd-rotate-phase sdd-status sdd-validate; do
  test "$(wc -l < "skills/$s/SKILL.md")" -le 500 || { echo "OVER 500: $s"; exit 1; }
done && echo "LINE BUDGETS OK"
grep -rn "uses_subagents\|Companion Skills and Agent Personas\|Subagent Delegation\|subagent-guide\|companion-skills\|spawn_subagent\|YOU MUST ALWAYS OFFLOAD AND DELEGATE" \
  skills/sdd-docs/ skills/sdd-plan-next-phase/ skills/sdd-populate-tasks/ skills/sdd-rotate-phase/ skills/sdd-status/ skills/sdd-validate/
# Expected: LINE BUDGETS OK and no output from grep (inspect evals/ separately if historical fixtures exist)
```

**Gate:** All 6 SDD lifecycle skills are self-contained inline, ≤ 500 lines, and free of `uses_subagents`, `spawn_subagent`, `subagent-guide.md`, `companion-skills.md`, `## Subagent Delegation`, and `## Companion Skills and Agent Personas`.

---

#### T31-06 — Clean the 7 QA, release, and verification skills (`go-qa`, `python-qa`, `rust-qa`, `quick-commit`, `release-prepare`, `release-publish`, `task-verify`)

- **Task ID:** `T31-06`
- **Workstream:** B (Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files))
- **Dependencies:** T31-04
- **Files:** `skills/go-qa/{SKILL.md,README.md,references/*.md}` (modified), `skills/python-qa/{SKILL.md,README.md,references/*.md}` (modified), `skills/rust-qa/{SKILL.md,README.md,references/*.md}` (modified), `skills/quick-commit/{SKILL.md,README.md,references/*.md}` (modified), `skills/release-prepare/{SKILL.md,README.md,references/*.md}` (modified), `skills/release-publish/{SKILL.md,README.md,references/*.md}` (modified), `skills/task-verify/{SKILL.md,README.md,references/*.md}` (modified)
- **Goal:** Remove all subagent delegation, `uses_subagents`, companion sections, and broken links from the 7 QA, release, and verification skills while preserving complete inline execution instructions and keeping every `SKILL.md` ≤ 500 lines.

**Steps:**
1. Activate `skill-creator` via `use_skill("skill-creator")` (per `specs/constitution.md` §7.5).
2. For each of the 7 skills (`go-qa`, `python-qa`, `rust-qa`, `quick-commit`, `release-prepare`, `release-publish`, `task-verify`):
   - Remove `uses_subagents: true` from `SKILL.md` frontmatter.
   - Remove the bold mandatory subagent-offload row from `## ⚠️ Mandatory Rules` (retaining `ask_followup_question`).
   - Remove `## Subagent Delegation`, `## Companion Skills and Agent Personas`, any `> **Subagent tip:**` callouts, Operating Assumptions lines about `spawn_subagent` delegation, and all `spawn_subagent` / persona-delegation instructions in workflow steps.
   - Ensure every QA, preflight, verification, and commit step executes cleanly inline in the active context without referencing subagents or agent personas (mitigating `R-30`).
   - Remove all links to `references/subagent-guide.md` and `references/companion-skills.md` from `SKILL.md`, `README.md`, and remaining `references/*.md`.
3. Verify line budgets (`≤ 500` lines) and zero remaining subagent/companion tokens across all 7 skill directories.

**Verification:**
```bash
for s in go-qa python-qa rust-qa quick-commit release-prepare release-publish task-verify; do
  test "$(wc -l < "skills/$s/SKILL.md")" -le 500 || { echo "OVER 500: $s"; exit 1; }
done && echo "LINE BUDGETS OK"
grep -rn "uses_subagents\|Companion Skills and Agent Personas\|Subagent Delegation\|subagent-guide\|companion-skills\|spawn_subagent\|YOU MUST ALWAYS OFFLOAD AND DELEGATE" \
  skills/go-qa/ skills/python-qa/ skills/rust-qa/ skills/quick-commit/ skills/release-prepare/ skills/release-publish/ skills/task-verify/
# Expected: LINE BUDGETS OK and no output from grep (inspect evals/ separately if historical fixtures exist)
```

**Gate:** All 7 QA, release, and verification skills are self-contained inline, ≤ 500 lines, and free of `uses_subagents`, `spawn_subagent`, `subagent-guide.md`, `companion-skills.md`, `## Subagent Delegation`, and `## Companion Skills and Agent Personas`.

---

#### T31-07 — Clean the 6 remaining skills (`github-cli`, `git-workflows`, `subagent-creator`, `task-commit`, `task-implement`, `task-merge`)

- **Task ID:** `T31-07`
- **Workstream:** B (Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files))
- **Dependencies:** T31-03, T31-04
- **Files:** `skills/github-cli/{SKILL.md,README.md,references/*.md}` (modified), `skills/git-workflows/{SKILL.md,README.md,references/*.md}` (modified), `skills/subagent-creator/{SKILL.md,README.md,references/*.md}` (modified), `skills/task-commit/{SKILL.md,README.md,references/*.md}` (modified), `skills/task-implement/{SKILL.md,README.md,references/*.md}` (modified), `skills/task-merge/{SKILL.md,README.md,references/*.md}` (modified)
- **Goal:** Remove `uses_subagents: false`, `## Companion Skills and Agent Personas`, and all dangling `subagent-guide.md` / `companion-skills.md` links from the 6 remaining skills, keeping `skills/subagent-creator/SKILL.md` compliant with `DEC-P31-03` (`R-32`).

**Steps:**
1. Activate `skill-creator` via `use_skill("skill-creator")` (per `specs/constitution.md` §7.5).
2. For each of the 6 skills (`github-cli`, `git-workflows`, `subagent-creator`, `task-commit`, `task-implement`, `task-merge`):
   - Remove `uses_subagents: false` from `SKILL.md` frontmatter.
   - Remove `## Companion Skills and Agent Personas` and all links to `references/subagent-guide.md` and `references/companion-skills.md` from `SKILL.md`, `README.md`, and remaining `references/*.md`.
   - For `skills/subagent-creator/SKILL.md`, ensure Bob's `spawn_subagent` tool-catalogue listing lives exclusively in `references/tooling-and-evals.md` per `DEC-P31-03` / `ASSUMPTION-P31-03` so `SKILL.md` passes the zero-exemption `spawn_subagent` check (`R-32`).
   - Confirm no `spawn_subagent` delegation instructions exist in any of the 6 skills.
3. Verify line budgets (`≤ 500` lines) and run the repo-wide grep across all 20 `skills/*/SKILL.md` files.

**Verification:**
```bash
for s in skills/*/; do
  test "$(wc -l < "${s}SKILL.md")" -le 500 || { echo "OVER 500: $s"; exit 1; }
done && echo "ALL 20 LINE BUDGETS OK"
grep -rn "uses_subagents\|Companion Skills and Agent Personas\|Subagent Delegation\|subagent-guide\|companion-skills\|spawn_subagent\|YOU MUST ALWAYS OFFLOAD AND DELEGATE" \
  skills/*/SKILL.md skills/*/README.md
# Expected: ALL 20 LINE BUDGETS OK and no output from grep
```

**Gate:** All 20 `skills/*/SKILL.md` and `skills/*/README.md` files pass the ≤ 500-line cap with zero occurrences of `uses_subagents`, `## Companion Skills and Agent Personas`, `## Subagent Delegation`, `subagent-guide`, `companion-skills`, `spawn_subagent`, or `YOU MUST ALWAYS OFFLOAD AND DELEGATE`.

---

### Workstream C — Adapt `scripts/` & `.github/workflows/` Validation Gates

---

#### T31-08 — Update `scripts/validate-skill.sh` to enforce the subagent-free skill contract and retire `scripts/ci-validate-openers.sh`

- **Task ID:** `T31-08`
- **Workstream:** C (Adapt `scripts/` & `.github/workflows/` Validation Gates)
- **Dependencies:** T31-03
- **Files:** `scripts/validate-skill.sh` (modified), `scripts/ci-validate-openers.sh` (deleted)
- **Goal:** Replace the legacy `uses_subagents` / `subagent-guide.md` / `## Subagent Delegation` checks in `scripts/validate-skill.sh` with explicit forbid checks enforcing the Phase 31 subagent-free contract, and delete `scripts/ci-validate-openers.sh` per `DEC-P31-02`.

**Steps:**
1. Update `scripts/validate-skill.sh` to replace old Checks 6–10 and 12 with forbid checks:
   - Fail if `metadata.uses_subagents` is present in frontmatter.
   - Fail if `references/subagent-guide.md` or `references/companion-skills.md` exists in the skill directory.
   - Fail if `## Subagent Delegation`, `## Companion Skills and Agent Personas`, or `YOU MUST ALWAYS OFFLOAD AND DELEGATE` appears in the `SKILL.md` body.
   - Fail if `spawn_subagent` appears in the `SKILL.md` body (uniformly across all 20 skills per `DEC-P31-03`).
2. Retain all structural checks in `scripts/validate-skill.sh` (YAML frontmatter validity, required metadata fields, allowed optional fields strictly after `example_prompts`, ≤ 500-line cap, `## ⚠️ Mandatory Rules` + `ask_followup_question`, `references/*.md` `## Contents` TOCs, `README.md` presence).
3. Delete `scripts/ci-validate-openers.sh` via `git rm` (per `DEC-P31-02`).
4. Verify bash syntax of `scripts/validate-skill.sh` (`bash -n`).

**Verification:**
```bash
bash -n scripts/validate-skill.sh && echo "SYNTAX OK"
test ! -e scripts/ci-validate-openers.sh && echo "OPENERS RETIRED OK"
# Expected: SYNTAX OK and OPENERS RETIRED OK
```

**Gate:** `scripts/validate-skill.sh` enforces all Phase 31 subagent-free forbid checks cleanly and `scripts/ci-validate-openers.sh` is removed.

---

#### T31-09 — Update `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh` and run full local validation

- **Task ID:** `T31-09`
- **Workstream:** C (Adapt `scripts/` & `.github/workflows/` Validation Gates)
- **Dependencies:** T31-05, T31-06, T31-07, T31-08
- **Files:** `.github/workflows/skill-lint.yml` (modified), `scripts/ci-lint.sh` (modified), `scripts/ci-validate.sh` (modified), `scripts/ci-test.sh` (modified)
- **Goal:** Remove `ci-validate-openers.sh` steps and legacy `uses_subagents` messages from CI scripts and workflows, confirm `agent_personas/` validation remains intact, and verify the entire local validation suite exits 0 across all 20 skills and 13 personas.

**Steps:**
1. Remove the `ci-validate-openers.sh --self-test` and `ci-validate-openers.sh` steps from `.github/workflows/skill-lint.yml`.
2. Update `scripts/ci-lint.sh` comments and Pass 2 log messages (structural + subagent-free skill checks via `validate-skill.sh` instead of `uses_subagents` checks).
3. Inspect and update `scripts/ci-validate.sh` and `scripts/ci-test.sh` so neither references `ci-validate-openers.sh` and both invoke the updated `validate-skill.sh` cleanly while keeping `scripts/ci-validate-personas.sh` intact (mitigating `R-31`).
4. Run bash syntax checks, YAML validation on `.github/workflows/skill-lint.yml`, and the full local validation suite across all 20 skills and 13 personas.

**Verification:**
```bash
bash -n scripts/ci-lint.sh scripts/ci-validate.sh scripts/ci-test.sh && echo "SYNTAX OK"
grep -rn "ci-validate-openers" scripts/ .github/workflows/
# Expected: SYNTAX OK and no output from grep
for s in skills/*/; do ./scripts/validate-skill.sh "$s"; done
./scripts/ci-lint.sh && \
  ./scripts/ci-validate.sh && \
  ./scripts/ci-validate-personas.sh && \
  ./scripts/ci-test.sh all
# Expected: all commands exit 0 across all 20 skills and 13 personas
```

**Gate:** Zero references to `ci-validate-openers.sh` remain in `scripts/` or `.github/workflows/`, `validate-skill.sh` passes 20/20, and `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, and `ci-test.sh all` all exit 0.

---

### Workstream D — Adapt `specs/`, Governance, Mode & Documentation

---

#### T31-10 — Update `specs/constitution.md`, `modes/sdd-workflower.yaml`, and scoped `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`)

- **Task ID:** `T31-10`
- **Workstream:** D (Adapt `specs/`, Governance, Mode & Documentation)
- **Dependencies:** T31-03, T31-08
- **Files:** `specs/constitution.md` (modified), `modes/sdd-workflower.yaml` (modified), `AGENTS.md` (modified), `skills/AGENTS.md` (modified), `scripts/AGENTS.md` (modified)
- **Goal:** Synchronize normative governance, mode instructions, and scoped `AGENTS.md` files with the Phase 31 subagent-free skill contract and retired `ci-validate-openers.sh` script (per `constitution.md` §9 and `R-33`).

**Steps:**
1. Update `specs/constitution.md`:
   - Remove `metadata.uses_subagents` from §1.1 frontmatter contract.
   - Replace `## Subagent Delegation`, `references/subagent-guide.md`, and `## Companion Skills and Agent Personas` requirements with the Phase 31 subagent-free skill invariant.
   - Update Check numbering and descriptions to match the updated `scripts/validate-skill.sh`.
   - Remove references to `scripts/ci-validate-openers.sh`.
2. Update `modes/sdd-workflower.yaml` (per `DEC-P31-04`): remove the clause instructing Bob to check `uses_subagents` metadata in `SKILL.md` (line 64) while preserving mode-level awareness of `agent_personas/`.
3. Update `skills/AGENTS.md` to remove `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, and `ci-validate-openers.sh` conventions, and document the subagent-free skill contract.
4. Update `scripts/AGENTS.md` (remove `ci-validate-openers.sh`, update `validate-skill.sh` description) and root `AGENTS.md` (update `scripts/validate-skill.sh` check summary if check count changed).

**Verification:**
```bash
grep -rn "uses_subagents\|ci-validate-openers\|subagent-guide\|companion-skills" \
  specs/constitution.md modes/sdd-workflower.yaml AGENTS.md skills/AGENTS.md scripts/AGENTS.md
# Expected: no active normative references (only historical/prohibition context in constitution.md if forbidding them)
```

**Gate:** `specs/constitution.md`, `modes/sdd-workflower.yaml`, `AGENTS.md`, `skills/AGENTS.md`, and `scripts/AGENTS.md` accurately reflect the Phase 31 subagent-free skill contract and updated validator checks.

---

#### T31-11 — Refresh `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` for post-Phase-31 state

- **Task ID:** `T31-11`
- **Workstream:** D (Adapt `specs/`, Governance, Mode & Documentation)
- **Dependencies:** T31-09, T31-10
- **Files:** `README.md` (modified), `docs/ARCHITECTURE.md` (modified), `specs/requirements.md` (modified), `specs/spec-index.md` (modified), `specs/risk-register.md` (modified)
- **Goal:** Refresh user-facing documentation and SDD tracking documents to reflect the simplified subagent-free skill architecture and Phase 31 completion state.

**Steps:**
1. Update `README.md` to remove `ci-validate-openers.sh`, `metadata.uses_subagents`, and skill-level `spawn_subagent` offload descriptions from the skills overview, and update version references to `1.25.0`.
2. Update `docs/ARCHITECTURE.md` to remove `ci-validate-openers.sh`, `uses_subagents`, and skill-level `spawn_subagent` offload from the repository tree and architecture narrative while clarifying that custom agents in `agent_personas/` remain independently invocable.
3. Update `specs/requirements.md` to mark Phase 31 resolved (`v1.25.0`) and update active skill requirements, flows, constraints, and Operational Status table to remove `uses_subagents`, `subagent-guide.md`, `companion-skills.md`, and skill-level `spawn_subagent` delegation.
4. Update `specs/spec-index.md` to promote Phase 31 entries (`SPEC-164`–`SPEC-168`) to `Implemented`, annotate superseded `uses_subagents` / `ci-validate-openers.sh` specs (`SPEC-143`, `SPEC-144`, `SPEC-145`, `SPEC-154`), and append the Phase 31 close entry to Version History.
5. Update `specs/risk-register.md` to close/archive `R-23` (or note superseded by Phase 31), mark `R-30`–`R-33` as `🟢 Mitigated` with verification evidence, and prepare `R-34` for `T31-12` release notes.

**Verification:**
```bash
grep -rn "ci-validate-openers\|uses_subagents" README.md docs/ARCHITECTURE.md
# Expected: no output
grep -q "SPEC-168" specs/spec-index.md && grep -q "R-34" specs/risk-register.md && echo "SPECS OK"
# Expected: SPECS OK
```

**Gate:** `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` accurately reflect the post-Phase-31 state with zero stale `ci-validate-openers.sh` or `uses_subagents` guidance.

---

### Workstream E — Pull Request, Release Rotation & `v1.25.0` Tag

---

#### T31-12 — Snapshot Phase 31, bump `VERSION` to `1.25.0`, update changelog/release notes, open/verify/merge PR, and tag `v1.25.0`

- **Task ID:** `T31-12`
- **Workstream:** E (Pull Request, Release Rotation & `v1.25.0` Tag)
- **Dependencies:** T31-09, T31-11
- **Files:** `VERSION` (modified), `skills/*/SKILL.md` (20 files synced to `1.25.0`), `CHANGELOG.md` (modified), `release-notes/RELEASE_NOTES.md` (modified), `specs/plan.md` (modified), `specs/tasks.md` (modified), `specs/validation.md` (modified), `specs/risk-register.md` (modified — mark `R-34` mitigated), `specs/phases/phase-31/{plan.md,tasks.md,validation.md,notes.md}` (new frozen snapshot files)
- **Goal:** Complete all `v1.25.0` release artifacts, run full local validation, freeze the Phase 31 snapshot, open and merge the Phase 31 PR with green CI (`skill-lint.yml` and `agent-persona-lint.yml`), and publish the `v1.25.0` Git tag and GitHub release.

**Steps:**
1. Bump `VERSION` from `1.24.0` to `1.25.0` and run `./scripts/sync-skill-versions.sh` to sync `metadata.version` across all 20 `skills/*/SKILL.md` files.
2. Update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` with Phase 31 (`v1.25.0`) entries — including an explicit upgrade note explaining that `references/subagent-guide.md` and `references/companion-skills.md` were removed and recommending `--clean` on reinstall (mitigating `R-34`). Validate via `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`.
3. Re-run the complete local validation suite (`validate-skill.sh` across all 20 skills, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`).
4. Mark all Phase 31 tasks `[x]` in `specs/tasks.md`, record all gate evidence in `specs/validation.md`, update `R-34` to `🟢 Mitigated` in `specs/risk-register.md`, update `specs/plan.md` Phase 31 status to `✅ Complete`, and create the frozen snapshot under `specs/phases/phase-31/`.
5. Push the Phase 31 branch, open a PR targeting `main`, confirm both `.github/workflows/skill-lint.yml` and `.github/workflows/agent-persona-lint.yml` pass on the PR, and merge to `main`.
6. On `main`, create and push annotated tag `v1.25.0` and confirm `.github/workflows/release.yml` publishes the GitHub release for `v1.25.0`.

**Verification:**
```bash
test "$(cat VERSION)" = "1.25.0" && echo "VERSION OK"
test -z "$(grep -L 'version: "1.25.0"' skills/*/SKILL.md)" && echo "20/20 SYNCED"
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
test -d specs/phases/phase-31 && test -z "$(grep -r -- '- \[ \]' specs/phases/phase-31/)" && echo "SNAPSHOT OK"
# Manual: verify PR CI green, PR merged to main, tag v1.25.0 pushed, and GitHub release published
```

**Gate:** `VERSION` is `1.25.0`, all 20 skills are synced, changelog and full CI pass locally and on the PR, `specs/phases/phase-31/` snapshot is committed, the PR is merged to `main`, and the `v1.25.0` GitHub release is published.
