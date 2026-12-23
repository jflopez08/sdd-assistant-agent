# Subagent Guide — `git-workflows`

**Not applicable.** `git-workflows` does not spawn subagents.

---

## Contents

- [Why No Subagent Delegation](#why-no-subagent-delegation)
- [Role as a Persona Knowledge Source](#role-as-a-persona-knowledge-source)

---

## Why No Subagent Delegation

`git-workflows` is a **knowledge skill** — it provides guidance on Git branching, commit conventions, pull request lifecycle, and troubleshooting. It runs entirely in the main context and never issues `spawn_subagent` calls.

## Role as a Persona Knowledge Source

`git-workflows` is the knowledge source activated by the `git-workflows-runner` agent persona. Other skills spawn `git-workflows-runner` as a subagent to execute local Git operations headlessly; those skills' `subagent-guide.md` files document the call patterns.

Skills that spawn `git-workflows-runner`:

- `sdd-docs`
- `sdd-rotate-phase`
- `sdd-populate-tasks`
- `sdd-validate`
- `quick-commit`
