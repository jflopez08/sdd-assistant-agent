# Phase Plan Format — `sdd-plan`

Canonical structure for `specs/phases/phase-<NN>/plan.md`, aligned with the bundled
[`templates/phase-plan.md.template`](../templates/phase-plan.md.template) format and permanent
freeze-in-place lifecycle (`D-24`).

---

## Contents

- [Permanent Path and Freeze-in-Place Lifecycle](#permanent-path-and-freeze-in-place-lifecycle)
- [Header Metadata and Lifecycle Notice](#header-metadata-and-lifecycle-notice)
- [Required Phase Sections](#required-phase-sections)
- [Exit Criteria Naming Convention](#exit-criteria-naming-convention)
- [Carry-Forward Conventions](#carry-forward-conventions)
- [Root Roadmap vs Phase Plan Boundary](#root-roadmap-vs-phase-plan-boundary)

---

## Permanent Path and Freeze-in-Place Lifecycle

Phase detail plans are created **directly at their permanent path** from day one:

```text
specs/phases/phase-<NN>/plan.md
```

- `<NN>` is a zero-padded two-digit phase number (e.g. `phase-01`, `phase-09`, `phase-32`).
- Phase plans are **never moved, renamed, or copied** at phase rotation.
- On creation, set `**Status:** 🔵 Active`.
- At phase close (`sdd-rotate-phase`), transition `**Status:** 🔵 Active` →
  `**Status:** 🔒 Frozen` **in place**.
- Root `specs/plan.md` keeps only the living Roadmap Overview row (linking to
  `phases/phase-<NN>/plan.md`), Phase Dependencies, Architecture Overview, Cross-Phase
  Decisions, and cross-phase Known Risks. Never trim or duplicate full phase details at root.

---

## Header Metadata and Lifecycle Notice

Every `specs/phases/phase-<NN>/plan.md` starts with a title, metadata block, and lifecycle
notice:

```markdown
# Phase <NN> Plan — <Short Descriptive Title> (<vX.Y.Z>)

**Project:** `<project-name>`
**Phase:** <NN> — <Full Phase Title>
**Status:** 🔵 Active
**Target Release:** Git tag `vX.Y.Z` (`<prev>` → `<next>`, MINOR|PATCH|MAJOR)
**Planned On:** <YYYY-MM-DD>
**Baseline:** `VERSION` `<prev>`; planning baseline commit `<full-sha>` (`<short-sha>`); prior frozen phase `specs/phases/phase-<NN-1>/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-<NN>/plan.md`. It is never moved on phase rotation — at Phase <NN> close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).
```

**Allowed `Status` values:**

| Value | Meaning |
|-------|---------|
| `🔵 Active` | Phase is currently being planned or executed |
| `🔒 Frozen` | Phase is closed; file is immutable (default post-rotation state) |

Run `date +%Y-%m-%d` for `Planned On` and `git rev-parse HEAD` / `--short HEAD` for
`Baseline`. Never fabricate dates or commit SHAs.

---

## Required Phase Sections

All eight sections below must appear in `specs/phases/phase-<NN>/plan.md` (matching
[`../templates/phase-plan.md.template`](../templates/phase-plan.md.template)):

### 1. Objectives (`### Objectives`)

Numbered goals (`1. **Goal 1 — <Title>:** ...`) stated in **outcome-oriented** terms — what
capability is added or problem is closed, not a raw list of filenames.

### 2. Deliverables Table (`### Deliverables`)

Concise table mapping every tangible artifact to its workstream, task ID, and work type:

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| `<artifact or change>` | `A` | `T<N>-01` | `governance` \| `authoring` \| `refactor` \| `validation` \| `release` |

Every file created or modified during the phase should be traceable to a row here.

### 3. Workstreams (`### Workstreams`)

One `#### Workstream <Letter> — <Name> (\`T<N>-XX\`–\`T<N>-YY\`)` subsection per workstream
summarizing scope, key invariants, boundaries, and major deliverables in scannable bullets.
Keep descriptions dense to stay comfortably under the 1,000-line ceiling. When multiple phases
run concurrently on separate branches, list the **owned files/directories** per workstream to
enforce disjoint ownership and prevent merge conflicts.

### 4. Non-Goals (`### Non-Goals for Phase <NN>`)

Explicit exclusions preventing scope creep, including:
- Protection of frozen historical phases (`phase-01`..`phase-<NN-1>`).
- Read-only reference directories or untouched sibling systems.
- Deferred capabilities (citing target follow-up phase if known).

### 5. Specs and Phase-Notes Update Tracker (`### Specs and Phase-Notes Update Tracker`)

Table listing every SDD or repository doc modified during the phase:

| Document | Phase `<NN>` Update | Task | Note |
|----------|---------------------|------|------|
| `specs/phases/phase-<NN>/plan.md` | `🔵 Active` → `🔒 Frozen` in place | planning, `T<N>-XX` | `wc -l <= 1000` |

### 6. Dependencies (`### Dependencies`)

Three categories:
1. Predecessor phase completion and released version tag (`v<prev>`), plus any **shared
   prerequisites** extracted onto the base branch before concurrent phase branches diverge.
2. Inter-workstream ordering constraints, parallel opportunities, and (for concurrent phases)
   **disjoint file/module ownership** boundaries plus deferred shared-root-file edits
   (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`,
   `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`).
3. Required governance tools/conventions (e.g. `date +%Y-%m-%d`, CI scripts, venv rules).

### 7. Exit Criteria (`### Exit Criteria`)

Objective, verifiable Markdown checkboxes using the `EC-<NN>-*` scheme (see below).

### 8. Maintainer Decisions Resolved (Planning) (`### Maintainer Decisions Resolved (Planning)`)

Table locking planning-time choices (`D1`, `D2`, ...) resolved with the user prior to task
decomposition (may include optional inline `[DEC-P<NN>-<XX>](../../decisions.md)` or
`[requirements.md](../../requirements.md)` links):

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| `D1` | `<topic>` | `<confirmed decision>` |

---

## Exit Criteria Naming Convention

Use deterministic `EC-<NN>-<WS><idx>` identifiers so `sdd-validation` and `sdd-status` can
trace every criterion cleanly to tasks (`T<N>-*`) and validation gates (`V<NN>-*`):

```markdown
- [ ] **EC-33-A1:** All governance decisions `DEC-P33-*` recorded in `specs/decisions.md`.
- [ ] **EC-33-B1:** New CLI flag passes unit tests and `scripts/ci-test.sh all` exits 0.
```

- `<NN>` — zero-padded two-digit phase number.
- `<WS>` — workstream letter (`A`, `B`, `C`, ...).
- `<idx>` — ascending integer within the workstream (`1`, `2`, `3`, ...).
- Every criterion must be objectively pass/fail verifiable (command exit 0, file exists,
  line count `<= 1000`, tag published). Avoid vague wording like "looks clean".
- Optionally append a `(#<N>)` issue annotation on `EC-<NN>-*` lines (e.g.
  `- [ ] **EC-<NN>-B1:** <Criterion> (#<N>).`) and include inline traceability links such as
  `[DEC-P<NN>-<XX>](../../decisions.md)` or `[requirements.md](../../requirements.md)`.
- Do not renumber existing `EC-<NN>-*` IDs once tasks or validation gates reference them.

---

## Carry-Forward Conventions

When Plan-Next-Phase carries incomplete tasks, non-passing gates, or deferred non-goals from
Phase `<N>` into Phase `<NN>`:

1. **Deliverables table:** Note the origin in the deliverable description:
   `| <artifact> (carried from Phase <N>, T<N>-XX) | A | T<NN>-01 | authoring |`
2. **Dependencies:** Call out the unresolved prerequisite:
   `- Phase <N>: T<N>-XX carried forward — must complete in Phase <NN>.`
3. **Exit Criteria:** Add an equivalent `EC-<NN>-*` item referencing the carried gate:
   `- [ ] **EC-<NN>-A1:** Equivalent of gate V<N>-XX passes for carried deliverable.`
4. **Deferred/dropped work:** If an item from Phase `<N>` is intentionally dropped rather
   than carried forward, record that decision in **Maintainer Decisions Resolved** and note
   it in `specs/phases/phase-<N>/notes.md`.

---

## Root Roadmap vs Phase Plan Boundary

| Content | Root `specs/plan.md` | `specs/phases/phase-<NN>/plan.md` |
|---------|----------------------|-----------------------------------|
| Roadmap Overview table | Yes (one row per phase + link) | No |
| Phase Dependencies (cross-phase) | Yes | Current phase only |
| Architecture Overview | Yes | No (delta only if needed) |
| Cross-Phase Decisions & Known Risks | Yes (summary + links) | Planning decisions (`D1`..) only |
| Objectives, Deliverables table, Workstreams | No | Yes |
| Non-Goals, Specs Update Tracker, `EC-<NN>-*` | No | Yes |
| Hard `wc -l <= 1000` ceiling (non-frozen phases, `D-24`) | Recommended | **Mandatory** |
