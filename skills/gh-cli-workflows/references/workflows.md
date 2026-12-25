# Workflow Operations (gh workflow / gh run)

Complete reference for GitHub CLI workflow and workflow run commands.

## Contents
- List and view workflows
- Enable/disable workflows
- Run workflows
- List and view workflow runs
- Watch workflow runs
- Download artifacts
- Rerun and cancel workflows
- Delete workflow runs

## List Workflows

```bash
# List all workflows
gh workflow list

# Include disabled workflows
gh workflow list --all

# Limit results
gh workflow list --limit 50

# JSON output
gh workflow list --json name,state,id
```

## View Workflow

```bash
# View default workflow
gh workflow view

# View specific workflow by name
gh workflow view workflow.yml

# View by workflow ID
gh workflow view 123456

# Open in browser
gh workflow view workflow.yml --web

# JSON output
gh workflow view workflow.yml --json name,state,path
```

## Enable/Disable Workflow

```bash
# Enable workflow
gh workflow enable workflow.yml

# Disable workflow
gh workflow disable workflow.yml

# Enable by ID
gh workflow enable 123456
```

## Run Workflow

```bash
# Run workflow (interactive)
gh workflow run workflow.yml

# Run on specific branch
gh workflow run workflow.yml --ref branch-name

# Run with inputs
gh workflow run workflow.yml --field key=value
gh workflow run workflow.yml --field environment=production

# Run with JSON inputs
gh workflow run workflow.yml --json

# Run and get run ID
gh workflow run workflow.yml --json | jq '.id'
```

## List Workflow Runs

```bash
# List all runs
gh run list

# Filter by workflow
gh run list --workflow workflow.yml

# Filter by branch
gh run list --branch main

# Filter by event
gh run list --event push
gh run list --event pull_request
gh run list --event schedule

# Filter by status
gh run list --status completed
gh run list --status failure
gh run list --status success
gh run list --status in_progress

# Filter by user
gh run list --user username

# Limit results
gh run list --limit 50

# JSON output
gh run list --json databaseId,status,conclusion
gh run list --json databaseId,status,conclusion,headBranch,event
```

## View Workflow Run

```bash
# View latest run
gh run view

# View specific run
gh run view 123456

# Open in browser
gh run view 123456 --web

# View logs
gh run view 123456 --log

# View only failed logs
gh run view 123456 --log-failed

# View specific job
gh run view 123456 --job 789

# JSON output
gh run view 123456 --json status,conclusion
gh run view 123456 --json status,conclusion,jobs,steps
```

## Watch Workflow Run

```bash
# Watch run in real-time
gh run watch 123456

# Watch with custom interval
gh run watch 123456 --interval 10

# Exit with run's exit status
gh run watch 123456 --exit-status
```

## Download Artifacts

```bash
# Download all artifacts from run
gh run download 123456

# Download to specific directory
gh run download 123456 --dir ./artifacts

# Download specific artifact
gh run download 123456 --name artifact-name

# Download from pattern
gh run download 123456 --pattern "test-*"
```

## Rerun Workflow

```bash
# Rerun entire workflow
gh run rerun 123456

# Rerun only failed jobs
gh run rerun 123456 --failed

# Rerun with debug logging
gh run rerun 123456 --debug
```

## Cancel Workflow Run

```bash
# Cancel running workflow
gh run cancel 123456

# Cancel all runs for a workflow
gh run list --workflow workflow.yml --status in_progress \
  --json databaseId \
  --jq '.[].databaseId' | \
  xargs -I {} gh run cancel {}
```

## Delete Workflow Run

```bash
# Delete workflow run
gh run delete 123456

# Delete without confirmation
gh run delete 123456 --yes
```

## Examples

### CI/CD Workflow

```bash
# 1. Trigger workflow
RUN_ID=$(gh workflow run ci.yml --ref main --json | jq -r '.id')

# 2. Watch the run
gh run watch "$RUN_ID"

# 3. Download artifacts on completion
gh run download "$RUN_ID" --dir ./artifacts

# 4. Check if successful
if gh run view "$RUN_ID" --json conclusion --jq '.conclusion' | grep -q "success"; then
  echo "Build successful!"
else
  echo "Build failed!"
  gh run view "$RUN_ID" --log-failed
fi
```

### Deployment Workflow

```bash
# 1. Run deployment workflow with environment
gh workflow run deploy.yml \
  --ref main \
  --field environment=production \
  --field version=v1.2.3

# 2. Get run ID
RUN_ID=$(gh run list --workflow deploy.yml --limit 1 --json databaseId --jq '.[0].databaseId')

# 3. Watch deployment
gh run watch "$RUN_ID" --exit-status

# 4. If successful, download deployment logs
if [ $? -eq 0 ]; then
  gh run download "$RUN_ID" --name deployment-logs
fi
```

### Workflow Monitoring

```bash
# Check status of all workflows
gh run list --limit 10 --json status,conclusion,workflowName,headBranch \
  --jq '.[] | "\(.workflowName) on \(.headBranch): \(.status) - \(.conclusion)"'

# Find failed runs in last 24 hours
gh run list --created ">=$(date -u -d '24 hours ago' +%Y-%m-%dT%H:%M:%SZ)" \
  --status failure \
  --json databaseId,workflowName,conclusion

# Monitor specific workflow
watch -n 30 'gh run list --workflow ci.yml --limit 5'
```

### Bulk Operations

```bash
# Cancel all in-progress runs
gh run list --status in_progress \
  --json databaseId \
  --jq '.[].databaseId' | \
  xargs -I {} gh run cancel {}

# Delete old workflow runs (older than 30 days)
gh run list --created "<$(date -u -d '30 days ago' +%Y-%m-%dT%H:%M:%SZ)" \
  --json databaseId \
  --jq '.[].databaseId' | \
  xargs -I {} gh run delete {} --yes

# Rerun all failed runs for a workflow
gh run list --workflow ci.yml --status failure \
  --json databaseId \
  --jq '.[].databaseId' | \
  xargs -I {} gh run rerun {} --failed
```

### Workflow Debugging

```bash
# 1. View failed run logs
gh run view 123456 --log-failed

# 2. Download logs for analysis
gh run download 123456 --name logs

# 3. Rerun with debug logging
gh run rerun 123456 --debug

# 4. Watch rerun
RERUN_ID=$(gh run list --workflow ci.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run watch "$RERUN_ID" --exit-status
```

### Scheduled Workflow Management

```bash
# List scheduled workflows
gh workflow list --json name,state,path | \
  jq '.[] | select(.path | contains("schedule"))'

# Disable scheduled workflow temporarily
gh workflow disable nightly-build.yml

# Re-enable later
gh workflow enable nightly-build.yml

# Trigger scheduled workflow manually
gh workflow run nightly-build.yml
```

### Artifact Management

```bash
# Download all artifacts from latest run
LATEST_RUN=$(gh run list --limit 1 --json databaseId --jq '.[0].databaseId')
gh run download "$LATEST_RUN" --dir ./latest-artifacts

# Download specific artifact type
gh run download "$LATEST_RUN" --pattern "test-results-*"

# List available artifacts
gh run view "$LATEST_RUN" --json artifacts --jq '.artifacts[].name'
```

### Workflow Status Dashboard

```bash
#!/bin/bash
# Create a simple workflow status dashboard

echo "=== Workflow Status Dashboard ==="
echo ""

# Get all workflows
gh workflow list --json name,state,id | jq -r '.[] | "\(.id)|\(.name)|\(.state)"' | \
while IFS='|' read -r id name state; do
  echo "Workflow: $name ($state)"
  
  # Get latest run
  latest=$(gh run list --workflow "$id" --limit 1 --json status,conclusion,createdAt \
    --jq '.[0] | "\(.status)|\(.conclusion)|\(.createdAt)"')
  
  if [ -n "$latest" ]; then
    IFS='|' read -r status conclusion created <<< "$latest"
    echo "  Latest: $status - $conclusion ($(date -d "$created" '+%Y-%m-%d %H:%M'))"
  else
    echo "  No runs found"
  fi
  echo ""
done
```

### Matrix Build Management

```bash
# View matrix build results
gh run view 123456 --json jobs \
  --jq '.jobs[] | "\(.name): \(.conclusion)"'

# Rerun only failed matrix jobs
gh run rerun 123456 --failed

# Download artifacts from specific matrix job
gh run view 123456 --json jobs \
  --jq '.jobs[] | select(.name | contains("ubuntu")) | .id' | \
  xargs -I {} gh run download 123456 --name "artifacts-{}"