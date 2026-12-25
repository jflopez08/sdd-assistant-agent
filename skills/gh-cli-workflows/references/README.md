# GitHub CLI Reference Documentation

This directory contains detailed command references for GitHub CLI (`gh`) operations in the
`gh-cli-workflows` skill. These files are loaded on-demand when you need specific command details.

## Contents

- [Available References](#available-references)
- [How to Use](#how-to-use)
- [Quick Command Lookup](#quick-command-lookup)

## Available References

### Core Operations

- **[pull-requests.md](pull-requests.md)** — Pull request operations (`gh pr`)
  - Create, list, view, checkout pull requests
  - Review, comment, edit, merge, close, and reopen PRs
  - Common merge patterns and check inspection
- **[issues.md](issues.md)** — Issue operations (`gh issue`)
  - Create, list, view, search issues
  - Comment, edit labels/milestones/assignees, close, reopen, pin, lock
  - Transfer, delete, and create linked branches (`gh issue develop`)
- **[repositories.md](repositories.md)** — Repository operations (`gh repo`)
  - Create, clone, fork, view, and list repositories
  - Edit settings, archive, delete, set default repo
  - Sync forks and manage deploy keys
- **[workflows.md](workflows.md)** — GitHub Actions operations (`gh workflow`, `gh run`)
  - List, view, enable/disable, and dispatch workflows
  - View, watch, download artifacts, rerun, cancel, and delete runs
- **[releases.md](releases.md)** — Releases, tags, assets, and direct API calls (`gh release`, `gh api`)
  - Draft, create, edit, publish, upload/download assets, and delete releases
  - Idempotent release creation and checksum verification
  - Read-only and confirmation-gated mutating `gh api` REST/GraphQL patterns
- **[troubleshooting.md](troubleshooting.md)** — Failure diagnosis and remediation
  - Auth failures, token scopes, 403 errors, repo context, rate limits, and blocked merges/dispatches

For additional `gh` subcommands without a dedicated reference file (such as `gh project`,
`gh gist`, `gh codespace`, `gh secret`, `gh variable`, `gh label`, or `gh extension`), consult
the official [GitHub CLI Manual](https://cli.github.com/manual/) or use `gh api` patterns in
[releases.md](releases.md).

## How to Use

When you need detailed information about a specific command category, refer to the matching file:

- Need to create, review, or merge a PR? See [pull-requests.md](pull-requests.md)
- Need to triage or link issues? See [issues.md](issues.md)
- Need to manage a repository or fork? See [repositories.md](repositories.md)
- Need to inspect or dispatch Actions workflows? See [workflows.md](workflows.md)
- Need to draft a release, upload assets, or call `gh api`? See [releases.md](releases.md)
- Hit an auth, scope, remote, or rate-limit error? See [troubleshooting.md](troubleshooting.md)

## Quick Command Lookup

**Pull Requests:**
```bash
gh pr list --state open
gh pr create --base main --title "..." --body-file pr-body.md
gh pr merge 123 --squash --delete-branch
```

**Issues:**
```bash
gh issue list --state open
gh issue create --title "..." --body-file issue.md
gh issue close 123 --reason completed
```

**Repositories:**
```bash
gh repo list
gh repo view owner/repo --json nameWithOwner,defaultBranchRef
gh repo sync
```

**Workflows:**
```bash
gh run list --limit 10
gh run view 123456 --log-failed
gh workflow run workflow.yml --ref main
```

**Releases & API:**
```bash
gh release list --limit 10
gh release create v1.30.0 --title "v1.30.0" --notes-file RELEASE_NOTES.md --draft
gh api rate_limit --jq '.resources.core | {remaining, limit, reset}'
```
