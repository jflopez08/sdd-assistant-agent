# Branch Strategy Reference

> **quick-commit skill — branch strategy and advisory-warning design**

---

## Contents

- [Section 1 — Remote Branch Protection Is the Authoritative Gate](#section-1--remote-branch-protection-is-the-authoritative-gate)
- [Section 2 — Advisory-Warning Branches](#section-2--advisory-warning-branches)
- [Section 3 — Branches Safe for Direct Push](#section-3--branches-safe-for-direct-push)
- [Section 4 — Bypass Guidance](#section-4--bypass-guidance)
- [Section 5 — Team Convention Notes](#section-5--team-convention-notes)

---

## Section 1 — Remote Branch Protection Is the Authoritative Gate

Remote branch protection rules are the authoritative gate. The advisory warning surfaced by
`quick-commit` when you push directly to `main`, `master`, or `develop` is a best-effort
guardrail only. If the remote repository has branch-protection rules enabled (required reviews,
status checks, linear history enforcement, etc.), the push will be rejected by the remote
regardless of whether the skill's advisory warning was acknowledged.

The skill cannot know at the time of the advisory whether the remote will accept the push. It
surfaces the warning to prompt conscious intent — it does not guarantee the push will succeed,
and it does not bypass any server-side protection.

**Summary:** Confirm your remote protection settings through GitHub, GitLab, or Bitbucket before
relying on a direct push to a protected branch. The advisory warning is informational, not
protective.

---

## Section 2 — Advisory-Warning Branches

The following branch name patterns trigger the advisory-warning confirmation prompt when detected
by `git branch --show-current`:

| Pattern   | Rationale |
|-----------|-----------|
| `main`    | Default integration branch; direct pushes bypass PR review at most remotes |
| `master`  | Legacy default integration branch; same risk profile as `main` |
| `develop` | Common integration branch in Gitflow; typically protected in larger teams |

The match is an exact string match against the current branch name. Branches named `maintenance`
or `developer-notes` do **not** trigger the warning — only branches whose full name equals one
of the three patterns above.

This design is documented in **DEC-021** (advisory warning vs. hard stop): the skill is
explicitly scoped to miscellaneous out-of-band changes, and teams that permit direct commits on
these branches (single-contributor repos, documentation-only repos, small teams) should not be
blocked. The warning makes the risk visible without preventing a legitimate workflow.

---

## Section 3 — Branches Safe for Direct Push

The following branch patterns are considered safe for direct push without an advisory warning.
`quick-commit` proceeds to commit and push without any confirmation prompt when these patterns
are detected:

| Pattern              | Examples                                 | Description |
|----------------------|------------------------------------------|-------------|
| `feature/<name>`     | `feature/t9-02`, `feature/add-logging`   | Task-scoped feature work |
| `fix/<name>`         | `fix/typo-readme`, `fix/null-pointer`    | Bug-fix branches |
| `hotfix/<name>`      | `hotfix/cve-2025-001`                    | Production hotfix branches |
| `release/<version>`  | `release/1.9.0`, `release/v2`            | Release preparation branches |
| `chore/<name>`       | `chore/bump-deps`                        | Maintenance branches |
| `docs/<name>`        | `docs/update-readme`                     | Documentation-only branches |
| `refactor/<name>`    | `refactor/extract-helpers`               | Code restructuring branches |
| Any other name       | `my-experiment`, `jdoe/wip`              | Any branch not matching an advisory pattern |

> **Note:** `quick-commit` does not enforce a naming convention. Any branch whose full name is
> not `main`, `master`, or `develop` is treated as safe.

---

## Section 4 — Bypass Guidance

If you need to push directly to an advisory-warned branch and have already confirmed your intent:

1. **When the advisory prompt appears**, respond **yes** to acknowledge and proceed.

2. **If the remote rejects the push** (branch protection is enabled), `quick-commit` will stop
   and report the push failure. You must resolve this at the remote:
   - Temporarily disable branch protection rules (requires admin access).
   - Use the remote's "allow admin push" bypass option if available.
   - Switch to a feature branch and open a PR instead.

3. **If you want to skip the advisory entirely** for a one-off push, you can run the raw git
   commands manually:
   ```bash
   git add .
   git commit -m "<message>"
   git push origin <branch>
   ```
   This bypasses the skill's advisory prompt but not the remote's protection rules.

4. **Recurring bypass need** — if your team regularly commits directly to `main` and the prompt
   is disruptive, consider adjusting your workflow to use `task-commit` / the `sdd-workflower` mode for
   structured work and reserving `quick-commit` for feature branches.

---

## Section 5 — Team Convention Notes

### Small Teams and Single-Contributor Repos

Direct pushes to `main` are common and often desirable. The advisory warning adds one
confirmation step rather than blocking the workflow. Recommended approach:

- Leave remote branch protection **disabled** or use a lightweight "require signed commits" rule.
- Respond **yes** to the advisory when pushing small fixes, version bumps, or documentation
  updates directly.
- Use `quick-commit` freely on any branch; reserve the `sdd-workflower` mode / `task-commit` for tracked
  feature work.

### Medium Teams (3–10 Contributors)

Direct pushes to `main` should be rare. Recommended approach:

- Enable branch protection requiring at least one PR approval.
- Use `quick-commit` only on feature or fix branches; push to `main` only for emergency
  hotfixes with verbal team acknowledgement.
- Use the `sdd-workflower` mode for all tracked task work.

### Large Teams (10+ Contributors)

Direct pushes to `main` should never happen in normal workflow. Recommended approach:

- Enable strict branch protection: required reviews, required status checks, linear history.
- Treat `quick-commit` as a feature-branch tool only.
- Any push to `main` or `develop` that triggers the advisory should be a signal to stop and
  open a PR instead.

---

*This document supports [DEC-021](../specs/decisions.md#dec-021-quick-commit-main-branch-guard--advisory-warning-vs-hard-stop) and satisfies validation gates V9-07 and V9-08.*
