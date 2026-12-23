# SDD Populate Tasks — Quick Reference

One-page condensed reference for the decomposition algorithm and output format rules.
Full details: [`sdd-populate-tasks/SKILL.md`](../SKILL.md)

---

## Contents

- [Input Structure (what to read from `plan.md`)](#input-structure-what-to-read-from-planmd)
- [Decomposition Algorithm](#decomposition-algorithm)
- [Output Format Checklist](#output-format-checklist)

---

## Input Structure (what to read from `plan.md`)

| Section | Heading pattern | Required? |
|---------|----------------|-----------|
| Objectives | `### Objectives` | Warn if absent |
| Deliverables | `### Deliverables` (grouped by `#### Workstream X` if present) | Yes |
| Non-Goals | `### Non-Goals for Phase N` | No |
| Dependencies | `### Dependencies` | No |
| Exit Criteria | `### Exit Criteria` | Warn if absent |

Read from `## Phase N —` down to (but not including) the next `## Phase` heading.

---

## Decomposition Algorithm

### Task ID Assignment

- Format: `T<phase>-XX` (e.g. `T9-01`)
- Sequential across all workstreams in the phase — IDs are **not** reset per workstream
- Start at `01` and increment by 1

### Deliverable → Task Mapping Rules

| Deliverable shape | Tasks to generate |
|-------------------|-------------------|
| Single file or artifact | 1 task |
| Multiple files in the same directory | 1 task covering all files |
| Multiple files across different directories / systems | 1 task per distinct system boundary |
| Compound deliverable (`X and Y`) with ordering dependency | 2 tasks |

Prefer fewer, larger tasks. Target ~30–90 min of focused work per task.

### Workstream Grouping

- Workstreams in the plan → `## Workstream X — Name` sections in `tasks.md`
- No workstreams in the plan → single `## Tasks` section

### Exit Criteria → Validation Block Mapping

| Exit criterion type | How to encode |
|--------------------|---------------|
| Shell-checkable (file exists, line count, CI script) | Concrete `bash` command |
| Subjective (review approved, design sign-off) | `# Manual: <criterion description>` |

Identify which task each exit criterion governs and add the check there.

### Dependency Chain Inference

| Situation | Rule |
|-----------|------|
| Task B consumes a file produced by Task A | `Dependencies: T<N>-XX (produces <file>)` |
| Same-workstream natural ordering (B1 → B2 → B3) | Chain each task to its predecessor |
| Cross-workstream dependency stated in plan | Allowed; reference plan's Dependencies block |
| No inferred or stated dependency | `Dependencies: None` |

---

## Output Format Checklist

### `tasks.md` File Header

```markdown
# Current Tasks — <Project Name>

**Phase:** <N> — <Phase Title>
**Version:** <prior> → <target>
**Target Release:** `<target version>`
**Status:** 🔵 Active

---

> **Lifecycle notice** …
```

### Task Index Table (required)

```markdown
| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T<N>-01 | <title> | A | [ ] |
```

- One row per task
- Status: `[ ]` pending, `[x]` complete

### Individual Task Block (exact template)

```markdown
### T<N>-XX — <Task Title>

**Objective:** <One sentence; starts with a verb; names the artifact and its purpose.>

**Expected changes:**
- `<path/to/file>` (new file)
- `<path/to/file>` (modified)

**Dependencies:** <None | T<N>-YY (reason)>

**Implementation Steps:**
1. <Concrete imperative step.>
2. <Step 2.>

**Validation:**
```bash
<command>
# Expected: <what success looks like>
```

**Gate:** <One sentence binary pass/fail criterion.>
```

### Field Constraints

| Field | Rule |
|-------|------|
| Objective | 1 sentence, verb-first |
| Expected changes | Every file the task creates or modifies, annotated `(new file)` or `(modified)` |
| Dependencies | Task IDs only; parenthetical reason if non-obvious |
| Implementation Steps | 2–8 steps, imperative, ordered |
| Validation | At least 1 runnable `bash` command |
| Gate | Mirrors the corresponding Exit Criterion; binary |

---

## Common Edge Cases

| Situation | Handling |
|-----------|---------|
| Phase section missing from `plan.md` | Stop; do not hallucinate tasks |
| Deliverable list is empty | Warn; offer skeleton from Objectives alone |
| Exit Criteria absent | Generate validation from deliverable descriptions; note the gap |
| `tasks.md` already exists for this phase | Warn before overwriting; default to showing a diff |
| Deliverable text is ambiguous | Ask one clarifying question before generating that task |
| 1:N exit-criteria mapping (one criterion spans multiple tasks) | Split the check into the task whose output it validates most directly; reference the others |
| Deferred task carried from prior phase | Keep the original task ID; do not renumber; add a `> **Deferred from Phase N-1**` note |
| Skill activation required (constitution §7.5) | Include `use_skill("<skill-name>")` as an explicit step |
