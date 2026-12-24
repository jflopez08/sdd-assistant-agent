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
description: <One-to-three sentence description of the specific scenario this skill troubleshoots and when to invoke it. Include the primary trigger phrases so the skill activator can match them. Keep it on a single inline line (no >- block scalar).>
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
VARIANT: SPECIALIZED
  Use this variant for a scenario-specific troubleshooting skill that is invoked only when a
  particular kind of evidence or symptom is present (for example, a specific artefact type).
  It adds three tier-specific sections to the base template: Use when, Do not use when,
  and Routed from. Other base-template optional sections (Templates, Input Format,
  Output Location, Output Format, Worked Example) may be copied from the base SKILL.md
  when needed.

PORTABILITY CONTRACT
  - This skill must be self-contained. Do not link to files outside this skill's
    own directory (i.e. outside ~/.bob/skills/<skill-name>/).
  - Do not reference absolute machine paths or tier-folder paths.
  - Refer to other skills by name only; never by directory path.
  - Use relative paths within the skill directory (e.g. references/foo.md).
-->

# <Skill Display Name>

<One paragraph describing the specific scenario this skill handles, who it is for, and what
it produces.>

For troubleshooting common issues, see
[`references/troubleshooting.md`](references/troubleshooting.md).

---

<!-- TIER-SPECIFIC SECTION (specialized) — keep; define the precise trigger conditions. -->

## Use When

<!--
List the concrete symptoms, artefacts, or user requests that make this skill the right choice.
Be specific enough that the skill is not activated for generic requests.
-->

- <Condition 1 — e.g. "The user supplies an artefact of type X.">
- <Condition 2 — e.g. "The reported symptom matches pattern Y.">
- <Condition 3>

---

<!-- TIER-SPECIFIC SECTION (specialized) — keep; prevent mis-routing to this skill. -->

## Do Not Use When

<!--
List situations that look similar but belong elsewhere. Name the better-suited skill
by name only — no paths.
-->

- <Exclusion 1 — e.g. "The request is a general case investigation; use `<other-skill>`.">
- <Exclusion 2>

---

<!-- TIER-SPECIFIC SECTION (specialized) — keep; document how the skill is reached. -->

## Routed From

<!--
Describe which skills, workflow stages, or user actions normally lead to this skill.
Name upstream skills by name only — no paths.
-->

| Upstream | Why it routes here |
|----------|--------------------|
| `<upstream-skill>` | <Condition that triggers the hand-off> |
| User request | <Direct invocation scenario> |

---

<!-- RECOMMENDED SECTION — keep unless the skill has no meaningful preconditions. -->

## Operating Assumptions

<!--
List the invariants the skill assumes to be true before it begins.
E.g. which directories must exist, which files the skill reads, what tools must be present.
-->

- <Assumption 1 — e.g. "The artefact is available as a local file.">
- <Assumption 2>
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
