# SDD Status Report Template — `sdd-status`

> **Upstream source:** Aligned with [`sdd-status/references/status-commit-guide.md`](../references/status-commit-guide.md).

---

## Purpose

The status report template provides a standard in-chat summary emitted by `sdd-status` before executing a status commit or push. It presents an auditable snapshot of modified files, updated task states, CHANGELOG entry details, validation results, and proposed Git actions, making pending actions and blockers explicit to the user.

---

## Template

```markdown
# 📊 SDD Status Report — Phase <PHASE-ID>

**Date/Time:** <YYYY-MM-DD HH:MM:SS or timestamp>  
**Branch:** `<branch-name>`  
**Phase:** Phase <PHASE-ID> (<phase-version>)  
**Overall Status:** <🟢 IN PROGRESS | 🟡 BLOCKED | 🔵 READY TO COMMIT | 🏁 PHASE COMPLETE>

---

## 1. Files Changed

<!-- List all files modified, created, or staged for this status update. Categorise cleanly. -->

### SDD Specifications & Tracking
- `specs/tasks.md` — <status/update summary>
- `specs/plan.md` — <status/update summary>
- `specs/validation.md` — <status/update summary>
- `CHANGELOG.md` — <status/update summary>

### Deliverables & Artifacts
- `<path/to/modified-or-created-file-1>` — <summary of changes>
- `<path/to/modified-or-created-file-2>` — <summary of changes>

---

## 2. Task States Updated

<!-- Table showing tasks touched or updated during this status run. -->

| Task ID | Description | Workstream | Previous State | New State | Notes / Artifacts |
|---------|-------------|------------|----------------|-----------|-------------------|
| `T<PHASE>-<NN>` | `<Task description>` | `<Workstream>` | `[ ]` / `[-]` | `[x]` / `[-]` | `<Key deliverable or link>` |
| `T<PHASE>-<NN>` | `<Task description>` | `<Workstream>` | `[ ]` | `[-]` | `<In-progress step>` |

**Task Progress:** `<N>` completed / `<TOTAL>` total in Phase `<PHASE-ID>` (`<PERCENT>%`)

---

## 3. CHANGELOG.md Status

- **Entry Type:** `<Added | Changed | Fixed | In Progress | None (checkpoint)>`
- **Section Target:** `## [Unreleased]` / `## [<phase-version>]`
- **Entry Summary:**
  > `<exact line or bullet added to CHANGELOG.md>`

---

## 4. Validation Results

<!-- Summary of local checks, script outputs, or task verification commands executed. -->

| Check / Command | Scope / Target | Status | Details |
|-----------------|----------------|--------|---------|
| `<verification command 1>` | `<target file or rule>` | ✅ PASS | `<output summary or assertion details>` |
| `<verification command 2>` | `<target file or rule>` | ✅ PASS | `<output summary or assertion details>` |
| `scripts/ci-validate.sh` | Full SDD Suite | ✅ PASS / ⚠️ WARN | `<exit code and summary>` |

**Validation Verdict:** `<✅ All checks passed | ⚠️ Passed with warnings | ❌ Validation failed>`

---

## 5. Blockers & Risks

<!-- Explicitly document any unresolved blockers, missing dependencies, or decisions needed. -->

- **Blockers:** `<None — ready to proceed | Description of blocking issue>`
- **Dependencies Pending:** `<None | List pending predecessor tasks or external inputs>`
- **Decisions Required:** `<None | Reference relevant DEC-NNN or architectural question>`

---

## 6. Proposed Git Actions

<!-- Detail the planned staging, commit message, and push/defer decision. -->

### Staged Files
```bash
git add <file-1> <file-2> ...
```

### Proposed Commit Message
```text
<type>(<scope>): <imperative subject ≤ 72 chars>

<optional body describing SDD updates and rationale>

Refs <TASK-ID>
Phase <PHASE-ID>
```

### Push Action
- **Action:** `<Push immediately to origin/<branch> | Defer push (local checkpoint)>`
- **Reason:** `<Task completed and verified | Checkpoint commit during active session>`

---

## 7. Next Actions

1. `<Immediate next step — e.g. Execute git commit and push>`
2. `<Subsequent step — e.g. Start next task T<PHASE>-<NN>>`
```

---

## Annotated Example

```markdown
# 📊 SDD Status Report — Phase 23

**Date/Time:** 2026-09-16 14:30:00  
**Branch:** `feature/t23-10`  
**Phase:** Phase 23 (v1.18.5)  
**Overall Status:** 🔵 READY TO COMMIT

---

## 1. Files Changed

### SDD Specifications & Tracking
- `specs/tasks.md` — marked T23-10 as complete `[x]`
- `specs/validation.md` — updated verification status for T23-10 to `[x]`
- `CHANGELOG.md` — added entry under `[Unreleased]` for `status-report.md` template

### Deliverables & Artifacts
- `sdd-status/templates/status-report.md` — created in-chat status reporting template

---

## 2. Task States Updated

| Task ID | Description | Workstream | Previous State | New State | Notes / Artifacts |
|---------|-------------|------------|----------------|-----------|-------------------|
| `T23-10` | Create `sdd-status/templates/status-report.md` | D (Templates) | `[ ]` | `[x]` | `sdd-status/templates/status-report.md` |

**Task Progress:** 7 completed / 19 total in Phase 23 (36.8%)

---

## 3. CHANGELOG.md Status

- **Entry Type:** `Added`
- **Section Target:** `## [Unreleased]`
- **Entry Summary:**
  > - `sdd-status/templates/status-report.md` — structured in-chat status report template (T23-10)

---

## 4. Validation Results

| Check / Command | Scope / Target | Status | Details |
|-----------------|----------------|--------|---------|
| `test -f sdd-status/templates/status-report.md` | Template File Existence | ✅ PASS | File exists |
| `grep -q "Files Changed" sdd-status/templates/status-report.md` | Required Sections Check | ✅ PASS | All required sections present |
| `./scripts/ci-validate.sh` | SDD Suite Validation | ✅ PASS | 0 errors |

**Validation Verdict:** ✅ All checks passed

---

## 5. Blockers & Risks

- **Blockers:** None — ready to proceed.
- **Dependencies Pending:** None for T23-11.
- **Decisions Required:** None.

---

## 6. Proposed Git Actions

### Staged Files
```bash
git add sdd-status/templates/status-report.md specs/tasks.md specs/validation.md CHANGELOG.md
```

### Proposed Commit Message
```text
docs(templates): create sdd-status status-report template

Add structured in-chat status report template for sdd-status containing
sections for changed files, task state updates, changelog additions,
validation results, blockers, and proposed commit/push actions.

Refs T23-10
Phase 23
```

### Push Action
- **Action:** Push immediately to `origin/feature/t23-10`
- **Reason:** Task T23-10 is complete and all verification checks have passed.

---

## 7. Next Actions

1. Commit and push changes for T23-10 to `feature/t23-10`.
2. Open PR for T23-10 and proceed to T23-11 (`sdd-status/evals/train.json`).
```

---

## Summary of Required Sections

Every status report generated using this template must include:

1. **Header & Metadata** — timestamp, active branch, phase identifier, and overall progress state.
2. **Files Changed** — categorized breakdown of SDD documents and task deliverables.
3. **Task States Updated** — tabular diff of previous vs new task states with completion percentage.
4. **CHANGELOG.md Status** — explicit notation of entry type and line added to changelog.
5. **Validation Results** — test commands run, targets, individual statuses, and overall verdict.
6. **Blockers & Risks** — explicit blockers, pending dependencies, and open decisions.
7. **Proposed Git Actions** — staged files, formatted commit message (with trailers), and push/defer decision with rationale.
8. **Next Actions** — immediate and upcoming steps.
