# Review Report

**PR:** <!-- e.g. #42 (https://github.com/org/repo/pull/42) or "local branch diff" -->
**Branch:** <!-- <head-branch> → <base-branch> -->
**Phase Gate (`phase-<NN>`):** <!-- ✅ PASS / ❌ BLOCKED / N/A -->
**Closing Keywords / Traceability:** <!-- e.g. `Refs #42` (valid) / `Closes #42` (premature — multi-task) / `D-03` ref present | N/A (gh unavailable or no specs/ present) -->
**Fallback:** <!-- none, or e.g. "gh unavailable — used local git diff" -->
**Reviewer:** <!-- @handle or "Bob / task-reviewer" -->
**Date:** <!-- YYYY-MM-DD -->

---

## Phase Completion Gate (phase-branch PRs only — `phase-<NN>`)

> Delete or mark `N/A` for single-task PRs.

- **Tasks (`specs/phases/phase-<NN>/tasks.md`):** <!-- All `[x]` / list unchecked task IDs -->
- **Validation (`specs/phases/phase-<NN>/validation.md`):** <!-- Pre-tag gates `✅ PASS` / list pending or failing gate IDs -->
- **Frozen-phase immutability:** <!-- Clean / list unintended modified frozen-phase paths -->

---

## Dimension results

| # | Dimension | Verdict | Findings |
|---|-----------|---------|----------|
| 1 | Correctness & Spec Adherence | ✅ / ⚠️ / ❌ | <!-- Acceptance criteria, closing keywords/traceability, error/boundary paths, dead code, scope --> |
| 2 | Tests & Verification | ✅ / ⚠️ / ❌ | <!-- Coverage observed, regressions, validation evidence --> |
| 3 | Naming & Code Style | ✅ / ⚠️ / ❌ | <!-- Naming clarity, formatting, frontmatter, rule prefixes --> |
| 4 | Security & Secrets | ✅ / ⚠️ / ❌ | <!-- Secrets, input validation, shell safety, dependencies --> |
| 5 | Architecture & Maintainability | ✅ / ⚠️ / ❌ | <!-- Boundaries, constitution invariants, line limits --> |

---

## Warnings (⚠️)

> Non-blocking observations. Record exact file/line evidence and follow-up guidance. Delete this section if there are none.

- **[Dimension]** (`<path>:<line>` — `<ref or n/a>`): <!-- Observed issue --> — Follow-up: <!-- suggested improvement -->

---

## Blocking findings (❌)

> All blocking findings must be resolved before handing off to `task-merge`. Delete this section if there are none.

- **[Dimension]** (`<path>:<line>` — `<ref or n/a>`): <!-- Observed violation --> — Remediation: <!-- required fix -->

---

## Overall verdict

**APPROVED** / **NEEDS CHANGES** / **BLOCKED** / **INCOMPLETE / NOT REVIEWED**

> - **APPROVED** — all five dimensions pass and Phase Completion Gate is `PASS` (or `N/A`). Ready to hand off to `task-merge`.
> - **NEEDS CHANGES** — zero blocking findings, one or more `⚠️` warnings. Confirm whether to fix first or explicitly accept warnings before `task-merge`.
> - **BLOCKED** — one or more `❌` blocking findings or failed phase gates exist. Do not merge until resolved and re-reviewed.
> - **INCOMPLETE / NOT REVIEWED** — missing/ambiguous input, unreadable diff, or unresolved base branch. Halt and supply the missing input before re-running.

---

## Next step

> Confirm via `ask_followup_question`:
> - **`APPROVED`:** Hand off to `task-merge` / Done for now.
> - **`NEEDS CHANGES`:** Fix warnings first / Accept warnings and hand off to `task-merge` / Done for now.
> - **`BLOCKED`:** Fix blocking findings and re-run `task-review` / Done for now.
