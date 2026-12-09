# SKILL.core.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `SKILL.core.md` (renamed to `SKILL.md`) is copied.

## Purpose

The variant template for a **core** skill: a universal, workflow-stage skill that sits inside the
standard support-ticket flow (investigate, search, respond, document). It extends the base
`SKILL.md` template with three tier-specific sections:

- **Position in the Workflow** — which stage the skill occupies and what runs before and after it.
- **Hand-off** — what the skill produces for the next stage and the condition for moving on.
- **Companion Skills** — skills used alongside this one, by name only.

Use this variant when the skill is a stage in a multi-skill flow. For a standalone skill use the
base `SKILL.md`; for a scenario-specific troubleshooting skill use `SKILL.specialized.md`; for a
small single-purpose skill use `SKILL.minimal.md`.

---

## Variables / Placeholders

All placeholders from the base template apply (see `SKILL.md.doc.md`). Variant-specific ones:

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| Position table rows | Position in the Workflow | Stage label, previous skill, next skill, expected inputs |
| `<skill name, or "—" …>` | Runs after / Runs before | A skill name only (no path), or `—` at either end of the flow |
| Hand-off table rows | Hand-off | Artefact produced, next skill name, hand-off condition |
| `<companion-skill-N>` | Companion Skills table | Names of skills invoked alongside this skill |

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
needed. The Hand-off section relies on it when the user must choose between next steps:

```markdown
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
```

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<skill-name>/` (the tier
   for this variant is `core`) and place this template at `skills/<tier>/<skill-name>/SKILL.md`.
   The installer copies it; do not copy files by hand.
2. Replace all `<…>` placeholders.
3. Fill the Position in the Workflow table, naming neighbouring skills by name only.
4. Fill the Hand-off table so the next stage knows what it receives.
5. List companion skills by name only; put call patterns in `references/companion-skills.md`.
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
- The three tier-specific sections (Position in the Workflow, Hand-off, Companion Skills) are
  present and populated.
- No tier-folder paths (`skills/core`, `skills/specialized`), absolute paths, or links outside the
  skill's own directory appear in the finished skill.
- The finished file does not exceed 500 lines.
