# Troubleshooting — `gh-cli-workflows`

Common failure modes encountered when running `gh` commands through the `gh-cli-workflows` skill, with
diagnostic steps and remediation actions for each.

---

## Contents

- [Failure Mode 1 — Authentication Required or Invalid Token](#failure-mode-1--authentication-required-or-invalid-token)
- [Failure Mode 2 — Insufficient Scopes or 403 Forbidden](#failure-mode-2--insufficient-scopes-or-403-forbidden)
- [Failure Mode 3 — Wrong Repository Context or Ambiguous Remote](#failure-mode-3--wrong-repository-context-or-ambiguous-remote)
- [Failure Mode 4 — GitHub API Rate Limit Exceeded](#failure-mode-4--github-api-rate-limit-exceeded)
- [Failure Mode 5 — Workflow Dispatch or PR Merge Rejected](#failure-mode-5--workflow-dispatch-or-pr-merge-rejected)
- [See Also](#see-also)

---

## Failure Mode 1 — Authentication Required or Invalid Token

**Symptom**

A `gh` command fails with `To get started with GitHub CLI, please run: gh auth login`,
`HTTP 401: Bad credentials`, or `error validating token: missing required scope`.

**Diagnosis**

1. Check current authentication state without printing any token value:
   ```bash
   gh auth status
   ```
2. Check whether `GH_TOKEN` or `GITHUB_TOKEN` is overriding keyring credentials (report presence only, never the value):
   ```bash
   test -n "$GH_TOKEN" && echo "GH_TOKEN is set" || echo "GH_TOKEN is unset"
   test -n "$GITHUB_TOKEN" && echo "GITHUB_TOKEN is set" || echo "GITHUB_TOKEN is unset"
   ```
3. Confirm the target host matches the authenticated host (for example `github.com` vs an Enterprise Server hostname):
   ```bash
   git remote -v
   ```

**Remediation**

- If unauthenticated or the cached token expired, re-authenticate interactively:
  ```bash
  gh auth login
  ```
- If targeting GitHub Enterprise Server, pass `--hostname`:
  ```bash
  gh auth login --hostname github.example.com
  ```
- If an expired environment variable is shadowing valid keyring credentials, unset it in the current shell and re-check with `gh auth status`.
- Never print, echo, or commit `GH_TOKEN`, `GITHUB_TOKEN`, or token files.

---

## Failure Mode 2 — Insufficient Scopes or 403 Forbidden

**Symptom**

Commands such as `gh pr create`, `gh workflow run`, `gh release create`, or `gh api` fail with
`HTTP 403: Resource not accessible by integration` or `must have push access to repository`.

**Diagnosis**

1. Inspect the active account and token scopes reported by `gh`:
   ```bash
   gh auth status
   ```
2. Verify access to the target repository:
   ```bash
   gh repo view owner/repo --json nameWithOwner,viewerPermission
   ```
3. If using multiple GitHub accounts, list authenticated accounts:
   ```bash
   gh auth status --show-token=false
   ```

**Remediation**

- If the token is missing required scopes (for example `repo`, `workflow`, or `read:org`), refresh scopes:
  ```bash
  gh auth refresh --scopes repo,workflow
  ```
- If the wrong account is active, switch accounts explicitly:
  ```bash
  gh auth switch --hostname github.com --user my-username
  ```
- If `viewerPermission` is `READ` or `TRIAGE`, ask the user to request write access or work from a fork and open a pull request. Do not bypass protections with `--admin` without explicit confirmation via `ask_followup_question`.

---

## Failure Mode 3 — Wrong Repository Context or Ambiguous Remote

**Symptom**

`gh pr list`, `gh issue create`, or `gh run list` returns `no git remotes found`,
`could not determine base repository`, or displays data from an upstream fork instead of the expected repository.

**Diagnosis**

1. Inspect configured Git remotes and the default `gh` repository:
   ```bash
   git remote -v
   gh repo set-default --view
   ```
2. Confirm you are inside the intended Git work tree:
   ```bash
   git rev-parse --show-toplevel
   ```

**Remediation**

- If multiple remotes exist (such as `origin` and `upstream`), set the default explicitly:
  ```bash
  gh repo set-default owner/repo
  ```
- For one-off commands against another repository, pass `--repo owner/repo`:
  ```bash
  gh pr list --repo owner/repo --state open
  ```
- If no remote is configured, run outside `gh-cli-workflows` (or via `git-workflows`) to configure `origin` before retrying.

---

## Failure Mode 4 — GitHub API Rate Limit Exceeded

**Symptom**

Commands fail with `HTTP 403: API rate limit exceeded` or `secondary rate limit`, especially
during `--paginate` queries or rapid polling loops.

**Diagnosis**

1. Check remaining REST and GraphQL quotas:
   ```bash
   gh api rate_limit --jq '{core: .resources.core, graphql: .resources.graphql}'
   ```
2. Confirm whether the request is running unauthenticated (60 requests/hour) or authenticated (5,000 requests/hour):
   ```bash
   gh auth status
   ```

**Remediation**

- Authenticate with `gh auth login` if running unauthenticated.
- Add `--limit` and narrow `--state` or `--search` filters instead of unbounded `--paginate` queries.
- Wait until the `reset` epoch shown by `gh api rate_limit` before retrying; do not retry in a tight loop.
- Prefer `gh run watch` over repeated manual `gh run view` polling calls.

---

## Failure Mode 5 — Workflow Dispatch or PR Merge Rejected

**Symptom**

`gh workflow run ci.yml` returns `could not find workflow` or `422 Unprocessable Entity`, or
`gh pr merge` fails because checks are pending, reviews are required, or the branch has conflicts.

**Diagnosis**

1. List available workflows and check the default branch and trigger configuration:
   ```bash
   gh workflow list
   ```
2. Inspect pull request checks, review status, and mergeability:
   ```bash
   gh pr view 123 --json mergeable,mergeStateStatus,reviewDecision,statusCheckRollup
   ```
3. Inspect recent failed workflow runs:
   ```bash
   gh run list --limit 10
   ```

**Remediation**

- For missing workflow errors, pass the exact workflow filename or ID from `gh workflow list` and verify the workflow defines a `workflow_dispatch` trigger on the target `--ref`.
- For blocked merges due to pending CI or missing reviews, wait for checks to pass or resolve requested reviews first.
- For merge conflicts, switch to local Git conflict resolution before retrying `gh pr merge`.
- Confirm with the user via `ask_followup_question` before deleting remote branches, closing PRs, or using `--admin` to override branch protection.

---

## See Also

- [`pull-requests.md`](pull-requests.md) — pull request creation, review, and merge commands
- [`issues.md`](issues.md) — issue querying, creation, and labeling reference
- [`repositories.md`](repositories.md) — repository inspection, defaults, and fork workflows
- [`workflows.md`](workflows.md) — GitHub Actions workflow dispatch and run monitoring
- [`releases.md`](releases.md) — release drafting, publishing, assets, and `gh api` patterns
