# references/companion-skills.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `companion-skills.md` itself is copied.

## Purpose

Provides a core-oriented catalogue of the companion skills relevant to a skill's workflows.
Core companions are listed with a hand-off artifact column; specialized companions are listed
in a separate table with scenario triggers. A "Companion linkage rules" block states that
skills are referenced by name only and that no skill requires another to run.

Use this template when your skill has two or more companion skills that users should know how
to invoke alongside it.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<skill-name>` | Title, intro paragraph, linkage rules | The name of the skill this file belongs to |
| `<core-companion-N>` | Core table, section headings, Quick Reference | Kebab-case name of a core companion skill |
| `<specialized-companion-N>` | Specialized table, Quick Reference | Kebab-case name of a specialized companion skill |
| `<Domain>` | Core table | Domain area of the companion |
| `<When to invoke>` | Core table, Quick Reference | The workflow moment when the companion is invoked |
| `<Artifact>` | Core table, hand-off column | The file, report, or summary passed between the skills |
| `<Scenario trigger>` | Specialized table | The condition that makes the specialized skill relevant |
| `<Use when>` / `<Do not use when>` | Specialized table | Situations where the skill does and does not apply |
| `<Brief description…>` | `**Purpose:**` lines | One sentence describing what the companion does |
| `"<phrase-N>"` | `**Trigger phrases:**` lines | Quoted example phrases that invoke the companion |
| Example invocation text | `**Example invocation:**` blocks | A concrete prompt the user would type |

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<name>/` and place this
   file at `skills/<tier>/<name>/references/companion-skills.md`. The installer copies the skill
   to the user's skills directory; do not copy files there by hand.
2. Delete the `TEMPLATE NOTES` comment block at the top of the copied file.
3. Fill in the core companion table and one `###` section per core companion.
4. Fill in the specialized companion table. Remove it if the skill has no specialized companions.
5. Keep the "Companion linkage rules" block unchanged unless the skill has a documented
   exception.
6. Update the Quick Reference table so it lists every companion in both tables.
7. Keep the `## Contents` section (DEC-15-07): the heading is exactly `## Contents`, it sits after
   the introduction and its `---`, lists every `##` heading that follows, and ends with one `---`.
   If you add, remove, or rename a section (for example by dropping the specialized table), edit
   the Contents entries to match.

---

## Provenance

Source file: upstream companion-skills reference under `external-references/` (removed in Phase 03; recoverable at tag `v1.1.0` — see `specs/decisions.md` DEC-P09)

This template was derived from the upstream companion-skills reference. All source-specific
companion skill names, workflow context, and invocation examples have been replaced with neutral
`<placeholder>` tokens. In Phase 03 (T03-05) it was reworked to be core-oriented and to add the
hand-off artifact column, the specialized-skills table, and the linkage rules block.

---

## Validation Expectations

- The `## Contents` section is present, lists every following `##` heading, resolves with GitHub
  slug rules, and ends with `---`.
- Every companion listed in the authored skill's `## Companion Skills` table has an entry in
  this file.
- Companions are referenced by name only. No `skills/core/` or `skills/specialized/` paths and
  no absolute paths appear in the authored file.
- The "Companion linkage rules" block is present.
- The Quick Reference table has one row per companion.
- No source-skill-specific references appear in a derived file.
