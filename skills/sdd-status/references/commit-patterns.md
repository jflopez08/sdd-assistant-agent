# Commit Patterns — `sdd-status`

Reference for generating Conventional Commit messages during **opt-in `--sync` mode** only.
Default `/sdd-status` is strictly read-only and never commits.

---

## Contents

- [Conventional Commit Format](#conventional-commit-format)
- [Scope Examples per SDD Workstream](#scope-examples-per-sdd-workstream)
- [feat vs docs vs chore](#feat-vs-docs-vs-chore)
- [Multi-Scope Commits](#multi-scope-commits)
- [Status Commit vs Git Workflows](#status-commit-vs-git-workflows)

---

## Conventional Commit Format

```text
<type>(<scope>): <imperative subject, ≤72 chars>

<optional body — what changed and why, wrapped at 72 chars>

Refs T32-XX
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

> **In-progress `--sync` commits** typically use `feat`, `docs`, or `chore` depending on the
> primary change. Use `feat` when a task step produces a concrete deliverable even if the task
> itself is still `[-]`.

---

## Scope Examples per SDD Workstream

| Workstream | Typical Scope | Examples |
|-----------|--------------|---------|
| Script Modernization | `scripts` | `feat(scripts): add phase line-limit check` |
| Skill Authoring | `skills` | `docs(skills): update sdd-status SKILL.md` |
| Reference Files | `references` | `docs(references): add cross-doc validation rules` |
| Templates | `templates` | `chore(templates): add status-validation-report template` |
| Tooling / CI | `ci` | `feat(ci): add workflow validation step` |
| SDD Phase Close | `sdd` | `chore(sdd): freeze phase 32 artifacts in place` |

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

### Example: in-progress skill update
```text
docs(skills): tighten read-only audit rules in sdd-status SKILL.md

Adds 3-step phase resolution and <= 1,000-line check.
Refs T32-09
```

### Example: reference file creation
```text
docs(references): add cross-doc-validation reference for sdd-status

Consolidates VR-* rules, traceability matrix, and counting conventions.
Refs T32-09
```

---

## Multi-Scope Commits

Avoid multi-scope commits where possible. When a `--sync` checkpoint genuinely touches two
scopes:

1. List the primary scope in the `(<scope>)` field.
2. Name the secondary scope in the commit body.
3. Reference all task IDs touched.

```text
feat(scripts): complete ci-lint line-ceiling check

Also updates docs(references)/cross-doc-validation.md with rule details.
Refs T32-09, T32-14
```

If the changes are large enough to warrant separate commits, split them — run
`/sdd-status --sync` twice, once per scope.

---

## Status Commit vs Git Workflows

| Situation | Skill to use |
|-----------|-------------|
| Checking project health / progress only | `sdd-status` (default read-only) |
| Task is **in progress** — saving checkpoint | `sdd-status --sync` (gated via `ask_followup_question`) |
| Task is **fully complete** — ready to commit | `git-workflows` |
| Task is complete + needs PR review | `sdd-workflower` mode (full pipeline) |

Default `/sdd-status` performs no writes. Use `/sdd-status --sync` for incremental
checkpoints, and switch to `git-workflows` once a task passes all verification gates.

> **Advisory (parallel phase branches):** Avoid running `/sdd-status --sync` concurrently on
> parallel phase branches because shared `CHANGELOG.md` updates risk merge conflicts. Defer
> shared-root living-file edits until post-merge integration (`sdd-rotate-phase --stage post-merge`).
