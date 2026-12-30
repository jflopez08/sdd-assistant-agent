# Pull Request Body Template

<!--
Template for pull request bodies created via `gh pr create --body-file`.
Review title, target --base branch, draft flag, and body via ask_followup_question (C-16)
before creating or updating a PR.
-->

**Task ID:** `<TXX-YY | N/A>`
**Base Branch:** `<base-branch>` *(resolved per `D-22`)*
**PR Type:** `feat` | `fix` | `docs` | `refactor` | `chore` | `test`

## Related Issues

<!--
One keyword per line. Fixes/Closes auto-close only on the default branch (use manual close + label
cleanup on non-default --base). Refs links without closing. Remove unused lines or write "None".
-->

Fixes #<N>
Closes #<N>
Refs #<N>

## Summary

`<Concise 1-3 sentence explanation of what changed and why.>`

## Changes

- `<path/to/file>` — `<summary of change>`
- `<path/to/file>` — `<summary of change>`

## Verification

- [ ] `<command 1>` — `<PASS | output summary>`
- [ ] `<command 2>` — `<PASS | output summary>`
- [ ] CI checks green / pending review noted

## Risk & Rollback Notes

- **Impact / Risk:** `<None | Low | Medium | High — short explanation>`
- **Rollback:** `<Revert PR commit / re-run previous release / N/A>`

## Checklist

- [ ] Diff scoped to stated objective with no stray files or secrets (`C-10`)
- [ ] Documentation / changelog / tests updated as applicable
