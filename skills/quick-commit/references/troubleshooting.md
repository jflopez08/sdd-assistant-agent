# Troubleshooting — `quick-commit`

Common failure modes encountered when running ad-hoc commits and pushes through the
`quick-commit` skill, with diagnostic steps and remediation actions for each.

---

## Contents

- [Failure Mode 1 — Detached HEAD State](#failure-mode-1--detached-head-state)
- [Failure Mode 2 — Protected Branch Push Blocked Missing Confirmation](#failure-mode-2--protected-branch-push-blocked-missing-confirmation)
- [Failure Mode 3 — Commit Message Fails Conventional Commits Validation](#failure-mode-3--commit-message-fails-conventional-commits-validation)
- [Failure Mode 4 — Non-Fast-Forward Push Rejection or Missing Upstream](#failure-mode-4--non-fast-forward-push-rejection-or-missing-upstream)
- [See Also](#see-also)

---

## Failure Mode 1 — Detached HEAD State

**Symptom**

`git branch --show-current` returns empty output in Step 2, so `quick-commit` cannot identify a
target branch to push to.

**Diagnosis**

1. Confirm HEAD state and recent commits:
   ```bash
   git branch --show-current
   git status --short --branch
   ```
2. Check existing local branches to see where work belongs:
   ```bash
   git branch -a
   ```

**Remediation**

- Stop immediately — do not commit or push from detached HEAD.
- Present branch options to the user via `ask_followup_question` (for example, creating a new named branch from current `HEAD` with `git checkout -b fix/short-description` or returning to an existing branch) and wait for explicit direction before retrying Step 2.

---

## Failure Mode 2 — Protected Branch Push Blocked Missing Confirmation

**Symptom**

A push targets a protected branch (`main`, `master`, or `develop`) without explicit user
confirmation, or the remote rejects the direct push due to branch-protection rules.

**Diagnosis**

1. Check the active branch name:
   ```bash
   git branch --show-current
   ```
2. Inspect the `git push` error output to distinguish missing local confirmation from a server-side branch-protection rejection.

**Remediation**

- If local confirmation was missing, surface the advisory warning from Step 2 and ask the user explicitly via `ask_followup_question`. Only proceed if the user answers **yes** — never push to a protected branch automatically.
- If the remote rejected the push due to server-side branch protection, do **not** retry with `--force`. Keep the local commit intact and ask whether to create a feature branch and open a PR using `task-commit` or `github-cli`.

---

## Failure Mode 3 — Commit Message Fails Conventional Commits Validation

**Symptom**

`scripts/validate_commit.py` rejects the proposed commit subject due to an invalid type,
missing colon/space, trailing period, or length exceeding 72 characters.

**Diagnosis**

1. Run the validator directly against the proposed subject line:
   ```bash
   python3 skills/quick-commit/scripts/validate_commit.py "docs(readme): fix install typo"
   ```
2. Measure character length of the subject line:
   ```bash
   printf '%s' "docs(readme): fix install typo" | wc -c
   ```

**Remediation**

- Revise the subject to match `<type>(<scope>): <imperative summary>`, at most 72 characters, with no trailing period (see [`conventional-commits.md`](conventional-commits.md)).
- Present the revised message to the user for approval via `ask_followup_question` before re-running Step 5.
- Never bypass `validate_commit.py` to force a malformed subject through.

---

## Failure Mode 4 — Non-Fast-Forward Push Rejection or Missing Upstream

**Symptom**

`git push` fails with `Updates were rejected because the remote contains work that you do not have locally` (non-fast-forward) or `has no upstream branch`.

**Diagnosis**

1. Inspect branch tracking and divergence against `origin`:
   ```bash
   git status -sb
   git remote -v
   ```
2. Fetch remote refs (read-only) to inspect ahead/behind counts:
   ```bash
   git fetch origin
   git log --oneline --left-right HEAD...@{upstream} 2>/dev/null || echo "No upstream configured"
   ```

**Remediation**

- For missing upstream on a new non-protected branch, re-run Step 6 using `git push --set-upstream origin feature/my-branch`.
- For non-fast-forward divergence, stop immediately — **never** force-push (`--force` or `--force-with-lease`). Tell the user to pull/rebase and resolve divergence manually, then re-run once synchronized.

---

## See Also

- [`branch-strategy.md`](branch-strategy.md) — branch detection and protected-branch rules
- [`conventional-commits.md`](conventional-commits.md) — Conventional Commits summary
