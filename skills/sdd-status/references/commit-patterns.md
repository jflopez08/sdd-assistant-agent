# Commit Patterns — `sdd-status`

Reference for generating conventional commit messages during SDD status updates.

---

## Contents

- [Conventional Commit Format](#conventional-commit-format)
- [Scope Examples per SDD Workstream](#scope-examples-per-sdd-workstream)
- [feat vs docs vs chore](#feat-vs-docs-vs-chore)
- [Multi-Scope Commits](#multi-scope-commits)
- [Status Commit vs Task Commit](#status-commit-vs-task-commit)

---

## Conventional Commit Format

```
<type>(<scope>): <imperative subject, ≤72 chars>

<optional body — what changed and why, wrapped at 72 chars>

Refs T3-XX
```

### Type Reference

| Type | When to use |
|------|------------|
| `feat(<scope>)` | New capability or deliverable is complete |
| `fix(<scope>)` | Bug fix or correction to existing behaviour |
| `docs(<scope>)` | Documentation-only change |
| `chore(<scope>)` | Build scripts, tooling, non-feature housekeeping |
| `refactor(<scope>)` | Code change without feature or fix |
| `test(<scope>)` | Test-only change |

> **In-progress commits** (sdd-status) typically use `feat`, `docs`, or `chore` depending on
> the primary change. Use `feat` when a task step produces a concrete deliverable even if the
> task itself isn't complete yet.

---

## Scope Examples per SDD Workstream

| Workstream | Typical Scope | Examples |
|-----------|--------------|---------|
| Script Modernization | `scripts` | `feat(scripts): add cleanup.sh skeleton` |
| Skill Rewrite | `skills` | `docs(skills): rewrite sdd-docs SKILL.md` |
| Reference Files | `references` | `docs(references): add commit-patterns reference` |
| Templates | `templates` | `chore(templates): add notes.md.template stub` |
| Agent Personas | `agents` | `feat(agents): draft sdd-snapshot-agent persona` |
| SDD Phase Close | `sdd` | `chore(sdd): snapshot phase 2 to phases/phase-02` |

When a commit spans two workstreams, use the primary one as the scope and mention the other
in the body.

---

## feat vs docs vs chore

| Decision | Rule |
|----------|------|
| Use `feat` | A new file, function, or user-visible capability is added |
| Use `docs` | Only `.md` files or comments changed; no runnable code altered |
| Use `chore` | Config, tooling, directory structure, housekeeping with no new capability |
| Use `fix` | A previously delivered task step was incorrect and is now corrected |

### Example: in-progress skill rewrite
```
docs(skills): tighten step descriptions in sdd-status SKILL.md

Added Companion Skills and Subagent Usage sections.
References T3-07
```

### Example: reference file creation
```
docs(references): create sdd-status references directory

Adds commit-patterns.md and subagent-guide.md per T3-12 spec.
References T3-12
```

---

## Multi-Scope Commits

Avoid multi-scope commits where possible. When a status update genuinely touches two scopes:

1. List the primary scope in the `(<scope>)` field.
2. Name the secondary scope in the commit body.
3. Reference all task IDs touched.

```
feat(scripts): complete ci-validate.sh

Also updates docs(references)/ci-patterns.md with new flag table.
References T3-02, T3-08
```

If the changes are large enough to warrant separate commits, split them — run `sdd-status`
twice, once per scope.

---

## Status Commit vs Task Commit

| Situation | Skill to use |
|-----------|-------------|
| Task is **in progress** — saving checkpoint | `sdd-status` |
| Task is **fully complete** — ready to commit | `task-commit` |
| Task is complete + needs PR review | `sdd-workflower` mode (full pipeline) |

Use `sdd-status` for incremental progress. Switch to `task-commit` once the task passes all
verification gates.
