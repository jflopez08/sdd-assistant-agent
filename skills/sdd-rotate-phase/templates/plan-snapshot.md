# Phase Plan Template — Legacy Pre-Phase-32 Reference

> **Superseded for Phase 32+ (`specs/constitution.md` §2.6):** Starting with Phase 32, phase
> plans live permanently at `specs/phases/phase-<NN>/plan.md` and are **frozen in place** by
> flipping `Status: 🔵 Active` → `Status: 🔒 Frozen`. Do **not** copy, move, or trim phase
> detail sections out of root `specs/plan.md` during rotation.
>
> To author a new phase plan (`specs/phases/phase-<NN+1>/plan.md`, `<= 1,000` lines), use the
> `sdd-plan` skill. For retrospective closeout notes (`specs/phases/phase-<NN>/notes.md`), use
> [`phase-notes.md`](phase-notes.md).

## Minimal Next-Phase Scaffold Header (for `--scaffold-next`)

When `sdd-rotate-phase` optionally scaffolds `specs/phases/phase-<NN+1>/plan.md`, write only
this lightweight header — do **not** invent deliverables, workstreams, or exit criteria:

```markdown
# Phase <NN+1> Plan — <Title TBD>

**Phase:** <NN+1> — <Title TBD>
**Target Release:** <TBD>
**Status:** 🔲 Planned

> **Lifecycle notice (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-<NN+1>/plan.md` and must not exceed 1,000 lines (`wc -l <= 1000`).
> Populate with `sdd-plan`, then derive tasks with `sdd-tasks` and gates with `sdd-validation`.
```
