# Companion Skills

Reference catalogue for the skills and delegatable personas that the `sdd-rotate-phase` workflow
depends on during phase rotation.

---

## Contents

- [1 — `git-workflows`](#1--git-workflows)
- [2 — `github-cli`](#2--github-cli)
- [Quick-reference table](#quick-reference-table)

---

## 1 — `git-workflows`

**What it is:** Skill that encodes commit-message conventions, branch-naming rules, and tagging
patterns for spec-driven development projects.

**When it is relevant:** Any time `sdd-rotate-phase` needs to author a rotation commit or a
snapshot tag. The skill defines the exact subject line format (`chore(sdd): rotate to phase N`),
body conventions, and trailer fields used to make rotation commits machine-readable.

**How it is used:** Activated (loaded into context with `use_skill`). The agent reads its
conventions and applies them when constructing the commit message for the rotation commit and,
optionally, the annotated tag.

**Example invocation pattern:**
```
use_skill git-workflows
# Then compose the commit:
git commit -m "chore(sdd): rotate to phase 3" \
  -m "Snapshot phase 2 artifacts into specs/phases/phase-02/.
Cleared tasks.md and validation.md for phase 3.
Updated plan.md exit status and trimmed completed phases."
```

---

## 2 — `github-cli`

**What it is:** Skill covering the `gh` CLI — pull-request creation, CI status inspection,
review management, and release operations against GitHub or GitHub Enterprise.

**When it is relevant:** After the rotation commit is pushed, `sdd-rotate-phase` optionally opens
a PR so the team can review snapshot artifacts before they are merged into `main`. This skill
provides the exact `gh pr create` flags and body format to use. It is also used to poll CI status
after the push (`gh run watch`) to confirm the snapshot build passes.

**How it is used:** Activated via `use_skill` when Phase 3 (Commit) is reached and the agent
needs to open a PR or check CI. If the `create_pull_request` built-in tool is available, the
skill is consulted only for the PR body format; otherwise the agent falls back to the `gh`
commands provided by the skill.

**Example invocation pattern:**
```
use_skill github-cli
# Open a PR for the rotation branch:
gh pr create \
  --base main \
  --head feature/rotate-phase-2 \
  --title "chore(sdd): rotate to phase 3" \
  --body "## Phase 2 → Phase 3 rotation

Snapshot artifacts archived to \`specs/phases/phase-02/\`.
Fresh \`tasks.md\` and \`validation.md\` ready for phase 3 planning.

### Verification
- \`test -d specs/phases/phase-02 && echo pass\`
- \`test -f specs/phases/phase-02/plan.md && echo pass\`"
```

---

## Quick-reference table

| Companion | Type | Primary use in rotation |
|---|---|---|
| `git-workflows` | Skill | Commit message format, tag conventions |
| `github-cli` | Skill | PR creation flags, CI polling commands |
