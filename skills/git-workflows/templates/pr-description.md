# Pull Request Description Template
<!--
  HOW TO USE:
  Copy this file's content when creating a new PR, or configure your GitHub / GitLab / Bitbucket
  repository to use it as the default PR template:
  
    GitHub: create .github/PULL_REQUEST_TEMPLATE.md
    GitLab: create .gitlab/merge_request_templates/Default.md

  Replace every <placeholder> with real content.
  Delete any section that is genuinely not applicable — do not leave empty sections.
-->

## Summary

<!--
  One or two sentences describing WHAT this PR does.
  State the outcome, not the implementation: "Adds OAuth2 PKCE login flow" not "Modified auth.go".
-->

<one-line description of what this PR accomplishes>

---

## Related Issues

<!--
  One keyword per line. Fixes/Closes auto-close only on the default branch (use manual close + label
  cleanup on non-default --base or --no-pr). Refs #<N> is mandatory for partial multi-task PRs
  (never close a multi-task issue prematurely). Remove unused lines or write "None".
-->

Fixes #<N>
Closes #<N>
Refs #<N>

---

## Motivation & Context

<!--
  Explain WHY this change is needed.
  • What problem does it solve?
  • Link to the relevant issue, task, or ticket.
  • If this is part of a larger effort, mention the parent task/epic.
-->

**Issue / Task:** <!-- e.g. Refs T13-06 (use ## Related Issues above for GitHub closing keywords) -->

<why this change is necessary>

---

## Changes Made

<!--
  Summarise the significant changes. Use bullet points grouped by area if the PR is large.
  Focus on decisions and non-obvious choices — the diff shows the rest.
-->

- 
- 
- 

---

## Testing Done

<!--
  Describe how you tested this change. Be specific.
  • Unit tests added / updated?
  • Manual test steps performed?
  • Edge cases exercised?
  • Any limitations in test coverage and why?
-->

- [ ] Existing tests pass locally (`<test command>`)
- [ ] New tests added for changed behaviour
- [ ] Manual testing performed:

  <describe steps and outcomes>

---

## Commits

<!--
  Paste the output of:
    git log <base>..<head> --oneline
  
  Example:
    a1b2c3d feat(auth): add PKCE code verifier generation
    9f8e7d6 test(auth): add unit tests for PKCE verifier
    5c4b3a2 docs(auth): document PKCE flow in README
-->

```
<paste git log output here>
```

---

## Checklist

<!-- Tick each box before requesting review. Remove items that do not apply. -->

- [ ] All tests pass (CI is green or I have verified locally)
- [ ] No secrets, tokens, or credentials are present in this diff
- [ ] Branch is up to date with `main` (rebased or merged)
- [ ] I have self-reviewed the diff and removed debug code / commented-out blocks
- [ ] Documentation updated (if behaviour changed)
- [ ] Breaking changes are documented (if applicable)
