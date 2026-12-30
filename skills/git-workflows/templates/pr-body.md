# Pull Request Template (Task / Phase)

<!--
Template for PR bodies generated during the git-workflows Tracked Task / Phase Commit & PR
pipeline (Workflow 1). For general / standalone PR descriptions see pr-description.md.
All fields are required when opening a PR for a completed task or phase.
-->

**Task / Phase ID:** `<TASK-ID or Phase NN>`
**Base Branch:** `<base-branch>` *(resolved per `D-22`)*
**Goal:** `<One-sentence objective/goal from specs/phases/phase-<NN>/tasks.md or plan.md>`

## Related Issues

<!--
One keyword per line. Fixes/Closes auto-close only on the default branch (use manual close + label
cleanup on non-default --base or --no-pr). Refs #<N> is mandatory for partial multi-task PRs
(never close a multi-task issue prematurely). Remove unused lines or write "None".
-->

Fixes #<N>
Closes #<N>
Refs #<N>

## Summary of Changes

- `<file path>` — `<description of changes>`
- `<file path>` — `<description of changes>`

## Verification Status

- [x] Verification commands passed:
  - `<command 1>` — PASSED
  - `<command 2>` — PASSED
- [x] Full test suite passed
- [x] All acceptance criteria / phase gates verified
