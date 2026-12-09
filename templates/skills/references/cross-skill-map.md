# Cross-Skill Map — `<skill-name>`

<!--
TEMPLATE NOTES (delete this comment block in the authored file):
- Two parts: Part 1 is the core lifecycle, ordered by workflow stage. Part 2 is the
  scenario-triggered specialized skills, ordered by trigger.
- Reference every skill by NAME ONLY. No directory paths, no absolute paths, no links
  outside this skill's own directory.
- Do not group skills by tier folder, and do not state or imply that a skill must "exist" in
  any repository folder. Availability is decided at run time, not in this file.
- Self-contained: this file must make sense without opening any other skill.
-->

How the skills around `<skill-name>` fit together: the core lifecycle in workflow order, then
the specialized skills that apply only in a specific scenario.

---

## Contents

- [Companion linkage rules](#companion-linkage-rules)
- [Part 1 — Core lifecycle](#part-1--core-lifecycle)
- [Part 2 — Scenario-triggered specialized skills](#part-2--scenario-triggered-specialized-skills)
- [Skill Lifecycle Matrix](#skill-lifecycle-matrix)
- [Skill Selection Quick Reference](#skill-selection-quick-reference)

---

## Companion linkage rules

- Companion skills are referenced **by name only**. Never link to a path or a directory.
- No skill requires another skill to run. Every companion is optional; `<skill-name>` must
  complete its own workflow when no companion is available.
- Activate a companion only when the situation calls for it. Do not activate companions
  speculatively.
- A hand-off passes an **artifact** (a file, a report, or a structured summary) — never hidden
  state. Name the artifact in the tables below so the user can see what moves between skills.
- When the user must choose between companions, present the choice with
  `ask_followup_question`; do not choose silently.

---

## Part 1 — Core lifecycle

Ordered by workflow stage. Read top to bottom to follow a typical run.

| Stage | Skill | Trigger phrase(s) | When to invoke | Hand-off artifact |
|-------|-------|-------------------|----------------|-------------------|
| 1 | `<skill-name>` | "<trigger phrase>" | <Lifecycle moment — e.g. "Project start — create the initial layout and core documents"> | <Artifact produced> |
| 2 | `<core-companion-1>` | "<trigger phrase>" | <Lifecycle moment> | <Artifact> |
| 3 | `<core-companion-2>` | "<trigger phrase>" | <Lifecycle moment> | <Artifact> |
| 4 | `<core-companion-3>` | "<trigger phrase>" | <Lifecycle moment> | <Artifact> |

---

## Part 2 — Scenario-triggered specialized skills

Invoke one of these only when its scenario trigger applies. Absent the trigger, skip them.

| Skill | Scenario trigger | Trigger phrase(s) | When to invoke |
|-------|------------------|-------------------|----------------|
| `<specialized-companion-1>` | <Condition — e.g. "Project uses language X"> | "<trigger phrase>" | <Situation where it adds value> |
| `<specialized-companion-2>` | <Scenario trigger> | "<trigger phrase>" | <When> |

---

## Skill Lifecycle Matrix

```text
<Lifecycle start>
  └─► <skill-name>                  <What this skill sets up>

<Active phase>
  ├─► <core-companion-1>            <What it handles>
  ├─► <core-companion-2>            <What it handles>
  └─► <core-companion-3>            <What it handles>

<Scenario-triggered>
  ├─► <specialized-companion-1>     <Handles, only when its trigger applies>
  └─► <specialized-companion-2>     <Handles, only when its trigger applies>
```

---

## Skill Selection Quick Reference

| Situation | Use this skill |
|-----------|---------------|
| <Situation 1> | `<skill-name>` |
| <Situation 2> | `<core-companion-1>` |
| <Situation 3> | `<core-companion-2>` |
| <Situation 4 — scenario-triggered> | `<specialized-companion-1>` |
