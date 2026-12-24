# Troubleshooting — `sdd-constitution`

Common failure modes when creating, updating, or validating `specs/constitution.md`, with
diagnosis steps and concrete fixes.

---

## Contents

- [Failure Mode 1 — Missing `specs/` Folder or Misplaced `constitution.md`](#failure-mode-1--missing-specs-folder-or-misplaced-constitutionmd)
- [Failure Mode 2 — Unapproved Edit to §7 or §8](#failure-mode-2--unapproved-edit-to-7-or-8)
- [Failure Mode 3 — Version Header Out of Sync with Version History](#failure-mode-3--version-header-out-of-sync-with-version-history)
- [Failure Mode 4 — Missing or Outdated §2.6 Rules](#failure-mode-4--missing-or-outdated-26-rules)
- [Failure Mode 5 — Unresolved Template Placeholders](#failure-mode-5--unresolved-template-placeholders)
- [Failure Mode 6 — Active Rules Still Reference Legacy Root Rotation](#failure-mode-6--active-rules-still-reference-legacy-root-rotation)
- [See Also](#see-also)

---

## Failure Mode 1 — Missing `specs/` Folder or Misplaced `constitution.md`

**Symptom**

Validation fails with `VR-CONST-05` (missing `specs/constitution.md`) or `VR-CONST-06`
(`constitution.md` found at the project root, in `docs/`, or inside `specs/phases/`).

**Diagnosis**

1. Check the repository root and locate any existing copies:
   ```bash
   find . -name "constitution.md" -not -path "./.git/*"
   ```
2. Verify `specs/` exists at the repository root:
   ```bash
   ls -la specs/
   ```

**Remediation**

- If no `constitution.md` exists anywhere, run **Workflow 1 — Create** to initialize
  `specs/constitution.md` from `templates/constitution.md.template`.
- If a misplaced file exists at the root or in `docs/`, ask the user via `ask_followup_question`
  before moving it to `specs/constitution.md`, then re-run **Workflow 3 — Validate**.
- If a copy was accidentally placed inside `specs/phases/phase-<NN>/`, do not touch frozen phase
  history without confirmation; confirm `specs/constitution.md` exists at `specs/` root.

---

## Failure Mode 2 — Unapproved Edit to §7 or §8

**Symptom**

A user requests a change touching **§7 (Agent Rules)** or **§8 (Versioning & Release)** directly
or bundled inside a broader constitution cleanup.

**Diagnosis**

Check whether any line being added, removed, or edited falls under `## 7` or `## 8` (including
sub-sections like `§7.5`, `§7.6`, `§8.1`–`§8.3`).

**Remediation**

- **Stop before editing `specs/constitution.md`.**
- Use `ask_followup_question` to present the exact section(s), proposed text change, rationale,
  and resulting version bump, requesting explicit maintainer approval.
- Only apply the patch after receiving explicit approval. If declined, leave §7 and §8 untouched
  and report that only approved sections (if any) were updated.

---

## Failure Mode 3 — Version Header Out of Sync with Version History

**Symptom**

Validation fails `VR-CONST-10`: the `**Version:**` header (e.g., `1.4`) does not match the latest
row in the Version History table (e.g., `1.3`), or a dated row is missing.

**Diagnosis**

1. Compare the `**Version:**` line near the top of `specs/constitution.md` with the last row of
   the Version History table.
2. Check whether an earlier edit updated a rule without appending a history entry.

**Remediation**

- Confirm the intended current version number and run `date +%Y-%m-%d` for the new row date (do
  not fabricate historical dates — note `(date unknown)` or check commit history if backfilling an
  undated prior change).
- Update the header or append the missing Version History row so both match exactly.
- Re-run **Workflow 3 — Validate** to verify `VR-CONST-10` passes.

---

## Failure Mode 4 — Missing or Outdated §2.6 Rules

**Symptom**

Validation fails `VR-CONST-09`: one or more of the four §2.6 pillars is missing from
`specs/constitution.md` (permanent `specs/phases/phase-<NN>/` layout, freeze-in-place rotation,
3-step phase resolution, or `≤ 1,000`-line limit on phase `plan.md` and `tasks.md`).

**Diagnosis**

Inspect `## 2` in `specs/constitution.md` for a `### 2.6` sub-section covering all four pillars.

**Remediation**

- Run **Workflow 2 — Update** to add or refresh `### 2.6 Phase Specification Layout & Line-Count
  Limits` using the wording from `templates/constitution.md.template`.
- Recommend recording the layout policy update in `specs/decisions.md` via `sdd-governance`.
- Bump the constitution version and append a dated Version History row, then re-validate.

---

## Failure Mode 5 — Unresolved Template Placeholders

**Symptom**

Validation emits `VR-CONST-A03` warnings for tokens such as `<Project Name>`, `<YYYY-MM-DD>`,
`<artefact>`, `TODO`, or `TBD`.

**Diagnosis**

Search `specs/constitution.md` for angle-bracket placeholders or draft markers:

```bash
grep -nE "<[A-Z][^>]*>|TODO|TBD" specs/constitution.md
```

**Remediation**

- Replace each placeholder with actual project rules, or remove inapplicable example sub-sections.
- Run `date +%Y-%m-%d` to replace any `<YYYY-MM-DD>` token in the Version History table.
- Re-run **Workflow 3 — Validate**.

---

## Failure Mode 6 — Active Rules Still Reference Legacy Root Rotation

**Symptom**

Validation emits `VR-CONST-A04`: rules instruct contributors to keep active tasks in root
`specs/tasks.md`, copy them to `specs/phases/phase-XX/` at phase end, and wipe the root files.

**Diagnosis**

Search for legacy copy-and-wipe instructions:

```bash
grep -nE "specs/tasks\.md|specs/validation\.md|wipe|rotate.*root" specs/constitution.md
```

Distinguish between:
- **Valid:** Mentioning root `specs/tasks.md` strictly as Step 3 legacy fallback in §2.6 or in
  historical Version History rows.
- **Stale:** Active instructions treating root `specs/tasks.md` or `specs/validation.md` as the
  current phase working files.

**Remediation**

- Update stale active instructions to reference permanent `specs/phases/phase-<NN>/tasks.md` and
  `specs/phases/phase-<NN>/validation.md` (with Step 3 fallback reserved for legacy repos).
- Do **not** rewrite historical Version History entries; append a new row describing the update.

---

## See Also

- [`schema-and-validation.md`](schema-and-validation.md) — full `VR-CONST-*` rule list and report
  template
- [`../templates/constitution.md.template`](../templates/constitution.md.template) — canonical
  template with §1–§10 and §2.6
- [`../SKILL.md`](../SKILL.md) — Create, Update, and Validate workflow procedures
