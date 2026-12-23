---
# FRONTMATTER RULES (Constitution §1.1)
# - Field order is mandatory: name → description → metadata (author, version,
#   display_name, short_description, iconName, example_prompts, uses_subagents).
# - metadata.author must always be exactly: "Product Excellence Office"
# - metadata.version must be a quoted three-part semver string, e.g. "1.0.0"
# - After uses_subagents, you MAY add these optional fields (no others):
#     argument-hint: "[hint text]"
#     user-invocable: true        # default true
#     disable-model-invocation: false   # default false
# - Total SKILL.md length must not exceed 500 lines (frontmatter + body).
#   If prose grows beyond that limit, move it to references/ and link here.
name: <skill-name>
description: <One-to-three sentence description of what this skill does and when to invoke it. Include the primary trigger phrases so the skill activator can match them. Keep it on a single inline line (no >- block scalar).>
metadata:
  author: "Product Excellence Office"
  version: "1.0.0"
  display_name: <Human-Readable Skill Name>
  short_description: <One sentence — what the skill does. Ends with a period.>
  iconName: <icon-name>
  example_prompts:
    - "<Trigger phrase 1>"
    - "<Trigger phrase 2>"
    - "<Trigger phrase 3>"
  uses_subagents: false
---

<!--
VARIANT: MINIMAL
  Use this variant for a small, single-purpose skill that needs only frontmatter and a short
  body. If the skill has no reference documents, keep an empty references/ directory by adding
  a zero-byte references/.gitkeep file so the directory is tracked and installed.

PORTABILITY CONTRACT
  - This skill must be self-contained. Do not link to files outside this skill's
    own directory (i.e. outside ~/.bob/skills/<skill-name>/).
  - Do not reference absolute machine paths or tier-folder paths.
  - Refer to other skills by name only; never by directory path.
-->

# <Skill Display Name>

<One paragraph describing what this skill does, who it is for, and what it produces.>

---

## ⚠️ Mandatory Rules

<!--
Keep this table short. The first row is inherited from the base template and must be kept.
This variant has no delegation row: a skill that delegates work must use a variant that carries it.
-->

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| <Rule 2> | <Anti-pattern> |

---

## Workflow

<!--
Describe the workflow in a few numbered steps. If it needs more than a short page,
switch to the base SKILL.md template and move detail into references/.
-->

1. <Step 1 — concrete, imperative action.>
2. <Step 2 — concrete, imperative action.>
3. <Step 3 — concrete, imperative action.>

<!--
This skill runs entirely in the main context (uses_subagents: false). This variant carries no
subagent delegation section. A skill with delegatable work MUST switch to a template variant
that carries the Subagent Delegation section (SKILL.md, SKILL.core.md, or SKILL.specialized.md).
-->
