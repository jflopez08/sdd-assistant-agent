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
    - "<Trigger phrase 4>"
    - "<Trigger phrase 5>"
  uses_subagents: false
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

For companion skills and agent personas, see
[`references/companion-skills.md`](references/companion-skills.md).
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

<!--
CONDITIONAL ROW (Mandatory Rules) — when `uses_subagents` is `true` the author MUST add the
bold row below to the table above, directly under the first row, then delete this comment.
When `uses_subagents` is `false`, delete this entire comment, including this text and the row.

| **YOU MUST ALWAYS OFFLOAD AND DELEGATE <DELEGATED WORK> TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `<persona-name>` agent persona, as a NON-NEGOTIABLE requirement.** | **NEVER do the <delegated work> inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
-->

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

<!--
CONDITIONAL SECTION (Subagent Delegation) — when `uses_subagents` is `true` the author MUST
add this section: remove the comment markers and this note, then replace every placeholder.
When `uses_subagents` is `false`, delete this entire comment, including this text and the
section inside it.

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE <DELEGATED WORK> TO SUBAGENTS THROUGH THE
`spawn_subagent` TOOL.** Run one persona run per <work unit> using the `<persona-name>` agent
persona. The call pattern, variables, and failure handling are in
[`references/subagent-guide.md`](references/subagent-guide.md).

Doing the <delegated work> inline on the parent thread is strictly prohibited when the input is
valid and the persona is available. The parent thread only <parent responsibilities, for example
resolves input, asks questions with `ask_followup_question`, spawns subagents, verifies results,
and merges>.

```text
spawn_subagent(name: "general", description:
  Act as the <persona-name> agent persona.
  <variables the persona needs>)
```

Check that `<persona-name>.md` exists in the agents directory before the spawn. Verify each
returned result against the output contract before using it. On a failed check, re-delegate
once with the specific corrections. The only permitted inline execution is the failure fallback.
It applies when the persona is not installed, or when a subagent failed or returned a malformed
result twice. In that case, do the <delegated work> inline with the same rules and checks, and
tell the user that delegation did not complete, with the reason. Never make a third attempt.

---
-->

<!-- TIER-SPECIFIC SECTION (core) — keep; skill names only, no directory paths. -->

## Companion Skills

<!--
List companion skills the user might invoke alongside this skill.
Use skill names only — no directory paths or absolute references.
For detailed call patterns, see references/companion-skills.md.
-->

Use these skills alongside `<skill-name>` throughout its workflow.

| Skill | When to invoke |
|-------|---------------|
| `<companion-skill-1>` | <When and why> |
| `<companion-skill-2>` | <When and why> |

<!--
CONDITIONAL SECTION — when uses_subagents is true in frontmatter, the author MUST keep the
heading below, fill it in, and delete the N/A line. When uses_subagents is false, delete the
block and keep only this line:
  "N/A — this skill runs entirely in the main context."
-->

### Subagent Usage Patterns

<!--
Describe each subagent call this skill makes:
  - The subagent name ("general" or "explore")
  - The task delegated
  - Whether fork_context is needed
  - What the parent context does with the result
-->

N/A — this skill runs entirely in the main context.
