# Status Commit Message Template — `sdd-status`

> **Upstream source:** Aligned with [`sdd-status/references/status-commit-guide.md`](../references/status-commit-guide.md)
> and Conventional Commits specification.

---

## Template

```text
<type>(<scope>): <subject>
# ^ Required. Format: <type>(<scope>): <subject>
# type    — one of: docs, feat, chore, fix, refactor, test
#           (use 'docs' for reference/doc additions, 'feat' for new scripts/capabilities, 'chore' for housekeeping)
# scope   — primary workstream or module (e.g., references, templates, scripts, skills, sdd)
# subject — imperative mood, ≤ 72 chars total, no trailing period
#           Example: docs(templates): create status-commit-message.md

[optional body]
# ^ Recommended when multiple files changed or reason is non-obvious. Separate with ONE blank line.
# Wrap lines at 72 characters.
# Describe what SDD state was updated (tasks completed, specs adjusted).
#
# Example:
#   Add annotated conventional commit template for SDD status updates,
#   including subject, body, task ID trailers, and phase reference trailers.

Refs <TASK-ID>
Phase <PHASE-ID>
# ^ Footer trailers (each on its own line):
# Refs <TASK-ID>   — required for task-driven status commits (e.g. Refs T23-09, or Refs T23-07, T23-08)
# Phase <PHASE-ID> — phase reference trailer (e.g. Phase 23, or Phase 23 (v1.18.5))
# Closes #<issue>  — optional; closes a linked issue if applicable
```

---

## Annotated Examples

### Single Task Completion (Documentation / Template)

```text
docs(templates): create status-commit-message.md

Add annotated template for status commit messages with conventional
commit format, task ID trailers, and phase references.

Refs T23-09
Phase 23
```

---

### Multiple Tasks / Checkpoint Update

```text
docs(references): add status-commit-guide and troubleshooting refs

Update SDD status documentation covering staging rules, commit format,
push guidelines, and troubleshooting scenarios.

Refs T23-07, T23-08
Phase 23
```

---

### Feature / Tooling Update

```text
feat(scripts): modernize status validation script

Add automated checks for SDD file consistency and task completion
states before committing status.

Refs T23-13
Phase 23
```

---

## Quick Checklist

Before committing a status update, confirm:

- [ ] `type` is appropriate (`docs`, `feat`, `chore`, `fix`, `refactor`, `test`)
- [ ] `scope` is lowercase kebab-case (`templates`, `references`, `scripts`, `skills`, `sdd`)
- [ ] `subject` is in imperative mood and ≤ 72 characters (no trailing period)
- [ ] Blank line separates subject and body (if body is present)
- [ ] Body wrapped at 72 characters per line
- [ ] `Refs <TASK-ID>` trailer included with exact task ID(s)
- [ ] `Phase <PHASE-ID>` trailer included with active phase reference
