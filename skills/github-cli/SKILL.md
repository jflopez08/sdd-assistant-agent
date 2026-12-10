---
name: github-cli
description: 'GitHub CLI (gh) comprehensive reference for repositories, issues, pull requests, Actions, releases, and ALL GitHub operations from command line. ALWAYS use for ANY GitHub-related request including: repositories, repos, pull requests, PRs, issues, GitHub Actions, workflows, releases, branches, commits, forks, clones, merges, github.com URLs, or ANY mention of GitHub/gh. Handles: fetching repo data, creating/updating issues and PRs, managing repositories, triggering workflows, searching GitHub, managing labels/milestones, code reviews, releases, gists, codespaces, organizations, extensions, and all gh CLI operations. Trigger on: GitHub, gh, repositories, repos, pull requests, PRs, issues, GitHub Actions, workflows, releases, branches, commits, forks, clones, merges, or github.com URLs. ALWAYS use this skill for GitHub requests - DO NOT use Jira, Atlassian, Monday, or other tools when user clearly needs GitHub data or operations.'
compatibility: Requires gh (GitHub CLI), git
metadata:
  author: GitHub
  version: "2.85.0"
  display_name: GitHub CLI
  short_description: GitHub CLI (gh) expert for repositories, PRs, issues, workflows, and all GitHub operations. Use for any GitHub-related request.
  iconName: github
  dependencies:
    - gh
  example_prompts:
    - "Fetch open pull requests from GitHub repository"
    - "List GitHub issues assigned to me"
    - "Create a GitHub pull request from current branch"
    - "Show GitHub repository information"
    - "List all open GitHub issues in this repository"
    - "Trigger a GitHub Actions workflow"
    - "Search for GitHub pull requests mentioning a keyword"
    - "Create a GitHub release with notes"
    - "Get GitHub issue details by number"
    - "List GitHub branches in repository"
    - "Show me my repos"
    - "List issues"
    - "Get details from github.com/owner/repo/issues/123"
    - "Clone that repository"
    - "Merge PR #123"
  connections:
    - github
---

# GitHub CLI (gh)

Comprehensive reference for GitHub CLI (gh) - work seamlessly with GitHub from the command line.

**Version:** 2.85.0 (current as of January 2026)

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
- **Repositories** (`gh repo`): Clone, create, fork, view, manage repos → See [reference/repositories.md](reference/repositories.md)
- **Pull Requests** (`gh pr`): Create, review, merge, manage PRs → See [reference/pull-requests.md](reference/pull-requests.md)
- **Issues** (`gh issue`): Create, list, edit, close issues → See [reference/issues.md](reference/issues.md)
- **Workflows** (`gh workflow`, `gh run`): Trigger, view, manage Actions → See [reference/workflows.md](reference/workflows.md)
- **Releases** (`gh release`): Create, manage releases → See [reference/releases.md](reference/releases.md)

### Additional Features
- **Projects** (`gh project`): Manage GitHub Projects → See [reference/projects.md](reference/projects.md)
- **Gists** (`gh gist`): Create, manage gists → See [reference/gists.md](reference/gists.md)
- **Codespaces** (`gh codespace`): Manage codespaces → See [reference/codespaces.md](reference/codespaces.md)
- **Search** (`gh search`): Search repos, code, issues, PRs → See [reference/search.md](reference/search.md)
- **Secrets & Variables** (`gh secret`, `gh variable`): Manage secrets/variables → See [reference/secrets-variables.md](reference/secrets-variables.md)
- **Labels** (`gh label`): Manage issue labels → See [reference/labels.md](reference/labels.md)
- **Extensions** (`gh extension`): Install, manage extensions → See [reference/extensions.md](reference/extensions.md)
- **API** (`gh api`): Make direct API requests → See [reference/api.md](reference/api.md)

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
| `--version` | Show gh version |
| `--repo [HOST/]OWNER/REPO` | Select another repository |
| `--hostname HOST` | GitHub hostname |
| `--jq EXPRESSION` | Filter JSON output |
| `--json FIELDS` | Output JSON with specified fields |
| `--template STRING` | Format JSON using Go template |
| `--web` | Open in browser |
| `--paginate` | Make additional API calls |
| `--verbose` | Show verbose output |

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