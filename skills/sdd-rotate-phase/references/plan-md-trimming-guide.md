# `plan.md` Trimming and Snapshot Guide

Authoritative guide for composing phase snapshot files (`specs/phases/phase-XX/plan.md`) and trimming the root roadmap file (`specs/plan.md`) during SDD phase rotation.

---

## Contents

- [Overview](#overview)
- [1 — Phase Snapshot Composition](#1--phase-snapshot-composition)
- [2 — Root `plan.md` Trimming Rules](#2--root-planmd-trimming-rules)
- [3 — Verification & Idempotency Checks](#3--verification--idempotency-checks)
- [4 — Edge Cases & Troubleshooting](#4--edge-cases--troubleshooting)

---

## Overview

In Spec-Driven Development (SDD), `specs/plan.md` serves as the live, multi-phase roadmap. Over time, as phases complete, the root roadmap grows with detailed execution logs and phase sections.

To keep root documents lean, fast to parse, and clear while preserving full auditability:
1. **Phase Snapshot (`specs/phases/phase-XX/plan.md`)**: A frozen, standalone record of the completed phase in context.
2. **Root Roadmap (`specs/plan.md`)**: A living roadmap containing the high-level status of all phases and full details for active and upcoming phases only.

---

## 1 — Phase Snapshot Composition

When archiving a phase at rotation time, generate `specs/phases/phase-XX/plan.md` using the canonical structure shown in [`specs/phases/phase-17/plan.md`](../../specs/phases/phase-17/plan.md).

### Snapshot Contents & Rules

A phase snapshot must contain:

1. **Title & Heading**: `# SDD Workflow Skills — Multi-Phase Roadmap` (or project roadmap title).
2. **Roadmap Overview Table**:
   - Filtered to include **only completed phases up to and including the current phase** (Phase 1 through Phase XX).
   - **Do not include future or planned phases** in the snapshot table.
   - All included phase rows must show status `✅ Complete`.
3. **Phase Dependencies**:
   - Filtered to include only dependency entries for the completed phases (up to Phase XX).
   - Exclude forward-looking dependencies for future phases.
4. **Architecture & Shared Sections (Verbatim)**:
   - Full `## Architecture Overview` (System Components, Component Responsibilities, Data Flow, etc.).
   - Full `## Data Model` (Entities, Invariants, Data Lifecycle).
   - Full `## Interfaces & API Contracts`.
   - Full `## Failure Modes & Resilience`.
   - Full `## Security & Privacy Considerations`.
   - Full `## Observability & Metrics`.
   - Full `## Risks & Assumptions`.
5. **Phase Detail Section**:
   - Include **only the detail section of the phase being snapshotted** (`## Phase XX — <Title>`).
   - Must contain the complete phase breakdown: Objectives, Workstreams, Target Directory Structure, Non-Goals, Dependencies, and Exit Criteria.
   - All Exit Criteria checklist items must be marked `[x]`.
   - **Do not include detail sections for previous or future phases.**

---

## 2 — Root `plan.md` Trimming Rules

After generating and validating the phase snapshot, update the root `specs/plan.md`:

### What to Keep in Root `specs/plan.md`

- **Roadmap Overview Table**: Keep **all** phase rows (Phase 1 through the final planned phase) so the total roadmap context remains visible.
- **Phase Dependencies**: Keep **all** dependency entries across all phases.
- **Architecture & Shared Sections**: Keep **all** shared architectural, data model, interface, failure mode, security, and observability sections verbatim.
- **Active & Future Phase Detail Sections**: Keep full detail sections (`## Phase YY — ...`) for all `🔵 In Progress` and `🔲 Planned` phases.

### What to Remove from Root `specs/plan.md`

- **Completed Phase Detail Sections**: Remove the entire detailed breakdown section (`## Phase XX — <Title>` through its Exit Criteria) for the phase that just completed (and all prior `✅ Complete` phases).
- **Status Update**: Update the Roadmap Overview table row for Phase XX from `🔵 In Progress` or `🔲 Planned` to `✅ Complete`.

---

## 3 — Verification & Idempotency Checks

Run the following automated verification checks to ensure the snapshot and root trimming were performed accurately:

### Check 1: Root `plan.md` Contains No Completed Phase Detail

Ensure that `specs/plan.md` does not retain detailed breakdown sections for completed phases:

```bash
# Verify no Phase detail section header exists for completed phases (e.g., Phase 1 through Phase XX)
# If Phase 24 just completed, check that Phase 1 through 24 detail headers are absent:
for p in $(seq 1 24); do
  if grep -q "^## Phase $p " specs/plan.md; then
    echo "FAIL: Root plan.md still contains detail section for completed Phase $p"
  fi
done
```

### Check 2: Snapshot Contains No Future Phase Rows

Ensure that the snapshot `specs/phases/phase-XX/plan.md` does not list future phases in its Roadmap Overview:

```bash
# For a snapshot of Phase XX (e.g. Phase 23), check that Phase 24+ does not appear in the table
SNAPSHOT="specs/phases/phase-23/plan.md"
CURRENT_PHASE=23
NEXT_PHASE=$((CURRENT_PHASE + 1))

if grep -E "^\| Phase ($NEXT_PHASE|[0-9]{3,})" "$SNAPSHOT"; then
  echo "FAIL: Snapshot contains future phase rows"
else
  echo "PASS: Snapshot table is properly filtered"
fi
```

### Check 3: Snapshot Has All Required Sections

```bash
SNAPSHOT="specs/phases/phase-XX/plan.md"
for section in "Roadmap Overview" "Phase Dependencies" "Architecture Overview" "Data Model" "Interfaces & API Contracts" "Phase XX"; do
  grep -q "$section" "$SNAPSHOT" && echo "OK: $section present" || echo "FAIL: $section missing"
done
```

---

## 4 — Edge Cases & Troubleshooting

### Partial Phase Completion

- **Scenario**: A phase needs to be rotated or split because certain workstreams are blocked or deferred, but core deliverables are done.
- **Remediation**: Do not mark the phase `✅ Complete` in `specs/plan.md` if critical exit criteria are unmet. Move deferred workstreams into a newly defined follow-on phase (e.g., `Phase XXb` or increment subsequent phase scopes). Explicitly record the split in `specs/decisions.md` and document carryover items in `specs/phases/phase-XX/notes.md`.

### Missing Architecture Sections

- **Scenario**: An older project's `specs/plan.md` lacks explicit `## Architecture Overview` or `## Data Model` sections.
- **Remediation**: Do not invent fake architectural sections during snapshot generation. Copy whatever shared high-level sections exist above the first phase detail section verbatim into the snapshot.

### Ambiguous Section Boundaries

- **Scenario**: Custom sub-headers or extra horizontal rules (`---`) make identifying the boundary between phase detail sections difficult.
- **Remediation**: Phase detail sections strictly begin with `## Phase XX — <Title>` (H2 level). The section extends until the next `## Phase YY` header or the end of the file. Shared introductory sections strictly precede `## Phase 1`. Use H2 markers as the authoritative delimiter.
