# Companion Skills — `<skill-name>`

<!--
TEMPLATE NOTES (delete this comment block in the authored file):
- Core-oriented: this file documents the companions of a CORE skill (a skill that owns a
  workflow stage). Specialized skills are listed separately, in the second table.
- Reference every companion by NAME ONLY. No directory paths, no absolute paths, no links
  outside this skill's own directory.
- Self-contained: this file must make sense without opening any other skill.
-->

A concise catalogue of the companion skills relevant to `<skill-name>` workflows. Each entry
says when the companion is relevant, what it hands back or receives, and how to invoke it.

---

## Contents

- [Companion linkage rules](#companion-linkage-rules)
- [Core companion skills](#core-companion-skills)
- [Specialized companion skills](#specialized-companion-skills)
- [Quick Reference](#quick-reference)

---

## Companion linkage rules

- Companion skills are referenced **by name only**. Never link to a path or a directory.
- No skill requires another skill to run. Every companion is optional; `<skill-name>` must
  complete its own workflow when no companion is available.
- Activate a companion only when the situation calls for it. Do not activate companions
  speculatively.
- A hand-off passes an **artifact** (a file, a report, or a structured summary) — never hidden
  state. Name the artifact in the table below so the user can see what moves between skills.
- When the user must choose between companions, present the choice with
  `ask_followup_question`; do not choose silently.

---

## Core companion skills

Core skills own a stage of the workflow. Use them before or after `<skill-name>`.

| Skill | Domain | Lifecycle moment | Hand-off artifact |
|-------|--------|------------------|-------------------|
| `<core-companion-1>` | <Domain — e.g. "Local Git strategy and hygiene"> | <When to invoke — e.g. "Before branching, committing, or merging"> | <Artifact passed between the skills — e.g. "Clean working tree"> |
| `<core-companion-2>` | <Domain> | <When to invoke> | <Artifact> |

### `<core-companion-1>`

**Purpose:** <Brief description of what this skill does.>

**When relevant to `<skill-name>` workflows:**
- <Situation 1 — the specific workflow moment where this skill is useful.>
- <Situation 2.>

**Trigger phrases:** `"<phrase-1>"`, `"<phrase-2>"`, `"<phrase-3>"`

**Example invocation:**

```text
<Example prompt that would trigger this companion skill in context.>
```

### `<core-companion-2>`

**Purpose:** <Brief description.>

**When relevant to `<skill-name>` workflows:**
- <Situation 1.>

**Trigger phrases:** `"<phrase-1>"`, `"<phrase-2>"`

**Example invocation:**

```text
<Example prompt.>
```

---

## Specialized companion skills

Specialized skills cover a narrow scenario. Invoke one only when its trigger applies.

| Skill | Scenario trigger | Use when | Do not use when |
|-------|------------------|----------|-----------------|
| `<specialized-companion-1>` | <Condition that makes this skill relevant — e.g. "Project uses language X"> | <Situation where it adds value> | <Situation where it would be noise> |
| `<specialized-companion-2>` | <Scenario trigger> | <Use when> | <Do not use when> |

---

## Quick Reference

| Skill | Tier | Lifecycle moment |
|-------|------|------------------|
| `<core-companion-1>` | Core | <When to invoke> |
| `<core-companion-2>` | Core | <When to invoke> |
| `<specialized-companion-1>` | Specialized | <When to invoke> |
