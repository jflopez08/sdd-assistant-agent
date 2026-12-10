# Issue Operations (gh issue)

Complete reference for GitHub CLI issue commands.

## Contents
- Create issues
- List and view issues
- Comment on issues
- Edit issues
- Close and reopen issues
- Pin and lock issues
- Transfer and delete issues
- Develop from issues

## Create Issue

```bash
# Interactive creation
gh issue create

# With title and body
gh issue create --title "Bug report" --body "Description"

# Assign to user
gh issue create --assignee @me
gh issue create --assignee user1,user2

# Add labels
gh issue create --label bug,help-wanted

# Set milestone
gh issue create --milestone v1.0

# Add to project
gh issue create --project "Project name"

# Open in browser
gh issue create --web

# Create from template
gh issue create --template bug_report.md
```

## List Issues

```bash
# List all issues
gh issue list

# Filter by state
gh issue list --state open
gh issue list --state closed
gh issue list --state all

# Filter by author
gh issue list --author @me
gh issue list --author username

# Filter by assignee
gh issue list --assignee user
gh issue list --assignee @me

# Filter by mention
gh issue list --mention user

# Filter by label
gh issue list --label bug
gh issue list --label "help wanted"

# Filter by milestone
gh issue list --milestone v1.0

# Search with query
gh issue list --search "is:open label:bug"

# Limit results
gh issue list --limit 50

# JSON output
gh issue list --json number,title,state
gh issue list --json number,title,labels,assignees
```

## View Issue

```bash
# View issue details
gh issue view 123

# Open in browser
gh issue view 123 --web

# Show comments
gh issue view 123 --comments

# JSON output
gh issue view 123 --json title,body,state
gh issue view 123 --json number,title,labels,assignees,createdAt
```

## Comment on Issue

```bash
# Add comment
gh issue comment 123 --body "Thanks for reporting!"

# Comment from file
gh issue comment 123 --body-file comment.txt

# Edit comment
gh issue comment 123 --edit

# Edit specific comment
gh issue comment 123 --edit-last
```

## Edit Issue

```bash
# Edit title
gh issue edit 123 --title "New title"

# Edit body
gh issue edit 123 --body "New description"

# Add/remove assignees
gh issue edit 123 --add-assignee user
gh issue edit 123 --remove-assignee user

# Add/remove labels
gh issue edit 123 --add-label bug
gh issue edit 123 --remove-label enhancement

# Add/remove from project
gh issue edit 123 --add-project "Project"
gh issue edit 123 --remove-project "Project"

# Set milestone
gh issue edit 123 --milestone v1.0

# Remove milestone
gh issue edit 123 --milestone ""
```

## Close Issue

```bash
# Close issue
gh issue close 123

# Close with comment
gh issue close 123 --comment "Fixed in #456"

# Close with reason
gh issue close 123 --reason completed
gh issue close 123 --reason "not planned"
```

## Reopen Issue

```bash
# Reopen closed issue
gh issue reopen 123

# Reopen with comment
gh issue reopen 123 --comment "Reopening to address new concerns"
```

## Pin/Unpin Issue

```bash
# Pin issue to repository
gh issue pin 123

# Unpin issue
gh issue unpin 123
```

## Lock/Unlock Issue

```bash
# Lock issue with reason
gh issue lock 123 --reason "off-topic"
gh issue lock 123 --reason "too heated"
gh issue lock 123 --reason "resolved"
gh issue lock 123 --reason "spam"

# Unlock issue
gh issue unlock 123
```

## Transfer Issue

```bash
# Transfer issue to another repository
gh issue transfer 123 owner/other-repo
```

## Delete Issue

```bash
# Delete issue (requires admin permissions)
gh issue delete 123

# Delete without confirmation
gh issue delete 123 --yes
```

## Develop from Issue

```bash
# Create branch from issue
gh issue develop 123 --checkout

# Create branch with custom name
gh issue develop 123 --branch feature/issue-123

# Create branch without checking out
gh issue develop 123 --branch feature/issue-123 --no-checkout
```

## View Issue Status

```bash
# View status of your issues
gh issue status
```

## Examples

### Bug Report Workflow

```bash
# 1. Create bug report
gh issue create \
  --title "Bug: Application crashes on startup" \
  --body "Steps to reproduce:
1. Launch application
2. Click on settings
3. Application crashes

Expected: Settings should open
Actual: Application crashes

Environment:
- OS: macOS 13.0
- Version: 1.2.3" \
  --label bug \
  --assignee @me

# 2. Add additional information
gh issue comment 456 --body "Attached stack trace in comment"

# 3. Link to PR that fixes it
gh issue comment 456 --body "Fixed in #457"

# 4. Close when fixed
gh issue close 456 --reason completed
```

### Feature Request Workflow

```bash
# 1. Create feature request
gh issue create \
  --title "Feature: Add dark mode support" \
  --body "## Description
Add dark mode theme to improve usability in low-light conditions.

## Use Case
Users working at night or in dark environments.

## Proposed Solution
- Add theme toggle in settings
- Implement dark color scheme
- Save preference in user settings" \
  --label enhancement \
  --milestone v2.0

# 2. Discuss and refine
gh issue comment 789 --body "Should we support system theme detection?"

# 3. Create branch when ready to implement
gh issue develop 789 --branch feature/dark-mode

# 4. Link PR
gh pr create --title "Implement dark mode" --body "Closes #789"
```

### Issue Triage Workflow

```bash
# 1. List new issues
gh issue list --label "needs-triage" --state open

# 2. Review and categorize
gh issue edit 123 --add-label bug --remove-label needs-triage
gh issue edit 124 --add-label enhancement --remove-label needs-triage

# 3. Assign to team members
gh issue edit 123 --add-assignee developer1
gh issue edit 124 --add-assignee developer2

# 4. Set priorities
gh issue edit 123 --add-label priority-high
gh issue edit 124 --add-label priority-medium

# 5. Add to milestone
gh issue edit 123 --milestone v1.1
```

### Bulk Issue Operations

```bash
# Close all stale issues
gh issue list --search "is:open label:stale" \
  --json number \
  --jq '.[].number' | \
  xargs -I {} gh issue close {} --comment "Closing as stale"

# Add label to multiple issues
gh issue list --search "is:open no:label" \
  --json number \
  --jq '.[].number' | \
  xargs -I {} gh issue edit {} --add-label needs-triage

# Assign issues to team members (round-robin)
TEAM=(alice bob charlie)
gh issue list --search "is:open no:assignee" \
  --json number \
  --jq '.[].number' | \
  while read -r issue; do
    assignee=${TEAM[$((RANDOM % ${#TEAM[@]}))]}
    gh issue edit "$issue" --add-assignee "$assignee"
  done
```

### Issue Reporting Template

```bash
# Create issue with comprehensive template
gh issue create \
  --title "Bug: [Brief description]" \
  --body "## Bug Description
[Clear description of the bug]

## Steps to Reproduce
1. [First step]
2. [Second step]
3. [Additional steps...]

## Expected Behavior
[What should happen]

## Actual Behavior
[What actually happens]

## Environment
- OS: [e.g., macOS 13.0, Windows 11, Ubuntu 22.04]
- Version: [e.g., 1.2.3]
- Browser: [if applicable]

## Additional Context
[Any other relevant information]

## Screenshots
[If applicable]" \
  --label bug \
  --assignee @me
```

### Issue Search Examples

```bash
# Find issues by keyword
gh issue list --search "crash"

# Find issues with multiple labels
gh issue list --search "label:bug label:high-priority"

# Find issues assigned to you
gh issue list --search "assignee:@me"

# Find issues created by specific user
gh issue list --search "author:username"

# Find issues mentioned in PRs
gh issue list --search "linked:pr"

# Find issues without assignees
gh issue list --search "no:assignee"

# Find issues created in date range
gh issue list --search "created:2024-01-01..2024-12-31"

# Find issues updated recently
gh issue list --search "updated:>2024-01-01"