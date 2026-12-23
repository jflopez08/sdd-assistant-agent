# Conventional Commits Reference

> **quick-commit skill — commit message format, types, and annotated examples**
>
> **Full specification:** [`git-workflows/reference/commits.md`](../../git-workflows/reference/commits.md)
> contains the complete Conventional Commits reference including the full type taxonomy, scope
> guidelines, subject/body/footer rules, squash strategies, rebase workflows, and `git log` recipes.
> The sections below are a concise summary; defer to that file for authoritative detail.

---

## Contents

- [Section 1 — Commit Types](#section-1--commit-types)
- [Section 2 — Scope Syntax](#section-2--scope-syntax)
- [Section 3 — Breaking Change Syntax](#section-3--breaking-change-syntax)
- [Section 4 — Subject Line Rules](#section-4--subject-line-rules)
- [Section 5 — Body Rules](#section-5--body-rules)
- [Section 6 — Footer Rules](#section-6--footer-rules)
- [Section 7 — Full Format Summary](#section-7--full-format-summary)
- [Section 8 — Annotated Examples](#section-8--annotated-examples)
- [Section 9 — Canonical Type List and Validator Alignment](#section-9--canonical-type-list-and-validator-alignment)

---

## Section 1 — Commit Types

Every conventional commit message begins with a type that describes the nature of the change.
The types below are a summary; see `git-workflows/reference/commits.md` §Type Taxonomy for the
authoritative list:

| Type       | Purpose |
|------------|---------|
| `feat`     | Introduces a new feature visible to users or consumers of the API |
| `fix`      | Patches a bug in the codebase |
| `docs`     | Documentation changes only (no production code affected) |
| `style`    | Formatting, whitespace, or punctuation changes that do not affect meaning or logic |
| `refactor` | Code restructuring that neither fixes a bug nor adds a feature |
| `perf`     | A change that improves performance |
| `test`     | Adding missing tests or correcting existing tests |
| `build`    | Changes that affect the build system, packaging, or external dependencies |
| `ci`       | Changes to CI/CD configuration files and scripts |
| `chore`    | Maintenance tasks that do not modify source or test files (e.g., version bumps, config) |
| `revert`   | Reverts a previous commit |

> **Selection guidance:** Use `feat` for user-visible additions, `fix` for defect corrections,
> and `chore` for anything that does not fit the above categories. When in doubt, prefer
> specificity — a well-chosen type makes changelogs and release automation significantly more
> useful.

---

## Section 2 — Scope Syntax

Scope is an optional parenthesised label placed immediately after the type:

```
<type>(<scope>): <subject>
```

### Rules

- Scope is **optional**. Omitting it is valid: `fix: correct null-check in parser`.
- Scope should be a single noun identifying the subsystem, package, or area affected:
  `auth`, `api`, `quick-commit`, `cli`, `tests`, `deps`.
- Scope is **advisory only** — the `quick-commit` skill does not enforce or validate scope
  values. Teams choose their own scope vocabulary. See **DEC-021** for the rationale behind
  advisory-only validation.
- Multi-word scopes use hyphens, not spaces: `user-profile`, not `user profile`.

### Examples

```
feat(auth): add OAuth 2.0 token refresh
fix(parser): handle empty input without panic
docs(quick-commit): update branch-strategy reference
```

---

## Section 3 — Breaking Change Syntax

A breaking change must be declared in at least one of two ways (both may be used together):

### 3a — The `!` suffix

Append `!` after the type (and optional scope) before the colon:

```
feat(api)!: remove deprecated /v1/users endpoint
```

### 3b — The `BREAKING CHANGE:` footer

Add a `BREAKING CHANGE:` token in the commit footer, separated from the body (or subject) by a
blank line:

```
chore(deps)!: upgrade openssl to 3.x

Users must recompile native addons.

BREAKING CHANGE: OpenSSL 1.x API removed. All consumers linking against libssl must rebuild.
```

### Rules

- `BREAKING CHANGE:` must be followed by a colon, a space, and a description.
- The description may span multiple lines but must be contiguous.
- The `!` suffix and the `BREAKING CHANGE:` footer are independent signals; using both is
  recommended so tooling that reads only headers still detects the break.
- A breaking change triggers a **major** version bump in semantic versioning tools.

---

## Section 4 — Subject Line Rules

The subject is the short imperative description on the first line of the commit message.

| Rule | Detail |
|------|--------|
| Length | ≤ 72 characters (including type, scope, and colon) |
| Mood  | Imperative mood — "add", "fix", "remove", not "added", "fixing", "removed" |
| Case  | Lowercase first letter after the colon and space |
| Period | No trailing period |
| Tense | Present tense ("change behaviour" not "changed behaviour") |

**Good:**

```
feat(cli): add --dry-run flag to preview commit message
fix: prevent panic when git index is empty
```

**Bad:**

```
feat(cli): Added the --dry-run flag.    ← past tense, trailing period
Fix: Prevent Panic When Git Index Is Empty  ← capitalised words, capitalised type
```

---

## Section 5 — Body Rules

The body is an optional, extended description of the change.

| Rule | Detail |
|------|--------|
| Blank line | A single blank line must separate the subject from the body |
| Length per line | Wrap at 72 characters for readability in terminals and web UIs |
| Content | Explain **what** changed and **why**, not **how** (the diff shows how) |
| Format | Free-form prose or short bullet list — no strict structure required |

**Example:**

```
fix(auth): prevent token expiry from locking active sessions

The previous implementation closed all active WebSocket connections
the moment the JWT expired, even when the user was actively typing.

This change queues a silent refresh 60 seconds before expiry and
only disconnects if the refresh fails three consecutive times.
```

---

## Section 6 — Footer Rules

Footers appear after the body (or after the subject if there is no body), separated by a blank
line. Each footer token follows the form `<token>: <value>` or `<token> #<value>`.

| Footer token         | Purpose | Example |
|----------------------|---------|---------|
| `BREAKING CHANGE:`   | Declares a breaking API change | `BREAKING CHANGE: --config flag removed` |
| `Fixes #<issue>`     | Closes a GitHub/GitLab issue on merge | `Fixes #142` |
| `Closes #<issue>`    | Synonym for `Fixes` | `Closes #88` |
| `Co-authored-by:`    | Credits a co-author | `Co-authored-by: Jane Doe <jane@example.com>` |
| `Refs <ID>`          | Non-closing reference to a task or issue | `Refs T9-03` |

Multiple footers are permitted — place each on its own line.

---

## Section 7 — Full Format Summary

```
<type>(<scope>)!: <subject>
<blank line>
<body>
<blank line>
<footer(s)>
```

Only the first line (`<type>: <subject>`) is required. Everything else is optional.

---

## Section 8 — Annotated Examples

The following 10 examples cover the most common commit scenarios.

---

### Example 1 — Plain bug fix (no scope)

```
fix: correct off-by-one error in page pagination
```

> **Notes:** No scope needed when the fix is self-evident. Imperative mood, lowercase, no
> trailing period. A one-liner is sufficient when the change is small and self-documenting.

---

### Example 2 — Feature with scope

```
feat(quick-commit): add advisory warning for protected branches
```

> **Notes:** Scope `quick-commit` identifies the skill. Type is `feat` because this is a new
> capability visible to the user. Subject stays under 72 characters.

---

### Example 3 — Breaking change with `!` and footer

```
feat(api)!: replace numeric user IDs with UUIDs

All consumer-facing endpoints now return and accept UUIDs for user
identifiers. Numeric IDs are no longer valid.

BREAKING CHANGE: Clients that pass integer user IDs must migrate to
UUID strings before upgrading. See the migration guide at docs/migrate-uuids.md.
```

> **Notes:** Both the `!` suffix and the `BREAKING CHANGE:` footer are present — belt and
> suspenders. The body and footer are separated by a blank line. The footer describes the impact
> and points to a migration resource.

---

### Example 4 — Multi-line body

```
refactor(parser): extract tokeniser into separate module

The tokeniser logic had grown to 600 lines inside parser.go,
making the file difficult to navigate and the tokeniser hard to
unit-test in isolation.

This commit moves all tokenisation functions to parser/tokeniser.go
with a stable public interface. No behaviour changes — all existing
tests pass without modification.
```

> **Notes:** The body uses two paragraphs separated by a blank line. Each paragraph wraps at
> 72 characters. The commit is purely structural (`refactor`), so no `feat` or `fix` type is
> used.

---

### Example 5 — Revert

```
revert: "feat(auth): add OAuth 2.0 token refresh"

This reverts commit a3f9c1d.

The token-refresh logic introduced a race condition under high
concurrency that was not caught in testing. Reverting until a
thread-safe implementation is ready.
```

> **Notes:** Type is `revert`. Subject quotes the original commit's subject (conventional).
> Body identifies the original SHA and explains the reason for reverting.

---

### Example 6 — Documentation update

```
docs(quick-commit): add conventional-commits reference file

Covers all commit types, scope syntax, breaking change declarations,
subject/body/footer rules, and 10 annotated examples.

Refs T9-03
```

> **Notes:** `docs` type because only documentation files changed. Footer `Refs T9-03` links
> the commit back to the task without closing it. Body summarises what the new document covers.

---

### Example 7 — CI configuration change

```
ci: enable parallel test execution on GitHub Actions

Splits the test matrix into unit, integration, and lint jobs so
they run concurrently. Reduces average CI wall-clock time from
~8 min to ~3 min on the main branch.
```

> **Notes:** Type `ci` because only workflow files (`.github/workflows/`) changed. The body
> explains the performance improvement and quantifies the impact.

---

### Example 8 — Chore release bump

```
chore(release): bump version to 1.9.0

Increment package.json and CHANGELOG.md for the 1.9.0 release.
No source changes included in this commit.
```

> **Notes:** `chore` for housekeeping tasks that do not affect source or tests. Scope `release`
> makes the intent unambiguous in the log. The body confirms no source changes to avoid
> confusion with automated version-bump tools.

---

### Example 9 — Performance fix

```
perf(search): replace linear scan with binary search in index lookup

Index lookups on large repositories were O(n) due to sequential
iteration over a sorted slice. Switching to sort.Search() reduces
worst-case lookup from ~40 ms to ~0.1 ms on a 50 000-entry index.
```

> **Notes:** `perf` signals an optimisation with no behaviour change. The body includes
> concrete before/after numbers — reviewers and future readers can immediately assess the
> impact without re-running benchmarks.

---

### Example 10 — Style cleanup

```
style: normalise indentation to 2 spaces across YAML config files

No logic changes. Purely whitespace normalisation to match the
project's .editorconfig settings after a batch of configs were
created with mixed tab/space indentation.
```

> **Notes:** `style` for formatting-only changes. Body explicitly confirms no logic changes —
> important so reviewers know they can skim the diff for whitespace noise without looking for
> hidden functional changes.

---

## Section 9 — Canonical Type List and Validator Alignment

Both validators in this repository enforce exactly the same eleven commit types:

| Type       | Accepted by `validate_commit.sh` | Accepted by `validate_commit.py` |
|------------|:---------------------------------:|:---------------------------------:|
| `feat`     | ✅ | ✅ |
| `fix`      | ✅ | ✅ |
| `docs`     | ✅ | ✅ |
| `style`    | ✅ | ✅ |
| `refactor` | ✅ | ✅ |
| `perf`     | ✅ | ✅ |
| `test`     | ✅ | ✅ |
| `build`    | ✅ | ✅ |
| `ci`       | ✅ | ✅ |
| `chore`    | ✅ | ✅ |
| `revert`   | ✅ | ✅ |

Both validators also share the same scope syntax rule: the first character must be a lowercase
letter or digit, and remaining characters may be lowercase letters, digits, dots (`.`),
underscores (`_`), forward-slashes (`/`), or hyphens (`-`).

**Both validators accept:** `feat(auth): add login endpoint`
**Both validators reject:** `wip stuff`

### Which validator is canonical?

- **Bash environments** (git hooks, shell scripts, CI runners with bash available):
  use `git-workflows/scripts/validate_commit.sh` — it is the canonical lint tool.
  It requires no runtime beyond bash and supports `--allow-pattern` for project-specific
  overrides.

- **CI environments without bash** (e.g., pure Python containers, Windows runners):
  use `quick-commit/scripts/validate_commit.py` — retained for portability.
  It provides the same type taxonomy and scope rules, plus advisory warnings for
  non-standard scopes and structured exit codes (0 = valid, 1 = invalid, 2 = file error).

---

*This document supports validation gates V9-09, V9-10, and V9-11, and is referenced by
`quick-commit/templates/commit-message.md` (T9-04). For the full specification, see
[`git-workflows/reference/commits.md`](../../git-workflows/reference/commits.md).*
