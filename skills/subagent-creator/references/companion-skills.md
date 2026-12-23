# Companion Skills — `subagent-creator`

A concise catalogue of the companion skills relevant to `subagent-creator` workflows. Each entry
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
- No skill requires another skill to run. Every companion is optional; `subagent-creator` must
  complete its own workflow when no companion is available.
- Activate a companion only when the situation calls for it. Do not activate companions
  speculatively.
- A hand-off passes an **artifact** (a file, a report, or a structured summary) — never hidden
  state. Name the artifact in the table below so the user can see what moves between skills.
- When the user must choose between companions, present the choice with
  `ask_followup_question`; do not choose silently.

---

## Core companion skills

Core skills own a stage of the workflow. Use them before or after `subagent-creator`.

| Skill | Domain | Lifecycle moment | Hand-off artifact |
|-------|--------|------------------|-------------------|
| `skill-creator` | Creating and iterating on skills (`SKILL.md`) | When building or updating a skill that delegates to the new persona | Validated agent persona `.md` file and canonical output schema |
| `sdd-docs` | Specification and governance documentation in `specs/` | When recording delegation architecture decisions or persona rules | Accepted decision entry or governance summary |

### `skill-creator`

**Purpose:** Guides creation, improvement, evaluation, and packaging of skills (`SKILL.md`),
including documenting subagent delegation rules and companion guides.

**When relevant to `subagent-creator` workflows:**
- A new persona will be invoked by a skill with `uses_subagents: true`.
- You need to scaffold or update a skill's `SKILL.md` and `references/subagent-guide.md` to match the persona's required inputs and canonical output schema.

**Trigger phrases:** `"create a skill"`, `"update my skill to use this agent"`, `"run skill evals"`

**Example invocation:**

```text
Create a skill that delegates read-only code auditing to the code-auditor persona.
```

### `sdd-docs`

**Purpose:** Maintains canonical SDD documents under `specs/`, including `decisions.md`,
`constitution.md`, and `spec-index.md`.

**When relevant to `subagent-creator` workflows:**
- Adding a repository-wide delegation contract requires an ADR in `specs/decisions.md`.
- Documenting persona governance rules or tool-access policies across phases.

**Trigger phrases:** `"record an ADR"`, `"update specs/decisions.md"`, `"document this governance rule"`

**Example invocation:**

```text
Record an ADR in specs/decisions.md explaining why code-auditor is read-only.
```

---

## Specialized companion skills

Specialized skills cover a narrow scenario. Invoke one only when its trigger applies.

| Skill | Scenario trigger | Use when | Do not use when |
|-------|------------------|----------|-----------------|
| `git-workflows` | Committing new or edited persona `.md` files | Branching strategy and Conventional Commits guidance | Designing or smoke-testing the persona prompt |
| `python-qa` | Modifying `scripts/init_agent.py`, `validate_agent.py`, or `grade_run.py` | Writing `pytest` tests, `ruff` checks, or `mypy` typing for Python scripts | Authoring Markdown persona definitions only |
| `quick-commit` | Small standalone typo or metadata tweak to an agent file | Out-of-band commit and push without a tracked task | Changes belong to an active `specs/tasks.md` task |

---

## Quick Reference

| Skill | Tier | Lifecycle moment |
|-------|------|------------------|
| `skill-creator` | Core | Wiring a new persona into a delegating `SKILL.md` |
| `sdd-docs` | Core | Recording delegation ADRs or governance in `specs/` |
| `git-workflows` | Specialized | Committing agent definitions with Conventional Commits |
| `python-qa` | Specialized | Testing or linting Python persona-tooling scripts |
| `quick-commit` | Specialized | Ad-hoc commits for minor persona doc fixes |
