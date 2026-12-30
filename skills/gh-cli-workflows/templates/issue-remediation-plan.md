# Issue Remediation Plan

<!--
Template for synthesizing one or more GitHub issues into an actionable remediation plan.
Resolve ambiguous proposals via ask_followup_question before finalizing tasks or mutating files.
Run `date +%Y-%m-%d` (Bash) or `Get-Date -Format yyyy-MM-dd` (PowerShell) to populate Date.
Never include tokens, passwords, or private credentials (C-10).
-->

## Metadata

- **Repository:** `<owner/repo>`
- **Milestone:** `<milestone title | None>`
- **Issues Covered:** `<#N, #M — short titles>`
- **Date:** `<YYYY-MM-DD>`
- **Target Mode:** `<SDD Phase Plan (specs/ exists) | SDD Active-Phase Insert-Task | Standalone (git-workflows)>`
- **Base Branch:** `<base-branch>`
- **Requirements Impact:** `<None | REQ-XXX updated via sdd-requirements Mode 2 | N/A (no specs/)>`
- **Governance Decision ID:** `<DEC-P<NN>-<XX> / DEC-<NNN> (via sdd-spec-author) | None | N/A (no specs/)>`

## Issue Classification & Resolution Matrix

| Issue | Classification | Relationships (Umbrella / Blockers) | Affected Files | Chosen Resolution | Source Criteria | Target Task |
|-------|----------------|-------------------------------------|----------------|-------------------|-----------------|-------------|
| `#<N>` | `Clear` / `Ambiguous` | `<Parent of #X / Blocked by #Y / None>` | `<path/to/file>` | `<Concise summary of chosen fix>` | `<AC items or # Manual:>` | `<Task ID or Step #>` |
| `#<M>` | `Clear` / `Ambiguous` | `<Parent of #X / Blocked by #Y / None>` | `<path/to/file>` | `<Concise summary of chosen fix>` | `<AC items or # Manual:>` | `<Task ID or Step #>` |

## Ambiguous Issue Decisions Resolved

For each issue classified as `Ambiguous`, record the decision confirmed via
`ask_followup_question` and the engineering rationale:

### `#<N>` — `<Short Issue Title>`

- **Open Question / Options Considered:** `<Option A vs. Option B>`
- **Chosen Option:** `<Selected option and owner confirmation>`
- **Rationale:**
  - **DRYness:** `<How this reuses existing code, helpers, docs, or single sources of truth>`
  - **Post-install Portability:** `<How this avoids unguarded repo-only paths or source leaks>`
  - **OS-awareness:** `<How this behaves across Linux/macOS Bash and Windows PowerShell>`

## Dependency-Ordered Remediation Steps & Verification

Execute steps in dependency order. Update or mark each step as verification passes.

1. **`<Task ID / Step 1>`** — Covers `<#N>`
   - **Files:** `<path/to/file>`
   - **Action:** `<Exact scoped change>`
   - **Depends on:** `None`
   - **Source Criteria:** `<Sanitized acceptance criteria from issue form, or # Manual: fallback>`
   - **Verification:**
     - Bash: `<validation command>`
     - PowerShell: `<equivalent validation command or note>`

2. **`<Task ID / Step 2>`** — Covers `<#M>`
   - **Files:** `<path/to/file>`
   - **Action:** `<Exact scoped change>`
   - **Depends on:** `<Task ID / Step 1>`
   - **Source Criteria:** `<Sanitized acceptance criteria from issue form, or # Manual: fallback>`
   - **Verification:**
     - Bash: `<validation command>`
     - PowerShell: `<equivalent validation command or note>`

## GitHub Issue Lifecycle Plan

Confirm mutations via `ask_followup_question` before executing remote `gh` updates. Use the
canonical `status:*` / `type:*` labels (no `phase:<NN>` labels; group by GitHub Milestone) or
transparent legacy fallback (`in-progress`, `bug`, `enhancement`) if canonical labels are absent.
Never close `Refs #<N>` issues.

| Issue | 1. Planned | 2. In Progress (Start) | 3. In Review (PR Open) | 4. Closed / Post-Merge Cleanup |
|-------|------------|------------------------|------------------------|--------------------------------|
| `#<N>` | Add `status:planned` (remove `status:backlog`) | Assign `@me`, add `status:in-progress` (fallback `in-progress`) | Add `status:in-review`, link in PR `## Related Issues` | Strip active `status:*`/`in-progress` (manual `gh issue close` + SHA on non-default `--base`) |
| `#<M>` | Add `status:planned` (remove `status:backlog`) | Assign `@me`, add `status:in-progress` (fallback `in-progress`) | Add `status:in-review`, link in PR `## Related Issues` | Strip active `status:*`/`in-progress` (manual `gh issue close` + SHA on non-default `--base`) |

- **Planned (Bash / PowerShell):**
  `gh issue edit <N> --add-label status:planned --remove-label status:backlog`
- **Start (Bash / PowerShell):**
  `gh issue edit <N> --add-assignee @me --add-label status:in-progress --remove-label status:planned`
- **Review (Bash / PowerShell):**
  `gh issue edit <N> --add-label status:in-review --remove-label status:in-progress`
- **Post-merge cleanup — auto-closed on default branch (Bash / PowerShell):**
  `gh issue edit <N> --remove-label status:in-review --remove-label status:in-progress --remove-label in-progress`
- **Post-merge cleanup — non-default `--base` fallback (Bash):**
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label status:in-review --remove-label status:in-progress --remove-label in-progress`
- **Post-merge cleanup — non-default `--base` fallback (PowerShell):**
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)."; if ($LASTEXITCODE -eq 0) { gh issue edit <N> --remove-label status:in-review --remove-label status:in-progress --remove-label in-progress }`

## Hand-off

- **SDD Multi-Issue Mode (`specs/` present):** Feed this plan into `sdd-plan` / `sdd-tasks` /
  `sdd-validation` (do not duplicate normative policy into source files).
- **SDD Single-Issue Mode (`specs/` present):** Route to active-phase `sdd-tasks` `Insert-Task`
  (atomic 3-file update via `sdd-phase-planner`).
- **Requirements / Governance (`specs/` present):** Trigger `sdd-requirements` (Mode 2 scope
  check) or `sdd-governance` (`DEC-P<NN>-<XX>` / `DEC-<NNN>` via `sdd-spec-author` with caller
  `date` and `D-06` deferral) when flagged above; skip when `specs/` is absent.
- **Standalone Mode (no `specs/`):** Execute the ordered steps on a task/feature branch via
  `git-workflows`, open a PR with `gh pr create` after approval (`C-16`), and complete Stage 4
  cleanup after merge.
