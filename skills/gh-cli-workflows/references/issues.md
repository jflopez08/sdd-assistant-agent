# Issue Operations (gh issue)

Complete reference for GitHub CLI issue commands.

## Contents
- Create issues
- List and view issues
- Read issues for planning (single & filtered)
- Ambiguity triage & grounding workflow
- Remediation plan synthesis & hand-off
- Active-to-closed issue lifecycle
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

## Read Issues for Planning (Single & Filtered)

Fetch structured issue payloads (including comments and URLs) before analyzing scope or drafting a
remediation plan. These commands are read-only and safe to run directly.

### Single Issue

**Bash (Linux/macOS / Git Bash):**
```bash
gh issue view <N> \
  --json number,title,state,labels,assignees,body,comments,url
```

**PowerShell (Windows):**
```powershell
$issue = gh issue view <N> `
  --json number,title,state,labels,assignees,body,comments,url |
  ConvertFrom-Json
$issue | Format-List number, title, state, url
$issue.body
$issue.comments | Select-Object author, createdAt, body
```

### Multiple or Filtered Issues

Use `--limit 100` for routine triage batches. For repositories with more than 100 matching issues,
use `gh api --paginate repos/<owner>/<repo>/issues?state=open&per_page=100` (filter out items with
`pull_request` present).

**Bash (Linux/macOS / Git Bash):**
```bash
# Filter by state (add --label "<label>", --assignee "<user>", or --search "<query>" as needed)
gh issue list --state open --limit 100 \
  --json number,title,state,labels,assignees,body,comments,url \
  --jq '.[] | {number, title, state, labels: [.labels[].name], assignees: [.assignees[].login], commentCount: (.comments | length), url}'

# Fetch full bodies & comments for an explicit list of issue numbers
for n in 101 102 103; do
  gh issue view "$n" \
    --json number,title,state,labels,assignees,body,comments,url
done
```

**PowerShell (Windows):**
```powershell
# Filter by state (add --label "<label>", --assignee "<user>", or --search "<query>" as needed)
$issues = gh issue list --state open --limit 100 `
  --json number,title,state,labels,assignees,body,comments,url |
  ConvertFrom-Json

$issues | ForEach-Object {
  [PSCustomObject]@{
    Number       = $_.number
    Title        = $_.title
    State        = $_.state
    Labels       = ($_.labels.name -join ', ')
    Assignees    = ($_.assignees.login -join ', ')
    CommentCount = $_.comments.Count
    Url          = $_.url
  }
} | Format-Table -AutoSize

# Fetch full bodies & comments for an explicit list of issue numbers
$batch = foreach ($n in 101, 102, 103) {
  gh issue view $n `
    --json number,title,state,labels,assignees,body,comments,url |
    ConvertFrom-Json
}
```

## Ambiguity Triage & Grounding Workflow

Never implement directly from unverified issue prose. Ground every issue against the local
workspace before writing a plan:

1. **Inspect referenced files & patterns:** Read the local files, scripts, tests, and docs named in
   each issue (or search for matching symbols) to verify current behavior and detect overlap across
   issues.
2. **Check comment threads & duplicates:** Incorporate decisions, clarifications, or scope changes
   captured in `comments` and flag issues that touch the same file or share a root cause.
3. **Classify each issue:**
   - **`Clear`:** Unambiguous defect, typo, or tightly specified change with a single obvious fix
     aligned with existing repository conventions and zero conflicting proposals.
   - **`Ambiguous`:** Multiple valid designs, missing acceptance criteria, conflicting comments,
     potential DRYness trade-offs, post-install portability risks (e.g., repo-only paths), or
     OS-awareness gaps (Bash vs. PowerShell parity).
4. **Resolve open choices via `ask_followup_question`:** Present a compact summary table of
   `Ambiguous` issues with concrete options, noting DRYness, post-install portability, and
   OS-awareness trade-offs. Do not finalize tasks or mutate files until the user confirms.
   - *Headless note:* When invoked from a read-only runner without user interaction, skip
     `ask_followup_question` and remote mutations; return the classification and open questions in
     `blocking_issues`.

## Remediation Plan Synthesis & Hand-off

Once classifications and ambiguous choices are confirmed:

1. **Populate the plan template:** Copy and fill
   [`templates/issue-remediation-plan.md`](../templates/issue-remediation-plan.md) with:
   - Header metadata (`Repository`, `Issues Covered`, `Date` via `date +%Y-%m-%d` or
     `Get-Date -Format yyyy-MM-dd`, `Target Mode`, `Base Branch`).
   - Issue Classification & Resolution Matrix (`Issue | Classification | Affected Files | Chosen Resolution | Target Task`).
   - Ambiguous Issue Decisions Resolved (DRYness, post-install portability, and OS-awareness
     rationale).
   - Dependency-ordered remediation steps with paired Bash/PowerShell verification commands.
   - GitHub Issue Lifecycle Plan (start and close commands).
2. **Choose the hand-off target (`D-25`):**
   - **SDD workspace (`specs/` present):** Hand off the synthesized plan to `sdd-plan` (phase/plan
     architecture), `sdd-tasks` (task breakdown and tracking), and `sdd-validation` (requirements
     and traceability checks).
   - **Standalone repository (no `specs/`):** Execute the ordered steps directly on a task or
     feature branch via `git-workflows`, then open a PR after Gate/approval (`C-16`).

## Active-to-Closed Issue Lifecycle

Confirm remote mutations via `ask_followup_question` before modifying assignees, labels, or issue
state. Never close issues silently or before the resolving commit is pushed.

### 1. Mark Active Before Starting Work

Ensure the `in-progress` label exists (create once if missing):

```bash
gh label list --search "in-progress"
# If missing (confirm first):
gh label create "in-progress" --color "FBCA04" --description "Work actively underway"
```

Assign `@me` and apply `in-progress`:

**Bash (Linux/macOS / Git Bash):**
```bash
gh issue edit <N> --add-assignee @me --add-label in-progress
```

**PowerShell (Windows):**
```powershell
gh issue edit <N> --add-assignee @me --add-label in-progress
```

### 2. Close After Resolving Commit Is Pushed

Verify the resolving commit SHA exists on the remote branch, then close citing that SHA and remove
`in-progress` (only if the close succeeded).

**Bash (Linux/macOS / Git Bash):**
```bash
gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && \
  gh issue edit <N> --remove-label in-progress
```

**PowerShell (Windows):**
```powershell
gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)."
if ($LASTEXITCODE -eq 0) {
  gh issue edit <N> --remove-label in-progress
}
```

Confirm both commands succeeded with `gh issue view <N> --json state,labels,assignees,closedAt`
before reporting completion.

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
```