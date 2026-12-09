# Skill Quality Checklist

Use this checklist when enhancing or reviewing an existing skill. Work through every section.
A checked item means the skill satisfies that criterion; an unchecked item is a required fix.

## 1 — Frontmatter Completeness and Field Order

- [ ] File starts with `---` (YAML delimiter, nothing on the same line)
- [ ] `name:` present; kebab-case; matches the containing directory name exactly
- [ ] `description:` present; non-empty; no colon (`:`) that breaks YAML parsing
- [ ] `metadata.author:` is exactly `"Product Excellence Office"`
- [ ] `metadata.version:` is a quoted three-part semver string (e.g. `"1.0.0"`)
- [ ] `metadata.display_name:` present; Title Case; human-readable
- [ ] `metadata.short_description:` one sentence; ends with a period; no markdown
- [ ] `metadata.iconName:` non-empty
- [ ] `metadata.example_prompts:` flat list of 3–5 items; no nested lists
- [ ] No tabs in YAML; indented with two spaces

## 2 — Trigger Phrases

- [ ] `description:` includes at least three representative trigger phrases
- [ ] Trigger phrases are specific enough to avoid false positives
- [ ] No PII in trigger phrases or `example_prompts` items

## 3 — Body Structure and Line Budget

- [ ] File is under 500 lines total (frontmatter + body)
- [ ] Body lines are under 100 characters where practical
- [ ] All code blocks carry a language identifier (e.g. ` ```bash`, ` ```yaml`)
- [ ] Top-level headings use `##`; sub-sections use `###`; deeper nesting avoided
- [ ] Excess prose moved to `references/` and linked from the body

## 4 — Mandatory Rules Table

- [ ] Mandatory Rules table is present
- [ ] First row requires `ask_followup_question` when presenting options or needing approval
- [ ] No option-presenting step proceeds without calling `ask_followup_question`
- [ ] If `uses_subagents: true`: table contains the bold mandatory delegation row (`**YOU MUST ALWAYS OFFLOAD…**`)

## 5 — `uses_subagents` Consistency

- [ ] `metadata.uses_subagents:` is a boolean (`true` or `false`), not a string
- [ ] If `true`: `references/subagent-guide.md` exists; `### Subagent Usage Patterns` block present
- [ ] If `false`: body contains no `spawn_subagent`; block reads `N/A — this skill runs entirely in the main context.`
- [ ] If `true`: `## Subagent Delegation` section is present in the body
- [ ] If `true`: `## Subagent Delegation` section contains the mandatory offload instruction (`spawn_subagent` call with the named agent persona)

## 6 — Output Contract

- [ ] Skill states what it produces (file, report, inline response, etc.)
- [ ] Output location is documented when the skill writes files
- [ ] Output format is defined (markdown structure, table, prose, etc.)

## 7 — Portability and Platform Neutrality

- [ ] No absolute paths anywhere in the body (use relative paths and `~` conventions)
- [ ] No tier-folder paths (`skills/core/`, `skills/specialized/`) in the body
- [ ] No links outside the skill's own directory
- [ ] No checks that imply a skill must exist in a specific repository folder
- [ ] No platform-specific commands without a platform-neutral fallback or note

## 8 — `references/` Directory

- [ ] `references/` directory exists (with at least a `references/.gitkeep` when empty)
- [ ] Every file linked from the body exists in `references/`
- [ ] No file in `references/` is linked from outside the skill's own directory
- [ ] Every reference file in `references/` contains a valid `## Contents` section (DEC-15-07)

## 9 — Companion Mentions

- [ ] Companion skills are referenced by name only (no paths, no directory prefixes)
- [ ] `references/companion-skills.md` is present when the skill lists companions

## 10 — Tier-Specific Items

### Core tier

- [ ] **Position in the Workflow** section is present and populated
- [ ] **Hand-off** section states what the skill produces and when to move on
- [ ] **Companion Skills** section lists companions by name only

### Specialized tier

- [ ] **Use When** section lists specific symptoms, artefacts, or requests
- [ ] **Do Not Use When** section names the better-suited skill for look-alike cases
- [ ] **Routed From** section names upstream skills by name only
