# SKILL.specialized.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `SKILL.specialized.md` (renamed to `SKILL.md`) is copied.

## Purpose

The variant template for a **specialized** skill: a scenario-specific troubleshooting skill that is
invoked only when a particular kind of evidence or symptom is present (for example, a specific
artefact type). It extends the base `SKILL.md` template with three tier-specific sections:

- **Use When** — the concrete symptoms, artefacts, or requests that make this skill the right one.
- **Do Not Use When** — look-alike situations that belong to another skill, named by skill name.
- **Routed From** — the upstream skills or user actions that normally lead here.

Use this variant when mis-routing is a risk and the skill must state its trigger boundaries. For a
stage in the standard flow use `SKILL.core.md`; for a small single-purpose skill use
`SKILL.minimal.md`; for anything else use the base `SKILL.md`.

---

## Variables / Placeholders

All placeholders from the base template apply (see `SKILL.md.doc.md`). Variant-specific ones:

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<Condition N>` | Use When | Specific symptoms, artefacts, or requests that select this skill |
| `<Exclusion N>` | Do Not Use When | Similar situations handled elsewhere; name the better skill |
| `<upstream-skill>` | Routed From table | Name of an upstream skill (no path) |
| Routed From rows | Routed From table | Why each upstream skill or the user routes here |
| `<companion-skill-1>` | Companion Skills and Agent Personas section | Names of skills invoked alongside this skill |

---

## Authoring Rules

### 500-line limit

The finished SKILL.md (frontmatter plus body) must not exceed **500 lines**. Move excess prose
into `references/` and link to it.

### Allowed optional frontmatter fields

After `uses_subagents`, only these optional fields are allowed: `argument-hint: "[hint text]"`,
`user-invocable: true` (default), and `disable-model-invocation: false` (default). No other custom
fields are allowed without a constitution update.

### `uses_subagents` consistency

- `true`: the author MUST unwrap both pre-written comment blocks (the bold row after the
  Mandatory Rules table, and the `## Subagent Delegation` section before the companion skills
  section), replace every placeholder, keep and fill the `### Subagent Usage Patterns` block,
  and add `references/subagent-guide.md` (`validate-skill.sh` check 8).
- `false`: delete both pre-written comment blocks entirely, including their comment text, and
  keep only the line `N/A — this skill runs entirely in the main context.`
  (`validate-skill.sh` check 9 warns if the literal `spawn_subagent` appears anywhere in the
  body, comments included).

The template ships with `uses_subagents: false`, the two conditional blocks, and the N/A line
already in place.

### `ask_followup_question` is mandatory

The first row of the Mandatory Rules table is inherited from the base template and must be kept.
It requires the skill to call `ask_followup_question` when presenting options or when approval is
needed, for example when the artefact is ambiguous and the user must pick how to proceed:

```markdown
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
```

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<skill-name>/` (the tier
   for this variant is `specialized`) and place this template at
   `skills/<tier>/<skill-name>/SKILL.md`. The installer copies it; do not copy files by hand.
2. Replace all `<…>` placeholders.
3. Make Use When specific enough that generic requests do not activate the skill.
4. In Do Not Use When, name the better-suited skill by name only.
5. In Routed From, name upstream skills by name only.
6. Copy optional base sections (Templates, Input Format, Output Location, Output Format,
   Worked Example) from `SKILL.md` only when needed.
7. Delete the FRONTMATTER RULES comment lines, the VARIANT comment, and the PORTABILITY CONTRACT
   comment block.
8. Run `scripts/validate-skill.sh` before publishing.

---

## Provenance

Authored in Phase 03 (T03-03) as a variant of the reworked base `SKILL.md` template. It inherits
the base frontmatter, portability contract, and Mandatory Rules row.

---

## Validation Expectations

- Frontmatter follows the Constitution §1.1 field order and parses as valid YAML.
- `metadata.version` is a quoted three-part semver string.
- The Mandatory Rules table keeps the `ask_followup_question` row.
- The three tier-specific sections (Use When, Do Not Use When, Routed From) are present and
  populated.
- No tier-folder paths (`skills/core`, `skills/specialized`), absolute paths, or links outside the
  skill's own directory appear in the finished skill.
- The finished file does not exceed 500 lines.
