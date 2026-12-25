# Pull Request Review Comment Template

<!--
Template for structured PR reviews submitted via `gh pr review --body-file`.
Confirm review event (--comment | --approve | --request-changes) and body via
ask_followup_question before posting.
-->

## Review Summary

**Decision:** `Comment` | `Approve` | `Request Changes`
**Scope Reviewed:** `<PR #123 — brief description of files/commits inspected>`

`<1-2 sentences summarizing overall quality, correctness, and readiness.>`

## Blocking Issues

<!-- Remove or mark "None" if approving. Include file:line references and concrete fixes. -->

- **`<path/to/file>:<line>`** — `<Defect description, impact, and suggested fix.>`

## Non-Blocking Suggestions

- **`<path/to/file>:<line>`** — `<Optional improvement, clarity, or follow-up note.>`

## Verification Notes

- [ ] Checks / tests reviewed (`gh pr checks <num>`)
- [ ] Edge cases and error handling inspected
- [ ] No hardcoded secrets, tokens, or unapproved destructive actions
- **Gaps / Follow-ups:** `<None | describe missing tests or unverified paths>`
