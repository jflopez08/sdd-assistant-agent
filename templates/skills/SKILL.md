---
# FRONTMATTER RULES (Constitution §1.1)
# - Field order is mandatory: name → description → metadata (author, version,
#   display_name, short_description, iconName, example_prompts).
# - metadata.author must always be exactly: "Product Excellence Office"
# - metadata.version must be a quoted three-part semver string, e.g. "1.0.0"
# - After example_prompts, you MAY add these optional fields (no others):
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
    - "<Trigger phrase 4>"
    - "<Trigger phrase 5>"
---

<!--
PORTABILITY CONTRACT
  - This skill must be self-contained. Do not link to files outside this skill's
    own directory (i.e. outside ~/.bob/skills/<skill-name>/).
  - Do not reference absolute machine paths or tier-folder paths.
  - Use relative paths within the skill directory (e.g. references/foo.md) or
    the ~/.bob/skills/ prefix convention when linking cross-skill.
-->

# <Skill Display Name>

<One paragraph describing what this skill does, who it is for, and what it produces.>

For troubleshooting common issues, see
[`references/troubleshooting.md`](references/troubleshooting.md).

---

<!-- RECOMMENDED SECTION — keep unless the skill has no meaningful preconditions. -->

## Operating Assumptions

<!--
List the invariants the skill assumes to be true before it begins.
E.g. which directories must exist, which files the skill reads, what tools must be present.
-->

- <Assumption 1 — e.g. "All spec files live in `specs/`.">
- <Assumption 2 — e.g. "The user is at the project root.">
- <Assumption 3>

---

<!-- RECOMMENDED SECTION — keep; populate with the skill's non-negotiable constraints. -->

## ⚠️ Mandatory Rules

<!--
Use this section for non-negotiable constraints the skill must enforce on every invocation.
Keep the list short — only rules whose violation would corrupt state or produce incorrect output.
-->

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| <Rule 2> | <Anti-pattern> |

---

<!-- RECOMMENDED SECTION — the primary operating workflow of this skill. -->

## Workflow

<!--
Describe the operating workflow in numbered steps. Each step should be a concrete,
imperative action that the skill takes or instructs the agent to take.
Reference any template files in templates/ or reference docs in references/ where helpful.
-->

### Step 1 — <Step Title>

<Description of what happens in this step.>

### Step 2 — <Step Title>

<Description of what happens in this step.>

### Step 3 — <Step Title>

<Description of what happens in this step.>

---

<!-- OPTIONAL SECTION — include only if this skill creates files from templates. -->

## Templates

<!--
If this skill creates files from templates, list them here with a brief purpose description.
Link to files in templates/ using relative paths.
-->

| Template | Purpose |
|----------|---------|
| [`<template-file>`](templates/<template-file>) | <What the template produces> |

---

<!-- OPTIONAL SECTION — include only if users need to provide structured input. -->

## Input Format

<!--
Describe the format of any structured input the user must provide (e.g. CSV rows,
JSON payloads, specific file paths). Omit if not applicable.
-->

<Input format description or example.>

---

<!-- OPTIONAL SECTION — include only if the skill writes output to files or locations. -->

## Output Location

<!--
Describe where output files are written, what they are named, and in what format.
Omit if output is only returned inline to the conversation.
-->

<Output location and naming convention.>

---

<!-- OPTIONAL SECTION — include only if a formal output schema or format matters. -->

## Output Format

<!--
Describe the structure of the output produced (e.g. markdown table, JSON schema,
prose narrative). Include an example if the format is non-obvious.
Omit if output is free-form prose.
-->

<Output format description or example.>

---

<!-- OPTIONAL SECTION — include a concrete end-to-end example to aid skill authors. -->

## Worked Example

<!--
Provide a concrete, anonymised example that shows the skill in action:
  1. The user's input
  2. The skill's steps
  3. The resulting output
Omit if the workflow steps are already self-explanatory.
-->

<Worked example here.>
