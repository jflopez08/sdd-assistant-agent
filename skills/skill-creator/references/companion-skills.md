# Companion Skills — `skill-creator`

A concise catalogue of the companion skills relevant to `skill-creator` workflows. Each entry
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
- No skill requires another skill to run. Every companion is optional; `skill-creator` must
  complete its own workflow when no companion is available.
- Activate a companion only when the situation calls for it. Do not activate companions
  speculatively.
- A hand-off passes an **artifact** (a file, a report, or a structured summary) — never hidden
  state. Name the artifact in the table below so the user can see what moves between skills.
- When the user must choose between companions, present the choice with
  `ask_followup_question`; do not choose silently.

---

## Core companion skills

Core skills own a stage of the workflow. Use them before or after `skill-creator`.

| Skill | Domain | Lifecycle moment | Hand-off artifact |
|-------|--------|------------------|-------------------|
| `subagent-creator` | Designing standalone specialist agent personas (`.md`) | When a new skill requires `uses_subagents: true` and needs a dedicated persona | Validated persona name, tool list, and canonical output schema |
| `sdd-docs` | Specification and governance documentation in `specs/` | When recording skill architecture, template adoption, or lifecycle decisions | ADR entry or updated spec summary |

### `subagent-creator`

**Purpose:** Guides designing, validating, and smoke-testing standalone agent persona `.md`
files in `~/.bob/agents/` or `.bob/agents/`.

**When relevant to `skill-creator` workflows:**
- A skill needs to offload heavy checks or isolated sub-tasks to a specialist subagent.
- You need a strict canonical output schema before writing a skill's `references/subagent-guide.md`.

**Trigger phrases:** `"create an agent persona"`, `"design a specialist sub-agent"`, `"write an agent file"`

**Example invocation:**

```text
Design a read-only agent persona that validates changelog formatting and returns PASS or FAIL.
```

### `sdd-docs`

**Purpose:** Creates and maintains SDD documents inside `specs/`, including `decisions.md`,
`spec-index.md`, and `constitution.md`.

**When relevant to `skill-creator` workflows:**
- Documenting a new skill's purpose and template variant in `specs/spec-index.md`.
- Recording design tradeoffs or scope decisions in `specs/decisions.md`.

**Trigger phrases:** `"record a decision in specs/decisions.md"`, `"update spec-index"`, `"document this skill architecture"`

**Example invocation:**

```text
Record a decision in specs/decisions.md defining the new skill's scope and delegation boundary.
```

---

## Specialized companion skills

Specialized skills cover a narrow scenario. Invoke one only when its trigger applies.

| Skill | Scenario trigger | Use when | Do not use when |
|-------|------------------|----------|-----------------|
| `git-workflows` | Branching and committing new or updated skill directories | Preparing Conventional Commits and PR hygiene | Designing prompts or running skill evals |
| `python-qa` | Editing Python helper scripts or eval scripts bundled with a skill | Adding `pytest` tests, `ruff` checks, or `mypy` type checks | Editing Markdown `SKILL.md` or reference prose only |
| `sdd-validate` | Validating repository SDD specs affected by new skills | Confirming `specs/` layout and gates remain compliant | Validating a standalone external skill outside SDD |

---

## Quick Reference

| Skill | Tier | Lifecycle moment |
|-------|------|------------------|
| `subagent-creator` | Core | Designing a subagent persona for a delegating skill |
| `sdd-docs` | Core | Recording skill ADRs and capability entries in `specs/` |
| `git-workflows` | Specialized | Committing skill changes with Conventional Commits |
| `python-qa` | Specialized | Testing or linting Python scripts bundled in a skill |
| `sdd-validate` | Specialized | Verifying `specs/` consistency after SDD skill updates |
