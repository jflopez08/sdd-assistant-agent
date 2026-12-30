---
name: gh-cli-workflows
description: Unified GitHub CLI (gh) workflow skill covering pull requests and code reviews, issue reading, ambiguity triage, remediation plan generation, backlog management, GitHub Actions CI inspection, releases, repository operations, and gh api automation. Use when working with GitHub PRs, reviews, issues, turning issues into plans, labels, milestones, Actions workflow runs, logs, artifacts, releases, tags, forks, clones, github.com URLs, or any gh command; for local-only Git operations use git-workflows.
metadata:
  author: "Product Excellence Office"
  version: "1.38.0"
  display_name: GitHub CLI Workflows
  short_description: Unified GitHub CLI (gh) workflows for pull requests, issue triage and remediation planning, Actions CI inspection, releases, repositories, and gh api automation.
  iconName: github
  example_prompts:
    - "List open pull requests and check their CI status"
    - "Review PR #42 and summarize blocking comments"
    - "Read open issues #12 and #15, triage ambiguities, and generate a remediation plan"
    - "Inspect the latest failed GitHub Actions workflow run and logs"
    - "Draft and publish a GitHub release for v1.30.0 with notes"
---

# GitHub CLI Workflows

Execute remote GitHub operations — pull requests and code reviews, issues and backlog triage,
GitHub Actions CI inspection, releases, repository management, and `gh api` automation — with
safe, reversible defaults under `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows).

> **Local Git & SDD hand-offs:** For local Git operations (branching, committing, rebasing,
> worktrees, conflict resolution), use `git-workflows`. For tracked PR verification and merge
> closeout, hand off to `task-merge`. For full release preparation, use `release-prepare` and
> `release-publish`.

## Workflow Selection

| Request type | Workflow |
|--------------|----------|
| PR listing, status summaries, creation, diff review, comments, checkout | **Workflow 1 — Pull Requests & Code Reviews** |
| Issue search, reading, ambiguity triage, remediation planning, creation, labels, milestones, lifecycle | **Workflow 2 — Issues, Labels & Backlog Triage** |
| Actions workflow listing, run status, failed logs, reruns, dispatch, artifacts | **Workflow 3 — GitHub Actions & CI Inspection** |
| Release drafting/publishing, assets, repo setup/fork/sync, `gh api` REST/GraphQL | **Workflow 4 — Releases, Repositories & `gh api` Automation** |

## Use When

- Working with GitHub repositories, PRs, reviews, issues, labels, Actions runs, or releases via `gh`.
- Inspecting CI failures, downloading artifacts, or querying GitHub REST/GraphQL endpoints with `gh api`.
- Managing forks, default repo targeting, or release notes/assets from the terminal.

## Do Not Use When

- Local-only Git operations (branching, rebasing, stashing, worktrees, conflict resolution) — use `git-workflows`.
- Committing a tracked task, phase, or ad-hoc change end-to-end — use `git-workflows`; merging with review — use `task-merge`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| `git-workflows` | PR creation via `gh` when native tooling is unavailable (`C-14`) |
| `task-merge` | PR lookup, `gh pr merge`, and post-merge status verification |
| `release-publish` | Creating GitHub Releases and uploading release assets |
| User request | Direct GitHub CLI or `github.com` workflow help |

## Operating Assumptions

- The `gh` CLI is installed and authenticated (`gh auth status` succeeds or `scripts/check_gh_auth.sh` passes). On Windows PowerShell, `.sh` helpers run via Git Bash; the direct `gh` commands below work in both Bash and `pwsh`.
- Target repository is resolved from the current remote or explicit `--repo OWNER/REPO` (and `--hostname HOST` for GitHub Enterprise Server).
- All `gh` commands and response summaries run inline in the active context.
- **Headless runner note (`gh-workflows-runner`):** When invoked read-only in headless mode, perform issue fetching and analysis only; skip `ask_followup_question` and all remote mutations, and report missing inputs or open ambiguities in `blocking_issues`.
- Authentication credentials live in the OS keyring or environment variables (`GH_TOKEN`, `GITHUB_TOKEN`) — never printed, logged, or committed (`C-10`).

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Confirm before any destructive or irreversible remote operation (`gh repo delete`, `gh release delete`, deleting remote branches, closing/reopening PRs or issues in bulk, cancelling active runs, or `gh pr merge --admin`). | Do not delete repositories, releases, or remote branches, close issues/PRs unconfirmed, or force-merge with `--admin`. |
| Keep authentication credentials strictly confidential (`C-10`). Pass tokens via stdin or environment variables and verify auth with `gh auth status` or `scripts/check_gh_auth.sh` without displaying token values. | Do not run `gh auth token` into logs/output, echo `GH_TOKEN`, or commit tokens in files, URLs, or scripts. |
| Present PR title, target base branch, and body before creating/editing a PR (`C-16`), and confirm target repository, ref/tag, and mutating payload before triggering workflows, publishing releases, or running non-GET `gh api` calls. | Do not create PRs, publish releases, trigger workflows, or run mutating `gh api` requests silently. |
| State clear limitations when `gh` cannot perform a web-UI-only task (analytics dashboards, branch-protection admin UI, Discussions/Wiki editing, visual Project boards) and offer the nearest URL or `gh api` alternative. | Do not invent nonexistent `gh` subcommands or silently fail on unsupported features. |

## Reference Files

| Topic | File |
|-------|------|
| Pull requests, reviews, checks, merge flags, checkout, drafts | [`references/pull-requests.md`](references/pull-requests.md) |
| Issues, labels, milestones, assignees, templates, linked branches | [`references/issues.md`](references/issues.md) |
| Repository create, clone, fork, sync, default repo, secrets/variables | [`references/repositories.md`](references/repositories.md) |
| Actions workflows, run inspection, logs, reruns, artifacts, dispatch | [`references/workflows.md`](references/workflows.md) |
| Releases, tags, asset uploads, draft/prerelease workflows, `gh api` | [`references/releases.md`](references/releases.md) |
| Auth failures, permissions, rate limits, pagination, Enterprise hosts | [`references/troubleshooting.md`](references/troubleshooting.md) |
| Reference index and navigation guide | [`references/README.md`](references/README.md) |

Templates live in [`templates/`](templates/) (`pr-body.md`, `pr-review-comment.md`,
`issue-bug.md`, `issue-feature.md`, `issue-remediation-plan.md`, `release-notes.md`). Scripts live in [`scripts/`](scripts/)
(`check_gh_auth.sh`, `issue_triage_summary.py`, `pr_status_summary.sh`, `test_gh_scripts.sh`, `validate_skill.py`).

---

## Workflow 1 — Pull Requests & Code Reviews

Use to inspect open PRs, summarize CI/review status, open PRs from pushed branches, review diffs,
or post review comments. For merging a verified task or phase PR, hand off to `task-merge`.

### Step 1 — Preflight Auth & Repository Context

```bash
bash skills/gh-cli-workflows/scripts/check_gh_auth.sh   # Git Bash on Windows
# Or directly:
gh auth status
gh repo view --json nameWithOwner,defaultBranchRef --jq '.nameWithOwner + " (" + .defaultBranchRef.name + ")"'
```

If auth fails, stop and direct the user to run `gh auth login` (or `gh auth refresh --scopes ...`).
See [`references/troubleshooting.md`](references/troubleshooting.md).

### Step 2 — List & Inspect PR Status

```bash
# Formatted PR + CI status summary (Git Bash on Windows)
bash skills/gh-cli-workflows/scripts/pr_status_summary.sh --state open

# Direct queries
gh pr list --state open --json number,title,author,headRefName,baseRefName,isDraft,reviewDecision
gh pr view <number> --json number,title,state,baseRefName,headRefName,reviewDecision,statusCheckRollup
gh pr checks <number>
gh pr diff <number>
```

### Step 3 — Create or Update a Pull Request

1. Populate [`templates/pr-body.md`](templates/pr-body.md) with summary, `## Related Issues` (`Fixes`/`Closes`/`Refs #<N>`, one per line), verification evidence, and base branch.
2. Present the PR title, target `--base <branch>`, draft/ready flag, and full body via `ask_followup_question` (`C-16`).
3. After approval, execute:

```bash
gh pr create --base <base-branch> --title "<title>" --body-file <path-to-body>
# Add --draft when work is still in progress
```

### Step 4 — Code Review & Feedback

1. Inspect changed files via `gh pr diff <number>` (or `gh pr checkout <number>` for local testing).
2. Structure review feedback using [`templates/pr-review-comment.md`](templates/pr-review-comment.md) (blocking vs. non-blocking items, file/line references, verification gaps).
3. Confirm the review event (`--comment`, `--approve`, or `--request-changes`) and body via `ask_followup_question` before posting:

```bash
gh pr review <number> --comment --body-file <path-to-review>
# Or: --approve / --request-changes
```

### Step 5 — Merge, Close & Cleanup Guard

- **Preferred merge path:** Hand off tracked PRs to `task-merge`.
- **Direct merge/close only with explicit confirmation via `ask_followup_question`:**

```bash
gh pr merge <number> --squash --delete-branch   # or --merge / --rebase (never --admin unconfirmed)
gh pr close <number> --comment "<reason>"       # confirm before closing
```

See [`references/pull-requests.md`](references/pull-requests.md) for draft conversion, auto-merge,
and stacked PR recipes.

---

## Workflow 2 — Issues, Labels & Backlog Triage

Use to search, inspect, create, label, assign, prioritize, link, or close GitHub issues.

### Step 1 — Search & Inspect Issues

```bash
gh issue list --state open --limit 50 \
  --json number,title,labels,assignees,milestone,updatedAt
gh issue list --state open --label "bug" --assignee "@me"
gh search issues --repo <owner/repo> --state open "<query>"
gh issue view <number> --comments
```

Use `--paginate` (or `gh api --paginate`) for repositories with more than 100 matching issues.

### Step 1b — Issue-to-Plan & Lifecycle

When turning one or more GitHub issues into an implementation plan:

1. Fetch structured JSON payloads (single `gh issue view <N>` or filtered/milestone `gh issue list --state open --limit 100`) including `milestone,updatedAt,body,comments,url`, and optionally summarize via `scripts/issue_triage_summary.py` (`python3` / `py -3` on Windows) — see [`references/issues.md`](references/issues.md) for paired recipes, hierarchy rules, Issue Form sanitization (`# Manual:` fallback), and label taxonomy/fallbacks.
2. Ground every issue against local repository files and comment history; classify each as **`Clear`** or **`Ambiguous`** (flagging DRYness, post-install portability, OS-awareness, or conflicting options).
3. Confirm open `Ambiguous` choices via `ask_followup_question` before finalizing scope (in headless read-only mode, report them in `blocking_issues` instead).
4. Synthesize the plan using [`templates/issue-remediation-plan.md`](templates/issue-remediation-plan.md) with milestone, relationships, `Source Criteria`, resolved decisions, dependency-ordered steps/verification, and SDD hand-offs (`Insert-Task`, `sdd-requirements` Mode 2, `sdd-governance` `DEC-P<NN>-<XX>` / `DEC-<NNN>` when `specs/` exists; see [`references/issues.md`](references/issues.md)).
5. **4-stage lifecycle (confirmation-gated):** Transition Planned (`status:planned`) → In Progress (`status:in-progress` + `@me`; legacy fallback `in-progress`) → In Review (`status:in-review`) → Post-merge cleanup (strip active labels; manual `gh issue close` + SHA on non-default `--base`; never close `Refs #<N>`). Paired Bash/PowerShell recipes live in [`references/issues.md`](references/issues.md).

### Step 2 — Create an Issue

For promoting `notes.md` carryovers, split-phase deferrals, or accepted review warnings into issues
(deduplicated & confirmation-gated), follow *Reverse SDD-to-GitHub Promotion* in
[`references/issues.md`](references/issues.md).

1. Select [`templates/issue-bug.md`](templates/issue-bug.md) for defects or [`templates/issue-feature.md`](templates/issue-feature.md) for enhancements.
2. Confirm title, body, labels, milestone, and assignees via `ask_followup_question`.
3. Create the issue:

```bash
gh issue create --title "<title>" --body-file <path-to-body> \
  --label "<label>" --assignee "<user>"
```

### Step 3 — Triage Labels, Milestones & Assignees

1. Summarize proposed triage changes in a compact table (issue #, current labels/assignee → proposed labels/assignee/milestone).
2. Confirm the batch via `ask_followup_question` before mutating.
3. Apply updates:

```bash
gh label list
gh label create "<name>" --color "<hex>" --description "<desc>"
gh issue edit <number> --add-label "<label>" --remove-label "<old>" --milestone "<milestone>"
```

### Step 4 — Link Branches or Close Issues

```bash
# Create a linked branch from an issue (local switch optional)
gh issue develop <number> --branch feature/issue-<number>

# Confirm explicitly before closing or transferring
gh issue close <number> --reason completed --comment "<resolution>"
```

See [`references/issues.md`](references/issues.md) for filtering, comments, pinning, transfers,
and issue templates.

---

## Workflow 3 — GitHub Actions & CI Inspection

Use to inspect workflow runs, diagnose failing jobs and logs, watch running checks, download
artifacts, or rerun/trigger workflows.

### Step 1 — List Workflows & Recent Runs

```bash
gh workflow list --all
gh run list --limit 20 --json databaseId,workflowName,headBranch,status,conclusion,createdAt
gh run list --branch <branch> --status failure --limit 10
```

### Step 2 — Inspect Jobs & Failing Logs

```bash
gh run view <run-id>
gh run view <run-id> --log-failed
# Save full logs locally for deeper inspection when needed (PowerShell: > "$env:TEMP\run-<run-id>.log")
gh run view <run-id> --log > /tmp/run-<run-id>.log
```

Summarize the failing job, step, exit code, and root error excerpt before proposing a fix.

### Step 3 — Watch Runs & Download Artifacts

```bash
gh run watch <run-id> --exit-status
gh run download <run-id> --dir ./artifacts
```

Confirm target directory before downloading large artifacts into the workspace, and never commit
downloaded artifacts to Git.

### Step 4 — Rerun or Dispatch Workflows (Confirmation Gate)

Confirm workflow name, target `--ref`, and any `-f` inputs via `ask_followup_question` before
triggering, rerunning, or cancelling runs:

```bash
gh run rerun <run-id> --failed
gh workflow run <workflow.yml> --ref <branch> -f key=value
gh run cancel <run-id>          # confirm before cancelling
```

See [`references/workflows.md`](references/workflows.md) for matrix filtering, dispatch inputs,
and run-debugging patterns.

---

## Workflow 4 — Releases, Repositories & `gh api` Automation

Use for GitHub Releases, repository lifecycle commands, and direct REST/GraphQL queries when a
dedicated `gh` subcommand does not exist.

### Releases & Assets

1. Verify tag/version target and draft release notes using [`templates/release-notes.md`](templates/release-notes.md).
2. Confirm tag name, target commit/branch, `--draft`/`--prerelease` flags, assets, and notes via `ask_followup_question` before publishing.
3. Execute (prefer `--draft` first when reviewing notes/assets):

```bash
gh release list --limit 10
gh release view <tag>
gh release create <tag> --title "<title>" --notes-file <path> --draft
gh release upload <tag> <asset-path>
gh release edit <tag> --draft=false          # confirm before publishing
# Destructive — explicit confirmation required:
gh release delete <tag> --yes
```

See [`references/releases.md`](references/releases.md) for auto-generated notes, checksums, and
release promotion recipes.

### Repository Operations

```bash
gh repo view --json nameWithOwner,description,visibility,defaultBranchRef
gh repo clone <owner/repo>
gh repo fork <owner/repo> --clone
gh repo sync
gh repo set-default <owner/repo>
```

Confirm before `gh repo create`, `gh repo edit`, `gh repo archive`, or `gh repo delete`. See
[`references/repositories.md`](references/repositories.md) for secrets, variables, and repo flags.

### `gh api` Automation & Pagination

Use read-only `GET` queries with `--jq`, `--template`, or `--paginate` first:

```bash
# Check REST rate limit
gh api rate_limit --jq '.resources.core | {remaining, limit, reset}'

# Paginated REST query
gh api --paginate repos/<owner>/<repo>/pulls?state=open \
  --jq '.[] | {number, title, head: .head.ref}'

# GraphQL query
gh api graphql -f query='query($o:String!,$r:String!){repository(owner:$o,name:$r){stargazerCount}}' \
  -F o=<owner> -F r=<repo>
```

Always confirm method, endpoint, and JSON payload via `ask_followup_question` before running any
mutating `gh api` call (`-X POST|PUT|PATCH|DELETE`).

### Limitations & Alternatives

| Area | Limitation in `gh` | Recommended alternative |
|------|-------------------|------------------------|
| Analytics & insights | No traffic/insights dashboards | Web UI (`Insights` tab) or targeted `gh api` metrics |
| Security scanning UI | Limited Dependabot/code-scanning triage | Web UI (`Security` tab) or `gh api` alerts endpoints |
| Visual project boards | No Kanban/Gantt rendering | `gh project` for items; web UI for board layout |
| Rich inline diffs | No full side-by-side diff UI | `gh pr view <num> --web` |
| Repo administration | Branch-protection/webhook settings partial | Web UI (`Settings` tab) or carefully confirmed `gh api` |
| Discussions & Wiki | No native `gh` subcommands | Web UI (`Discussions` / `Wiki` tabs) |

Official reference: <https://cli.github.com/manual/> · REST & GraphQL docs:
<https://docs.github.com/en/rest> · <https://docs.github.com/en/graphql>

## Hand-off

| Workflow | Produces | Next step / skill |
|----------|----------|-------------------|
| Workflow 1 (PR created / reviewed) | PR URL, status summary, or posted review | `task-merge` (for tracked PR merge) or author fixes |
| Workflow 2 (Issues / triage / remediation plan) | Created/updated issues, labels, linked branch, or `issue-remediation-plan.md` | `sdd-plan` / `sdd-tasks` / `sdd-validation` (when `specs/` exists per `D-25`), or standalone `git-workflows` |
| Workflow 3 (Actions / CI) | Failure diagnosis, logs summary, or rerun result | Fix code/workflow, then re-check CI |
| Workflow 4 (Releases / repo / API) | Draft/published release, repo state, or JSON report | `release-publish` closeout or downstream automation |
