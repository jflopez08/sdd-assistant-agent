# Schema and Validation Rules — `sdd-requirements`

Normative structure, quality criteria, and `VR-REQ-*` validation rules for `specs/requirements.md`.

---

## Contents

- [Document Role and Lifecycle](#document-role-and-lifecycle)
- [Validation Rules (`VR-REQ-*`)](#validation-rules-vr-req-)
- [Required and Recommended Section Schema](#required-and-recommended-section-schema)
- [Quality Criteria for Authoring](#quality-criteria-for-authoring)
- [Placement and Naming Rules](#placement-and-naming-rules)
- [Validation Report Format](#validation-report-format)
- [Severity Legend](#severity-legend)

---

## Document Role and Lifecycle

`specs/requirements.md` is the **living repo-wide "Why" specification** in the 8-skill SDD lifecycle:

- **Canonical path:** `specs/requirements.md` (singular, lowercase, inside `specs/`).
- **Rotation:** Never rotated at phase boundaries. It remains at `specs/requirements.md` across all
  phases.
- **Snapshot:** Optional at major scope changes (do not modify frozen `specs/phases/phase-*/`
  directories; record approved scope changes in `specs/decisions.md` via `sdd-governance`).
- **Downstream consumers:** `sdd-plan` derives roadmap phases and exit criteria from the goals and
  success criteria in `specs/requirements.md`; `sdd-status` audits cross-document alignment.

---

## Validation Rules (`VR-REQ-*`)

These rules absorb the canonical `VR-REQ-*` checks from the legacy `sdd-validate` specification
and add two optional extended advisory checks (`VR-REQ-A03`, `VR-REQ-A04`) for full section
coverage.

### Required Rules (Block Sign-Off / Phase Rotation)

| Rule ID | Check | Description | Authority |
|---------|-------|-------------|-----------|
| `VR-REQ-01` | Required section present | `## Problem Statement` (or equivalent h1/h2 with non-empty body text) must exist | `specs/constitution.md` §1, §2.6 |
| `VR-REQ-02` | Required section present | `## Goals` or `## Functional Goals` section must exist with non-empty content | `specs/constitution.md` §1, §2.6 |
| `VR-REQ-03` | Required section present | `## Users`, `## Users & Personas`, `## Personas`, or `## Primary Users` section must exist | `specs/constitution.md` §1, §2.6 |
| `VR-REQ-04` | File present | `specs/requirements.md` must exist; absence blocks downstream planning (`sdd-plan`) | `specs/constitution.md` §2.6 |
| `VR-REQ-05` | Placement policy | `requirements.md` must not appear outside `specs/` (e.g. project root or `docs/`) | `specs/constitution.md` §2.6 |

### Advisory Rules (`VR-REQ-A*`)

| Rule ID | Check | Description |
|---------|-------|-------------|
| `VR-REQ-A01` | Recommended section | `## Non-Goals` present — defines explicit scope boundaries |
| `VR-REQ-A02` | Recommended section | `## Success Criteria` or `## Acceptance Criteria` present — defines measurable outcomes |
| `VR-REQ-A03` | Extended advisory | `## Assumptions & Constraints` or `## Constraints` present — captures platform, compliance, and policy limits |
| `VR-REQ-A04` | Extended advisory | `## Open Questions` checked — unresolved blockers flagged before `sdd-plan` starts |

### Evaluation Order

1. Check `VR-REQ-04` (file presence) first. If `specs/requirements.md` is absent, report `FAIL`
   and mark section checks (`VR-REQ-01`–`VR-REQ-03`, `VR-REQ-A*`) as `N/A`.
2. Check `VR-REQ-05` (placement policy) across the project root and `docs/` (excluding
   `specs/phases/` snapshots and `.git/`). Report `PLACEMENT VIOLATION` if a stray copy exists.
3. Check `VR-REQ-01` through `VR-REQ-03` using case-insensitive substring matching on Markdown
   headings and verify each section has substantive body text (not only HTML comments or `TBD`).
4. Check advisory rules `VR-REQ-A01` through `VR-REQ-A04` and record `PASS` or `WARN`.
5. Run a quick hygiene check: confirm no unreplaced `<placeholder>` tokens, no absolute machine
   paths, and no secrets or real PII remain in the file.

---

## Required and Recommended Section Schema

| Section | Match Pattern (case-insensitive) | Expected Content | Status |
|---------|----------------------------------|------------------|--------|
| Problem Statement | `## Problem Statement` | Numbered problems (2–3 sentences each); why it matters; optional resolved-phase notes | Required (`VR-REQ-01`) |
| Users & Personas | `## Users`, `## Users & Personas`, `## Personas`, `## Primary Users` | Primary users, operators, or automated systems and what they rely on | Required (`VR-REQ-03`) |
| Goals | `## Goals`, `## Functional Goals` | Functional goals and non-functional goals with measurable targets | Required (`VR-REQ-02`) |
| Non-Goals | `## Non-Goals` | Explicit exclusions with one-sentence rationale each | Advisory (`VR-REQ-A01`) |
| Constraints & Assumptions | `## Assumptions & Constraints`, `## Constraints` | Hard limits (platform, security, deps, compliance) separated from working assumptions | Advisory (`VR-REQ-A03`) |
| Success Criteria | `## Success Criteria`, `## Acceptance Criteria` | Table or list mapping concrete criteria to numeric/binary targets and verification methods | Advisory (`VR-REQ-A02`) |
| Primary User Flows | `## Primary User Flows` | Optional step-by-step summaries of core user journeys | Optional |
| Open Questions | `## Open Questions` | Checkbox list of unresolved decisions with owner/target phase | Advisory (`VR-REQ-A04`) |

---

## Quality Criteria for Authoring

Use these checks when drafting or reviewing `specs/requirements.md`:

- **Problem clarity:** Describe the pain and impact without prescribing a single premature
  implementation choice.
- **Persona specificity:** Name distinct roles (e.g. developer, maintainer, CI pipeline) rather
  than generic "users".
- **Measurable goals:** Every goal states an observable capability, numeric threshold, or clear
  completion condition. Prefer "CLI responds in < 200 ms p95" over "CLI is fast".
- **Non-goals prevent drift:** Include at least two concrete non-goals that clarify adjacent
  features intentionally excluded from scope.
- **Constraints match constitution:** Cross-check `specs/constitution.md` (when present) so
  dependency, security, and platform constraints agree without contradiction.
- **Verifiable success criteria:** Every row in `## Success Criteria` pairs a measurable target
  with how to verify it (command, test, or inspection check).
- **Clean placeholders:** Replace all `<...>` template tokens and remove instruction comments
  before declaring the document ready for `sdd-plan`.
- **No secrets or PII:** Use fictional names and generic examples only.

---

## Placement and Naming Rules

- Canonical path: `specs/requirements.md`
- Never create `requirements.md` at the project root (`./requirements.md`) or under `docs/`
  (`docs/requirements.md`).
- Never rename to `REQUIREMENTS.md`, `requirement.md`, or `specs/requirements-v2.md`.
- Only lowercase kebab-case or single-word lowercase filenames are allowed inside `specs/`.
- Frozen historical snapshots under `specs/phases/phase-*/` must never be edited.

---

## Validation Report Format

When executing the Validate workflow, present findings in this compact format:

```markdown
## Requirements Validation Report

- **Target:** `specs/requirements.md`
- **Checked on:** <YYYY-MM-DD>
- **Result:** PASS | PASS WITH WARNINGS | FAIL

| Rule ID | Check | Status | Notes |
|---------|-------|--------|-------|
| VR-REQ-04 | File present | PASS | Found `specs/requirements.md` |
| VR-REQ-05 | Placement policy | PASS | No stray `requirements.md` outside `specs/` |
| VR-REQ-01 | Problem Statement | PASS | Non-empty section present |
| VR-REQ-02 | Goals | PASS | Functional and non-functional goals present |
| VR-REQ-03 | Users / Personas | PASS | Primary user personas defined |
| VR-REQ-A01 | Non-Goals | PASS | 3 non-goals listed |
| VR-REQ-A02 | Success Criteria | WARN | Criteria lack explicit verification commands |
| VR-REQ-A03 | Assumptions & Constraints | PASS | Constraints separated from assumptions |
| VR-REQ-A04 | Open Questions | PASS | No blocking open questions |

### Remediation
- (List exact actions for any FAIL or WARN rows, or "None.")
```

---

## Severity Legend

| Status | Meaning | Blocks `sdd-plan` / Rotation? |
|--------|---------|-------------------------------|
| `PASS` | Rule satisfied | No |
| `WARN` | Advisory rule (`VR-REQ-A*`) not met or quality gap noticed | No |
| `FAIL` | Required rule (`VR-REQ-01`–`VR-REQ-05`) violated | Yes |
| `N/A` | Skipped because `VR-REQ-04` failed (file absent) | Yes (via `VR-REQ-04`) |
