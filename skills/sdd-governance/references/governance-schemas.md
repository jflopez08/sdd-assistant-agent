# Governance Document Schemas & Validation Rules — `sdd-governance`

Canonical schemas, ID conventions, allowed statuses, mutability rules, and read-only validation
checks for `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.

---

## Contents

- [ID Conventions](#id-conventions)
- [Concurrent Phase Branch Deferral](#concurrent-phase-branch-deferral)
- [1. `specs/decisions.md` — Append-Only ADR Register](#1-specsdecisionsmd--append-only-adr-register)
- [2. `specs/risk-register.md` — Risk Register](#2-specsrisk-registermd--risk-register)
- [3. `specs/spec-index.md` — Specification Index](#3-specsspec-indexmd--specification-index)
- [Validation Checks](#validation-checks)
- [Cross-Reference & Phase Path Rules](#cross-reference--phase-path-rules)
- [Read-Only Audit Snippets](#read-only-audit-snippets)

---

## ID Conventions

Match the repository's existing convention when updating a file. When creating a new file, pick
one style per register and stay consistent.

| Document | Sequential style | Phase-scoped style | Example |
|----------|------------------|--------------------|---------|
| `specs/decisions.md` | `DEC-NNN` (3-digit) | `DEC-P<NN>-<XX>` | `DEC-047`, `DEC-P32-01` |
| `specs/risk-register.md` | `R-NN` or `R-NNN` | `RSK-P<NN>-<XX>` | `R-34`, `RSK-P32-04` |
| `specs/spec-index.md` | `SPEC-NNN` (3-digit) | — (always sequential) | `SPEC-169` |

Rules:
- IDs are permanent and unique within their file.
- Never reuse an ID from a superseded, closed, mitigated, or removed entry.
- Never renumber existing entries when inserting or correcting ordering.
- Both sequential and phase-scoped IDs may coexist in the same register during repo evolution
  (for example, legacy `DEC-001`–`DEC-047` followed by `DEC-P32-01`–`DEC-P32-06`), provided
  every ID remains globally unique inside the file.
- **Concurrent phase branches (mandatory):** Whenever two or more active phase branches exist
  concurrently, **use phase-scoped IDs (`DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`) exclusively** for
  new decisions and risks. Sequential `DEC-NNN`, `R-NNN`, and `SPEC-NNN` IDs risk silent
  numbering collisions when parallel branches merge.

---

## Concurrent Phase Branch Deferral

Because `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md` are shared
living files at the `specs/` root, **defer editing them on parallel phase branches until
post-merge integration** on the base branch whenever practical (for example during
`sdd-rotate-phase --stage post-merge`):

- **Deferred shared root living files:** `CHANGELOG.md`, `specs/plan.md`,
  `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`,
  `specs/spec-index.md`, and `VERSION`.
- **Safe on concurrent phase branches:** Record phase-scoped decision/risk drafts inside the
  phase's own `specs/phases/phase-<NN>/plan.md` (with `DEC-P<NN>-<XX>` / `RSK-P<NN>-<XX>`
  IDs), then append them to the shared root registers once the phase PR lands.
- **If an edit is required pre-merge:** Use only phase-scoped IDs (`DEC-P<NN>-<XX>`,
  `RSK-P<NN>-<XX>`), keep entries strictly append-only at the end of the file, and never edit
  rows owned by another active phase.

---

## 1. `specs/decisions.md` — Append-Only ADR Register

### Required Document Structure

1. Title (`# <Project Name> — Decision Register`) and scope paragraph.
2. `## Purpose`
3. `## Status Legend`
4. `## Decision Template` (optional when entries already exist, recommended on fresh registers)
5. One or more `## DEC-...: <Title>` entries appended chronologically.

### Allowed ADR Statuses

| Status | Meaning |
|--------|---------|
| `Proposed` | Candidate decision, not yet adopted |
| `Accepted` | Active decision currently in force |
| `Deferred` | Intentionally postponed |
| `Superseded (by <DEC-ID>)` | Replaced by a newer ADR; original text preserved verbatim |

Inline annotations such as `Superseded (by [DEC-P32-01](#...))` are valid.

### Entry Schema

```markdown
## DEC-P32-01: <Short decision title>

- **Date:** YYYY-MM-DD (Phase <NN>)
- **Status:** Accepted
- **Scope:** <Architecture | Process | Tooling | Scope | Release>
- **Related Docs:** [`constitution.md`](constitution.md), [`phases/phase-32/plan.md`](phases/phase-32/plan.md)

### Context

<Problem, ambiguity, or constraint prompting the decision.>

### Decision

<Clear, positive statement of what was decided.>

### Alternatives Considered

- **<Option A>** — Rejected because <reason>.
- **<Option B>** — Rejected because <reason>.

### Consequences

- <Positive outcome, tradeoff, or downstream requirement.>

### Verification & Exit Gates

- [ ] <Verification step or linked task/gate>
```

### Append-Only Enforcement Rules

- **Allowed on prior entries:** updating `- **Status:**` (e.g., `Accepted` → `Superseded (by ...)`)
  or checking off an item under `### Verification & Exit Gates` / `### Follow-up`.
- **Forbidden on prior entries:** deleting an ADR heading/block, changing an ADR ID, rewriting
  `### Context`, `### Decision`, `### Alternatives Considered`, or `### Consequences`, or
  overwriting the historical `Date:`.
- If a prior ADR contains a factual typo in a link or decision detail, append a brief clarifying
  addendum or a new ADR referencing it rather than erasing the historical record.

---

## 2. `specs/risk-register.md` — Risk Register

### Required Document Structure

1. Title (`# <Project Name> — Risk Register`) plus header metadata:
   - `**Version:**`
   - `**Scope:**`
   - `**Review cycle:**`
2. `## Status Legend`
3. `## Severity & Probability Scale`
4. `## Risk Index` (Markdown table with 7 columns)
5. `## Risk Details` with one `### <ID>: <Title>` block and one `#### Validation Gate <gate-id>`
   table per risk.

### Allowed Risk Statuses (Emoji Required)

| Status | Meaning | Closeout Rule |
|--------|---------|---------------|
| `🟢 Mitigated` | Control is in place and verified | Gate evidence recorded (`✅ PASS`) |
| `🟡 Monitored` | Control exists; ongoing observation required | Allowed with documented residual risk |
| `🔵 Accepted` | Risk acknowledged; no active mitigation planned | Requires rationale in `Mitigation` |
| `🔴 Open` | No mitigation in place; action required | Blocks phase closeout unless explicitly deferred |
| `⏸ Deferred` | Mitigation intentionally scheduled for future phase | Name target phase or follow-up |

Legacy closed annotations such as `Superseded / Closed (Phase NN — ...)` are permitted on
historical rows from completed phases.

### Severity & Probability Ratings

| Rating | Meaning |
|--------|---------|
| `H` | High |
| `M` | Medium |
| `L` | Low |

### Risk Index Row Schema

```markdown
| ID | Title | Severity | Probability | Status | Mitigating Task(s) | Validation Gate |
|----|-------|----------|-------------|--------|--------------------|-----------------|
| [RSK-P32-01](#rsk-p32-01-short-title) | <Short risk title> | M | H | 🟡 Monitored | T32-13, T32-17 | [V-RSK-P32-01](#validation-gate-v-rsk-p32-01) |
```

### Risk Detail & Validation Gate Schema

```markdown
### RSK-P32-01: <Short Title>

- **Severity:** M | **Probability:** H | **Status:** 🟡 Monitored
- **Description:** <Failure mode.>
- **Mitigation:** <Control in place or linked tasks.>
- **Residual risk:** <What remains after mitigation.>
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| <Verification condition> | <Expected result or gate> | ⬜ PENDING | |
```

Gate result tokens: `⬜ PENDING`, `✅ PASS`, `❌ FAIL`, `⏭ N/A`.

---

## 3. `specs/spec-index.md` — Specification Index

### Required Document Structure

1. Title (`# <Project Name> — Specification Index`) and scope paragraph.
2. `## Purpose`
3. `## Status Legend`
4. `## Capability Index` (Markdown table)
5. Detail entries (`## SPEC-NNN: <Capability Area>`) for newly indexed or active capabilities
   (historical compact indexes may retain table-only rows for older frozen phases).
6. `## Traceability Map` (living root docs vs. phase-scoped `phases/phase-<NN>/` docs).
7. `## Maintenance Rules`
8. `## Version History` (append-only list of updates).

### Allowed Capability Statuses

| Status | Meaning |
|--------|---------|
| `Planned` | Identified for a future or upcoming phase |
| `In Progress` | Active work in the current phase |
| `Implemented` | Delivered and verified in the repository |
| `Maintained` | Implemented and actively operated |
| `Deferred` | Postponed pending prioritization |
| `Superseded` | Replaced by a newer `SPEC-*` entry (note replacement ID) |
| `Deprecated` | No longer recommended; retained for reference |
| `Removed` | Deleted from the repository (retain row for history) |

### Capability Index Row Schema

```markdown
| ID | Capability Area | Status | Introduced In | Primary Docs |
|----|-----------------|--------|---------------|--------------|
| SPEC-169 | <Capability Area> | Planned | Phase 32 (v1.26.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md) |
```

### Detail Entry Schema

```markdown
## SPEC-169: <Capability Area>

- **Status:** Planned
- **Phase Introduced:** Phase 32 (v1.26.0)

### Summary

<Concise paragraph describing what the capability delivers.>

### Requirements

- Traces to: [`requirements.md`](requirements.md) — Goal <N>

### Plan Reference

- Defined in: [`phases/phase-32/plan.md`](phases/phase-32/plan.md) — Workstream <X>

### Tasks

- Implemented by: [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) — T32-<NN>

### Validation

- Verified by: [`phases/phase-32/validation.md`](phases/phase-32/validation.md) — Gate V32-<NN>

### Notes

<Constraints, superseded specs, or ADR cross-references.>
```

---

## Validation Checks

Every check is read-only. Classify failures as **FAIL** (blocks validation pass) or **WARN**
(advisory; does not corrupt structure).

| Check ID | File | Rule | Severity |
|----------|------|------|----------|
| `GOV-DEC-01` | `decisions.md` | Lives directly at `specs/decisions.md` with `## Purpose` and `## Status Legend` | FAIL |
| `GOV-DEC-02` | `decisions.md` | Every `## DEC-*` heading has a unique ID | FAIL |
| `GOV-DEC-03` | `decisions.md` | Every ADR includes `Date`, `Status`, `Context`, `Decision` | FAIL |
| `GOV-DEC-04` | `decisions.md` | Every `Status:` value is in the allowed status set; `Superseded` names a replacement ID | FAIL |
| `GOV-DEC-05` | `decisions.md` | Append-only check: no prior `## DEC-*` IDs missing compared to baseline when available | FAIL |
| `GOV-RSK-01` | `risk-register.md` | Lives directly at `specs/risk-register.md` with Status Legend, Scale, Risk Index, Risk Details | FAIL |
| `GOV-RSK-02` | `risk-register.md` | Every risk ID is unique; index rows match `### <ID>:` headings 1-to-1 | FAIL |
| `GOV-RSK-03` | `risk-register.md` | Status uses valid emoji token and matches between Risk Index and Risk Details | FAIL |
| `GOV-RSK-04` | `risk-register.md` | Severity and Probability are each `H`, `M`, or `L` | FAIL |
| `GOV-RSK-05` | `risk-register.md` | Each risk has a `#### Validation Gate` table and mitigating task/control reference | FAIL |
| `GOV-RSK-06` | `risk-register.md` | `🟢 Mitigated` risks have recorded gate evidence (`✅ PASS`); flag `🔴 Open` risks at closeout | WARN |
| `GOV-IDX-01` | `spec-index.md` | Lives directly at `specs/spec-index.md` with Status Legend, Capability Index, Traceability Map, Version History | FAIL |
| `GOV-IDX-02` | `spec-index.md` | Every `SPEC-*` ID in Capability Index is unique | FAIL |
| `GOV-IDX-03` | `spec-index.md` | Every `Status` uses an allowed status token (and matches its detail block if present) | FAIL |
| `GOV-IDX-04` | `spec-index.md` | `Superseded` / `Removed` entries preserve historical row and cite replacement or decision | WARN |
| `GOV-XRF-01` | All three | Relative Markdown file links resolve to existing files in the repository | WARN |
| `GOV-XRF-02` | All three | Referenced task IDs (`T<N>-<XX>`) and gate IDs (`V<NN>-<XX>`) exist in the target phase file | WARN |
| `GOV-ID-01` | `decisions.md`, `risk-register.md` | Concurrent phase branches use phase-scoped IDs (`DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`) rather than sequential `DEC-NNN` / `R-NNN` | WARN |

---

## Cross-Reference & Phase Path Rules

- From any file inside `specs/`:
  - Link sibling living docs directly: `[constitution.md](constitution.md)`, `[plan.md](plan.md)`.
  - Link phase-scoped artifacts via permanent paths:
    `[phases/phase-32/tasks.md](phases/phase-32/tasks.md)`,
    `[phases/phase-32/validation.md](phases/phase-32/validation.md)`.
  - Link repo files outside `specs/` via `../`: e.g., `[../skills/sdd-governance/SKILL.md](../skills/sdd-governance/SKILL.md)`.
- **Legacy fallback:** If a repository still uses root `specs/tasks.md` and `specs/validation.md`
  with no active `specs/phases/phase-*/` directories, accept those links as valid during
  validation and report an advisory migration note recommending permanent `specs/phases/phase-<NN>/`
  directories.
- Never rewrite links inside frozen `specs/phases/phase-<NN>/` directories.

---

## Read-Only Audit Snippets

Use read-only checks to quickly inspect IDs, duplicates, and open risks:

```bash
# Check for duplicate DEC-* headings in specs/decisions.md
grep -oE "^## DEC-[A-Z0-9-]+" specs/decisions.md | sort | uniq -d

# Check for duplicate risk IDs in specs/risk-register.md Risk Details
grep -oE "^### (R|RSK)-[A-Z0-9-]+" specs/risk-register.md | sort | uniq -d

# Check for duplicate SPEC-* IDs in specs/spec-index.md Capability Index
grep -oE "^\| \[?SPEC-[0-9]+" specs/spec-index.md | tr -d '| [' | sort | uniq -d

# List any currently Open risks
grep -E "^\|.*🔴 Open" specs/risk-register.md || true
```
