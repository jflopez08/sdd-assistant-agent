# Pull Request Operations (gh pr)

Complete reference for GitHub CLI pull request commands.

## Contents
- Create pull requests
- List and view pull requests
- Review pull requests
- Edit pull requests
- Merge pull requests (with common patterns)
- Close and reopen pull requests
- Additional PR operations

## Create Pull Request

```bash
# Interactive creation
gh pr create

# With title and body
gh pr create --title "Fix bug" --body "Description"

# Specify base and head branches
gh pr create --base develop --head feature

# Create as draft
gh pr create --draft

# Assign reviewers and assignees
gh pr create --assignee @me
gh pr create --reviewer user1,user2

# Add labels and milestone
gh pr create --label bug,enhancement
gh pr create --milestone v1.0

# Add to project
gh pr create --project "Project name"

# Open in browser
gh pr create --web

# Use commit info for title/body
gh pr create --fill
```

## List Pull Requests

```bash
# List all PRs
gh pr list

# Filter by state
gh pr list --state open
gh pr list --state closed
gh pr list --state merged
gh pr list --state all

# Filter by author/assignee
gh pr list --author @me
gh pr list --assignee user

# Filter by label
gh pr list --label bug

# Filter by branch
gh pr list --base main
gh pr list --head feature

# Search with query
gh pr list --search "is:open label:bug"

# Limit results
gh pr list --limit 50

# JSON output
gh pr list --json number,title,state
```

## View Pull Request

```bash
# View PR details
gh pr view 123

# Open in browser
gh pr view 123 --web

# Show comments
gh pr view 123 --comments

# JSON output
gh pr view 123 --json title,body,state
```

## Checkout Pull Request

```bash
# Checkout by number
gh pr checkout 123

# Checkout by branch name
gh pr checkout branch-name

# Checkout by URL
gh pr checkout https://github.com/owner/repo/pull/123
```

## Review Pull Request

```bash
# Interactive review
gh pr review 123

# Approve PR
gh pr review 123 --approve

# Request changes
gh pr review 123 --request-changes

# Comment only
gh pr review 123 --comment

# Add review body
gh pr review 123 --body "Looks good!"
```

## Comment on Pull Request

```bash
# Add comment
gh pr comment 123 --body "Great work!"

# Comment from file
gh pr comment 123 --body-file comment.txt
```

## Edit Pull Request

```bash
# Edit title
gh pr edit 123 --title "New title"

# Edit body
gh pr edit 123 --body "New description"

# Add/remove assignees
gh pr edit 123 --add-assignee user
gh pr edit 123 --remove-assignee user

# Add/remove labels
gh pr edit 123 --add-label bug
gh pr edit 123 --remove-label enhancement

# Add/remove reviewers
gh pr edit 123 --add-reviewer user
gh pr edit 123 --remove-reviewer user

# Add/remove from project
gh pr edit 123 --add-project "Project"
gh pr edit 123 --remove-project "Project"

# Set milestone
gh pr edit 123 --milestone v1.0

# Change base branch
gh pr edit 123 --base main
```

## Merge Pull Request

```bash
# Interactive merge
gh pr merge 123

# Merge commit
gh pr merge 123 --merge

# Squash merge
gh pr merge 123 --squash

# Rebase merge
gh pr merge 123 --rebase

# Delete branch after merge
gh pr merge 123 --delete-branch

# Auto-merge when checks pass
gh pr merge 123 --auto

# Admin merge (bypass protections)
gh pr merge 123 --admin
```

### Common Merge Patterns

```bash
# Standard squash merge with branch cleanup (recommended)
gh pr merge 123 --squash --delete-branch

# Standard merge commit with branch cleanup
gh pr merge 123 --merge --delete-branch

# Rebase merge with branch cleanup
gh pr merge 123 --rebase --delete-branch

# Auto-merge when checks pass (with cleanup)
gh pr merge 123 --auto --squash --delete-branch

# Merge with custom commit message and cleanup
gh pr merge 123 --squash --delete-branch --body "Custom merge message"

# Admin merge (bypass branch protections) with cleanup
gh pr merge 123 --admin --squash --delete-branch
```

## Close Pull Request

```bash
# Close PR
gh pr close 123

# Close with comment
gh pr close 123 --comment "Closing because..."

# Close and delete branch
gh pr close 123 --delete-branch
```

## Reopen Pull Request

```bash
# Reopen closed PR
gh pr reopen 123
```

## Mark as Ready

```bash
# Convert draft to ready
gh pr ready 123
```

## Lock/Unlock Pull Request

```bash
# Lock PR with reason
gh pr lock 123 --reason "off-topic"

# Unlock PR
gh pr unlock 123
```

## View PR Checks

```bash
# View check status
gh pr checks 123

# Watch checks in real-time
gh pr checks 123 --watch

# Show only required checks
gh pr checks 123 --required
```

## View PR Diff

```bash
# View diff
gh pr diff 123

# View as patch
gh pr diff 123 --patch
```

## View PR Status

```bash
# View status of your PRs
gh pr status
```

## Examples

### Complete PR Workflow

```bash
# 1. Create feature branch
git checkout -b feature/new-feature

# 2. Make changes and commit
git add .
git commit -m "Add new feature"
git push -u origin feature/new-feature

# 3. Create PR
gh pr create --title "Add new feature" \
  --body "This PR adds..." \
  --label enhancement \
  --reviewer team-lead

# 4. Address review feedback
git add .
git commit -m "Address review comments"
git push

# 5. Merge when approved
gh pr merge --squash --delete-branch
```

### Bulk PR Operations

```bash
# Add label to multiple PRs
gh pr list --search "review:required" \
  --json number \
  --jq '.[].number' | \
  xargs -I {} gh pr edit {} --add-label needs-review

# Close stale PRs
gh pr list --search "is:open updated:<2024-01-01" \
  --json number \
  --jq '.[].number' | \
  xargs -I {} gh pr close {} --comment "Closing stale PR"
```

### PR Review Workflow

```bash
# 1. List PRs needing review
gh pr list --search "review-requested:@me"

# 2. Checkout PR locally
gh pr checkout 123

# 3. Test changes
npm test

# 4. Review and approve
gh pr review 123 --approve --body "LGTM! Tests pass."

# 5. Return to main branch
git checkout main