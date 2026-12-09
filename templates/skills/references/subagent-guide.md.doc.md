# references/subagent-guide.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `subagent-guide.md` itself is copied.

## Purpose

Provides a persona inventory table, the required opener format, a Validation subsection, and
full call patterns, variable tables, output schemas, verification scripts, and failure modes for
all agent personas that can be spawned from a skill's workflows via `spawn_subagent`.

Use this template when your skill sets `uses_subagents: true` in SKILL.md and delegates work
to one or more named agent personas. Each persona gets its own section.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<skill-name>` | Title, intro, Validation | The name of the skill this document belongs to |
| `<persona-name>` | Required opener format | Left as a literal placeholder; each call pattern replaces it with a real persona name |
| Persona inventory rows | Persona inventory | Keep only the personas the skill spawns; names only, no file paths |
| `<persona-1-name>` | Section heading, call pattern | Snake-case or kebab-case name of the first subagent persona |
| `<persona-2-name>` | Section heading, call pattern | Name of the second persona |
| `<persona-3-name>` | Section heading, call pattern | Name of the third persona (e.g. a git runner) |
| `<One sentence describing…>` | Each persona section intro | What the persona does and when it is spawned |
| `<condition>` | When to Spawn | The runtime condition that triggers spawning |
| Instruction text inside `description:` | Call Pattern | Exact instructions passed to the subagent |
| `${variable1}`, `${variable2}` | Call Pattern template literals | Variables interpolated before the call |
| `<path/to/file-N>` | Call Pattern, Verification | Paths the subagent writes |
| `<summary_field>` | JSON schema | Name of the summary field in the return JSON |
| `variable1`, `variable2` | Variables table | Variable names and their sources |
| Verification bash block | Verification After Return | Commands to confirm files were written |

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<name>/` and place this
   file at `skills/<tier>/<name>/references/subagent-guide.md`. The installer copies the skill
   to the user's skills directory; do not copy files there by hand.
2. Delete the `TEMPLATE NOTES` comment block at the top of the copied file.
3. Trim the persona inventory table to the personas the skill spawns. Reference personas by name
   only.
4. Add one top-level `## <persona-name>` section per delegatable agent persona.
5. For each persona, fill in: When to Spawn, Call Pattern, Variables table, Verification, Failure Modes.
6. The `description:` string in each Call Pattern is the exact text passed to `spawn_subagent`.
   Write it as if addressing the subagent directly (imperative, specific, constrained).
7. Begin every `description:` with the canonical opener
   (`**Act as the <persona-name> agent persona.**`). The "Required opener format" and
   "Validation" sections document the exact rule; keep them unchanged.
8. Every call pattern must include a JSON return schema with `"warnings": []`.
9. Remove persona sections for agents the skill does not use.
10. Run `scripts/validate-skill.sh` (check 10) and `scripts/ci-validate-openers.sh`. Persona
    lookup is recursive under `agent_personas/`, so tier subfolders are supported.
11. Regenerate the `## Contents` entries (DEC-15-07) after replacing the placeholder persona
    headings: one entry per `##` heading, anchors by GitHub slug rules, one trailing `---`.
12. Keep the "When to Spawn" wording mandatory: delegation is required for the designated work,
    and inline execution is permitted only as the failure fallback (persona not installed, or a
    subagent failed or returned a malformed result twice), reported to the user with the reason.
    Do not reintroduce a choice to "do it inline".

---

## Provenance

Source file: upstream subagent-guide reference under `external-references/` (removed in Phase 03; recoverable at tag `v1.1.0` — see `specs/decisions.md` DEC-P09)

This template was derived from the upstream subagent guide. All source-specific agent personas
and their concrete call patterns have been replaced with neutral `<placeholder>` sections. The
section structure, call pattern format, variable table, and verification patterns are preserved.
In Phase 03 (T03-07) it was reworked to add the persona inventory table, the required opener
format, and the Validation subsection that names `validate-skill.sh` check 10 and
`ci-validate-openers.sh`.

---

## Validation Expectations

- The `## Contents` section is present, lists every following `##` heading, resolves with GitHub
  slug rules, and ends with `---`.
- Each "When to Spawn" section states that delegation is mandatory and allows inline execution
  only as a reported failure fallback.
- Every agent persona listed in `SKILL.md`'s `### Subagent Usage Patterns` section must have
  a corresponding section in this file.
- Personas are referenced by name only; no `agent_personas/` paths and no absolute paths appear
  in the authored file.
- Every `description:` block opens with the canonical opener and names a persona that exists
  under `agent_personas/` (checked by `validate-skill.sh` check 10 and
  `ci-validate-openers.sh`).
- Each section must include: When to Spawn, Call Pattern, Variables table, and Failure Modes.
- Every Call Pattern `description:` must include explicit constraints (which paths the subagent
  may and may not write).
- Every Call Pattern must specify a JSON return schema with at least `"warnings": []`.
- No source-skill-specific persona names or paths should appear in a derived file.
