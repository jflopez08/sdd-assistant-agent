# Troubleshooting — `sdd-requirements`

Common failure modes when creating, updating, or validating `specs/requirements.md`, with diagnosis
and remediation steps.

---

## Contents

- [Failure Mode 1 — Missing `specs/` Directory](#failure-mode-1--missing-specs-directory)
- [Failure Mode 2 — Stray `requirements.md` Outside `specs/` (`VR-REQ-05`)](#failure-mode-2--stray-requirementsmd-outside-specs-vr-req-05)
- [Failure Mode 3 — Missing Required Section (`VR-REQ-01`–`VR-REQ-03`)](#failure-mode-3--missing-required-section-vr-req-01vr-req-03)
- [Failure Mode 4 — Unmeasurable Goals or Vague Success Criteria](#failure-mode-4--unmeasurable-goals-or-vague-success-criteria)
- [Failure Mode 5 — Unapproved Scope Change During Update](#failure-mode-5--unapproved-scope-change-during-update)
- [Failure Mode 6 — Stale Open Questions or Unresolved Placeholders](#failure-mode-6--stale-open-questions-or-unresolved-placeholders)
- [See Also](#see-also)

---

## Failure Mode 1 — Missing `specs/` Directory

**Symptom:** Creating or validating `specs/requirements.md` fails because `specs/` does not exist
(`VR-REQ-04`).

**Diagnosis:**

1. Confirm whether the working directory is the repository root.
2. Check for misnamed directories (`spec/`, `Specs/`, `.specs/`):
   ```bash
   ls -la
   ```

**Remediation:**

- Ask the user via `ask_followup_question` before initializing `specs/` (or rename a misnamed
  directory after confirmation).
- Offer to run `sdd-constitution` first if `specs/constitution.md` is also missing, then proceed
  to create `specs/requirements.md`.

---

## Failure Mode 2 — Stray `requirements.md` Outside `specs/` (`VR-REQ-05`)

**Symptom:** Validation reports a placement violation because `requirements.md` exists at the
project root, in `docs/`, or in another non-`specs/` folder.

**Diagnosis:**

```bash
find . -iname 'requirements*.md' -not -path './.git/*' -not -path './specs/phases/*'
```

**Remediation:**

1. Compare the stray file with `specs/requirements.md` (if both exist) so no content is lost.
2. Ask the user via `ask_followup_question` whether to move the stray file to
   `specs/requirements.md`, merge its unique content into `specs/requirements.md`, or delete the
   duplicate.
3. Re-run the Validate workflow to confirm `VR-REQ-05` passes.

---

## Failure Mode 3 — Missing Required Section (`VR-REQ-01`–`VR-REQ-03`)

**Symptom:** Validation reports `FAIL` for `VR-REQ-01` (Problem Statement), `VR-REQ-02` (Goals),
or `VR-REQ-03` (Users / Personas), or flags a section that contains only HTML comments or `TBD`.

**Diagnosis:**

Check existing headings:

```bash
grep -E '^#{1,3} ' specs/requirements.md
```

**Remediation:**

- Use the Update workflow to add the missing section following
  [`../templates/requirements.md.template`](../templates/requirements.md.template).
- Replace empty placeholders or comment-only blocks with concrete project statements.
- Note that `## Users`, `## Users & Personas`, `## Personas`, and `## Primary Users` all satisfy
  `VR-REQ-03`, and both `## Goals` and `## Functional Goals` satisfy `VR-REQ-02`.

---

## Failure Mode 4 — Unmeasurable Goals or Vague Success Criteria

**Symptom:** Goals use subjective adjectives ("fast", "reliable", "user-friendly", "scalable") or
`## Success Criteria` rows lack a verification method.

**Diagnosis:**

Review each bullet in `## Goals` and each row in `## Success Criteria` asking: "How would an
automated check or reviewer prove this passed?"

**Remediation:**

- Rewrite each vague goal with an observable outcome or numeric threshold:
  - Weak: "Make search fast."
  - Strong: "Return search results in under 200 ms p95 for indexes up to 100k documents."
- Pair every success criterion with a concrete verification command, test suite, or audit check.
- If a metric is genuinely unknown, add it to `## Open Questions` with an owner rather than
  inventing a number.

---

## Failure Mode 5 — Unapproved Scope Change During Update

**Symptom:** An update request adds major capabilities, removes stated goals, reverses a non-goal,
or weakens a hard constraint.

**Diagnosis:**

Compare the proposed diff against the current `## Goals`, `## Non-Goals`, and `## Constraints`
sections. Any addition, removal, or reversal affecting project scope is a scope change.

**Remediation:**

1. Stop before writing to `specs/requirements.md`.
2. Summarize the exact before/after impact (including which downstream roadmap phases or success
   criteria may be affected) and ask for explicit approval via `ask_followup_question`.
3. Once approved, apply targeted edits only.
4. Recommend recording the rationale in `specs/decisions.md` via `sdd-governance`, and remind the
   user to review downstream impacts in `sdd-plan`.

---

## Failure Mode 6 — Stale Open Questions or Unresolved Placeholders

**Symptom:** `specs/requirements.md` still contains `<placeholder>` tokens, unchecked questions
from already-completed phases, or unresolved blockers right before planning a new phase.

**Diagnosis:**

```bash
grep -nE '<[^>]+>|TBD|TODO|\[ \]' specs/requirements.md
```

**Remediation:**

- Replace all `<...>` template tokens with real project content (ignoring angle brackets inside
  legitimate technical examples).
- Remove resolved open questions or move settled architectural decisions to `specs/decisions.md`
  via `sdd-governance`.
- Keep genuinely unresolved items unchecked and flag them during hand-off to `sdd-plan`.

---

## See Also

- [`schema-and-validation.md`](schema-and-validation.md) — `VR-REQ-*` rules and report format
- [`../templates/requirements.md.template`](../templates/requirements.md.template) — canonical starter template
