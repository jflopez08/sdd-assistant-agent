# GitHub CLI Skill

This skill enables Bob to help you work with GitHub repositories, pull requests, issues, and workflows using the official GitHub CLI (`gh`) tool.

## Prerequisites

The GitHub CLI must be installed and authenticated on your system:

```bash
# Install gh CLI (macOS)
brew install gh

# Install gh CLI (Linux)
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh

# Install gh CLI (Windows)
winget install --id GitHub.cli

# Authenticate
gh auth login
```

## Usage

Once installed, you can ask Bob to help with GitHub operations:

### Common Examples

**Working with Pull Requests:**
- "Create a pull request for my current branch"
- "Show me open pull requests in this repo"
- "Review the latest PR"
- "Merge pull request #123"

**Managing Issues:**
- "Create an issue for the bug I just found"
- "Show me my assigned issues"
- "Close issue #456"
- "Add labels to issue #789"

**Repository Operations:**
- "Clone the repository owner/repo"
- "Fork this repository"
- "Show repository information"
- "List all branches"

**Workflows and Actions:**
- "Show workflow runs"
- "Trigger a workflow"
- "Check the status of the latest workflow"

## Features

The skill provides access to all `gh` CLI capabilities including:

- **Pull Requests**: Create, review, merge, and manage PRs
- **Issues**: Create, list, update, and close issues
- **Repositories**: Clone, fork, view, and manage repos
- **Workflows**: View and trigger GitHub Actions workflows
- **Releases**: Create and manage releases
- **Gists**: Create and manage gists
- **Authentication**: Manage GitHub authentication

## How It Works

Bob uses the `gh` CLI tool to interact with GitHub. The skill:

1. Translates your natural language requests into appropriate `gh` commands
2. Executes the commands using your authenticated GitHub account
3. Presents the results in a clear, readable format
4. Handles errors and provides helpful suggestions

## Troubleshooting

**"gh: command not found"**
- Install the GitHub CLI using the instructions above

**Authentication errors**
- Run `gh auth login` to authenticate with GitHub
- Check your authentication status with `gh auth status`

**Permission errors**
- Ensure you have the necessary permissions for the repository
- Check if you need to authenticate with additional scopes: `gh auth refresh -s repo,workflow`

## Additional Resources

- [GitHub CLI Documentation](https://cli.github.com/manual/)
- [GitHub CLI Repository](https://github.com/cli/cli)
- [GitHub CLI Cheat Sheet](https://github.com/cli/cli/blob/trunk/docs/cheatsheet.md)