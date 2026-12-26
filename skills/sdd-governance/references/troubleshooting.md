# Troubleshooting — `sdd-governance`

Common failure modes when creating, updating, or validating `specs/decisions.md`,
`specs/risk-register.md`, and `specs/spec-index.md`, with diagnosis and remediation.

---

## Contents

- [Failure Mode 1 — Missing `specs/` Directory](#failure-mode-1--missing-specs-directory)
- [Failure Mode 2 — Duplicate or Colliding Entry IDs](#failure-mode-2--duplicate-or-colliding-entry-ids)
- [Failure Mode 3 — Attempted Deletion or Rewrite of a Prior ADR](#failure-mode-3--attempted-deletion-or-rewrite-of-a-prior-adr)
- [Failure Mode 4 — Status Mismatch or Invalid Risk Emoji](#failure-mode-4--status-mismatch-or-invalid-risk-emoji)
- [Failure Mode 5 — Broken Cross-References or Legacy Root Links](#failure-mode-5--broken-cross-references-or-legacy-root-links)
- [Failure Mode 6 — Open `🔴` Risk or Missing Validation Gate at Closeout](#failure-mode-6--open--risk-or-missing-validation-gate-at-closeout)
- [Failure Mode 7 — Governance Document Placed Outside `specs/`](#failure-mode-7--governance-document-placed-outside-specs)
- [See Also](#see-also)

---

## Failure Mode 1 — Missing `specs/` Directory

**Symptom**

Create or validate stops because `specs/` does not exist at the repository root.

**Diagnosis**

```bash
pwd && ls -la
```

Check whether you are inside a subdirectory or if the folder is misnamed (e.g. `spec/`).

**Remediation**

- Confirm you are at the repository root.
- If SDD has not been initialized yet, invoke `sdd-constitution` (or confirm via
  `ask_followup_question` before creating `specs/` for standalone governance logs).

---

## Failure Mode 2 — Duplicate or Colliding Entry IDs

**Symptom**

Validation reports duplicate `DEC-*`, `R-*` / `RSK-*`, or `SPEC-*` IDs (often after merging two
parallel branches that both incremented the same counter).

**Diagnosis**

```bash
grep -oE "^## DEC-[A-Z0-9-]+" specs/decisions.md | sort | uniq -d
grep -oE "^### (R|RSK)-[A-Z0-9-]+" specs/risk-register.md | sort | uniq -d
grep -oE "^\| \[?SPEC-[0-9]+" specs/spec-index.md | tr -d '| [' | sort | uniq -d
```

**Remediation**

- Keep the **older / already-merged** entry's ID unchanged so historical references remain valid.
- Assign the next unused ID to the **newly added uncommitted** entry, then update any links
  pointing to that new entry.
- For concurrent phase work, prefer phase-scoped IDs (`DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`) to
  avoid cross-branch collisions.

---

## Failure Mode 3 — Attempted Deletion or Rewrite of a Prior ADR

**Symptom**

A request or diff deletes a prior `## DEC-*` section or rewrites the `Context` or `Decision` of
an already-accepted ADR in `specs/decisions.md`.

**Diagnosis**

Compare the current headings against the original file (or review the diff carefully when
provided by the user) to verify no existing `## DEC-*` heading was removed or altered.

**Remediation**

- Refuse to delete or rewrite prior ADR prose.
- Append a **new** ADR explaining the new context and decision.
- On the superseded ADR, change **only** the `- **Status:**` line to:
  `Superseded (by [DEC-<NEW>](#dec-<new>-slug))`.
- If a replacement ID is ambiguous, ask the user via `ask_followup_question`.

---

## Failure Mode 4 — Status Mismatch or Invalid Risk Emoji

**Symptom**

Validation flags an unknown status word, a missing emoji in `specs/risk-register.md`, or a mismatch
between a summary index row and its detail section.

**Diagnosis**

- Check the status value against the allowed sets in
  [`governance-schemas.md`](governance-schemas.md).
- Compare the **Risk Index** table row with the corresponding `### <ID>:` line in **Risk Details**,
  and compare the **Capability Index** row with the `## SPEC-NNN:` block.

**Remediation**

- Normalize the status to an exact allowed value (including emoji for `risk-register.md`).
- Update both the index row and detail section together so they stay synchronized.
- For `Superseded` ADRs, always include the replacing decision ID.

---

## Failure Mode 5 — Broken Cross-References or Legacy Root Links

**Symptom**

Validation warns that a link inside `specs/decisions.md`, `specs/risk-register.md`, or
`specs/spec-index.md` points to a missing file (for example, `tasks.md` or `validation.md` after a
repository migrated to permanent `specs/phases/phase-<NN>/` directories).

**Diagnosis**

```bash
ls specs/
ls specs/phases/ 2>/dev/null || true
```

**Remediation**

- For active and new phase references (frozen legacy phases exempt), update living governance links to the permanent path
  (`phases/phase-<NN>/tasks.md` or `phases/phase-<NN>/validation.md`).
- For historical ADRs in `specs/decisions.md` that recorded old root paths accurately at the time,
  leave the historical entry untouched (append-only) and treat the warning as informational.
- For legacy repos without `specs/phases/phase-*/` directories, retain root links and add an
  advisory migration note.
- Never edit frozen `specs/phases/phase-<NN>/` files to repair inbound links.

---

## Failure Mode 6 — Open `🔴` Risk or Missing Validation Gate at Closeout

**Symptom**

`specs/risk-register.md` contains a risk marked `🔴 Open` or missing its `#### Validation Gate`
table when preparing to close a phase or cut a release.

**Diagnosis**

```bash
grep -E "^\|.*🔴 Open" specs/risk-register.md || true
```

**Remediation**

- Add the missing `#### Validation Gate <gate-id>` table linking concrete verification checks.
- If mitigation is verified, record evidence (`✅ PASS`) in the gate table and update both index
  and detail status to `🟢 Mitigated`.
- If the risk genuinely cannot be mitigated in the current phase, ask the user via
  `ask_followup_question` whether to transition it to `🔵 Accepted` (with rationale),
  `🟡 Monitored`, or `⏸ Deferred` (naming the follow-up phase).

---

## Failure Mode 7 — Governance Document Placed Outside `specs/`

**Symptom**

A `decisions.md`, `risk-register.md`, or `spec-index.md` is found at the repository root, under
`docs/`, or inside a `specs/phases/phase-<NN>/` directory.

**Diagnosis**

```bash
find . -maxdepth 4 \( -name "decisions.md" -o -name "risk-register.md" -o -name "spec-index.md" \) -not -path "./.git/*"
```

**Remediation**

- Confirm with the user via `ask_followup_question` before relocating or merging the misplaced file.
- Place living governance logs strictly at `specs/decisions.md`, `specs/risk-register.md`, and
  `specs/spec-index.md`.
- Do not move or edit files inside frozen `specs/phases/phase-<NN>/` snapshots.

---

## See Also

- [`governance-schemas.md`](governance-schemas.md) — canonical schemas, ID rules, and validation checks
- [`../SKILL.md`](../SKILL.md) — full `sdd-governance` workflow instructions
