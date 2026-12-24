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
VARIANT: CORE
  Use this variant for a universal, workflow-stage skill that sits inside the standard
  support-ticket flow (investigate, search, respond, document). It adds three tier-specific
  sections to the base template: Position in the workflow, Hand-off, and Companion Skills.
  Other base-template optional sections (Templates, Input Format, Output Location,
  Output Format, Worked Example) may be copied from the base SKILL.md when needed.

PORTABILITY CONTRACT
  - This skill must be self-contained. Do not link to files outside this skill's
    own directory (i.e. outside ~/.bob/skills/<skill-name>/).
  - Do not reference absolute machine paths or tier-folder paths.
  - Refer to other skills by name only; never by directory path.
  - Use relative paths within the skill directory (e.g. references/foo.md).
-->

# <Skill Display Name>

<One paragraph describing what this skill does, who it is for, and what it produces.>

For troubleshooting common issues, see
[`references/troubleshooting.md`](references/troubleshooting.md).

---

<!-- TIER-SPECIFIC SECTION (core) — keep; state where this skill sits in the workflow. -->

## Position in the Workflow

<!--
Describe the stage this skill occupies in the end-to-end support flow and what must have
happened before it runs. Name neighbouring skills by name only — no paths.
-->

| Aspect | Description |
|--------|-------------|
| Stage | <e.g. "Stage 2 of 4 — knowledge search"> |
| Runs after | <skill name, or "—" if it is the first stage> |
| Runs before | <skill name, or "—" if it is the last stage> |
| Inputs expected | <what the skill needs from the previous stage or the user> |

---

<!-- RECOMMENDED SECTION — keep unless the skill has no meaningful preconditions. -->

## Operating Assumptions

<!--
List the invariants the skill assumes to be true before it begins.
E.g. which directories must exist, which files the skill reads, what tools must be present.
-->

- <Assumption 1 — e.g. "The case identifier has been provided by the user.">
- <Assumption 2 — e.g. "Read-only access to the ticketing system is available.">
- <Assumption 3>

---

<!-- RECOMMENDED SECTION — keep; populate with the skill's non-negotiable constraints. -->

## ⚠️ Mandatory Rules

<!--
Use this section for non-negotiable constraints the skill must enforce on every invocation.
Keep the list short — only rules whose violation would corrupt state or produce incorrect output.
The first row is inherited from the base template and must be kept.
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

<!-- TIER-SPECIFIC SECTION (core) — keep; state what this skill hands to the next stage. -->

## Hand-off

<!--
State what this skill produces for the next stage and how the user should proceed.
Name the next skill by name only. If the hand-off needs the user to choose between next
steps, present the choice with ask_followup_question (see Mandatory Rules).
-->

| Aspect | Description |
|--------|-------------|
| Produces | <artefact or summary handed to the next stage> |
| Next skill | <skill name, or "none — end of flow"> |
| Hand-off condition | <what must be true before moving on> |

---

<!-- TIER-SPECIFIC SECTION (core) — keep; skill names only, no directory paths. -->

## Companion Skills

<!--
List companion skills the user might invoke alongside this skill.
Use skill names only — no directory paths or absolute references.
-->

Use these skills alongside `<skill-name>` throughout its workflow.

| Skill | When to invoke |
|-------|---------------|
| `<companion-skill-1>` | <When and why> |
| `<companion-skill-2>` | <When and why> |
