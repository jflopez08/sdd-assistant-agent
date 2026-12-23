---
name: github-cli
description: >-
  GitHub CLI (gh) comprehensive reference for repositories, issues, pull requests, Actions,
  releases, and all GitHub operations from the command line. Use for any GitHub-related request
  including repositories, pull requests, PRs, issues, GitHub Actions, workflows, releases,
  branches, commits, forks, clones, merges, github.com URLs, or any mention of GitHub or gh.
  Handles fetching repo data, creating and updating issues and PRs, managing repositories,
  triggering workflows, searching GitHub, managing labels and milestones, code reviews, releases,
  gists, codespaces, organizations, extensions, and all gh CLI operations.
metadata:
  author: "Product Excellence Office"
  version: "1.23.0"
  display_name: GitHub CLI
  short_description: GitHub CLI (gh) reference for repositories, PRs, issues, workflows, and all GitHub operations.
  iconName: github
  example_prompts:
    - "Fetch open pull requests from GitHub repository"
    - "List GitHub issues assigned to me"
    - "Create a GitHub pull request from current branch"
    - "Trigger a GitHub Actions workflow"
    - "Create a GitHub release with notes"
  uses_subagents: false
---

# GitHub CLI (gh)

Comprehensive reference for GitHub CLI (gh) - work seamlessly with GitHub from the command line.

**Version:** 2.85.0 (current as of January 2026)

For companion skills and hand-offs, see [`references/companion-skills.md`](references/companion-skills.md).
For common failure modes and remediation, see [`references/troubleshooting.md`](references/troubleshooting.md).

## Use When

- Working with GitHub repositories, PRs, issues, Actions workflows, or releases via `gh`.
- Inspecting CI runs, reviewing PRs, or querying GitHub API endpoints from the terminal.

## Do Not Use When

- Local-only Git operations (branching, rebasing, stashing, conflict resolution) — use `git-workflows`.
- Committing a tracked task end-to-end — use `task-commit`; merging with review — use `task-merge`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-commit | PR creation via `gh` when native tooling is unavailable |
| task-merge | PR lookup, `gh pr merge`, and post-merge status verification |
| release-publish | Creating GitHub Releases and uploading release assets |
| User request | Direct GitHub CLI or `github.com` workflow help |

## Operating Assumptions

- The `gh` CLI is installed and authenticated (`gh auth status` succeeds).
- Target repository is accessible from the current remote or `--repo OWNER/REPO`.
- Credentials remain in environment variables or keyring — never printed or committed.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Confirm before destructive remote operations (`gh repo delete`, deleting remote branches or releases, or force merges with `--admin`). | Do not delete repositories, branches, or releases, or bypass protections with `--admin` without explicit confirmation. |
| Keep authentication credentials confidential; pass tokens via environment variables or stdin without exposing their values. | Do not print, echo, log, or expose `GH_TOKEN` or auth token values in messages, files, or logs. |

## Quick Reference (Top 10 Commands)

The most commonly used GitHub CLI commands for quick access:

```bash
# 1. List open pull requests
gh pr list --state open

# 2. Create a pull request
gh pr create --title "Feature: Add login" --body "Description here"

# 3. List open issues
gh issue list --state open

# 4. Create an issue
gh issue create --title "Bug: Fix timeout" --body "Description" --label bug

# 5. View repository information
gh repo view --json name,description,stargazersCount

# 6. Merge a pull request (with cleanup)
gh pr merge 123 --squash --delete-branch

# 7. Check workflow runs
gh run list --limit 10

# 8. View pull request details
gh pr view 123

# 9. Checkout a pull request locally
gh pr checkout 123

# 10. Create a release with auto-generated notes
gh release create v1.0.0 --title "Version 1.0.0" --generate-notes
```

## Prerequisites

### Installation

```bash
# macOS
brew install gh

# Linux
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh

# Windows
winget install --id GitHub.cli

# Verify installation
gh --version
```

### Authentication

```bash
# Interactive login (default: github.com)
gh auth login

# Login with specific hostname
gh auth login --hostname enterprise.internal

# Login with token
gh auth login --with-token < mytoken.txt

# Check authentication status
gh auth status

# Switch accounts
gh auth switch --hostname github.com --user username

# Logout
gh auth logout --hostname github.com --user username
```

### Setup Git Integration

```bash
# Configure git to use gh as credential helper
gh auth setup-git

# View active token
gh auth token

# Refresh authentication scopes
gh auth refresh --scopes write:org,read:public_key
```

## Command Categories

GitHub CLI organizes commands into these main categories:

### Core Operations
- **Repositories** (`gh repo`): Clone, create, fork, view, manage repos → See [references/repositories.md](references/repositories.md)
- **Pull Requests** (`gh pr`): Create, review, merge, manage PRs → See [references/pull-requests.md](references/pull-requests.md)
- **Issues** (`gh issue`): Create, list, edit, close issues → See [references/issues.md](references/issues.md)
- **Workflows** (`gh workflow`, `gh run`): Trigger, view, manage Actions → See [references/workflows.md](references/workflows.md)
- **Releases** (`gh release`): Create, manage releases (reference doc not bundled locally; use `gh release --help`)

### Additional Features
- **Projects** (`gh project`): Manage GitHub Projects (reference doc not bundled locally; use `gh project --help`)
- **Gists** (`gh gist`): Create, manage gists (reference doc not bundled locally; use `gh gist --help`)
- **Codespaces** (`gh codespace`): Manage codespaces (reference doc not bundled locally; use `gh codespace --help`)
- **Search** (`gh search`): Search repos, code, issues, PRs (reference doc not bundled locally; use `gh search --help`)
- **Secrets & Variables** (`gh secret`, `gh variable`): Manage secrets/variables (reference doc not bundled locally; use `gh secret --help`)
- **Labels** (`gh label`): Manage issue labels (reference doc not bundled locally; use `gh label --help`)
- **Extensions** (`gh extension`): Install, manage extensions (reference doc not bundled locally; use `gh extension --help`)
- **API** (`gh api`): Make direct API requests (reference doc not bundled locally; use `gh api --help`)

## Common Workflows

### Create PR from Issue

```bash
# Create branch from issue
gh issue develop 123 --branch feature/issue-123

# Make changes, commit, push
git add .
git commit -m "Fix issue #123"
git push

# Create PR linking to issue
gh pr create --title "Fix #123" --body "Closes #123"
```

### Repository Setup

```bash
# Create repository with initial setup
gh repo create my-project --public \
  --description "My awesome project" \
  --clone \
  --gitignore python \
  --license mit

cd my-project

# Set up branches
git checkout -b develop
git push -u origin develop

# Create labels
gh label create bug --color "d73a4a" --description "Bug report"
gh label create enhancement --color "a2eeef" --description "Feature request"
```

### CI/CD Workflow

```bash
# Run workflow and wait
RUN_ID=$(gh workflow run ci.yml --ref main --jq '.databaseId')

# Watch the run
gh run watch "$RUN_ID"

# Download artifacts on completion
gh run download "$RUN_ID" --dir ./artifacts
```

### Fork Sync

```bash
# Fork repository
gh repo fork original/repo --clone

cd repo

# Sync fork
gh repo sync

# Or manual sync
git fetch upstream
git checkout main
git merge upstream/main
git push origin main
```

## Output Formatting

### JSON Output

```bash
# Basic JSON
gh repo view --json name,description

# Nested fields with jq
gh repo view --json owner,name --jq '.owner.login + "/" + .name'

# Array operations
gh pr list --json number,title --jq '.[] | select(.number > 100)'

# Complex queries
gh issue list --json number,title,labels \
  --jq '.[] | {number, title: .title, tags: [.labels[].name]}'
```

### Template Output

```bash
# Custom template
gh repo view \
  --template '{{.name}}: {{.description}}'

# Multiline template
gh pr view 123 \
  --template 'Title: {{.title}}
Author: {{.author.login}}
State: {{.state}}
'
```

## Global Flags

| Flag | Description |
|------|-------------|
| `--help` / `-h` | Show help for command |
| **--version** | Show gh version |
| `--repo [HOST/]OWNER/REPO` | Select another repository |
| `--hostname HOST` | GitHub hostname |
| `--jq EXPRESSION` | Filter JSON output |
| `--json FIELDS` | Output JSON with specified fields |
| `--template STRING` | Format JSON using Go template |
| **--web** | Open in browser |
| **--paginate** | Make additional API calls |
| **--verbose** | Show verbose output |

## Best Practices

1. **Authentication**: Use environment variables for automation
   ```bash
   export GH_TOKEN=$(gh auth token)
   ```

2. **Default Repository**: Set default to avoid repetition
   ```bash
   gh repo set-default owner/repo
   ```

3. **JSON Parsing**: Use jq for complex data extraction
   ```bash
   gh pr list --json number,title --jq '.[] | select(.title | contains("fix"))'
   ```

4. **Pagination**: Use --paginate for large result sets
   ```bash
   gh issue list --state all --paginate
   ```

## Limitations and Alternatives

The GitHub CLI (`gh`) is powerful but has limitations. When you encounter a request that GitHub CLI cannot fulfill, clearly communicate the limitation and suggest alternatives.

### What GitHub CLI Cannot Do

**1. Analytics and Insights**
- ❌ Cannot generate traffic reports, visitor analytics, or insights dashboards
- ✅ Alternative: Use GitHub web UI (Insights tab) or GitHub API with custom scripts
- Example: "GitHub CLI doesn't support generating analytics dashboards. This requires the GitHub web UI's Insights tab at github.com/owner/repo/insights. I can help you navigate there or use the GitHub API to fetch specific metrics if you'd like."

**2. Advanced Security Features**
- ❌ Cannot manage Dependabot alerts, code scanning, or secret scanning in detail
- ❌ Cannot configure security policies or view security overview
- ✅ Alternative: Use GitHub web UI (Security tab) or GitHub API
- Example: "GitHub CLI has limited security scanning capabilities. For detailed Dependabot alerts and code scanning results, use the Security tab at github.com/owner/repo/security."

**3. Project Management Visualizations**
- ❌ Cannot generate Gantt charts, burndown charts, or visual roadmaps
- ❌ Cannot display project boards with drag-and-drop interface
- ✅ Alternative: Use GitHub Projects web UI or third-party tools
- Example: "GitHub CLI can manage project items but cannot display visual boards. Use github.com/users/username/projects or github.com/orgs/orgname/projects for the visual interface."

**4. Code Review UI**
- ❌ Cannot provide rich diff viewing with syntax highlighting in terminal
- ❌ Cannot display inline comments with full context
- ✅ Alternative: Use `gh pr view --web` to open in browser
- Example: "For detailed code review with syntax highlighting and inline comments, use: `gh pr view 123 --web`"

**5. Repository Settings and Administration**
- ❌ Cannot configure branch protection rules in detail
- ❌ Cannot manage webhooks, deploy keys, or repository settings comprehensively
- ✅ Alternative: Use GitHub web UI (Settings tab) or GitHub API
- Example: "GitHub CLI has limited repository settings capabilities. For branch protection rules, use github.com/owner/repo/settings/branches."

**6. Discussions and Wiki**
- ❌ Cannot create or manage GitHub Discussions
- ❌ Cannot edit wiki pages
- ✅ Alternative: Use GitHub web UI
- Example: "GitHub CLI doesn't support Discussions. Use github.com/owner/repo/discussions to participate in discussions."

### How to Communicate Limitations

When a user requests something GitHub CLI cannot do:

1. **Clearly state the limitation**: "GitHub CLI doesn't support [specific feature]"
2. **Explain why**: "This requires [web UI/API/specific tool]"
3. **Suggest alternative**: "You can [specific action] instead"
4. **Offer to help with alternative if possible**

**Example response:**
> "GitHub CLI doesn't support generating repository analytics dashboards. This requires the GitHub web UI's Insights tab. I can help you navigate there by opening github.com/owner/repo/insights, or I can use the GitHub API to fetch specific metrics like stars, forks, or traffic data if you'd like."

## Troubleshooting

### Common Issues

**Authentication Errors**
```bash
# Problem: "authentication required" or "token invalid"
# Solution: Re-authenticate
gh auth login

# Check current authentication status
gh auth status

# Refresh authentication with additional scopes
gh auth refresh --scopes write:org,read:public_key
```

**Permission Errors**
```bash
# Problem: "Resource not accessible by integration" or "403 Forbidden"
# Solution: Check repository permissions and authentication scopes

# Verify you have access to the repository
gh repo view owner/repo

# Use --admin flag for merge operations (if you have admin rights)
gh pr merge 123 --admin --squash --delete-branch
```

**Rate Limiting**
```bash
# Problem: "API rate limit exceeded"
# Solution: Check rate limit status

# View current rate limit
gh api rate_limit

# Authenticated requests have higher rate limits (5,000/hour vs 60/hour)
gh auth login
```

## Getting Help

```bash
# General help
gh --help

# Command help
gh pr --help
gh issue create --help

# Help topics
gh help formatting
gh help environment
gh help exit-codes
```

## References

- Official Manual: https://cli.github.com/manual/
- GitHub Docs: https://docs.github.com/en/github-cli
- REST API: https://docs.github.com/en/rest
- GraphQL API: https://docs.github.com/en/graphql
- GitHub Status: https://www.githubstatus.com/

---

## Companion Skills and Agent Personas

Use these skills alongside `github-cli` for complete Git and GitHub workflows.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Local Git branching, commits, rebasing, and conflict resolution |
| task-commit | Committing a verified task and opening a pull request |
| task-merge | Reviewing, rebasing, and merging an open pull request |
| release-publish | Tagging and publishing a release after notes are approved |

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context.
