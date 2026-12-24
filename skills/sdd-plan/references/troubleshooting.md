# Troubleshooting — `sdd-plan`

Common failure modes when creating, updating, validating, or planning next phases with
`sdd-plan`, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — Phase Plan Exceeds 1,000 Lines](#failure-mode-1--phase-plan-exceeds-1000-lines)
- [Failure Mode 2 — Multiple Active Phases Found](#failure-mode-2--multiple-active-phases-found)
- [Failure Mode 3 — Target Phase Is Already Frozen](#failure-mode-3--target-phase-is-already-frozen)
- [Failure Mode 4 — Root `specs/plan.md` Missing](#failure-mode-4--root-specsplanmd-missing)
- [Failure Mode 5 — Prior Phase Exit Criteria Incomplete](#failure-mode-5--prior-phase-exit-criteria-incomplete)
- [Failure Mode 6 — Legacy Inline Phase Details in Root `specs/plan.md`](#failure-mode-6--legacy-inline-phase-details-in-root-specsplanmd)
- [Failure Mode 7 — Conflicting Target Release and `VERSION`](#failure-mode-7--conflicting-target-release-and-version)

---

## Failure Mode 1 — Phase Plan Exceeds 1,000 Lines

**Symptom:** `wc -l specs/phases/phase-<NN>/plan.md` returns `> 1000` (for `NN >= 32`), or
Validate reports `❌ FAIL [VR-PPLAN-12]`.

**Remediation:**

| Root cause | Action |
|-----------|--------|
| Verbose narrative or duplicated prose | Move lengthy ADR rationale to `specs/decisions.md` (via `sdd-governance`), tighten prose into scannable tables, and re-run `wc -l`. |
| Phase scope is genuinely too large | **Do not waive the cap.** Follow [Split-Phase Guidance](schema-and-validation.md#split-phase-guidance) to split into `phase-<NN>` and `phase-<NN+1>`, each `<= 1000` lines. |
| Historical phase (`phase-01`..`phase-31`) flagged | Phases 01–31 are grandfathered and immutable — do not trim them. Skip `VR-PPLAN-12` for `NN < 32`. |

---

## Failure Mode 2 — Multiple Active Phases Found

**Symptom:** Step 2 status scan returns two or more `specs/phases/phase-*/plan.md` files with
`Status: 🔵 Active` or `Status: 🔵 In Progress`.

**Diagnostic command:**

```bash
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/plan.md
```

**Remediation:** Halt immediately and ask the user via `ask_followup_question` which phase
to target. Recommend running `sdd-rotate-phase` to freeze any completed phase that was left
marked `🔵 Active`.

---

## Failure Mode 3 — Target Phase Is Already Frozen

**Symptom:** Requested `Update` targets a phase plan whose header reads `Status: 🔒 Frozen`
(or any historical directory `phase-01` through `phase-31`).

**Remediation:** Refuse the edit by default. Inform the user that frozen phases are immutable
audit records. Suggest either:
1. Planning the change in the next active phase (`Plan-Next-Phase`), or
2. Confirming explicit maintainer approval via `ask_followup_question` if a controlled
   historical correction is truly required.

---

## Failure Mode 4 — Root `specs/plan.md` Missing

**Symptom:** `specs/plan.md` cannot be found at the repository root's `specs/` directory.

**Diagnostic steps:**

```bash
ls -la specs/ 2>/dev/null || echo "specs/ directory missing"
find . -maxdepth 3 -name "plan.md" -not -path "*/.git/*"
```

**Remediation:**

| Root cause | Action |
|-----------|--------|
| New project without `specs/` | Run **Workflow 1 — Create** to initialize `specs/plan.md` (and recommend `sdd-constitution` / `sdd-requirements`). |
| `plan.md` placed at root or `docs/` | Ask the user via `ask_followup_question` to confirm moving it to `specs/plan.md` (placement policy violation `VR-PLAN-05`). |

---

## Failure Mode 5 — Prior Phase Exit Criteria Incomplete

**Symptom:** During **Plan-Next-Phase**, `specs/phases/phase-<N>/tasks.md` has unchecked
`[ ]` tasks or `validation.md` has pending/failing gates.

**Remediation:** Pause before drafting `phase-<NN>/plan.md` and present the summary counts
via `ask_followup_question`:
- Option A: Finish Phase `<N>` tasks/gates before planning `<NN>`.
- Option B: Carry forward named tasks/gates using the carry-forward conventions in
  [`phase-plan-format.md`](phase-plan-format.md#carry-forward-conventions).
- Option C: Formally defer or drop items and record the rationale in `notes.md` and
  `Maintainer Decisions Resolved (Planning)`.

---

## Failure Mode 6 — Legacy Inline Phase Details in Root `specs/plan.md`

**Symptom:** Root `specs/plan.md` contains full `## Phase N` deliverable/task sections and no
`specs/phases/phase-<N>/plan.md` exists (Step 3 legacy fallback triggered).

**Remediation:** Read the legacy section read-only and emit a migration hint recommending
creating new phases (`Phase N+1` onward) directly at `specs/phases/phase-<NN>/plan.md` while
keeping root `specs/plan.md` roadmap-only. Never silently rewrite historical root sections.

---

## Failure Mode 7 — Conflicting Target Release and `VERSION`

**Symptom:** `Target Release` in `specs/phases/phase-<NN>/plan.md` conflicts with `VERSION`
or the latest `git tag`.

**Diagnostic steps:**

```bash
cat VERSION && git tag --sort=-v:refname | head -n 5
grep -n "Target Release" specs/phases/phase-<NN>/plan.md
```

**Remediation:** Treat `git tag` as ground truth for already-released phases and `VERSION`
as the current baseline. Ask the user via `ask_followup_question` to confirm the correct
semver bump (`PATCH`, `MINOR`, or `MAJOR`) before updating `Target Release`.
