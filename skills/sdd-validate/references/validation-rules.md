# Validation Rules — `sdd-validate`

Normative listing of all structural validation rules applied by the `sdd-validate` skill.
Each rule is mapped to the corresponding section of `specs/constitution.md` that mandates it.

Rules are grouped by document. The rule-ID scheme is `VR-<DOC>-<NN>` where `<DOC>` is a
three- or four-letter document abbreviation and `<NN>` is a zero-padded sequence number.

---

## Contents

- [Document Abbreviations](#document-abbreviations)
- [`specs/requirements.md`](#specsrequirementsmd)
- [`specs/plan.md`](#specsplanmd)
- [`specs/tasks.md`](#specstasksmd)
- [`specs/validation.md`](#specsvalidationmd)
- [`specs/constitution.md`](#specsconstitutionmd)
- [Rule Severity Legend](#rule-severity-legend)
- [How Rules Are Applied](#how-rules-are-applied)
- [Companion Skills](#companion-skills)

---

## Document Abbreviations

| Abbreviation | Document |
|--------------|----------|
| `REQ` | `specs/requirements.md` |
| `PLAN` | `specs/plan.md` |
| `TASKS` | `specs/tasks.md` |
| `VAL` | `specs/validation.md` |
| `CONST` | `specs/constitution.md` |

---

## `specs/requirements.md`

| Rule ID | Check | Description | `constitution.md` Section |
|---------|-------|-------------|--------------------------|
| VR-REQ-01 | Required section present | `## Problem Statement` (or equivalent h1 with body text) must exist | §1 — Document Structure Standards |
| VR-REQ-02 | Required section present | `## Goals` or `## Functional Goals` section must exist | §1 — Document Structure Standards |
| VR-REQ-03 | Required section present | `## Users`, `## Personas`, or `## Primary Users` section must exist | §1 — Document Structure Standards |
| VR-REQ-04 | File present | `specs/requirements.md` must exist; absence blocks all downstream documents | §2 — Core Document Policy |
| VR-REQ-05 | Placement policy | `requirements.md` must not appear outside `specs/` (e.g., at project root or in `docs/`) | §2 — Core Document Policy |

### Advisory Checks (VR-REQ-A*)

| Rule ID | Check | Description |
|---------|-------|-------------|
| VR-REQ-A01 | Recommended section | `## Non-Goals` present — clarifies scope boundaries |
| VR-REQ-A02 | Recommended section | `## Success Criteria` or `## Acceptance Criteria` present — measurable outcomes defined |

---

## `specs/plan.md`

| Rule ID | Check | Description | `constitution.md` Section |
|---------|-------|-------------|--------------------------|
| VR-PLAN-01 | Required section present | A roadmap overview table (Markdown table with a `Phase` column) must exist | §1 — Document Structure Standards |
| VR-PLAN-02 | Required section present | At least one `## Phase N` or `## Phase N —` heading must exist | §1 — Document Structure Standards |
| VR-PLAN-03 | Required section present | `## Architecture Overview` or equivalent architecture section must exist | §1 — Document Structure Standards |
| VR-PLAN-04 | File present | `specs/plan.md` must exist | §2 — Core Document Policy |
| VR-PLAN-05 | Placement policy | `plan.md` must not appear outside `specs/` | §2 — Core Document Policy |
| VR-PLAN-06 | Rotation policy | Current phase in the roadmap table must be marked with a status indicator (e.g., `🔲 Planned`, `🟡 In Progress`, `✅ Done`) | §5 — Phase Rotation Policy |

### Advisory Checks (VR-PLAN-A*)

| Rule ID | Check | Description |
|---------|-------|-------------|
| VR-PLAN-A01 | Recommended content | Phase sections include dependency notes or exit criteria |
| VR-PLAN-A02 | Recommended content | Each phase lists non-goals or scope constraints |

---

## `specs/tasks.md`

| Rule ID | Check | Description | `constitution.md` Section |
|---------|-------|-------------|--------------------------|
| VR-TASKS-01 | Required section present | A task index table (Markdown table containing task IDs matching `T\d+-\d+`) must exist | §1 — Document Structure Standards |
| VR-TASKS-02 | Required section present | At least one task block with a `### T` heading (e.g., `### T22-01`) must exist | §1 — Document Structure Standards |
| VR-TASKS-03 | Required field present | Each task block must include a `**Task ID:**` or `**ID:**` field | §3 — Task Block Schema |
| VR-TASKS-04 | Required field present | Each task block must include a `**Goal:**`, `**Objective:**`, or `**Files:**` field | §3 — Task Block Schema |
| VR-TASKS-05 | Required field present | Each task block must include a `**Verification:**` or `**Validation:**` field | §3 — Task Block Schema |
| VR-TASKS-06 | Required field present | Each task block must include a `**Dependencies:**` field (value may be `None`) | §3 — Task Block Schema |
| VR-TASKS-07 | File present | `specs/tasks.md` must exist | §2 — Core Document Policy |
| VR-TASKS-08 | Placement policy | `tasks.md` must not appear outside `specs/` | §2 — Core Document Policy |
| VR-TASKS-09 | Status completeness | Task index table must include a `Status` column; each row must have a `[ ]` or `[x]` checkbox | §3 — Task Block Schema |
| VR-TASKS-10 | Exit-criteria check | If all tasks in the index show `[x]`, the phase is considered complete; the overall `**Status:**` header field must be updated accordingly | §5 — Phase Rotation Policy |

### Advisory Checks (VR-TASKS-A*)

| Rule ID | Check | Description |
|---------|-------|-------------|
| VR-TASKS-A01 | Recommended content | Task index table includes `Workstream` and `Deps` columns for traceability |
| VR-TASKS-A02 | Recommended content | Each task block contains estimated effort or story points |

---

## `specs/validation.md`

| Rule ID | Check | Description | `constitution.md` Section |
|---------|-------|-------------|--------------------------|
| VR-VAL-01 | Required section present | At least one `## Gate`, `### Gate`, or a gates table must exist | §1 — Document Structure Standards |
| VR-VAL-02 | Required field present | Each gate row must include a status indicator (`[x]`, `[ ]`, `✅`, or `❌`) | §4 — Validation Gate Schema |
| VR-VAL-03 | Required field present | Each gate row must be linked to a task ID (e.g., `T22-01`) | §4 — Validation Gate Schema |
| VR-VAL-04 | Required field present | Each gate row must include an evidence command or description | §4 — Validation Gate Schema |
| VR-VAL-05 | File present | `specs/validation.md` must exist | §2 — Core Document Policy |
| VR-VAL-06 | Placement policy | `validation.md` must not appear outside `specs/` | §2 — Core Document Policy |
| VR-VAL-07 | Exit-criteria check | All required gates (`Required: ✅ Yes`) must show `[x]` before phase rotation is allowed | §5 — Phase Rotation Policy |
| VR-VAL-08 | Rotation policy | Document must reference current phase in heading or `**Phase:**` field | §5 — Phase Rotation Policy |

### Advisory Checks (VR-VAL-A*)

| Rule ID | Check | Description |
|---------|-------|-------------|
| VR-VAL-A01 | Recommended section | `## Optional Gates` section is present if conditional tasks exist |
| VR-VAL-A02 | Recommended section | `## Merge Readiness Checklist` is present to summarise final gate state |

---

## `specs/constitution.md`

| Rule ID | Check | Description | `constitution.md` Section |
|---------|-------|-------------|--------------------------|
| VR-CONST-01 | Required section present | `## 1` or a section containing "Coding Standards" must exist | §1 — Coding Standards |
| VR-CONST-02 | Required section present | `## 2` or a section containing "Architecture" must exist | §2 — Architecture Rules |
| VR-CONST-03 | Required section present | `## 7` or a section containing "Agent Rules" must exist | §7 — Agent Rules |
| VR-CONST-04 | Required section present | `## 8` or a section containing "Versioning" must exist | §8 — Versioning |
| VR-CONST-05 | File present | `specs/constitution.md` must exist; it is the root authority for all other checks | §2 — Core Document Policy |
| VR-CONST-06 | Placement policy | `constitution.md` must not appear outside `specs/` | §2 — Core Document Policy |
| VR-CONST-07 | Required table present | A forbidden-patterns table (§1.1) or equivalent list must be present | §1 — Coding Standards |
| VR-CONST-08 | Required table present | A required fields table for skill frontmatter must be present | §1 — Coding Standards |

### Advisory Checks (VR-CONST-A*)

| Rule ID | Check | Description |
|---------|-------|-------------|
| VR-CONST-A01 | Recommended section | `## 6` or a "Pull Request Gates" section is present |
| VR-CONST-A02 | Recommended content | Phase Rotation Policy section (§5) describes snapshot requirements |

---

## Rule Severity Legend

| Symbol | Meaning |
|--------|---------|
| ❌ Required | Absence is reported as `FAIL`; blocks phase rotation |
| ⚠️ Advisory | Absence is reported as `WARN`; does not block rotation |

Rules without an `A` suffix in their ID are **required** (❌).
Rules with an `A` suffix are **advisory** (⚠️).

---

## How Rules Are Applied

1. **File-presence rules** (`VR-*-04`, `VR-*-05`, `VR-CONST-05`, `VR-CONST-06`) are checked first.
   If a file is absent, all subsequent rules for that document are skipped and reported as N/A.

2. **Placement-policy rules** (`VR-*-05`, `VR-*-06`) scan filenames outside `specs/`
   (project root and `docs/`) and report a `PLACEMENT VIOLATION` if found.

3. **Section-presence rules** use case-insensitive substring matching on Markdown headings.
   The match patterns are defined in [`quick-reference.md`](quick-reference.md).

4. **Exit-criteria checks** (`VR-TASKS-10`, `VR-VAL-07`) apply only when preparing for phase
   rotation; they are informational during normal development.

5. **Rotation-policy rules** (`VR-PLAN-06`, `VR-TASKS-10`, `VR-VAL-07`, `VR-VAL-08`) mirror
   the gates enforced by the `sdd-rotate-phase` skill.

---

## Companion Skills

- [`sdd-validate`](../SKILL.md) — consumes these rules during Steps 3–7 of the validation workflow.
- [`sdd-rotate-phase`](../../sdd-rotate-phase/SKILL.md) — enforces exit-criteria rules at phase close.
- [`quick-reference.md`](quick-reference.md) — per-document section checklists (section match patterns).
