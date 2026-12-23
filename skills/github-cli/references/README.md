# GitHub CLI Reference Documentation

This directory contains detailed command references for GitHub CLI operations. These files are loaded on-demand when you need specific command details.

## Contents

- [Available References](#available-references)
- [How to Use](#how-to-use)
- [Quick Command Lookup](#quick-command-lookup)

## Available References

### Core Operations
- **[repositories.md](repositories.md)** - Repository operations (`gh repo`)
  - Create, clone, fork repositories
  - View and list repositories
  - Edit settings, archive, delete
  - Sync forks, manage deploy keys

- **[pull-requests.md](pull-requests.md)** - Pull request operations (`gh pr`)
  - Create, list, view pull requests
  - Review and comment
  - Edit, merge, close PRs
  - Common merge patterns

- **[issues.md](issues.md)** - Issue operations (`gh issue`)
  - Create, list, view issues
  - Comment and edit
  - Close, reopen, pin, lock
  - Transfer, delete, develop from issues

- **[workflows.md](workflows.md)** - Workflow operations (`gh workflow`, `gh run`)
  - List, view, enable/disable workflows
  - Run workflows with inputs
  - View, watch, download artifacts
  - Rerun, cancel, delete runs

### Additional Features
- **releases.md** - Release management (`gh release`)
- **projects.md** - GitHub Projects (`gh project`)
- **gists.md** - Gist operations (`gh gist`)
- **codespaces.md** - Codespace management (`gh codespace`)
- **search.md** - Search operations (`gh search`)
- **secrets-variables.md** - Secrets and variables (`gh secret`, `gh variable`)
- **labels.md** - Label management (`gh label`)
- **extensions.md** - Extension management (`gh extension`)
- **api.md** - Direct API requests (`gh api`)

## How to Use

When you need detailed information about a specific command category, refer to the appropriate file. For example:

- Need to merge a PR? See [pull-requests.md](pull-requests.md)
- Need to create a repository? See [repositories.md](repositories.md)
- Need to trigger a workflow? See [workflows.md](workflows.md)
- Need to manage issues? See [issues.md](issues.md)

Each reference file includes:
- Complete command syntax
- Common usage patterns
- Practical examples
- Workflow demonstrations
- Bulk operation examples

## Quick Command Lookup

### Most Common Commands

**Pull Requests:**
```bash
gh pr list --state open
gh pr create --title "..." --body "..."
gh pr merge 123 --squash --delete-branch
```

**Issues:**
```bash
gh issue list --state open
gh issue create --title "..." --body "..."
gh issue close 123
```

**Repositories:**
```bash
gh repo list
gh repo create my-repo --public
gh repo view owner/repo
```

**Workflows:**
```bash
gh run list --limit 10
gh workflow run workflow.yml
gh run watch 123456
```

For complete details, see the individual reference files.