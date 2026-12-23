# Quick Reference — `sdd-validate`

Per-document section checklists used during the SDD Validate workflow (Step 3 and Step 4).
Each table lists the required or recommended sections for that document type. The skill
checks for heading **presence** (case-insensitive substring match) — not exact wording.

---

## Contents

- [Core Document Checklists](#core-document-checklists)
- [Optional Document Checklists](#optional-document-checklists)
- [Phase Snapshot Checklist](#phase-snapshot-checklist)
- [Placement Policy — Files That Must Not Appear Outside `specs/`](#placement-policy--files-that-must-not-appear-outside-specs)
- [Severity Legend](#severity-legend)

---

## Core Document Checklists

### `specs/requirements.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Problem statement | `## Problem Statement` | ❌ Required |
| 2 | Goals section | `## Goals` or `## Functional Goals` | ❌ Required |
| 3 | Users / Personas | `## Users` or `## Personas` or `## Primary Users` | ❌ Required |

**Recommended (advisory):**
- `## Non-Goals` — clarifies scope boundaries
- `## Success Criteria` or `## Acceptance Criteria` — measurable outcomes

---

### `specs/plan.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Roadmap overview table | Markdown table with `Phase` column | ❌ Required |
| 2 | At least one phase section | `## Phase` heading | ❌ Required |
| 3 | Architecture overview | `## Architecture` or `## System` | ❌ Required |

**Recommended (advisory):**
- Phase dependency notes
- Non-goals per phase
- Exit criteria per phase

---

### `specs/tasks.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Task index table | Markdown table containing `T` + digit IDs | ❌ Required |
| 2 | At least one task block | `### T` heading (e.g. `### T1-01`) | ❌ Required |

**Recommended (advisory):**
- Each task block should contain `**Objective:**` or `**Goal:**`
- Each task block should contain `**Verification:**` or `**Validation:**`
- Each task block should contain `**Dependencies:**`

---

### `specs/validation.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Gates section or table | `## Gate` or `### Gate` or a table with gate IDs | ❌ Required |
| 2 | Status indicators | `✅` or `PASS` or `FAIL` present in document | ❌ Required |

**Recommended (advisory):**
- Phase-level exit criteria checklist
- Per-gate command or verification step

---

### `specs/constitution.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Coding standards | `## 1` or section containing "Coding Standards" | ❌ Required |
| 2 | Architecture rules | `## 2` or section containing "Architecture" | ❌ Required |
| 3 | Agent rules | `## 7` or section containing "Agent Rules" | ❌ Required |
| 4 | Versioning | `## 8` or section containing "Versioning" | ❌ Required |

**Recommended (advisory):**
- Forbidden patterns table (§1.1)
- Field rules table (§1.1)
- Pull request gates (§6)

---

## Optional Document Checklists

### `specs/decisions.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Decision register table | Markdown table with `DEC-` or `ADR-` IDs | ⚠️ Warning if absent |
| 2 | At least one decision entry | `### DEC-` or `## ADR-` heading or table row | ⚠️ Warning if absent |

---

### `specs/risk-register.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Risk table | Markdown table with risk rows | ⚠️ Warning if absent |
| 2 | Status indicators | 🔴 / 🟡 / 🟢 / ✅ or text equivalents | ⚠️ Warning if absent |

---

### `specs/spec-index.md`

| # | Required Section | Match Pattern | Severity |
|---|-----------------|---------------|----------|
| 1 | Skill or capability index | Markdown table or list of skills/capabilities | ⚠️ Warning if absent |

---

## Phase Snapshot Checklist

For each `specs/phases/phase-XX/` directory:

| File | Severity |
|------|----------|
| `plan.md` | ⚠️ Warning if absent |
| `tasks.md` | ⚠️ Warning if absent |
| `validation.md` | ⚠️ Warning if absent |
| `notes.md` | ⚠️ Warning if absent |

Phase snapshot checks are advisory (⚠️ WARN) because snapshot completeness is
enforced at rotation time (`sdd-rotate-phase`), not during ongoing validation.

---

## Placement Policy — Files That Must Not Appear Outside `specs/`

If any of the following filenames appear outside `specs/` (e.g., at project root or
inside `docs/`), report `❌ PLACEMENT VIOLATION`:

- `requirements.md`
- `plan.md`
- `tasks.md`
- `validation.md`
- `constitution.md`

---

## Severity Legend

| Symbol | Meaning |
|--------|---------|
| ❌ Required | Must be present; absence is a FAIL |
| ⚠️ Warning | Recommended; absence is a WARN (advisory, does not block rotation) |
| ✅ Pass | Section or file found; check passed |
