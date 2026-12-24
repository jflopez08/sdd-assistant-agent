# Rotation Commit Message Template — `sdd-rotate-phase`

> **Upstream source:** Aligned with the Conventional Commits specification and
> [`../references/rotation-checklist.md`](../references/rotation-checklist.md).

---

## Template

```text
chore(sdd): freeze phase-<NN> in place and write notes
# ^ Subject line: type(scope): imperative summary, ≤ 72 chars, no trailing period.
#   Replace <NN> with zero-padded two-digit phase number (e.g. 32).

Frozen in place under specs/phases/phase-<NN>/:
  - plan.md       (Status: 🔒 Frozen)
  - tasks.md      (Status: 🔒 Frozen)
  - validation.md (Status: 🔒 Frozen)
  - notes.md      (7-section retrospective, dated YYYY-MM-DD)

Updated living records:
  - specs/plan.md          (Phase <NN> roadmap row marked ✅ Complete)
  - specs/phases/README.md (Phase History row & Frozen Snapshots entry)
  - CHANGELOG.md           (Phase <NN> completion entry)
# Include next line only if optional scaffold was approved:
# Scaffolded next phase:
#   - specs/phases/phase-<NN+1>/{plan,tasks,validation}.md (Status: 🔲 Planned)

Refs <TASK-ID>
Phase <NN>
```

---

## Examples

### Standard Freeze-in-Place Closeout

```text
chore(sdd): freeze phase-32 in place and write notes

Frozen in place under specs/phases/phase-32/:
  - plan.md       (Status: 🔒 Frozen)
  - tasks.md      (Status: 🔒 Frozen)
  - validation.md (Status: 🔒 Frozen)
  - notes.md      (7-section retrospective, dated 2026-12-24)

Updated living records:
  - specs/plan.md          (Phase 32 roadmap row marked ✅ Complete)
  - specs/phases/README.md (Phase History row & Frozen Snapshots entry)
  - CHANGELOG.md           (Phase 32 completion entry)

Refs T32-18
Phase 32
```

### Closeout With Optional Next-Phase Scaffold

```text
chore(sdd): freeze phase-32 in place and write notes

Frozen in place under specs/phases/phase-32/:
  - plan.md       (Status: 🔒 Frozen)
  - tasks.md      (Status: 🔒 Frozen)
  - validation.md (Status: 🔒 Frozen)
  - notes.md      (7-section retrospective, dated 2026-12-24)

Updated living records:
  - specs/plan.md          (Phase 32 roadmap row marked ✅ Complete)
  - specs/phases/README.md (Phase History row & Frozen Snapshots entry)

Scaffolded next phase:
  - specs/phases/phase-33/{plan,tasks,validation}.md (Status: 🔲 Planned)

Refs T32-18
Phase 32
```

---

## Quick Checklist

- [ ] `chore(sdd):` prefix, imperative mood, `<= 72` chars, no trailing period
- [ ] Phase number is zero-padded to two digits (e.g. `32`)
- [ ] Body lists in-place frozen files (no claims of moving files or trimming root `plan.md`)
- [ ] Body lists updated living records (and optional scaffold only if created)
- [ ] `Refs <TASK-ID>` and `Phase <NN>` trailers present
- [ ] Lines wrapped at 72 characters
