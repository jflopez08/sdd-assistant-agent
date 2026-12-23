# Rotation Checklist

Step-by-step checklist for completing a phase rotation in a spec-driven development project.
Work through each section in order. Do not proceed to the next section until the current one
is fully checked off.

---

## Contents

- [1 — Snapshot Artifacts](#1--snapshot-artifacts)
- [2 — Rotation Steps](#2--rotation-steps)
- [3 — Invariant Files](#3--invariant-files)
- [4 — Snapshot Completeness Verification](#4--snapshot-completeness-verification)
- [5 — Plan Snapshot Composition](#5--plan-snapshot-composition)
- [6 — Root Plan Trimming](#6--root-plan-trimming)
- [Quick-Reference Summary](#quick-reference-summary)

---

## 1 — Snapshot Artifacts

Files that must be captured in `specs/phases/phase-XX/` before any root file is cleared.

- [ ] `specs/plan.md` → `specs/phases/phase-XX/plan.md`
  (phase excerpt only — see [`plan-md-trimming-guide.md`](plan-md-trimming-guide.md) for format)
- [ ] `specs/tasks.md` → `specs/phases/phase-XX/tasks.md` (verbatim copy)
- [ ] `specs/validation.md` → `specs/phases/phase-XX/validation.md` (verbatim copy)
- [ ] `specs/phases/phase-XX/notes.md` written with: summary, deviations, lessons learned,
  risks discovered, and carryover items for the next phase
- [ ] (Optional) `specs/notes.md` → `specs/phases/phase-XX/notes.md` if a root notes file
  exists and contains phase-scoped content worth preserving

**Snapshot completeness check** (run before clearing any root file):

```bash
for f in specs/phases/phase-XX/plan.md \
          specs/phases/phase-XX/tasks.md \
          specs/phases/phase-XX/validation.md \
          specs/phases/phase-XX/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

All four lines must print `OK`. If any print `FAIL`, write the missing file before continuing.

---

## 2 — Rotation Steps

Actions that transform the root `specs/` files for the next phase. Perform these only after
the snapshot is confirmed complete (Section 1 fully checked).

- [ ] `specs/tasks.md` cleared and replaced with a fresh Phase NN+1 header
- [ ] `specs/validation.md` cleared and replaced with a fresh Phase NN+1 header
- [ ] `specs/plan.md` phase status row updated: current phase marked `✅ Complete`
- [ ] `specs/plan.md` phase detail section annotated with a completion note
- [ ] `specs/phases/README.md` updated: new row appended for the completed phase
- [ ] `CHANGELOG.md` prepended with a new phase-completion entry

---

## 3 — Invariant Files

These files must **not** be rotated, cleared, or replaced. They are living documents that
accumulate content across all phases.

| File | Reason |
|------|--------|
| `specs/requirements.md` | Accumulates product and engineering requirements across phases |
| `specs/constitution.md` | Defines project-wide rules and conventions — never phase-scoped |
| `specs/decisions.md` | Append-only decision log — past decisions must not be cleared |
| `specs/risk-register.md` | Living risk log — open risks carry forward automatically |
| `specs/spec-index.md` | Capability index — updated in place, not per-phase |

If you are uncertain whether a file is phase-scoped or cross-phase, treat it as invariant
until confirmed otherwise.

---

## 4 — Snapshot Completeness Verification

Before clearing root files, verify the snapshot is complete and non-empty.

**Automated check:**

```bash
# Replace XX with the zero-padded current phase number (e.g. 24)
PHASE=XX
for f in specs/phases/phase-${PHASE}/plan.md \
          specs/phases/phase-${PHASE}/tasks.md \
          specs/phases/phase-${PHASE}/validation.md \
          specs/phases/phase-${PHASE}/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Manual checks:**

- [ ] `specs/phases/phase-XX/tasks.md` contains `[x]` for every task in the phase
- [ ] `specs/phases/phase-XX/validation.md` contains the acceptance criteria that were active
  at phase close (not a blank template)
- [ ] `specs/phases/phase-XX/plan.md` matches the canonical phase-snapshot format (see
  [`plan-md-trimming-guide.md`](plan-md-trimming-guide.md))
- [ ] `specs/phases/phase-XX/notes.md` is non-empty and covers all five required sections

Do not clear `specs/tasks.md` or `specs/validation.md` until every check above passes.

---

## 5 — Plan Snapshot Composition

The frozen `specs/phases/phase-XX/plan.md` must be built in canonical format, not a raw
copy of the root `specs/plan.md`.

**Required sections (in order):**

1. **Roadmap Overview table** — filtered to completed phases only (no 🔲 Planned or
   🔵 In Progress rows)
2. **Phase Dependencies** — filtered to the same set of completed phases
3. **Architecture, Data Model, Interfaces, Failure Modes, Security, Observability, Risks**
   — verbatim copy from root `specs/plan.md` (unchanged)
4. **Phase XX detail section only** — the single `### Phase XX — …` block that was executed;
   no other phase detail sections

For the full format specification and an annotated example, see
[`plan-md-trimming-guide.md`](plan-md-trimming-guide.md).

---

## 6 — Root Plan Trimming

After the snapshot is written, trim `specs/plan.md` to remove completed phase detail sections.

**Keep in root `specs/plan.md`:**

- Roadmap Overview table (all rows — including future phases)
- Phase Dependencies (all entries — including future phases)
- All architecture sections (verbatim)
- Detail sections for 🔲 Planned and 🔵 In Progress phases only

**Remove from root `specs/plan.md`:**

- Detail sections for all `✅ Complete` phases (their detail is now frozen in the snapshot)

**Idempotency check:**

```bash
# No ✅ Complete phase should have a detail section remaining in the root plan
# Replace the grep pattern with the actual phase heading format used in your plan
grep -n "^### Phase" specs/plan.md
```

Cross-reference the output against the Roadmap Overview table. Every `✅ Complete` phase
listed in the table should have **no** corresponding `### Phase XX —` detail block remaining
in the root file.

---

## Quick-Reference Summary

| Section | What it covers |
|---------|---------------|
| 1 — Snapshot Artifacts | Four files to capture before clearing root files |
| 2 — Rotation Steps | Root file updates after snapshot is confirmed |
| 3 — Invariant Files | Files that must never be rotated |
| 4 — Snapshot Completeness Verification | Automated + manual checks before clearing |
| 5 — Plan Snapshot Composition | Canonical format for `specs/phases/phase-XX/plan.md` |
| 6 — Root Plan Trimming | Which sections to keep vs. remove from root `specs/plan.md` |
