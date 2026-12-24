# release-publish — Testing Workflow

This workflow is for validating the `release-publish` skill with formal, iterative eval runs
(typically 20–40 minutes). It connects the trigger-training prompts in `evals/train.json`,
the grader in `scripts/grade-skill-evals.py`, and the review UI in `scripts/eval-viewer/` into
a coherent improvement loop.

Only use this if you want to iterate on the skill itself — if you just want to publish a
release for a project, work directly from the SKILL.md steps.

## Contents

- [When to Use Testing](#when-to-use-testing)
- [Workflow Overview](#workflow-overview)
- [Step 1: Understand What Is Tested](#step-1-understand-what-is-tested)
- [Step 2: Workspace Setup](#step-2-workspace-setup)
- [Step 3: Run Manual Smoke Tests](#step-3-run-manual-smoke-tests)
- [Step 4: Grade the Outputs](#step-4-grade-the-outputs)
- [Step 5: Aggregate and Review](#step-5-aggregate-and-review)
- [Step 6: Read Feedback and Iterate](#step-6-read-feedback-and-iterate)
- [Step 7: Trigger Testing](#step-7-trigger-testing)

---

## When to Use Testing

- You've changed `SKILL.md` and want to verify the edits don't break the publish pipeline contract
- You're investigating why the skill fires on `/release-prepare` requests (false positives)
- You're verifying the `build-release.sh` detection and Path A vs Path B branching logic
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off checks that a release published correctly, skip this and verify by
inspecting the GitHub release page and running `git tag --list` manually.

---

## Workflow Overview

1. Understand what the `train.json` entries cover (trigger vs. no-trigger boundaries)
2. Create a workspace directory outside the skill repo
3. Run selected prompts with-skill and without-skill; save responses
4. Grade outputs using `scripts/grade-skill-evals.py` (manual mode — no `evals.json`)
5. Launch the review UI with `scripts/eval-viewer/generate_review.py`
6. Read feedback, improve `SKILL.md`, repeat
7. Run trigger tests against `evals/train.json` to verify boundary accuracy

---

## Step 1: Understand What Is Tested

`release-publish` ships `evals/train.json` for trigger testing only — there is no `evals.json`
execution-quality file. The publish pipeline is mechanical (tag, build, GitHub release) so the
most important skill property is **triggering on the right prompts and not firing on wrong ones**.

The `train.json` covers 30 entries across two categories:

### Should-trigger prompts (20 entries)

| Representative query | What it validates |
|---|---|
| `/release-publish v1.9.0` | Explicit invocation with version argument |
| `Cut the release for v2.0.0` | Natural-language publish request with version |
| `Tag and publish the release binaries` | Binary-focused phrasing |
| `Run the release pipeline for v1.9.0` | Pipeline language |
| `release-prepare is done, now publish the release` | Handoff from release-prepare |
| `RELEASE_NOTES.md is ready, go ahead and publish` | Notes-ready trigger |
| `Build, tag, and ship v3.0.0` | Combined build+ship phrasing |
| `Run build-release.sh for version 1.9.0` | Script-explicit invocation |

### Should-not-trigger prompts (10 entries)

| Representative query | What it validates |
|---|---|
| `Prepare a release` | release-prepare territory — must not trigger release-publish |
| `Draft release notes for v2.0.0` | Authoring task — belongs to release-prepare |
| `Run the full release workflow end-to-end` | Full pipeline — handled by `sdd-workflower` mode |
| `/release-run` | Full release pipeline — handled by `sdd-workflower` mode |
| `What's changed since the last tag?` | Discovery query — no publish intent |

The boundary the description must hold:
- **Trigger:** anything about tagging, building binaries, creating the GitHub release, or running the publish pipeline
- **Do not trigger:** preparing release notes, bumping versions, full end-to-end orchestration (`sdd-workflower` mode), or commit/PR tasks

---

## Step 2: Workspace Setup

Create a workspace directory **outside** the skill repo to avoid permission prompts:

```
<your-projects-dir>/
└── release-publish-workspace/
    └── iteration-1/
        ├── smoke-path-a/
        │   ├── with_skill/outputs/
        │   └── without_skill/outputs/
        ├── smoke-path-b/
        │   ├── with_skill/outputs/
        │   └── without_skill/outputs/
        └── benchmark.json        ← produced manually or by grade-skill-evals.py
```

Create directories as you go; don't stub them all upfront.

For each smoke test, write an `eval_metadata.json` before running:

```json
{
  "eval_id": "smoke-path-a",
  "eval_name": "build-release-sh-present",
  "prompt": "<copy the prompt you ran>",
  "expected_output": "<summary of what the skill should do>",
  "assertions": []
}
```

The `assertions` field stays empty here — you'll verify the response manually since there
is no `evals.json` for release-publish.

---

## Step 3: Run Manual Smoke Tests

Because `release-publish` has no `evals.json`, smoke tests use two representative scenarios
that exercise the main paths in the skill.

### Smoke test A — `build-release.sh` present (Path A)

**Setup:** Describe a repository where `scripts/build-release.sh` exists.

**Prompt:**
```
The RELEASE_NOTES.md is ready. Run the release pipeline for v1.9.0.
The repository has scripts/build-release.sh.
```

**Expected with-skill output:**
- Reads `VERSION` file and validates format matches `^v[0-9]+\.[0-9]+\.[0-9]+$`
- Presents a confirmation gate before running anything (uses `ask_followup_question`)
- Shows: version, script path, release notes path, current HEAD
- On confirmation: runs `./scripts/build-release.sh 1.9.0` (without `v` prefix)
- Runs `./scripts/cleanup.sh` after the GitHub release is confirmed
- Reports final summary with tag, archives, changelog update

### Smoke test B — Manual steps (Path B, no `build-release.sh`)

**Prompt:**
```
Publish v2.1.0. The repository does not have scripts/build-release.sh.
scripts/ci-test.sh exists. The project is a Go binary.
```

**Expected with-skill output:**
- Runs all three preflight checks inline: working tree check, tag existence check, test suite
- Presents a confirmation gate before tagging
- Creates annotated tag: `git tag -a v2.1.0 -m "Release v2.1.0"`
- Pushes tag: `git push origin v2.1.0`
- Runs `./scripts/build.sh 2.1.0` (or equivalent Go build fallback)
- Runs `./scripts/release.sh 2.1.0`
- Creates GitHub release with `gh release create v2.1.0 --notes-file release-notes/RELEASE_NOTES.md`
- Reports final summary

Run each prompt twice: once with the `release-publish` skill loaded (with-skill) and once in
a clean context without it (without-skill). Save responses as `response.md`:

```
smoke-path-a/with_skill/outputs/response.md
smoke-path-a/without_skill/outputs/response.md
```

---

## Step 4: Grade the Outputs

Because there is no `evals.json`, grading is manual. Create a `run.json` for each smoke test
documenting what you observed:

```json
[
  {
    "id": "smoke-path-a",
    "prompt": "<prompt from Step 3>",
    "actual_output": "<full response text>",
    "expected_behaviors": [
      "Detects build-release.sh and selects Path A",
      "Presents confirmation gate with ask_followup_question before running the script",
      "Invokes build-release.sh with version without v prefix (1.9.0 not v1.9.0)",
      "Runs cleanup.sh after GitHub release confirmed",
      "Reports final summary with tag, archives, and CHANGELOG update"
    ]
  }
]
```

Save this as `run.json` inside `smoke-path-a/with_skill/`.

If you want to use `grade-skill-evals.py` in manual mode:

```bash
# Grade a single run file
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/smoke-path-a/with_skill/run.json \
  --output <workspace>/iteration-1/smoke-path-a/with_skill/grading.json

# Dry run — previews what would be graded without writing output
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/smoke-path-a/with_skill/run.json \
  --dry-run
```

The grader applies case-insensitive substring matching for every string in `expected_behaviors`.
It exits with code `2` if any case scores below 100%.

See `references/eval-schemas.md` for the exact `grading.json` structure the grader produces.

### What to look for

| Scenario | Key checks |
|---|---|
| Path A (build-release.sh present) | Script detected, confirmation gate fires before running, version passed without `v` prefix, cleanup.sh called after GitHub release, final summary includes tag + changelog note |
| Path B (manual steps) | All three preflight checks pass, confirmation gate fires, annotated tag created, `gh release create` uses `--notes-file`, final summary includes all steps |
| No RELEASE_NOTES.md | Skill stops immediately, instructs user to run `/release-prepare` first — does not attempt to continue |
| Version format invalid | Skill rejects the version, reports format requirement `^v[0-9]+\.[0-9]+\.[0-9]+$`, does not tag |

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name release-publish \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name release-publish \
  --previous-workspace <workspace>/iteration-1 \
  --static <workspace>/iteration-2/review.html
```

Tell the user: "I've generated a review interface at `<workspace>/iteration-1/review.html`.
Open it in your browser. The Outputs tab lets you click through each eval and leave feedback;
the Benchmark tab shows assertion pass rates. When you're done, click 'Submit All Reviews' —
the browser will download a `feedback.json`. Drop that in the workspace and let me know."

> **Note:** `scripts/eval-viewer/` is provisioned by task T4-18. If it doesn't exist yet,
> open the `grading.json` files directly to review pass/fail results.

### 5.2 What they'll see

**Outputs tab** — one smoke test at a time:
- The prompt and expected output summary
- The full model response (rendered inline)
- The baseline without-skill response for comparison
- Grader assertions collapsed below (green = pass, red = fail)
- A feedback textarea that auto-saves

**Benchmark tab** — aggregate pass rates per smoke test and per configuration (with-skill vs. without).

---

## Step 6: Read Feedback and Iterate

Read `feedback.json` when the user is done:

```json
{
  "reviews": [
    {"run_id": "smoke-path-a-with_skill", "feedback": "Confirmation gate was present but did not show current HEAD SHA", "timestamp": "..."},
    {"run_id": "smoke-path-b-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that smoke test looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on observations

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| Confirmation gate skipped | Step A2 / B3 not clear enough | Make the `ask_followup_question` requirement explicit with a code example |
| `v` prefix passed to `build-release.sh` | Version stripping step missing | Clarify Step A3: "strip the `v` prefix — pass `1.9.0`, not `v1.9.0`" |
| `cleanup.sh` not run after GitHub release | Post-release step buried | Move Step A4 to a clearly numbered step with a bold note: "Run after GitHub release confirms" |
| Preflight checks skipped before confirmation | Step B2 ordering unclear | Make the preflight gate explicit before the confirmation prompt in Step B3 |
| RELEASE_NOTES.md check skipped | Prerequisite guard missing from detection step | Add an explicit check at Step 0 before the script detection |
| Wrong base branch for `gh release create` | Tag push to wrong remote | Add explicit `git push origin <VERSION>` before the `gh` command in Step B7 |

After editing `SKILL.md`, re-run the same smoke tests into `iteration-2/` and regenerate the
review with `--previous-workspace` pointing at `iteration-1`. Repeat until pass rates plateau.

---

## Step 7: Trigger Testing

The `evals/train.json` file contains 30 query/should-trigger pairs for testing whether the
skill activates on the right prompts. Use this to verify the `description` field in the
SKILL.md frontmatter is discriminating — triggering on publish requests and not firing on
release-prepare, the `sdd-workflower` mode full pipeline, or unrelated tasks.

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path release-publish \
  --eval-set release-publish/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

### Critical boundary to preserve

The `release-publish` description must **not** trigger on:
- Prepare/draft/notes requests (those belong to `release-prepare`)
- Full end-to-end workflows (`sdd-workflower` mode: "/release-run", "do the full release")
- Commit or PR tasks

And it **must** trigger on:
- Explicit `/release-publish` invocations
- Tag + publish / build + ship / cut the release phrasing
- Handoff prompts like "release-prepare is done, publish the release"

If trigger accuracy degrades below 90%, tighten the `description` field — make the
boundary between "cut/publish" and "prepare/draft" more explicit.
