# references/cross-skill-map.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `cross-skill-map.md` itself is copied.

## Purpose

Provides a single map of how a skill and its companions fit together. Part 1 lists the core
lifecycle in workflow order, with a hand-off artifact for each stage. Part 2 lists the
scenario-triggered specialized skills. A text-art lifecycle matrix and a quick-reference table
complete the map. A "Companion linkage rules" block states that skills are referenced by name
only and that no skill requires another to run. The block matches the one in
`companion-skills.md`.

Use this template when a skill has three or more companions and users need one place to see
which skill to invoke at each lifecycle moment.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<skill-name>` | Title, intro, linkage rules, Part 1, matrix | The name of the skill this file belongs to |
| `<core-companion-N>` | Part 1, lifecycle matrix, Quick Reference | Kebab-case name of a core companion skill |
| `<specialized-companion-N>` | Part 2, lifecycle matrix, Quick Reference | Kebab-case name of a specialized companion skill |
| `"<trigger phrase>"` | Trigger phrase(s) column | Quoted phrases that invoke each skill |
| `<Lifecycle moment>` | Part 1 | The workflow moment when the skill is invoked |
| `<Artifact>` | Part 1, hand-off column | The file, report, or summary passed between the skills |
| `<Scenario trigger>` | Part 2 | The condition that makes the specialized skill relevant |
| Lifecycle matrix text | Code block | Text-art flow showing when each skill is invoked |
| `<Situation N>` | Quick Reference table | Concrete scenario description |

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<name>/` and place this
   file at `skills/<tier>/<name>/references/cross-skill-map.md`. The installer copies the skill
   to the user's skills directory; do not copy files there by hand.
2. Delete the `TEMPLATE NOTES` comment block at the top of the copied file.
3. Replace `<skill-name>` with the skill's kebab-case name.
4. Fill Part 1 with the core lifecycle, one row per stage, in workflow order.
5. Fill Part 2 with the specialized skills and their scenario triggers. Remove Part 2 if the
   skill has no specialized companions.
6. Draw the lifecycle matrix so it shows every skill from both parts.
7. Fill the Quick Reference table with concrete scenarios and their recommended skills.
8. Keep the "Companion linkage rules" block unchanged unless the skill has a documented
   exception.
9. Keep the `## Contents` section (DEC-15-07): the heading is exactly `## Contents`, it sits after
   the introduction and its `---`, lists every `##` heading that follows, and ends with one `---`.
   If you remove Part 2 or rename a heading, edit the Contents entries to match. Em-dashes in
   headings become a double hyphen in the anchor (`#part-1--core-lifecycle`).

---

## Provenance

Source file: upstream cross-skill-map reference under `external-references/` (removed in Phase 03; recoverable at tag `v1.1.0` — see `specs/decisions.md` DEC-P09)

This template was derived from the upstream cross-skill map. All source-specific skill names,
paths, trigger phrases, and lifecycle matrix content have been replaced with neutral
`<placeholder>` tokens. In Phase 03 (T03-06) it was reworked into a core-lifecycle part and a
scenario-triggered specialized part. Tier-folder grouping and any "exists in `skills/`" check
were removed, and the linkage rules block was added.

---

## Validation Expectations

- The `## Contents` section is present, lists every following `##` heading, resolves with GitHub
  slug rules, and ends with `---`.
- Every companion listed in `references/companion-skills.md` appears in this map.
- The lifecycle matrix shows every skill from both parts at its lifecycle moment.
- Skills are referenced by name only. No tier-folder paths and no absolute paths appear in the
  authored file, and nothing implies a check that a skill exists in a repository folder.
- The "Companion linkage rules" block is present and matches the one in `companion-skills.md`.
- The Quick Reference table covers the most common "which skill do I use?" decisions.
- No source-skill-specific references appear in a derived file.
