---
name: task-review
description: Use when the user wants a strictly read-only code or pull-request review for an SDD task or phase branch without modifying files, git state, or merging (e.g. "review the PR", "review this PR without merging", "task-review", "audit the diff for T35-03", "check phase-35 completion gates", "review phase/35-task-review-qa-shell-ci before merging"). Resolves base branch and phase deterministically, inspects diffs across five dimensions against specs/constitution.md and .bob/rules-sdd-assistant/sdd-rules.md (global fallback ~/.bob/rules-sdd-assistant/sdd-rules.md on macOS/Linux or $HOME\.bob\rules-sdd-assistant\sdd-rules.md on Windows; populated by both global and --workspace/-Workspace installs), audits phase-PR completion gates and frozen-phase immutability, returns a structured APPROVED / NEEDS CHANGES / BLOCKED verdict, and hands off to task-merge when ready.
metadata:
  author: "Product Excellence Office"
  version: "1.38.0"
  display_name: Task Review
  short_description: Performs a strictly read-only 5-dimension PR/diff review and phase-PR completion gate audit, then hands off to task-merge.
  iconName: checkmark
  example_prompts:
    - "Review the PR for task T35-03 without merging"
    - "task-review — audit the diff on the current feature branch"
    - "Review phase/35-task-review-qa-shell-ci against develop and check phase gates"
    - "Check whether PR #42 meets spec, security, and test requirements"
    - "Run a read-only diff review for T34-05 before handing off to task-merge"
---

# Task Review

Performs a strictly read-only, five-dimension code and pull-request review for SDD single-task
branches (`feature/<task-id>`) and phase branches (`phase/<NN>-<slug>` or `feature/phase-<NN>`).
Audits diffs against `specs/constitution.md`, `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows — both global and `--workspace`/`-Workspace` installs populate the global fallback), and the active
`specs/phases/phase-<NN>/tasks.md`, runs phase-PR completion and frozen-phase immutability checks,
issues a structured verdict (`APPROVED` / `NEEDS CHANGES` / `BLOCKED`), and hands off to
**`task-merge`** when the change is ready to integrate.

> **Read-only guarantee:** This skill never edits files, never mutates git history or branch
> state, and never merges, approves, comments on, or closes a PR on GitHub. Use **`task-merge`**
> for sync and merge execution.

### Supported Flags

| Flag | Purpose |
|------|---------|
| `--base <branch>` | Explicit target base branch (overrides `D-22` Steps 2–4 detection) |
| `--phase <NN>` | Explicit phase number for phase-PR completion gate verification and `tasks.md` resolution |
| `--pr <number>` | Explicit pull request number to inspect via `gh pr view` and `gh pr diff` |
| `--paths <path...>` | Explicit repo-relative file or directory path(s) to review via diff limited to `-- <paths>`, falling back to full-file inspection when no diff exists |
| `--diff <range>` | Explicit Git diff or commit range (e.g., `HEAD~1..HEAD`, `origin/main...HEAD`) to inspect via `git diff <range>` |

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Pre-Merge Review Gate — read-only diff audit and phase-PR completion check |
| Runs after | `git-workflows` (Workflow 1 PR creation) or `task-implement` |
| Runs before | `task-merge` (sync and merge execution) |
| Inputs expected | Feature (`feature/<task-id>`) or phase (`phase/<NN>-<slug>` / `feature/phase-<NN>`) branch, or `--pr <number>`, and governing SDD docs |

## Operating Assumptions

- Commands run inside an initialized Git repository with remote `origin` configured (or an accessible local base branch ref).
- The `gh` CLI is optional: when installed and authenticated it supplies PR metadata (`baseRefName`, `headRefName`, `state`, `url`, `body`) and `gh pr diff`; when unavailable, the skill falls back to read-only local `git diff` and discloses the fallback.
- Target `<base-branch>` resolves per the canonical 5-step `D-22` order in `.bob/rules-sdd-assistant/sdd-rules.md` (see Phase 1, Step 4).
- Active phase files resolve via deterministic phase resolution including Step 1.5 branch-name inference (`^(feature/)?phase[-/]?0*([0-9]+)`), with legacy root `specs/tasks.md` fallback; when `specs/` is absent, apply standalone no-`specs/` mode per `D-25` Step 4.
- When invoked headlessly by the `task-reviewer` agent persona, skip `ask_followup_question`, return any missing/ambiguous inputs (or unresolved `<base-branch>` / unreadable diff) in `blocking_findings`, and map verdicts using [`references/review-checklist.md`](references/review-checklist.md#verdict-mapping-markdown-and-persona-json).

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when confirmation is required before the next step (e.g., ambiguous branch/phase, handing off to `task-merge`, or deciding how to handle `NEEDS CHANGES`). | Do not ask in plain prose or silently advance to `task-merge` without explicit user direction. |
| Stay strictly read-only: only execute inspection commands (`git branch --show-current`, `git status --short`, `git log`, `git diff`, `git show`, `git rev-list`, `gh pr view`, `gh pr diff`). | Do not edit, create, or delete files, and never run `git add`, `git commit`, `git push`, `git checkout`, `git switch`, `git rebase`, `git merge`, `git reset`, `git tag`, `git branch -d/-D`, `gh pr merge`, `gh pr review`, `gh pr edit`, or `gh pr close`. |
| Return `BLOCKED` whenever any ❌ blocking finding exists — including spec violations, security issues, failing/weakened tests, unchecked phase tasks, failed/pending pre-tag validation gates, or unintended edits to frozen phase directories. | Do not return `APPROVED` when a blocking issue, unchecked task, pending pre-tag gate, or frozen-phase mutation is present. |
| Ground every finding in exact file paths, line numbers/hunks, and rule/spec/task IDs observed directly in the inspected diff or governing files. | Do not invent, extrapolate, or fabricate diff lines, symbol names, rule IDs, test results, or review findings. |

---

## Phase 1 — Identify Branch, PR, Base Branch, and Phase

1. Check the current branch and working-tree status (read-only):
   ```bash
   git branch --show-current
   git status --short
   ```
   - If `--pr <number>`, `--paths <path...>`, or `--diff <range>` is supplied, inspect that scope directly in Steps 3 and 6 even when checked out on another branch.
   - If no `--pr <number>`, `--paths <path...>`, or `--diff <range>` is supplied and HEAD is detached or on a protected/base branch (`<resolved-base-branch> (D-22) ∪ {main, master, develop}`), call `ask_followup_question` to ask which branch, PR number, diff range, path(s), or task/phase scope to review. Do not guess.

2. Classify the scope under review:
   - **Single-task branch:** `feature/<task-id>` (e.g., `feature/t35-03`)
   - **Phase branch:** `phase/<NN>-<slug>` or `feature/phase-<NN>` matching `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/35-task-review-qa-shell-ci`, `feature/phase-35`)
   - **File/path scope (`--paths <path...>`):** inspect `git diff <base-ref>...HEAD -- <paths>` (or `git diff -- <paths>` for uncommitted working-tree changes), falling back to full-file read inspection when no diff exists (disclose the fallback in the review summary).
   - **Diff/commit-range scope (`--diff <range>`):** inspect `git diff <range>` (and `git log <range> --oneline` when applicable for a commit range).
   - If the branch matches neither pattern and no `--pr` / `--phase` / `--paths` / `--diff` was given, confirm the intended scope via `ask_followup_question` before continuing.

3. Surface PR metadata via `gh` when available (read-only):
   ```bash
   gh pr view [<pr-number>] --json number,title,state,baseRefName,headRefName,url,body 2>/dev/null || echo "gh CLI unavailable or no open PR"
   # PowerShell: try { gh pr view [<pr-number>] --json number,title,state,baseRefName,headRefName,url,body } catch { "gh CLI unavailable or no open PR" }
   ```
   Record the PR number, title, URL, head branch, base branch, state, and body (for the Dimension 1 closing-keyword audit) if returned. If `gh` is unavailable or unauthenticated, continue with local read-only git inspection and note the fallback in the review summary (skip closing-keyword checks cleanly).

4. Resolve `<base-branch>` using the canonical 5-step `D-22` precedence order in `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows): explicit `--base` / caller → existing PR `baseRefName` → `specs/constitution.md` → `origin/HEAD` / `origin/main` / `origin/master` / local `main` or `master` → halt and call `ask_followup_question` (or return `"comment"` / `"blocked"` in read-only subagents).

5. Resolve the active phase specification (`<TASKS_FILE>`) using this deterministic 4-step rule:
   1. **Step 1:** Explicit `--phase <NN>` or task-ID prefix (`T<N>-XX` → `specs/phases/phase-<NN>/tasks.md`, zero-padded to two digits).
   2. **Step 1.5:** Branch-name inference — if the head/current branch matches `^(feature/)?phase[-/]?0*([0-9]+)`, extract the numeric capture group zero-padded to two digits and target `specs/phases/phase-<NN>/tasks.md`.
   3. **Step 2:** Active status header scan across `specs/phases/phase-*/tasks.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress` (halt and call `ask_followup_question` if more than one match exists).
   4. **Step 3:** Legacy fallback to root `specs/tasks.md` (note the migration hint pointing to `specs/phases/phase-<NN>/`).

6. Inspect commit history, diff statistics, or target files (read-only; do **not** run `git fetch` if doing so is disallowed in strict read-only environments — use `origin/<base-branch>` if present, otherwise `<base-branch>`):
   ```bash
   git log <base-ref>..HEAD --oneline
   git diff <base-ref>...HEAD --stat
   ```
   - When `--pr <number>` is supplied and `gh` is available, inspect PR files/diff with `gh pr diff <pr-number>`. Note clearly if falling back from `gh pr diff` to local `git diff <base-ref>...HEAD`.
   - When `--diff <range>` is supplied, inspect `git diff <range>` (and `git log <range> --oneline` when applicable).
   - When `--paths <path...>` is supplied, inspect `git diff <base-ref>...HEAD -- <paths>` (or `git diff -- <paths>` for working-tree edits). If no diff exists for those paths (e.g., clean/untracked/full-file review), perform full-file read inspection and disclose the fallback in the review summary.

---

## Phase 2 — Load Governing Standards & Run Phase-PR Gate

1. Read the governing documents relevant to the scope:
   - `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows; populated by both global and `--workspace`/`-Workspace` installs)
   - **Standalone no-`specs/` mode (`D-25` Step 4):** If `specs/` is absent, skip missing spec/phase reads, review strictly against `.bob/rules-sdd-assistant/sdd-rules.md` (if present) and local repository conventions, report `N/A (no specs/ present)` for spec/phase gates, and do not fail or fabricate spec findings.
   - Otherwise, read `specs/constitution.md` and resolved `specs/phases/phase-<NN>/tasks.md` (or legacy `specs/tasks.md`).
   - For phase-branch PRs (or when `--phase <NN>` is provided), also read `specs/phases/phase-<NN>/validation.md` and `specs/phases/phase-<NN>/plan.md` (if present).

2. **Phase-PR Completion Gate** (mandatory whenever the head branch matches `^(feature/)?phase[-/]?0*([0-9]+)` or `--phase <NN>` targets a phase-branch PR):
   - **Task completion:** Confirm every in-scope task in `specs/phases/phase-<NN>/tasks.md` is marked `[x]` — flag every remaining `- [ ]` row or incomplete task block as a **blocking** finding.
   - **Pre-tag / pre-merge validation gates:** Confirm all pre-tag / pre-merge gates in `specs/phases/phase-<NN>/validation.md` (and `plan.md` exit criteria, if present) are marked `✅ PASS` — flag every pending `[ ]` or failing `❌` gate as a **blocking** finding.
   - **Frozen-phase immutability:** Inspect changed paths (`git diff <base-ref>...HEAD --name-status` or `gh pr diff <pr-number> --name-only`) and check whether any modified file resides under a `specs/phases/phase-*/` directory whose files are marked `Status: 🔒 Frozen`. Any unintended mutation to a frozen phase directory is a **blocking** finding (record exact paths).
   - Record the Phase Completion Gate verdict: `✅ PASS`, `❌ BLOCKED`, or `N/A` (single-task PR without phase-PR scope).

---

## Phase 3 — Strictly Read-Only 5-Dimension Diff Review

Inspect the full diff (`gh pr diff <pr-number>`, `git diff <range>`, or `git diff <base-ref>...HEAD [-- <paths>]`), or the full file contents when `--paths` has no diff. If no diff or target file can be read, stop and return `INCOMPLETE / NOT REVIEWED` (halt; `"comment"` in persona JSON with `blocking_findings` populated) explaining why the scope could not be evaluated.

Evaluate every one of the **five dimensions** without skipping any category, even when it passes cleanly. Full scoring rules, checklists, phase-gate checks, and example findings live in [`references/review-checklist.md`](references/review-checklist.md).

1. **Correctness & Spec Adherence** — implementation satisfies stated task/phase acceptance criteria, contracts, and normal/error/boundary paths; no debug leftovers, dead code, or unrelated scope creep. Includes the read-only, offline-safe, no-`specs/`-safe PR closing-keyword & multi-task safety audit in [`references/review-checklist.md`](references/review-checklist.md#1-correctness--spec-adherence).
2. **Tests & Verification** — changed behaviour is covered by tests or validation checks; existing tests are not deleted, skipped, or weakened; reported verification evidence matches the diff. (If tests need execution, suggest running `qa-go`, `qa-rust`, or `qa-python` — do not mutate repo state.)
3. **Naming & Code Style** — identifiers, filenames, YAML frontmatter, rule/spec prefix formats (`- (Letter-##)`), and formatting follow `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows; populated by both global and `--workspace`/`-Workspace` installs) and local repository conventions.
4. **Security & Secrets** — no hardcoded credentials, tokens, or secrets; inputs validated safely; no unsafe shell interpolation, privilege escalation, or sensitive-data exposure; no unjustified risky dependencies.
5. **Architecture & Maintainability** — respects layer, skill, and agent persona ownership boundaries, `specs/constitution.md` invariants, least-privilege scoping, and line/size limits; avoids unnecessary coupling or structural drift.

For every issue found, record:
- Severity: `⚠️` (non-blocking warning) or `❌` (blocking finding)
- Dimension
- Exact repo-relative file path and line number / hunk header
- Governing reference (rule ID, constitution section, or task ID if applicable)
- Concrete observed issue and actionable remediation

---

## Phase 4 — Structured Verdict & Hand-Off Report

Render the review using [`templates/review-report.md`](templates/review-report.md) (include the Phase Completion Gate block for phase-branch PRs):

```markdown
## PR Review: <head-branch> → <base-branch> (read-only)

**PR:** <#number + URL, or "local branch diff">
**Phase Gate (`phase-<NN>`):** ✅ PASS / ❌ BLOCKED / N/A
**Fallback:** <none, or e.g. "gh unavailable — used local git diff">

### ✅ / ❌  Phase Completion Gate (phase-branch PRs only — phase-<NN>)
<all tasks [x], validation.md pre-tag gates ✅ PASS, zero frozen-phase mutations — or exact blockers>

### ✅ / ⚠️ / ❌  Correctness & Spec Adherence
<evidence-backed findings or "Clean — no issues found">

### ✅ / ⚠️ / ❌  Tests & Verification
<evidence-backed findings>

### ✅ / ⚠️ / ❌  Naming & Code Style
<evidence-backed findings>

### ✅ / ⚠️ / ❌  Security & Secrets
<evidence-backed findings>

### ✅ / ⚠️ / ❌  Architecture & Maintainability
<evidence-backed findings>

---
Overall: APPROVED / NEEDS CHANGES / BLOCKED / INCOMPLETE / NOT REVIEWED
```

**Verdict rules:** (see canonical 4-row mapping in [`references/review-checklist.md`](references/review-checklist.md#verdict-mapping-markdown-and-persona-json)):
- **BLOCKED:** Any `❌` finding in any dimension, any unchecked in-scope phase task, any pending/failing pre-tag validation gate, or any unintended frozen-phase mutation. Do **not** recommend merging; list every required fix.
- **NEEDS CHANGES:** Zero `❌` findings, one or more `⚠️` warnings. Summarize follow-ups and ask via `ask_followup_question` whether to fix first or explicitly proceed to `task-merge` with documented warnings.
- **APPROVED:** All five dimensions `✅` and Phase Completion Gate `✅ PASS` (or `N/A` / `N/A (no specs/ present)`). Note that the review is clean and offer hand-off to `task-merge` via `ask_followup_question`.
- **INCOMPLETE / NOT REVIEWED (halt):** Missing/ambiguous input, unreadable diff, or unresolved `<base-branch>`. Do **not** recommend merging; list missing inputs to supply before re-running.

**Next-step prompt:** Call `ask_followup_question` with choices matching the verdict:
- On `APPROVED`: Hand off to `task-merge` / Stay read-only (done for now).
- On `NEEDS CHANGES`: Fix warnings first / Accept warnings and hand off to `task-merge` / Done for now.
- On `BLOCKED`: Fix blockers and re-run `task-review` / Done for now (never offer direct merge).
- *Optional follow-up:* Accepted `⚠️` warnings can be promoted to tracked GitHub issues via the parent orchestrator or `gh-cli-workflows` (confirmation-gated; see `gh-cli-workflows/references/issues.md` *Reverse SDD-to-GitHub Promotion*).

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Read-only 5-dimension review report, Phase Completion Gate verdict (when applicable), structured verdict (`APPROVED` / `NEEDS CHANGES` / `BLOCKED`), and exact remediation list |
| Next skill | `task-merge` (only on `APPROVED` or explicitly accepted `NEEDS CHANGES`), or `task-implement` to fix blockers/warnings |
| Hand-off condition | Review verdict issued and user explicitly selects the next action via `ask_followup_question` |

---

## Reference Files

| File | Contents |
|---|---|
| [`references/review-checklist.md`](references/review-checklist.md) | Five-dimension checklist, phase-PR gate checklist, scoring guide, blocking rules, and persona JSON mapping |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Common failure modes, fallbacks, and recovery steps for read-only reviews |
| [`templates/review-report.md`](templates/review-report.md) | Canonical Markdown review report template |
