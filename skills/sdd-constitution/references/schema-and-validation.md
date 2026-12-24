# Schema and Validation — `sdd-constitution`

Normative structural rules, §2.6 invariants, approval-guard criteria, and report format used by
the **Validate** (and post-Create / post-Update) workflows of `sdd-constitution`.

---

## Contents

- [Document Purpose and Placement](#document-purpose-and-placement)
- [Required Checks (`VR-CONST-*`)](#required-checks-vr-const-)
- [Advisory Checks (`VR-CONST-A*`)](#advisory-checks-vr-const-a)
- [§2.6 Permanent Layout Verification](#26-permanent-layout-verification)
- [§7 and §8 Amendment Approval Guard](#7-and-8-amendment-approval-guard)
- [Version Header and History Schema](#version-header-and-history-schema)
- [Validation Report Format](#validation-report-format)

---

## Document Purpose and Placement

`specs/constitution.md` is the root governance authority for an SDD project. It defines coding,
architecture, tooling, security, testing, review, agent, and versioning rules.

| Property | Standard |
|----------|----------|
| Canonical path | `specs/constitution.md` |
| Lifecycle | Living repo-wide document (updated via PR + version bump) |
| Rotation | Never rotated and never moved into `specs/phases/phase-<NN>/` |
| Forbidden locations | Project root (`constitution.md`), `docs/`, `specs/phases/phase-<NN>/` |

---

## Required Checks (`VR-CONST-*`)

Every check below is evaluated during **Workflow 3 — Validate**. Missing required checks are
reported as `❌ FAIL` and block clean hand-off.

| Rule ID | Check | Pass Criterion |
|---------|-------|----------------|
| `VR-CONST-01` | Coding standards section | `## 1` or heading containing "Coding Standards" exists |
| `VR-CONST-02` | Architecture rules section | `## 2` or heading containing "Architecture" exists |
| `VR-CONST-03` | Agent rules section | `## 7` or heading containing "Agent Rules" exists |
| `VR-CONST-04` | Versioning section | `## 8` or heading containing "Versioning" exists |
| `VR-CONST-05` | File exists | `specs/constitution.md` exists and is non-empty |
| `VR-CONST-06` | Placement policy | No stray `constitution.md` exists outside `specs/` (root, `docs/`, `specs/phases/`) |
| `VR-CONST-07` | Forbidden patterns | Coding standards section includes an explicit list or table of forbidden patterns |
| `VR-CONST-08` | Required fields / structure | Primary artefact standards include a required-fields table or structure block |
| `VR-CONST-09` | §2.6 phase layout & line cap | Section `§2.6` (or equivalent) specifies permanent `specs/phases/phase-<NN>/` paths, freeze-in-place rotation, 3-step phase resolution, and the `≤ 1,000`-line limit on phase `plan.md`/`tasks.md` |
| `VR-CONST-10` | Version header & history sync | A `**Version:**` header and Version History table exist, and the header version matches the latest row in the table |

### Matching Notes

- Heading checks are case-insensitive substring matches (e.g., `## 1. Coding Standards` and
  `## Coding Standards` both satisfy `VR-CONST-01`).
- `VR-CONST-05` is fatal: if `specs/constitution.md` is missing, skip content checks and report
  only `VR-CONST-05` and `VR-CONST-06` with remediation to run **Workflow 1 — Create**.
- `VR-CONST-09` checks for all four §2.6 pillars — if any pillar is missing, report which
  specific element is absent.

---

## Advisory Checks (`VR-CONST-A*`)

Advisory checks produce `⚠️ WARN` when absent. They improve governance clarity but do not block
hand-off.

| Rule ID | Check | Description |
|---------|-------|-------------|
| `VR-CONST-A01` | Pull Request & Review Gates | `## 6` or a "Pull Request" / "Review Gates" section is present |
| `VR-CONST-A02` | Security & Testing sections | Sections covering Security/Privacy and Testing rules exist |
| `VR-CONST-A03` | No unresolved placeholders | No leftover `<Project Name>`, `<YYYY-MM-DD>`, `<artefact>`, `TODO`, or `TBD` tokens |
| `VR-CONST-A04` | Clean legacy references | Mentions of root `specs/tasks.md` / `specs/validation.md` appear only as Step 3 legacy fallback or historical context — never as the active rotation workflow |
| `VR-CONST-A05` | Glossary present | A short glossary defines project-specific terms (including SDD) |

---

## §2.6 Permanent Layout Verification

Confirm `specs/constitution.md` explicitly covers all four §2.6 invariants:

1. **Living vs. phase-scoped separation:**
   - Root `specs/`: `constitution.md`, `requirements.md`, `plan.md` (roadmap/architecture),
     `decisions.md`, `risk-register.md`, `spec-index.md`.
   - Permanent phase directory `specs/phases/phase-<NN>/`: `plan.md`, `tasks.md`,
     `validation.md`, and `notes.md` (added at phase close).
2. **Freeze-in-place rotation:**
   - Phase artifacts transition `Status: 🔵 Active` → `Status: 🔒 Frozen` in place.
   - Completed phase directories are immutable and never moved or rewritten.
   - Root `specs/tasks.md` and `specs/validation.md` are not active working files.
3. **Mandatory `≤ 1,000`-line cap:**
   - `specs/phases/phase-<NN>/plan.md` and `specs/phases/phase-<NN>/tasks.md` must stay at or
     below 1,000 lines (`wc -l <= 1000`).
   - Oversized phases must be tightened or split into sequential phases rather than waived.
4. **Deterministic 3-step phase resolution:**
   - Step 1: Explicit `--phase <NN>` or task-ID prefix (`T<N>-XX` → `phase-<NN>`).
   - Step 2: Scan `specs/phases/phase-*/tasks.md` (or `plan.md`) for `Status: 🔵 Active` /
     `🔵 In Progress`.
   - Step 3: Legacy fallback to root `specs/tasks.md` with a migration hint when no active phase
     directory exists.

---

## §7 and §8 Amendment Approval Guard

Any modification to either of these sections requires explicit maintainer confirmation via
`ask_followup_question` **before** editing `specs/constitution.md`:

| Protected Section | Scope | Why Approval Is Required |
|-------------------|-------|--------------------------|
| `§7` — Agent Rules | Allowed/forbidden agent operations, edit limits, skill/persona consultation rules | Changes autonomous agent boundaries and safety guarantees |
| `§8` — Versioning & Release | Semver bump table, release steps, `VERSION` format | Changes release discipline and downstream compatibility contracts |

Approval checklist before applying a §7 or §8 edit:

1. Show the exact section number(s) and rule text changing.
2. State the rationale and any affected downstream files or tasks.
3. State the new `**Version:**` number and dated history row to append.
4. Wait for an explicit "Approve" response via `ask_followup_question`.

---

## Version Header and History Schema

### Header Format

```markdown
**Version:** <major>.<minor> (<context note, e.g. Phase 1 baseline>)
**Applies to:** All contributors, agents, and automated tooling working in this repository.
```

### Version History Table Format

```markdown
| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-01-15 | Initial constitution baseline (includes §2.6 permanent phase layout) |
| 1.1 | 2026-02-02 | Added §1.2 linting rule and retroactive task check |
```

Rules:

- Dates use `YYYY-MM-DD` obtained from `date +%Y-%m-%d` (never guessed).
- Rows are append-only in ascending version order — never delete or rewrite prior rows.
- The `**Version:**` header number must match the final row's `Version` column exactly.
- Significant rule changes should also cite the corresponding `DEC-NNN` entry in
  `specs/decisions.md` (managed via `sdd-governance`).

---

## Validation Report Format

Emit this read-only report at the end of **Workflow 3 — Validate**:

```markdown
## Constitution Validation Report

**Target:** `specs/constitution.md`
**Checked at:** <YYYY-MM-DD from date +%Y-%m-%d>
**Header Version:** <version or "missing">
**Latest History Row:** <version or "missing">

### Required Checks

| Check | Rule ID | Status | Notes |
|-------|---------|--------|-------|
| File exists | VR-CONST-05 | ✅ PASS | Present and non-empty |
| Placement policy | VR-CONST-06 | ✅ PASS | Only at `specs/constitution.md` |
| Coding standards (§1) | VR-CONST-01 | ✅ PASS | Heading present |
| Architecture rules (§2) | VR-CONST-02 | ✅ PASS | Heading present |
| Agent rules (§7) | VR-CONST-03 | ✅ PASS | Heading present |
| Versioning (§8) | VR-CONST-04 | ✅ PASS | Heading present |
| Forbidden patterns | VR-CONST-07 | ✅ PASS | Present in §1 |
| Required fields table | VR-CONST-08 | ✅ PASS | Present in §1 |
| §2.6 phase layout & line cap | VR-CONST-09 | ✅ PASS | All 4 pillars present |
| Version header & history sync | VR-CONST-10 | ✅ PASS | Header matches latest row |

### Advisory Checks

| Check | Rule ID | Status | Notes |
|-------|---------|--------|-------|
| PR & review gates (§6) | VR-CONST-A01 | ✅ PASS | Present |
| Security & testing (§4–§5) | VR-CONST-A02 | ✅ PASS | Present |
| No placeholders | VR-CONST-A03 | ✅ PASS | Clean |
| Clean legacy references | VR-CONST-A04 | ✅ PASS | No active root-rotation rules |
| Glossary | VR-CONST-A05 | ✅ PASS | Present |

### Summary

**Result:** ✅ PASS — 0 errors, 0 warnings

### Remediation Steps

- None required. (Or list numbered concrete edits per `❌ FAIL` / `⚠️ WARN` row.)
```
