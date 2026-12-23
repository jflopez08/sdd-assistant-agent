# SKILL.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `SKILL.md` itself is copied.

## Purpose

The primary structural template for any new Bob skill. Defines the full SKILL.md file format:
YAML frontmatter with required metadata fields, and a markdown body with operating instructions,
workflow steps, templates reference, companion skills, and subagent usage patterns.

Use this template when creating a new skill from scratch. For a skill that fits a narrower shape,
start from a variant instead: `SKILL.core.md` (workflow-stage skill), `SKILL.specialized.md`
(scenario-specific troubleshooting skill), or `SKILL.minimal.md` (small single-purpose skill).
Each variant has its own `.doc.md` authoring aid.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<skill-name>` | `name:` field, all body references | Kebab-case skill name matching the directory name (e.g. `my-skill`) |
| `<One-to-three sentence description…>` | `description:` field | Skill description including primary trigger phrases |
| `"Product Excellence Office"` | `metadata.author` | Not a placeholder; keep the value exactly as shown |
| `"1.0.0"` | `metadata.version` | Initial semantic version string (quoted, three-part) |
| `<Human-Readable Skill Name>` | `metadata.display_name` | Title-cased display name shown in the skill catalogue |
| `<One sentence — what the skill does. Ends with a period.>` | `metadata.short_description` | One-sentence catalogue description |
| `<icon-name>` | `metadata.iconName` | Icon identifier (e.g. `tools`, `notebook`, `star`) |
| `<Trigger phrase N>` | `metadata.example_prompts` | Five representative trigger phrases |
| `false` / `true` | `metadata.uses_subagents` | Default `false`; set to `true` if the skill delegates work to subagents (delegation is then mandatory) |
| `<Skill Display Name>` | H1 heading | Same as `display_name` |
| Operating Assumptions list | Operating Assumptions section | Invariants the skill assumes |
| Mandatory Rules table | Mandatory Rules section | Non-negotiable constraints the skill enforces |
| `<Step Title>` and step descriptions | Workflow section | Concrete, imperative workflow steps |
| `<template-file>` | Templates table | Template files listed in the `templates/` folder |
| `<companion-skill-N>` | Companion Skills table | Names of skills invoked alongside this skill |

---

## Authoring Rules

### 500-line limit

The finished SKILL.md (frontmatter plus body) must not exceed **500 lines**. When prose grows
past that limit, move it into `references/` and link to it from the body.

### Allowed optional frontmatter fields

After `uses_subagents`, you may add only these optional fields:

| Field | Form | Default |
|-------|------|---------|
| `argument-hint` | `"[hint text]"` | none |
| `user-invocable` | `true` / `false` | `true` |
| `disable-model-invocation` | `true` / `false` | `false` |

No other custom metadata fields are allowed without a constitution update.

### `uses_subagents` consistency

`metadata.uses_subagents` is a native YAML boolean and must agree with the rest of the skill:

The template ships with `uses_subagents: false` (the safe default) and two pre-written conditional
comment blocks. Delegation is mandatory when the flag is `true` and absent when it is `false`:

- `true`: the author MUST (1) unwrap the bold row from the comment after the Mandatory Rules table
  and place it under the first row, (2) unwrap the `## Subagent Delegation` section from the
  comment before `## Companion Skills and Agent Personas` and replace every placeholder,
  (3) keep and fill the `### Subagent Usage Patterns` block, and (4) add
  `references/subagent-guide.md`. `validate-skill.sh` check 8 fails if the guide is missing.
- `false`: the author deletes both pre-written comment blocks entirely, including the comment
  text, and replaces the `### Subagent Usage Patterns` block content with the single line
  `N/A — this skill runs entirely in the main context.` `validate-skill.sh` check 9 warns if
  the literal `spawn_subagent` still appears anywhere in the body, comments included.

When a subagent guide exists, its openers are checked by `validate-skill.sh` check 10 and by
`ci-validate-openers.sh`.

### `ask_followup_question` is mandatory

Every skill's Mandatory Rules table keeps the first row, which requires the skill to call
`ask_followup_question` whenever it presents options or needs approval before the next step.
Do not delete or weaken it; add skill-specific rules below it.

Example of the required first row:

```markdown
| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| <Rule 2> | <Anti-pattern> |
```

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<skill-name>/` and place
   this template at `skills/<tier>/<skill-name>/SKILL.md`. The installer copies the skill to the
   user's skills directory; do not copy files there by hand.
2. Replace all `<…>` placeholders with project-specific content.
3. Keep `uses_subagents: false` unless the skill delegates work. If it does, set it to `true`,
   unwrap both pre-written blocks (the bold Mandatory Rules row and `## Subagent Delegation`),
   and add a `references/subagent-guide.md` using the companion template. If it does not,
   delete both blocks and their comments.
4. Update the `## Workflow` section to describe the actual steps the skill executes.
5. Keep the optional sections (`Templates`, `Input Format`, `Output Location`, `Output Format`,
   `Worked Example`) only when they apply; delete the rest along with their HTML comments.
6. Delete the FRONTMATTER RULES comment lines and the PORTABILITY CONTRACT comment block.
7. Validate the frontmatter is valid YAML and run `scripts/validate-skill.sh` before publishing.
8. Do not copy this `.doc.md` file into the skill.

---

## Provenance

Source file: upstream skill directory under `external-references/` (removed in Phase 03; recoverable at tag `v1.1.0` — see `specs/decisions.md` DEC-P09)

This template was derived from the upstream skill SKILL.md. All source-specific content
(skill name, description, workflow steps, companion skills) has been replaced with neutral
`<placeholder>` tokens. The YAML frontmatter structure and markdown body layout are preserved.
In Phase 03 it was reworked to add the Mandatory Rules `ask_followup_question` row, the
portability contract, and the optional-field and 500-line guidance documented above.

---

## Validation Expectations

- `name:` value must be kebab-case and match the skill's directory name.
- `description:` must be a non-empty single-line inline string; do not use `>-` / `>` / `|` YAML block scalars.
- `metadata.author` must be exactly `"Product Excellence Office"`.
- `metadata.version` must be a quoted three-part semver string (e.g. `"1.0.0"`).
- `metadata.example_prompts` must contain at least three items.
- `metadata.uses_subagents` must be a boolean (`true` or `false`) and must be consistent with the
  body and with the presence of `references/subagent-guide.md`.
- Only the optional fields listed above may follow `uses_subagents`.
- The finished file must not exceed 500 lines.
- The Mandatory Rules table must keep the `ask_followup_question` row.
- The file must start with `---` (YAML front-matter delimiter).
- No source-skill-specific content should remain in a derived skill.
