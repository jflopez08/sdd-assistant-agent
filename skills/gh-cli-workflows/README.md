# gh-cli-workflows

Unified GitHub CLI (`gh`) workflow skill covering pull requests and code
reviews, issues and backlog triage, GitHub Actions CI inspection, releases, repository operations,
and `gh api` automation.

## Prerequisites & Installation

Install the official GitHub CLI (`gh`) and authenticate before running workflows:

```bash
# macOS
brew install gh

# Debian / Ubuntu Linux
sudo apt update && sudo apt install gh

# Windows
winget install GitHub.cli

# Verify & authenticate
gh --version
gh auth login
gh auth status
```

Optional: check auth and repository readiness safely (without printing tokens) via:

```bash
bash skills/gh-cli-workflows/scripts/check_gh_auth.sh
```

For GitHub Enterprise Server, pass `--hostname <host>` during `gh auth login` and commands.

## Workflows

1. **Workflow 1 — Pull Requests & Code Reviews**
   - Auth preflight (`check_gh_auth.sh`), PR/CI status summary (`pr_status_summary.sh`), PR
     creation using `templates/pr-body.md` (`C-16`), diff inspection, structured reviews using
     `templates/pr-review-comment.md`, and confirmation-gated close/merge actions.
2. **Workflow 2 — Issues, Labels & Backlog Triage**
   - Search, filter, and fetch full issue payloads (`--json`/`--jq`/`ConvertFrom-Json`/`--paginate`),
     ground against local files to classify Clear vs. Ambiguous proposals, synthesize remediation
     plans from `templates/issue-remediation-plan.md`, create bug/feature issues from `templates/`,
     batch-confirm label/milestone/assignee triage, link branches with `gh issue develop`, and run
     the confirmation-gated active-to-closed lifecycle (`in-progress` + `@me` → close citing
     commit SHA + remove `in-progress`).
3. **Workflow 3 — GitHub Actions & CI Inspection**
   - List workflows and runs, inspect failing jobs and `--log-failed` output, watch active runs,
     download artifacts safely, and confirmation-gate reruns, `workflow_dispatch`, and cancellations.
4. **Workflow 4 — Releases, Repositories & `gh api` Automation**
   - Draft/publish GitHub Releases and upload assets using `templates/release-notes.md`, manage
     repositories/forks/syncing, execute read-only REST/GraphQL `gh api` queries, confirm mutating
     API calls, and communicate web-UI-only limitations clearly.

## Usage Notes & Common Examples

- **Pull requests:** "List open pull requests and check their CI status", "Review PR #42 and summarize blocking comments"
- **Issues & triage:** "Read open issues #12 and #15, triage ambiguities, and generate a remediation plan", "Triage open bug issues labeled needs-triage and assign priorities", "Create a bug issue using the template"
- **CI / Actions:** "Inspect the latest failed GitHub Actions workflow run and logs", "Rerun failed jobs on run 123456789"
- **Releases & API:** "Draft a GitHub release for v1.30.0 with notes", "Query open PRs with failing checks via gh api and jq"

All credentials remain in the OS keyring or environment variables (`GH_TOKEN` / `GITHUB_TOKEN`) —
never printed, logged, or committed (`C-10`). Destructive remote operations (`gh repo delete`,
`gh release delete`, remote branch deletion, `--admin` merges, bulk closes, mutating `gh api`
calls) always require explicit confirmation via `ask_followup_question`.

## Directory Structure

### References (`references/`)

| File | Contents |
|------|----------|
| [`references/pull-requests.md`](references/pull-requests.md) | PR lifecycle, reviews, checks, drafts, auto-merge, checkout, and merge flags |
| [`references/issues.md`](references/issues.md) | Issue search, structured reading (Bash/PowerShell), ambiguity triage, remediation planning, active-to-closed lifecycle, labels, milestones, assignees, and linked branches |
| [`references/repositories.md`](references/repositories.md) | Repository create, clone, fork, sync, default repo, secrets, and variables |
| [`references/workflows.md`](references/workflows.md) | GitHub Actions workflow listing, run inspection, logs, reruns, dispatch, and artifacts |
| [`references/releases.md`](references/releases.md) | Release drafting/publishing, tags, asset uploads, checksums, and `gh api` patterns |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Auth, scope/permission errors, rate limits, pagination, and Enterprise hosts |
| [`references/README.md`](references/README.md) | Reference index and quick navigation guide |

### Templates (`templates/`)

| File | Purpose |
|------|---------|
| [`templates/pr-body.md`](templates/pr-body.md) | Structured pull request description template |
| [`templates/pr-review-comment.md`](templates/pr-review-comment.md) | Code review summary template (blocking vs. non-blocking) |
| [`templates/issue-bug.md`](templates/issue-bug.md) | Bug report template with reproduction steps and environment |
| [`templates/issue-feature.md`](templates/issue-feature.md) | Feature request / enhancement proposal template |
| [`templates/issue-remediation-plan.md`](templates/issue-remediation-plan.md) | Issue-to-plan template with classification matrix, resolved ambiguity decisions, ordered steps, and lifecycle plan |
| [`templates/release-notes.md`](templates/release-notes.md) | Structured release notes template for drafts and published releases |

### Scripts (`scripts/`)

| File | Purpose |
|------|---------|
| [`scripts/check_gh_auth.sh`](scripts/check_gh_auth.sh) | Read-only preflight check for `gh` binary, auth status, and optional host/repo access (token-safe) |
| [`scripts/pr_status_summary.sh`](scripts/pr_status_summary.sh) | Read-only PR and CI check summary formatter (`--repo`, `--state`) |
| [`scripts/test_gh_scripts.sh`](scripts/test_gh_scripts.sh) | Offline unit tests stubbing `gh` on `PATH` |
| [`scripts/validate_skill.py`](scripts/validate_skill.py) | Local skill self-validator mirroring `skills/git-workflows/scripts/validate_skill.py` |

### Evaluations (`evals/` & `eval-viewer/`)

| File | Purpose |
|------|---------|
| [`evals/evals.json`](evals/evals.json) | Evaluation prompts covering PR, issue, workflow, release, `gh api`, and negative local-Git triggers |
| [`evals/train.json`](evals/train.json) | Training/triggering prompt set for description tuning |
| [`eval-viewer/generate_review.py`](eval-viewer/generate_review.py) | Local review generator mirroring `skills/git-workflows/eval-viewer/` |
| [`eval-viewer/viewer.html`](eval-viewer/viewer.html) | Browser UI for inspecting evaluation outputs |

## Companion Skills

| Skill | When to invoke |
|-------|----------------|
| `git-workflows` | Local Git operations, tracked task/phase commits, ad-hoc pushes, branching, worktrees, conflict resolution |
| `task-merge` | Verify, merge (with `--base` / `--strategy`), and clean up after a tracked PR is opened |
| `sdd-plan` / `sdd-tasks` / `sdd-validation` | Hand off synthesized `issue-remediation-plan.md` outputs when `specs/` exists (`D-25`) |
| `release-prepare` | Version bump commit and release-notes preparation |
| `release-publish` | Tag creation, GitHub Release publishing, and asset uploads |

## Subagent Usage

`gh-cli-workflows` runs entirely inline in the active context and does not spawn subagents
(`DEC-P31-01`). It also serves as the knowledge source for the `gh-workflows-runner` persona installed at
`.bob/agents/gh-workflows-runner.md` (source-repository location: `agent_personas/` in `sdd-assistant-agent`, not present in installed workspaces).

## See Also

- [`SKILL.md`](SKILL.md) — full LLM-facing instructions
- [`evals/evals.json`](evals/evals.json) — evaluation test cases covering all 4 workflows
- [GitHub CLI Manual](https://cli.github.com/manual/) — official `gh` command documentation
- [GitHub CLI Repository](https://github.com/cli/cli) — upstream source and releases
