# Issue Remediation Plan

<!--
Template for synthesizing one or more GitHub issues into an actionable remediation plan.
Resolve ambiguous proposals via ask_followup_question before finalizing tasks or mutating files.
Run `date +%Y-%m-%d` (Bash) or `Get-Date -Format yyyy-MM-dd` (PowerShell) to populate Date.
Never include tokens, passwords, or private credentials (C-10).
-->

## Metadata

- **Repository:** `<owner/repo>`
- **Issues Covered:** `<#N, #M — short titles>`
- **Date:** `<YYYY-MM-DD>`
- **Target Mode:** `<SDD Phase Plan (specs/ exists) | Standalone (git-workflows)>`
- **Base Branch:** `<base-branch>`

## Issue Classification & Resolution Matrix

| Issue | Classification | Affected Files | Chosen Resolution | Target Task |
|-------|----------------|----------------|-------------------|-------------|
| `#<N>` | `Clear` / `Ambiguous` | `<path/to/file>` | `<Concise summary of chosen fix>` | `<Task ID or Step #>` |
| `#<M>` | `Clear` / `Ambiguous` | `<path/to/file>` | `<Concise summary of chosen fix>` | `<Task ID or Step #>` |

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
   - **Verification:**
     - Bash: `<validation command>`
     - PowerShell: `<equivalent validation command or note>`

2. **`<Task ID / Step 2>`** — Covers `<#M>`
   - **Files:** `<path/to/file>`
   - **Action:** `<Exact scoped change>`
   - **Depends on:** `<Task ID / Step 1>`
   - **Verification:**
     - Bash: `<validation command>`
     - PowerShell: `<equivalent validation command or note>`

## GitHub Issue Lifecycle Plan

Confirm mutations via `ask_followup_question` before executing remote `gh` updates. Ensure the
`in-progress` label exists (or create it once before editing issues).

| Issue | Start Action (Before Editing Code) | Close Action (After Commit Is Pushed) |
|-------|------------------------------------|---------------------------------------|
| `#<N>` | Assign `@me` and add label `in-progress` | Close citing resolving commit SHA (`Resolved in commit <SHA> (<summary>).`) and remove `in-progress` |
| `#<M>` | Assign `@me` and add label `in-progress` | Close citing resolving commit SHA (`Resolved in commit <SHA> (<summary>).`) and remove `in-progress` |

- **Start command (Bash / PowerShell):**
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
- **Close command (Bash):**
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- **Close command (PowerShell):**
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)."; if ($LASTEXITCODE -eq 0) { gh issue edit <N> --remove-label in-progress }`

## Hand-off

- **SDD Mode (`specs/` present):** Feed this plan into `sdd-plan` / `sdd-tasks` / `sdd-validation`
  (do not duplicate normative policy into source files).
- **Standalone Mode (no `specs/`):** Execute the ordered steps on a task/feature branch via
  `git-workflows`, open a PR with `gh pr create` after approval (`C-16`), and close issues after
  the resolving commit is pushed or merged.
