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

## 5 — Subagent-Free Compliance

- [ ] Frontmatter omits any subagent-flag field (skills execute directly in the main context)
- [ ] Body contains no subagent-spawning tool calls or delegation instructions
- [ ] No subagent guide or companion catalogue reference file exists under `references/`
- [ ] Body contains no subagent-delegation or combined companion skills and agent personas section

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
- [ ] No separate companion catalogue file is added under `references/` (use `references/cross-skill-map.md` when mapping multiple skills)

## 10 — Tier-Specific Items

### Core tier

- [ ] **Position in the Workflow** section is present and populated
- [ ] **Hand-off** section states what the skill produces and when to move on
- [ ] **Companion Skills** section lists companions by name only

### Specialized tier

- [ ] **Use When** section lists specific symptoms, artefacts, or requests
- [ ] **Do Not Use When** section names the better-suited skill for look-alike cases
- [ ] **Routed From** section names upstream skills by name only
