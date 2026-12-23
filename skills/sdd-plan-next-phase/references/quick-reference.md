# Quick Reference — `sdd-plan-next-phase`

Checklists and templates used during the SDD Plan Next Phase workflow.

---

## Contents

- [Pre-Planning Checklist](#pre-planning-checklist)
- [Canonical Phase Section Template](#canonical-phase-section-template)
- [Five Required Subsections](#five-required-subsections)
- [Carry-Forward Reference Format](#carry-forward-reference-format)
- [Naming Guidelines](#naming-guidelines)
- [Workstream Grouping Rules](#workstream-grouping-rules)
- [Insertion Point in specs/plan.md](#insertion-point-in-specsplanmd)
- [Step Summary](#step-summary)

---

## Pre-Planning Checklist

Before drafting the Phase N+1 section, confirm all of the following:

| # | Check | Tool |
|---|-------|------|
| 1 | Current phase number identified from `specs/plan.md` | `read_file` |
| 2 | Incomplete tasks counted from `specs/tasks.md` | `read_file` |
| 3 | Gate status read from `specs/validation.md` | `read_file` |
| 4 | Open requirements identified from `specs/requirements.md` | `read_file` |
| 5 | Phase notes read from `specs/phases/phase-N/notes.md` (if present) | `read_file` |
| 6 | Carry-forward list presented and confirmed by user | Ask |

---

## Canonical Phase Section Template

```markdown
## Phase N+1 — <Short Title>

**Target Release:** `vX.Y.0`

### Objectives

1. <Primary objective — one sentence, starts with a verb>
2. <Secondary objective>

### Deliverables

#### Workstream A — <Title>

- `<path/to/file>` — <one-line description>

### Non-Goals for Phase N+1

- <Out-of-scope item>

### Dependencies

- Phase N complete (vX.Y-1.0 released, all exit criteria met).

### Exit Criteria

- [ ] <Verifiable criterion>
```

---

## Five Required Subsections

All five must be present before writing to `specs/plan.md`:

| Subsection | Heading Pattern | Block Complete? |
|-----------|----------------|----------------|
| Objectives | `### Objectives` | ☐ |
| Deliverables | `### Deliverables` | ☐ |
| Non-Goals | `### Non-Goals for Phase N+1` | ☐ |
| Dependencies | `### Dependencies` | ☐ |
| Exit Criteria | `### Exit Criteria` | ☐ |

---

## Carry-Forward Reference Format

When an incomplete task or requirement is carried into Phase N+1, reference it explicitly:

**In Deliverables:**
```markdown
- `<artifact>` — carried from Phase N (T<N>-XX)
```

**In Dependencies:**
```markdown
- Phase N: T<N>-XX must be resolved or formally deferred before this phase starts.
```

**In Exit Criteria:**
```markdown
- [ ] Equivalent of Gate V<N>-XX passes for Phase N+1 deliverables.
```

---

## Naming Guidelines

| Element | Convention | Example |
|---------|-----------|---------|
| Phase title | Dominant theme, ≤ 8 words, title case | "Eval Infrastructure & Skill Quality Validation" |
| Target release | Increment minor version | `v1.5.0` after `v1.4.0` |
| Workstream labels | Action noun, ≤ 4 words | "New Skills", "Subagent Enhancement" |
| Exit criteria | Start with verifiable verb | "All three skill eval sets exist…" |

---

## Workstream Grouping Rules

| Deliverable count | Structure |
|-------------------|-----------|
| 1–2 | Flat list under `### Deliverables` |
| 3–6 | 1–2 workstreams (`#### Workstream A`, `#### Workstream B`) |
| 7+ | 3+ workstreams grouped by theme or timeline |

---

## Insertion Point in specs/plan.md

1. Find the last `## Phase N` section.
2. Scroll to the end of that section's content (last non-blank line before EOF or `---`).
3. Insert the new `## Phase N+1` block after one blank line.
4. Do **not** insert before existing phase sections — always append at the end.

---

## Step Summary

| Step | Action | Output |
|------|--------|--------|
| 1 | Determine current phase number | Phase N identified |
| 2 | Read task completion state | X / Y tasks done |
| 3 | Read open requirements | Unaddressed items listed |
| 4 | Identify carry-forwards | Confirmed list |
| 5 | Draft Phase N+1 section | Full section in code block |
| 6 | Present for user review | Accept / Edit / Abort |
| 7 | Write to specs/plan.md | Confirmed insertion |
