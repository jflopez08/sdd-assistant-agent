# SKILL.minimal.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `SKILL.minimal.md` (renamed to `SKILL.md`) is copied.

## Purpose

The variant template for a **minimal** skill: a small, single-purpose skill that needs only
frontmatter, a one-paragraph description, a short Mandatory Rules table, and a short numbered
workflow. It omits the Operating Assumptions section, the optional base sections, and the
Companion Skills section.

Use this variant when the whole workflow fits on a short page. If it needs more, switch to the base
`SKILL.md` and move detail into `references/`. If the skill has no reference documents, keep the
`references/` directory tracked by adding a zero-byte `references/.gitkeep` file.

---

## Variables / Placeholders

All placeholders from the base template apply (see `SKILL.md.doc.md`). Variant-specific ones:

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<Trigger phrase N>` | `metadata.example_prompts` | Three representative trigger phrases (this variant ships three, not five) |
| `<Rule 2>` / `<Anti-pattern>` | Mandatory Rules table | A skill-specific rule and its anti-pattern, or delete the row |
| `<Step N — …>` | Workflow list | Concrete, imperative actions in a short numbered list |

---

## Authoring Rules

### 500-line limit

The finished SKILL.md (frontmatter plus body) must not exceed **500 lines**. A minimal skill
should stay far below it; if it grows, move to the base template and use `references/`.

### Allowed optional frontmatter fields

After `uses_subagents`, only these optional fields are allowed: `argument-hint: "[hint text]"`,
`user-invocable: true` (default), and `disable-model-invocation: false` (default). No other custom
fields are allowed without a constitution update.

### `uses_subagents` consistency

The template ships with `uses_subagents: false` and carries no pre-written bold row, no
`## Subagent Delegation` section, and no Subagent Usage Patterns section. Delegation is mandatory
for any skill that sets `uses_subagents: true`, so a skill with delegatable work MUST switch to
`SKILL.md`, `SKILL.core.md`, or `SKILL.specialized.md`, which carry the pre-written blocks, and add
`references/subagent-guide.md` (`validate-skill.sh` check 8). The two retained comments in this
variant do not contain the literal `spawn_subagent`, because `validate-skill.sh` check 9 warns if
it appears in the body while the flag is `false`.

### `ask_followup_question` is mandatory

The first row of the Mandatory Rules table is inherited from the base template and must be kept,
even in a short skill. It requires the skill to call `ask_followup_question` when presenting
options or when approval is needed:

```markdown
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
```

---

## Usage Instructions

1. Create the skill under its tier folder and place this template at
   `skills/<tier>/<skill-name>/SKILL.md`. The installer copies it; do not copy files by hand.
2. Replace all `<…>` placeholders; keep at least three `example_prompts`.
3. Keep the Mandatory Rules first row; add a second row only if the skill needs one.
4. Write the workflow as a short numbered list.
5. If there are no reference documents, add an empty `references/.gitkeep`.
6. Delete the FRONTMATTER RULES comment lines, the VARIANT comment, and the PORTABILITY CONTRACT
   comment block.
7. Run `scripts/validate-skill.sh` before publishing.

---

## Provenance

Authored in Phase 03 (T03-03) as a variant of the reworked base `SKILL.md` template. It inherits
the base frontmatter, portability contract, and Mandatory Rules row.

---

## Validation Expectations

- Frontmatter follows the Constitution §1.1 field order and parses as valid YAML.
- `metadata.version` is a quoted three-part semver string.
- `metadata.example_prompts` contains at least three items.
- The Mandatory Rules table keeps the `ask_followup_question` row.
- No tier-folder paths (`skills/core`, `skills/specialized`), absolute paths, or links outside the
  skill's own directory appear in the finished skill.
- The finished file does not exceed 500 lines.
