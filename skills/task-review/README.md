# task-review

Perform a strictly read-only, five-dimension PR and diff review (plus phase-PR completion gate
auditing) for SDD task and phase branches, then hand off to `task-merge` when ready.

## What it does

Provides a dedicated, read-only review workflow separated from merge execution (`task-merge`).
Resolves `<base-branch>` (`--base <branch>` → `gh pr view --json baseRefName` → remote default)
and `<TASKS_FILE>` deterministically (including Step 1.5 branch-name inference via
`^(feature/)?phase[-/]?0*([0-9]+)`). Inspects the full diff across five dimensions
(`Correctness & Spec Adherence`, `Tests & Verification`, `Naming & Code Style`, `Security & Secrets`,
`Architecture & Maintainability`) against `specs/constitution.md`, `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`), and the active
`tasks.md`. On phase-branch PRs, also verifies that all in-scope tasks are `[x]`, pre-tag gates in
`validation.md` are `✅ PASS`, and zero frozen phase directories were modified. Never edits files,
never mutates git state, and never merges PRs.

## Supported flags

| Flag | Purpose |
|------|---------|
| `--base <branch>` | Explicit target base branch (overrides `gh pr view --json baseRefName` and default detection) |
| `--phase <NN>` | Explicit phase number for phase-PR completion gate verification and `tasks.md` resolution |
| `--pr <number>` | Explicit pull request number to inspect via `gh pr view` and `gh pr diff` |

## How to invoke

```
Review the PR for task T35-03 without merging
task-review — audit the diff on the current feature branch
Review phase/35-task-review-qa-shell-ci against develop and check phase gates
Check whether PR #42 meets spec, security, and test requirements
Run a read-only diff review for T34-05 before handing off to task-merge
```

## Example output

```markdown
## PR Review: feature/t35-03 → main (read-only)

**PR:** #42 — https://github.com/org/repo/pull/42
**Phase Gate (`phase-35`):** N/A
**Fallback:** none

### ✅  Correctness & Spec Adherence
All task acceptance criteria in `specs/phases/phase-35/tasks.md` are satisfied; no dead code or unrelated changes.

### ✅  Tests & Verification
`validate-skill.sh` and `ci-validate-personas.sh` pass cleanly.

### ✅  Naming & Code Style
Frontmatter, TOC headings, and persona references follow repository conventions.

### ✅  Security & Secrets
Documentation and validator wrapper only — no hardcoded secrets or unsafe shell handling.

### ✅  Architecture & Maintainability
Strictly read-only skill separated cleanly from `task-merge`; aligned with `specs/constitution.md`.

---
Overall: APPROVED
```

## Workflow structure

**Phase 1 — Identify branch, PR, base branch, and phase**
- Read-only check of current branch and status; rejects detached/protected HEAD unless `--pr` is given
- Classifies single-task (`feature/<task-id>`) vs phase (`phase/<NN>-<slug>` / `feature/phase-<NN>`)
- Reads PR metadata via `gh pr view` when available (discloses fallback to local `git diff`)
- Resolves `<base-branch>` and `<TASKS_FILE>` (with Step 1.5 branch-name inference)

**Phase 2 — Load governing standards & run phase-PR gate**
- Reads `specs/constitution.md`, `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`), active `tasks.md`, and (for phase PRs) `validation.md` / `plan.md`
- Audits all tasks `[x]`, pre-tag gates `✅ PASS`, and frozen-phase immutability

**Phase 3 — Strictly read-only 5-dimension diff review**
- Reads full diff (`gh pr diff` or `git diff <base-ref>...HEAD`)
- Records evidence-backed `✅` / `⚠️` / `❌` findings across all five dimensions

**Phase 4 — Structured verdict & hand-off report**
- Issues `APPROVED`, `NEEDS CHANGES`, or `BLOCKED`
- Prompts next step via `ask_followup_question` (hands off to `task-merge` only when appropriate)

## Review dimensions

| Dimension | What is checked |
|-----------|-----------------|
| Correctness & Spec Adherence | Acceptance criteria, normal/error/boundary paths, no debug leftovers or scope creep |
| Tests & Verification | Changed behaviour covered, no weakened/deleted tests, evidence aligns with diff |
| Naming & Code Style | Clear names, frontmatter, rule prefix format (`- (Letter-##)`), formatting conventions |
| Security & Secrets | No hardcoded secrets, safe input handling, no unsafe shell interpolation or attack surface |
| Architecture & Maintainability | Ownership boundaries, constitution invariants, least privilege, line/size limits |

## Companion skills

| Skill | When to activate |
|-------|-----------------|
| task-merge | Downstream sync and merge execution after `APPROVED` (or explicitly waived `NEEDS CHANGES`) |
| task-implement | Upstream/remediation implementation when blockers or warnings must be fixed |
| git-workflows | Upstream branch/PR creation and conflict resolution |
| qa-go / qa-rust / qa-python | Inline QA execution if tests must be re-run before final verdict |

## Persona alignment

`task-review` pairs 1:1 with the read-only `.bob/agents/task-reviewer.md` persona (source-repository location: `agent_personas/` in `sdd-assistant-agent`, not present in installed workspaces) (`use_skill("task-review")`). The skill itself runs without subagent delegation.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
- [`references/review-checklist.md`](./references/review-checklist.md) — checklist, phase gates, scoring, and persona JSON mapping
- [`references/troubleshooting.md`](./references/troubleshooting.md) — common failure patterns and fallbacks
- [`templates/review-report.md`](./templates/review-report.md) — canonical Markdown report template
