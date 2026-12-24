# Conventional Commit Message Template

> Fill in each field marked `<…>` and remove optional lines you do not need.
> Full specification: [`references/commits.md`](../references/commits.md).
> Editor templates: [`commit-message.txt`](./commit-message.txt) and [`.gitmessage`](./.gitmessage).

---

## Template

```text
<type>(<scope>): <subject>

<body>

<footer>
```

---

## Field Guide

| Field | Required | Rules |
|-------|----------|-------|
| `<type>` | Yes | One of: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert` |
| `(<scope>)` | Optional | Lowercase kebab-case subsystem (e.g. `git-workflows`, `auth`, `api`); advisory on direct ad-hoc commits |
| `!` | Optional | Append after type/scope for breaking changes (`feat!:`, `feat(api)!:`) and include `BREAKING CHANGE:` footer |
| `<subject>` | Yes | Imperative mood, lowercase after colon, no trailing period, ≤ 50 chars ideal (72 chars hard cap) |
| `<body>` | Optional | Blank line after subject; wrap at 72 chars; explain *why* not *what*; omit for trivial changes |
| `<footer>` | Optional | Blank line after body; include `Refs <TASK-ID>` for tracked tasks/phases; `Closes #<issue>`; `BREAKING CHANGE: <detail>` |

---

## Examples

### Tracked Task Commit (Workflow 1)

```text
feat(git-workflows): add --no-pr commit-only mode

Allow multi-task phase branches to commit and push verified tasks
incrementally without opening a per-task PR.

Refs T33-04
```

### Direct Commit / Out-of-Band (Workflow 2)

```text
docs(readme): fix typo in installation section
```

### Breaking Change

```text
feat(api)!: remove deprecated /v1/login endpoint

BREAKING CHANGE: /v1/login has been removed. Migrate to /v2/auth/token.

Refs T33-04
Closes #88
```

---

## Validation & Quick Check

Validate before committing using either aligned validator:

```bash
printf '%s\n' "<subject>" | bash skills/git-workflows/scripts/validate_commit.sh
python3 skills/git-workflows/scripts/validate_commit.py "<subject>"
```

- [ ] `type` is one of the 11 approved Conventional Commit types
- [ ] Subject uses imperative mood, no trailing period, ≤ 50 chars ideal (≤ 72 max)
- [ ] `Refs <TASK-ID>` present for tracked task/phase commits
- [ ] `BREAKING CHANGE:` footer present if `!` is used
