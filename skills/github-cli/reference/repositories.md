# Repository Operations (gh repo)

Complete reference for GitHub CLI repository commands.

## Contents
- Create repositories
- Clone and fork repositories
- View and list repositories
- Edit repository settings
- Archive and delete repositories
- Sync forks
- Deploy keys

## Create Repository

```bash
# Create public repository
gh repo create my-repo --public --description "My project"

# Create private repository
gh repo create my-repo --private --clone

# Create internal repository (Enterprise)
gh repo create org/my-repo --internal

# Create with template
gh repo create my-repo --template owner/template-repo

# Create with gitignore and license
gh repo create my-repo --public \
  --gitignore python \
  --license mit

# Create and clone
gh repo create my-repo --public --clone

# Create in organization
gh repo create org/my-repo --public
```

## Clone Repository

```bash
# Clone repository
gh repo clone owner/repo

# Clone to specific directory
gh repo clone owner/repo target-dir

# Clone with SSH
gh repo clone owner/repo -- --depth 1
```

## Fork Repository

```bash
# Fork repository
gh repo fork owner/repo

# Fork and clone
gh repo fork owner/repo --clone

# Fork with remote
gh repo fork owner/repo --remote

# Fork to organization
gh repo fork owner/repo --org my-org
```

## View Repository

```bash
# View current repository
gh repo view

# View specific repository
gh repo view owner/repo

# Open in browser
gh repo view owner/repo --web

# JSON output
gh repo view --json name,description,url

# View with specific fields
gh repo view --json name,description,stargazersCount,forksCount
```

## List Repositories

```bash
# List your repositories
gh repo list

# List organization repositories
gh repo list owner

# Limit results
gh repo list --limit 50

# Only non-forks
gh repo list --source

# Only forks
gh repo list --fork

# Include archived
gh repo list --archived

# Filter by language
gh repo list --language python

# Filter by topic
gh repo list --topic machine-learning

# Filter by visibility
gh repo list --visibility public
gh repo list --visibility private
gh repo list --visibility internal

# JSON output
gh repo list --json name,description,url
```

## Edit Repository

```bash
# Edit description
gh repo edit --description "New description"

# Edit homepage
gh repo edit --homepage "https://example.com"

# Change visibility
gh repo edit --visibility private
gh repo edit --visibility public

# Enable/disable features
gh repo edit --enable-issues
gh repo edit --enable-wiki
gh repo edit --enable-projects

# Set default branch
gh repo edit --default-branch main

# Enable auto-delete branches
gh repo edit --delete-branch-on-merge

# Configure merge options
gh repo edit --enable-merge-commit
gh repo edit --enable-squash-merge
gh repo edit --enable-rebase-merge

# Enable auto-merge
gh repo edit --enable-auto-merge

# Allow update branch
gh repo edit --allow-update-branch

# Add topics
gh repo edit --add-topic python,cli,tool

# Remove topics
gh repo edit --remove-topic old-topic
```

## Archive/Unarchive Repository

```bash
# Archive repository
gh repo archive owner/repo

# Unarchive repository
gh repo unarchive owner/repo
```

## Delete Repository

```bash
# Delete repository (with confirmation)
gh repo delete owner/repo

# Delete without confirmation
gh repo delete owner/repo --yes
```

## Rename Repository

```bash
# Rename current repository
gh repo rename new-name

# Rename specific repository
gh repo rename owner/old-name new-name
```

## Set Default Repository

```bash
# Set default repository for commands
gh repo set-default owner/repo
```

## Sync Fork

```bash
# Sync fork with upstream
gh repo sync

# Sync specific branch
gh repo sync --branch main

# Force sync (overwrite local changes)
gh repo sync --force

# Sync from specific source
gh repo sync --source owner/repo
```

## Deploy Keys

```bash
# Add deploy key
gh repo deploy-key add key.pub --title "Deploy key"

# Add read-write deploy key
gh repo deploy-key add key.pub --title "Deploy key" --allow-write

# List deploy keys
gh repo deploy-key list

# Delete deploy key
gh repo deploy-key delete key-id
```

## Examples

### Complete Repository Setup

```bash
# 1. Create repository with initial setup
gh repo create my-project --public \
  --description "My awesome project" \
  --clone \
  --gitignore python \
  --license mit

# 2. Navigate to repository
cd my-project

# 3. Set up branches
git checkout -b develop
git push -u origin develop

# 4. Configure repository settings
gh repo edit --enable-issues \
  --enable-wiki \
  --enable-projects \
  --delete-branch-on-merge \
  --enable-auto-merge

# 5. Create labels
gh label create bug --color "d73a4a" --description "Bug report"
gh label create enhancement --color "a2eeef" --description "Feature request"
gh label create documentation --color "0075ca" --description "Documentation"

# 6. Add topics
gh repo edit --add-topic python,cli,automation
```

### Fork and Contribute Workflow

```bash
# 1. Fork repository
gh repo fork original/repo --clone

# 2. Navigate to fork
cd repo

# 3. Create feature branch
git checkout -b feature/my-feature

# 4. Make changes and commit
git add .
git commit -m "Add my feature"
git push -u origin feature/my-feature

# 5. Create pull request to upstream
gh pr create --repo original/repo \
  --title "Add my feature" \
  --body "This PR adds..."

# 6. Keep fork in sync
gh repo sync
```

### Repository Migration

```bash
# 1. Clone old repository
gh repo clone old-org/old-repo

# 2. Create new repository
gh repo create new-org/new-repo --private

# 3. Update remote
cd old-repo
git remote set-url origin https://github.com/new-org/new-repo.git

# 4. Push all branches
git push --all origin

# 5. Push all tags
git push --tags origin

# 6. Archive old repository
gh repo archive old-org/old-repo
```

### Bulk Repository Operations

```bash
# List all repositories and clone them
gh repo list owner --limit 100 --json name --jq '.[].name' | \
  xargs -I {} gh repo clone owner/{}

# Archive all repositories with specific topic
gh repo list owner --topic deprecated --json name --jq '.[].name' | \
  xargs -I {} gh repo archive owner/{}

# Add topic to multiple repositories
for repo in repo1 repo2 repo3; do
  gh repo edit owner/$repo --add-topic production
done