# Commit Message Guide

> **Upstream source:** [`git-workflows/reference/commits.md`](../../git-workflows/reference/commits.md)
> contains the full authoritative reference. This document is a focused quick-reference for the
> `task-commit` pipeline — covering the rules an agent needs to produce a well-formed message.
> Do not duplicate upstream content; link instead.

---

## Contents

- [Type Taxonomy](#type-taxonomy)
- [Scope Guidelines](#scope-guidelines)
- [Subject-Line Rules](#subject-line-rules)
- [Body and Footer Conventions](#body-and-footer-conventions)
- [Quick Checklist for `task-commit`](#quick-checklist-for-task-commit)
- [See Also](#see-also)

---

## Type Taxonomy

Use one of the following types as the first token of every commit subject:

| Type       | When to use                                                          |
|------------|----------------------------------------------------------------------|
| `feat`     | A new feature or user-visible capability                             |
| `fix`      | A bug fix                                                            |
| `docs`     | Documentation only — no code change                                  |
| `refactor` | Code restructure with no behaviour change and no new feature         |
| `test`     | Adding or updating tests                                             |
| `chore`    | Maintenance: dependency bumps, config, tooling, build scripts        |
| `perf`     | A change that improves performance                                   |
| `ci`       | CI/CD pipeline configuration changes                                 |
| `build`    | Changes to the build system or external dependencies                 |

If none of these fit, prefer the closest match. Never invent new types.

---

## Scope Guidelines

A scope is optional. Include it when the commit touches a well-defined subsystem or module and
the scope makes the log easier to scan.

**Format:** `type(scope): subject`

**When to include a scope:**
- The change is confined to one logical area (e.g. `auth`, `api`, `docs`, `cli`)
- The scope is stable and meaningful to reviewers — not a file name or a one-off label
- The repository has more than one major subsystem and disambiguation helps

**When to omit a scope:**
- The change is project-wide or cross-cutting
- The repository is small and every commit's scope would be the same

**Format rules:**
- Use lowercase kebab-case: `task-commit`, not `TaskCommit` or `task_commit`
- Keep it short (one word or short phrase) — it should fit comfortably in the subject line
- See [Scope Guidelines](../../git-workflows/reference/commits.md#scope-guidelines) for common
  examples and context

---

## Subject-Line Rules

The subject line is the first (and often only) line of the commit message.

**50-character limit** — subject lines longer than 50 characters are truncated in most Git UIs.
Count characters, including the `type(scope): ` prefix.

**Imperative mood** — write the subject as a command:
- ✅ `add commit-message-guide reference`
- ✅ `fix null pointer in auth handler`
- ❌ `added commit-message-guide reference`
- ❌ `fixes null pointer`

**No trailing period** — the subject is a title, not a sentence.

**Capital first letter after the colon** — `feat: Add …`, not `feat: add …` (some teams prefer
lowercase; follow the project convention, but be consistent).

**Checklist:**
- [ ] ≤ 50 characters
- [ ] Starts with a valid type (and optional scope)
- [ ] Imperative mood
- [ ] No trailing period
- [ ] Accurately describes what the commit does

---

## Body and Footer Conventions

### Body

Add a body when the *why* is not obvious from the subject alone.

- Separate from the subject with a blank line
- Wrap at 72 characters per line
- Explain the motivation and contrast with the previous behaviour
- Do **not** repeat what the diff shows — explain context instead

Example:
```
feat(task-commit): add commit-message-guide reference

This guide centralises the commit-format rules the task-commit skill
needs to produce well-formed messages, removing the need to re-read the
full git-workflows reference on every invocation.
```

### Breaking Changes

A breaking change must be declared in the footer using the `BREAKING CHANGE:` token:

```
feat(api)!: remove deprecated /v1/login endpoint

BREAKING CHANGE: /v1/login has been removed. Clients must migrate to
/v2/auth/token. See migration guide in docs/api-migration.md.
```

The `!` after the type/scope is optional but recommended for quick visual scanning.

### Issue References

Reference related issues or tasks in the footer:

```
Refs T16-01
Closes #42
Fixes GH-1234
```

Multiple references are allowed on separate lines.

> **Full reference:** see [Body and Footer Conventions](../../git-workflows/reference/commits.md#body-and-footer-conventions)
> in the upstream `git-workflows` commits reference.

---

## Quick Checklist for `task-commit`

Before `git commit`, verify the message satisfies:

1. **Type** is one of the nine approved types
2. **Subject** is ≤ 50 characters, imperative mood, no trailing period
3. **Body** is present if the why is not obvious (wrap at 72 chars)
4. **Footer** contains `Refs <TASK-ID>` for every task-driven commit
5. **BREAKING CHANGE** footer is present if the commit introduces a breaking change

---

## See Also

- [`git-workflows/reference/commits.md`](../../git-workflows/reference/commits.md) — full
  authoritative reference: amend patterns, interactive rebase, squash strategies, `git log` recipes
