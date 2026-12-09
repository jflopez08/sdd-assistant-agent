# references/troubleshooting.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `troubleshooting.md` itself is copied.

## Purpose

Documents common failure modes for a skill, with diagnostic steps and remediation actions for
each. Provides a repeatable structure for up to five (or more) failure modes, each with a
Symptom, Diagnosis, and Remediation block.

Use this template when your skill has recurring failure modes that users or agents may encounter.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<skill-name>` | Title, intro, See Also section | The name of the skill this document belongs to |
| `<Failure Mode Title>` | Each section heading | Short descriptive title of the failure (e.g. "Missing `specs/` Folder") |
| Symptom description | `**Symptom**` paragraphs | What the user or agent observes; include error messages |
| Diagnostic step descriptions | `**Diagnosis**` numbered lists | Concrete commands or checks to confirm the failure |
| `<diagnostic command>` | Bash blocks within Diagnosis | The shell command to run for diagnosis |
| Remediation descriptions | `**Remediation**` bullet lists | Concrete fix actions, with commands where applicable |
| `<fix command>` | Bash blocks within Remediation | The shell command to apply the fix |
| `<path/to/file>` | `git checkout` remediation commands | The path of the file to restore |

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<name>/` and place this
   file at `skills/<tier>/<name>/references/troubleshooting.md`. The installer copies the skill
   to the user's skills directory; do not copy files there by hand.
2. Delete the `TEMPLATE NOTES` comment block at the top of the copied file.
3. Replace `<skill-name>` in the title and intro with your skill's name.
4. Replace the five `## Failure Mode N — <Title>` sections with the actual failure modes
   encountered during testing or operation of your skill.
5. For each failure mode: fill in a concrete Symptom description, at least two Diagnosis steps
   with commands, and at least one Remediation action.
6. Add more failure mode sections as needed; remove unused placeholder sections.
7. Update the `## See Also` links at the bottom to reference the relevant companion files for
   your skill.
8. Regenerate the `## Contents` entries (DEC-15-07) after replacing the placeholder headings: one
   entry per `##` heading (including `## See Also`), anchors by GitHub slug rules (an em-dash
   becomes a double hyphen), one trailing `---`. Delete the regenerate-reminder comment.

---

## Provenance

Source file: upstream troubleshooting reference under `external-references/` (removed in Phase 03; recoverable at tag `v1.1.0` — see `specs/decisions.md` DEC-P09)

This template was derived from the upstream troubleshooting reference. All source-specific
failure modes have been replaced with neutral `<placeholder>` sections. The Symptom / Diagnosis
/ Remediation structure and See Also format are preserved. In Phase 03 (T03-08) it was updated
to align with the repository authoring flow.

---

## Validation Expectations

- The `## Contents` section is present, lists every following `##` heading, resolves with GitHub
  slug rules, and ends with `---`.
- The file must contain at least three `## Failure Mode N` sections.
- Each section must contain a `**Symptom**`, `**Diagnosis**`, and `**Remediation**` sub-section.
- Diagnosis sections must include at least one shell command in a bash block.
- The `## See Also` section must link to at least one companion reference.
- No `skills/core/` or `skills/specialized/` paths and no absolute paths appear in the authored file.
- No source-skill-specific failure modes or paths should appear in a derived file.
