# Troubleshooting — `sdd-validation`

Common failure modes when creating, updating, or validating
`specs/phases/phase-<NN>/validation.md`, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — Missing `plan.md` or `tasks.md` When Creating `validation.md`](#failure-mode-1--missing-planmd-or-tasksmd-when-creating-validationmd)
- [Failure Mode 2 — Unmapped `EC-<NN>-*` Exit Criteria or Orphan Gates](#failure-mode-2--unmapped-ec-nn--exit-criteria-or-orphan-gates)
- [Failure Mode 3 — Self-Matching Grep Count (Missing Bracket Form)](#failure-mode-3--self-matching-grep-count-missing-bracket-form)
- [Failure Mode 4 — Release Gate Marked Before Publication or Pending Pre-tag Gates](#failure-mode-4--release-gate-marked-before-publication-or-pending-pre-tag-gates)
- [Failure Mode 5 — Header Counter or Gate Coverage Summary Drift](#failure-mode-5--header-counter-or-gate-coverage-summary-drift)
- [Failure Mode 6 — Missing Evidence Label or Unverified Output](#failure-mode-6--missing-evidence-label-or-unverified-output)
- [Failure Mode 7 — Multiple Active Phases or Frozen Phase Edit Attempt](#failure-mode-7--multiple-active-phases-or-frozen-phase-edit-attempt)

---

## Failure Mode 1 — Missing `plan.md` or `tasks.md` When Creating `validation.md`

**Symptom:** Workflow 1 (Create) cannot find `specs/phases/phase-<NN>/plan.md` or
`specs/phases/phase-<NN>/tasks.md`.

**Remediation:**

- Stop before drafting `validation.md`. Never invent `EC-<NN>-*` criteria or `T<N>-*` task
  IDs.
- Ask the user via `ask_followup_question` to run `sdd-plan` (if `plan.md` is missing) or
  `sdd-tasks` (if `tasks.md` is missing) first.

---

## Failure Mode 2 — Unmapped `EC-<NN>-*` Exit Criteria or Orphan Gates

**Symptom:** Validate reports `❌ FAIL [VR-VAL-07]` (an `EC-<NN>-*` criterion in `plan.md` has
no matching `V<NN>-*` row) or `❌ FAIL [VR-VAL-08]` (an `Owner` references a task ID missing
from `tasks.md`).

**Diagnostic commands:**

```bash
grep -oE "EC-[0-9]+-[A-Z][0-9]+" specs/phases/phase-<NN>/plan.md | sort -u
grep -oE "EC-[0-9]+-[A-Z][0-9]+" specs/phases/phase-<NN>/validation.md | sort -u
```

**Remediation:** Compare the two sorted lists with `diff`. Add missing gate rows (or update
stale `EC` / `Owner` cells) via Workflow 2, present the diff with `ask_followup_question`,
and re-run Validate.

---

## Failure Mode 3 — Self-Matching Grep Count (Missing Bracket Form)

**Symptom:** A pending gate row appears in `grep "✅ PASS"` output because its own
`Evidence command` column quotes the literal string `"✅ PASS"`, causing premature sign-off
or inflated counts (`❌ FAIL [VR-VAL-12]`).

**Diagnostic command:**

```bash
grep -nE "^\| V<NN>-.*⬜ PENDING.*✅ PASS" specs/phases/phase-<NN>/validation.md || true
```

**Remediation:** Replace every literal `"✅ PASS"` inside grep command strings with the
bracket form **`"✅ PAS[S]"`**. Re-run the count using:

```bash
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]" || true
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]" || true
```

---

## Failure Mode 4 — Release Gate Marked Before Publication or Pending Pre-tag Gates

**Symptom:** A Release gate shows `✅ PASS` while a Pre-tag gate is still `⬜ PENDING`, or
before the git tag / GitHub release actually exists (`❌ FAIL [VR-VAL-11]`).

**Remediation:**

- Revert the premature Release gate to `⬜ PENDING` (after user confirmation via
  `ask_followup_question`).
- Finish and verify all Pre-tag gates first. Create the release tag only when the Pre-tag
  pending count equals `0`.
- Re-run the live tag and release verification commands (`git tag -l vX.Y.Z`, release view)
  and record them labelled **`re-run`** after publication.

---

## Failure Mode 5 — Header Counter or Gate Coverage Summary Drift

**Symptom:** Validate reports `❌ FAIL [VR-VAL-13]` because the top `**Status:**` counter,
the Pre-tag / Release gate tables, and the `## Gate Coverage Summary` table show different
numbers.

**Diagnostic command:**

```bash
grep -cE "^\| V<NN>-" specs/phases/phase-<NN>/validation.md
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]" || true
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "⬜ PENDING" || true
```

**Remediation:** Recompute counts per workstream directly from the two gate tables, update
the top `**Status:**` line and every affected row (plus `**Total**`) in
`## Gate Coverage Summary` in one diff, and obtain approval via `ask_followup_question`.

---

## Failure Mode 6 — Missing Evidence Label or Unverified Output

**Symptom:** Validate reports `❌ FAIL [VR-VAL-10]` (a `✅ PASS` row has no matching
`## Evidence Section` entry, lacks a `re-run` / `cited` label, or lacks a valid ISO date) or
`⚠️ WARN [VR-VAL-A03]`.

**Remediation:**

- For work done earlier: open `specs/phases/phase-<NN>/tasks.md`, verify the owning task's
  `**Task record:**`, and add a **`cited`** entry naming the task ID, date, and result.
- If the `**Task record:**` is missing or incomplete: execute the read-only evidence command
  now, capture its real output/exit code, run `date +%Y-%m-%d`, and add a **`re-run`** entry.
- If the command fails: revert the gate status to `⬜ PENDING` (or `❌ FAIL`) until resolved.

---

## Failure Mode 7 — Multiple Active Phases or Frozen Phase Edit Attempt

**Symptom:** Step 2 scan returns more than one active `validation.md`, or Update targets a
file marked `Status: 🔒 Frozen` (or historical `phase-01`..`phase-31`).

**Remediation:**

- **Multiple active phases:** Halt and ask the user via `ask_followup_question` which phase
  to target; recommend `sdd-rotate-phase` to freeze any completed phase left `🔵 Active`.
- **Frozen phase:** Refuse to edit. Offer via `ask_followup_question` to target the active
  phase instead. Only proceed on explicit maintainer approval for a controlled correction.
