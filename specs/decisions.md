# SDD Workflow Skills — Decision Register

This document records durable architectural, process, and scope decisions for the
`sdd-workflower-agent` repository.

It complements [`constitution.md`](constitution.md), [`requirements.md`](requirements.md),
[`plan.md`](plan.md), and [`tasks.md`](tasks.md) by preserving the reasoning behind major choices.

---

## Purpose

Use this file to answer:

- Why was a specific technical approach chosen?
- What alternatives were considered?
- What tradeoffs were accepted?
- Which decisions are still active, superseded, or deferred?

---

## Status Legend

- **Accepted** — Current decision in force
- **Superseded** — Replaced by a newer decision
- **Deferred** — Intentionally postponed
- **Proposed** — Candidate decision, not yet adopted

---

## DEC-001: Version string format in SKILL.md metadata

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`requirements.md`](requirements.md), [`constitution.md`](constitution.md)

### Context

The `persona-creator` reference skill uses `version: "1.1"` (two-part, short form).
The repository `VERSION` file uses `1.0.0` (three-part semver). These formats are not
directly interchangeable and could cause confusion when the sync script reads one and
writes to the other.

### Decision

Use three-part semver (`"1.0.0"`) for `metadata.version` in all SKILL.md files. The
`sync-skill-versions.sh` script writes the value verbatim from the `VERSION` file, which
already uses three-part semver.

Existing skills at `"1.0"` will be updated to `"1.0.0"` as part of the first live run
of the sync script.

### Alternatives Considered

- **Keep `"1.0"` short form** — Rejected because it diverges from the VERSION file and
  would require the script to transform the version string.
- **Use the VERSION file as-is per skill** — Accepted (this is the decision).

### Consequences

- All SKILL.md files will show `version: "1.0.0"` after Phase 1 Workstream B completes.
- Future `persona-creator` installs may show a different format if that skill uses short form.
  This is acceptable — the format is per-repository.

---

## DEC-002: Version sync script trigger mechanism

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md)

### Context

The version sync script needs to run reliably on every release. Options considered:
a) Git pre-tag hook (runs before tag is created)
b) Git post-tag hook (runs after tag is created)
c) Called explicitly by the `release-publish` skill workflow
d) Called by a CI/CD GitHub Actions workflow (Phase 2)

### Decision

For Phase 1: call `sync-skill-versions.sh` explicitly from within the `release-publish`
skill workflow, immediately after the VERSION file is written and before the git tag is
pushed.

For Phase 2: wire it into GitHub Actions as well (belt-and-suspenders).

### Alternatives Considered

- **Git pre-tag hook** — Rejected for Phase 1; hooks require local installation and are
  not automatically applied to new clones.
- **Git post-tag hook** — Same objection as pre-tag.
- **GitHub Actions only** — Too complex for Phase 1; requires CI setup before basic
  local release workflow is proven.

### Consequences

- Release engineers must use the `release-publish` skill (not manual `git tag`) to ensure
  the sync runs.
- Phase 2 will add CI enforcement so that a manually created tag also triggers the sync.

---

## DEC-003: `python3` for in-place YAML patching over `sed`

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md) §Implementation Notes, [`constitution.md`](constitution.md) §1.2

### Context

The version sync script needs to modify the `version:` line inside YAML frontmatter.
`sed -i` is the simplest approach but behaves differently on macOS (`sed -i ''`) vs.
GNU/Linux (`sed -i`). This causes portability issues in a mixed-OS development environment.

### Decision

Use `python3` (standard library only) for the in-place frontmatter patch. Python is
available on all target platforms and provides portable in-place file modification
without the macOS/Linux `sed -i` flag difference.

### Alternatives Considered

- **`sed -i ''` with Linux fallback** — Rejected; fragile and requires OS detection logic.
- **`awk`** — Possible but less readable; `python3` is clearer for YAML boundary detection.
- **`perl -i -pe`** — Available on most systems but adds another dependency requirement.

### Consequences

- `python3` is a hard dependency for `sync-skill-versions.sh`.
- The script uses only `import re, sys, os` — no pip packages required.

---

## DEC-004: SDD specs live in `specs/` (not `docs/`)

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`sdd-docs/SKILL.md`](../skills/sdd-docs/SKILL.md)

### Context

The `sdd-docs` skill defines a canonical folder layout where SDD specification documents
live in `specs/` and user-facing reference documentation lives in `docs/`. The reference
project (`jira-mcp`) used `docs/` for both SDD specs and reference docs before the
sdd-docs standard was established.

### Decision

This repository follows the canonical `sdd-docs` layout: SDD documents go in `specs/`.
If user-facing documentation is added in the future, it goes in `docs/`.

### Consequences

- `specs/` is the authoritative location for requirements, plan, tasks, validation,
  constitution, decisions, risk register, and spec index.
- No SDD documents appear in the repository root or in `docs/`.

---

## DEC-005: pyyaml validation uses a temporary virtual environment

- **Date:** Phase 1 (amended during active development)
- **Status:** Accepted
- **Scope:** Process / Architecture
- **Related Docs:** [`constitution.md §3.3`](constitution.md), [`validation.md`](validation.md),
  [`tasks.md`](tasks.md)

### Context

Several validation and verification commands throughout `tasks.md` and `validation.md` call
`python3 -c "import yaml; yaml.safe_load(...)"` to check YAML frontmatter correctness after
patching. `pyyaml` is not part of the Python standard library and is not installed by default
on macOS (via system Python) or most Linux distributions. Running these commands bare would
fail with `ModuleNotFoundError: No module named 'yaml'` unless the developer happened to
have pyyaml globally installed.

The `scripts/sync-skill-versions.sh` script itself does **not** import `yaml` (it uses pure
regex on the raw text — see DEC-003), so the script has no problem. The issue is specific to
human/agent-run validation commands.

### Decision

All verification commands that `import yaml` must use a temporary virtual environment,
created and cleaned up inline:

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
"$VENV_DIR/bin/python3" -c "import yaml; ..."
rm -rf "$VENV_DIR"
```

This pattern is self-contained, requires no global install, leaves no residue, and works
identically on macOS and Linux.

### Alternatives Considered

- **Require global `pip install pyyaml`** — Rejected; adds a required setup step not tracked
  in the constitution and breaks on developer machines with externally-managed Python (PEP 668
  on modern macOS/Debian).
- **Use `ruamel.yaml`** — Rejected; same problem, less ubiquitous, not meaningful here.
- **Parse YAML with pure Python regex / string splitting** — Rejected for validation use; the
  whole point of the validation command is to confirm the YAML is structurally valid, which
  requires an actual YAML parser. Pure regex is appropriate for the sync script (which only
  substitutes a known key-value line) but not for a correctness check.
- **Rely on developer's existing environment** — Rejected; non-deterministic across machines.

### Consequences

- Every `import yaml` verification command in `tasks.md` and `validation.md` uses the venv
  pattern.
- The `sync-skill-versions.sh` script remains venv-free (no `import yaml` in scripts).
- Constitution §3.3 codifies this rule for all future additions.

---

## DEC-006: Phase 1 closes with a v1.1.0 tag release

- **Date:** Phase 1 (amended during active development)
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`tasks.md T1-22`](tasks.md), [`plan.md §Phase 1 Exit Criteria`](plan.md),
  [`constitution.md §8`](constitution.md)

### Context

Phase 1 delivers metadata completeness enforcement and version synchronization automation
(T1-01 through T1-21). Without actually cutting a tagged release at the end of the phase,
the primary deliverable of Phase 1 — `metadata.version` values in SKILL.md matching the
repository version — remains unverified against a real release event. Additionally, the
`sync-skill-versions.sh` script is only exercised in isolation during T1-16; a real release
end-to-end test is needed.

### Decision

Phase 1 concludes with task T1-22: bump `VERSION` to `1.1.0`, run
`scripts/sync-skill-versions.sh`, commit, tag `v1.1.0`, and publish a GitHub release. This
makes all SKILL.md `metadata.version` fields read `"1.1.0"` and proves the full release
pipeline works with the new sync step integrated.

The tag release (T1-22) is the final gate item in the Phase 1 Completion Gate.

### Alternatives Considered

- **Defer the actual tag to Phase 2** — Rejected; Phase 1's primary deliverable is
  version synchronization, which is not complete until at least one real release has used the
  sync script.
- **Require a Phase 1 tag during Phase 2 pre-work** — Rejected; awkward sequencing and
  conflates phases.

### Consequences

- `VERSION` at Phase 1 close = `1.1.0`.
- All SKILL.md files: `metadata.version: "1.1.0"`.
- Git tag `v1.1.0` exists on `main`.
- Phase 2 begins from a clean `1.1.0` baseline.

---

## DEC-007: Mandatory `skill-creator` consultation for managed skill directories

- **Date:** Phase 1 (amendment)
- **Status:** Accepted
- **Scope:** Process / Agent Rules
- **Related Docs:** [`constitution.md §7.5`](constitution.md), [`requirements.md §Skill Modification Constraint`](requirements.md),
  [`risk-register.md R-03`](risk-register.md)

### Context

After Phase 1 Workstream A established metadata completeness for all current SKILL.md files,
the risk remained that future edits to those files would silently re-introduce missing or
malformed metadata fields (see R-03). Two options existed:

a) **Rely solely on Gate V-01** — run the metadata completeness check after every edit and
   catch problems at review/validation time.
b) **Mandate proactive use of `skill-creator`** — require that the `skill-creator` skill
   is activated *before* making edits in the managed directories, so schema guidance is
   available during authoring rather than only in post-edit validation.

### Decision

Any agent or human contributor editing, creating, or enhancing files in any of the following
skill directories must activate the `skill-creator` skill **before** making changes:

```
git-workflows, go-qa, python-qa, quick-commit, release-notes, release-prepare,
release-publish, release-run, sdd-rotate-phase, rust-qa, sdd-docs, sdd-status,
task-commit, task-implement, task-merge, task-run, task-verify
```

> **Note:** `gh-workflows` was removed from the repository after Phase 1 and is no longer
> in this list.

This is codified in `constitution.md` §7.5 and enforced by the §6.2 PR review checklist.

### Alternatives Considered

- **Gate V-01 only (post-edit)** — Rejected as the sole control. Post-edit checks catch
  problems but do not guide the author during the edit, increasing the chance of a failed
  review cycle.
- **Enforce via CI lint script alone** — Viable for Phase 2 but not yet available. The
  `skill-creator` consultation provides a Phase 1 procedural control until CI is wired in.
- **No formal rule** — Rejected; without a documented rule, the metadata-completeness work
  of Workstream A will gradually erode as skills are updated.

### Consequences

- The §6.2 PR review checklist gains a `skill-creator` consultation checkbox.
- Risk R-03 is upgraded from "Deferred (Phase 2 CI only)" to "Monitored" with an active
  Phase 1 procedural mitigation.
- `requirements.md` Flow 3 is updated to describe the managed-directory workflow.
- The `spec-index.md` gains SPEC-022 to track this capability.

---

## DEC-008: Mandatory `persona-creator` consultation for agent persona files

- **Date:** Phase 1 (amendment)
- **Status:** Accepted
- **Scope:** Process / Agent Rules
- **Related Docs:** [`constitution.md §7.6`](constitution.md), [`requirements.md §Flow 4`](requirements.md),
  [`risk-register.md R-07`](risk-register.md)

### Context

Several skills in this repository can be enhanced to leverage subagents — for example,
a skill that spawns a focused investigator or builder subagent to reduce main-context
token usage (see `cavecrew` pattern). When such enhancements are made, the corresponding
agent persona YAML files are placed in `agent_personas/` (at the repository root). Without a
governing rule, those files could be authored inconsistently: missing system prompt
structure, using more tools than necessary, omitting a canonical output schema, or lacking
behavior constraints — all of which degrade subagent reliability.

The parallel situation for SKILL.md files is covered by DEC-007 (`skill-creator`
consultation). A symmetric rule is needed for `agent_personas/`.

### Decision

Any agent or human contributor creating or modifying a persona YAML file in `agent_personas/`
must activate the `persona-creator` skill **before** making changes. This is codified in
`constitution.md` §7.6.

The `persona-creator` skill enforces:
- Identity design (WHO the agent is, what it specializes in)
- System prompt authoring
- Minimal and purposeful tool selection
- Canonical output schema definition
- Behavior constraints

### Alternatives Considered

- **No rule — author ad-hoc** — Rejected; produces inconsistent personas that may use
  excessive tools, have vague identities, or return unstructured output.
- **Enforce via schema lint only (Phase 2)** — Deferred but not sufficient alone; a YAML
  schema validator cannot assess whether the system prompt is coherent or tool selection
  is appropriate.

### Consequences

- Any skill enhancement that introduces a subagent persona must include a `persona-creator`
  consultation as part of the authoring step.
- New agent personas trigger a `MINOR` version bump per `constitution.md` §8.1.
- `spec-index.md` gains SPEC-023 to track this capability.
- R-07 in `risk-register.md` tracks the residual risk of poorly authored agent personas.

---

## DEC-009: Install script warns but does not require Bob to be installed

- **Date:** Phase 2 baseline
- **Status:** Accepted
- **Scope:** Process / Architecture
- **Related Docs:** [`requirements.md §Open Questions`](requirements.md), [`plan.md §Phase 2`](plan.md)

### Context

The install scripts (`install.sh`, `install.ps1`) copy skills into `~/.bob/skills/` and
agents into `~/.bob/agents/`. A user who runs the installer without Bob AI installed will
get the files in place but won't be able to use them yet. Two options were considered:

a) **Fail if `~/.bob/` does not exist** — explicit guard prevents confusing partial installs.
b) **Warn but proceed** — the user may be pre-staging skills for a Bob installation they
   intend to complete shortly after.

### Decision

The install scripts **warn** if `~/.bob/` does not exist but **do not fail**. They still
create `~/.bob/skills/` and `~/.bob/agents/` via `mkdir -p` and copy all files. A yellow
warning message is printed:

```
[WARN] ~/.bob/ does not exist — Bob AI may not be installed.
[WARN] Skills and agents have been installed and will be available once Bob is set up.
```

### Alternatives Considered

- **Fail if `~/.bob/` missing** — Rejected; too aggressive. A user installing Bob for the
  first time might run the skills installer first.
- **No check at all** — Rejected; silent install into a directory tree not associated with
  any installed Bob instance is confusing for debuggers.

### Consequences

- `install.sh` and `install.ps1` always complete successfully if network and git are
  available, even on a machine without Bob installed.
- The warning is actionable: the user is told Bob may need to be installed.

---

## DEC-010: Install scripts use `git clone --depth 1` as primary, curl tarball as fallback

- **Date:** Phase 2 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md §Phase 2 Implementation Notes`](plan.md)

### Context

The install scripts need to fetch the source tree at a specific tag to copy skill
directories to the user's machine. Two approaches exist:

a) **`git clone --depth 1 --branch <tag>`** — clean, familiar, produces a full directory
   tree, handles permissions correctly, works with private repositories if the user has
   git credentials configured.
b) **`curl` tarball download** — works without git installed; used by many install scripts.
   GitHub provides tarballs at `archive/refs/tags/<tag>.tar.gz`.

### Decision

Use `git clone --depth 1 --branch ${VERSION}` as the **primary strategy**, with a `curl`
tarball download as a **fallback** if git clone fails or `git` is not in PATH.

The fallback uses:
```bash
curl -fsSL "https://${GH_HOST}/${REPO}/archive/refs/tags/${VERSION}.tar.gz" | tar xz
```

### Alternatives Considered

- **`curl` only** — Rejected as primary; less reliable for private repos; `git` is
  universally available on developer machines and CI runners.
- **`git clone` only, no fallback** — Rejected; too brittle in environments where git is
  not installed (some minimal Docker images, Windows without Git for Windows).

### Consequences

- `git` is a soft dependency: install works without it (via fallback), but `git` is preferred.
- Install scripts print a `[WARN]` message when falling back to curl.

---

## DEC-011: GitHub Actions workflows use `ubuntu-latest` and `GITHUB_TOKEN`

- **Date:** Phase 2 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md §GitHub Actions: Runner & Permissions`](plan.md)

### Context

The two GitHub Actions workflows (`skill-lint.yml`, `release.yml`) need a runner and
authentication mechanism. Options considered:

a) **`ubuntu-latest`** — GitHub-hosted runner; zero cost for public repos; `python3` and
   `git` are pre-installed.
b) **Self-hosted runner** — would require maintaining runner infrastructure.

For authentication, the release workflow needs to create GitHub releases. Options:
a) **`GITHUB_TOKEN`** — automatically provided by Actions; no manual secret management.
b) **Personal access token (PAT)** — requires manual setup and rotation.

### Decision

Use `ubuntu-latest` GitHub-hosted runners. Use the auto-provided `GITHUB_TOKEN` for
the release workflow. No custom secrets are required.

### Alternatives Considered

- **Self-hosted runner** — Rejected for Phase 2; adds operational complexity.
- **PAT for release** — Rejected; `GITHUB_TOKEN` with `contents: write` permission is
  sufficient and requires no manual secret management.

### Consequences

- Both workflows work out-of-the-box on any GitHub repository with Actions enabled.
- The `release.yml` workflow requires `permissions: contents: write` in its YAML.
- No secrets beyond `GITHUB_TOKEN` need to be configured in repository settings.

---

## DEC-012: Extract lint logic into `scripts/ci-validate.sh` (script decomposition)

- **Date:** Phase 3 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md §Phase 3`](plan.md), [`tasks.md T3-02`](tasks.md)

### Context

`scripts/ci-release.sh` (Phase 2) reimplements the Python venv + YAML lint logic inline. This
coupling means the lint check cannot be run independently — a developer wanting to validate
SKILL.md files locally must either run the full release orchestrator (which has side effects) or
read the inline Python code and reproduce it manually. The same logic is also duplicated in
the GitHub Actions `skill-lint.yml` workflow description.

### Decision

Extract the metadata completeness and YAML validity logic into a standalone
`scripts/ci-validate.sh`. `ci-release.sh` calls `ci-validate.sh` in Step 1 instead of
reimplementing it. The GitHub Actions workflow can also call `ci-validate.sh` directly.

### Alternatives Considered

- **Keep inline logic in `ci-release.sh`** — Rejected; developers cannot run validation
  without triggering the full release path.
- **Create a Python script instead of bash** — Rejected; the Python venv pattern already
  handles the `pyyaml` dependency in a self-contained way; a bash wrapper is consistent
  with the existing script style.

### Consequences

- `scripts/ci-validate.sh` is the single authoritative lint implementation.
- `scripts/ci-release.sh` shrinks; its Step 1 is a delegation call.
- CI workflows can call `ci-validate.sh` directly without wrapping inline Python.

---

## DEC-013: SKILL.md bodies must not exceed 500 lines

- **Date:** Phase 3 baseline
- **Status:** Accepted
- **Scope:** Process / Coding Standards
- **Related Docs:** [`constitution.md §1.3`](constitution.md), [`tasks.md T3-04`](tasks.md)

### Context

As skills mature, their SKILL.md bodies grow. The three core SDD skills (`sdd-docs`,
`rotate-phase-sdd`, `status-sdd`) approach or exceed a length where the full body is
difficult to read in a single pass and causes token-budget pressure when loaded into agent
context. The `persona-creator` skill demonstrates that dense prose can be replaced by concise
instructions + `references/` files without losing information.

### Decision

Any SKILL.md that exceeds 500 lines must be refactored to ≤ 500 lines before the phase closes.
Excess prose is moved to `references/` documents within the skill directory and linked from
the SKILL.md body.

This rule is codified as a Phase 3 exit criterion and will be enforced by
`scripts/validate-skill.sh` in Phase 4.

### Alternatives Considered

- **No hard limit** — Rejected; unbounded growth makes skills unwieldy for agent loading.
- **200-line limit** — Rejected; too aggressive for skills with multi-step workflows;
  would require moving core instructions into references, degrading discoverability.
- **700-line limit** — Rejected; already too long to review in a single context window.

### Consequences

- Three SKILL.md files require rewriting in Phase 3 (T3-04, T3-05, T3-06).
- New skills created in Phase 5 must stay ≤ 500 lines from inception.
- `scripts/validate-skill.sh` (Phase 4) will automate this check.

---

## DEC-014: Phase 4 introduces eval infrastructure before new skills ship

- **Date:** Phase 3 baseline
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`plan.md §Phase 4`](plan.md), [`plan.md §Phase 5`](plan.md)

### Context

Phase 5 introduces two new skills (`sdd-validate`, `sdd-plan-next-phase`). Without a way to
measure skill quality (trigger accuracy, output completeness, edge case handling), shipping
new skills is a guess. The `persona-creator` skill has demonstrated that eval sets + grading
scripts significantly improve skill reliability and give maintainers objective evidence of
improvement across iterations.

### Decision

Phase 4 builds eval infrastructure before Phase 5 ships new skills. Eval sets are written for
the three enhanced SDD skills (as a baseline) and the `validate-skill.sh` script provides a
structural gate. New skills in Phase 5 must have an eval set as part of their Definition of Done.

### Alternatives Considered

- **Skip evals, ship new skills directly** — Rejected; produces skills of unknown quality
  with no way to measure regressions after future edits.
- **Write evals in Phase 5 alongside new skills** — Rejected; eval-first forces clearer
  spec authoring and avoids retrofitting evals to an already-shipped design.

### Consequences

- Phase 4 is a prerequisite for Phase 5.
- Every new skill added after Phase 4 must include `evals/evals.json` and `evals/train.json`.
- The `validate-skill.sh` script checks for evals presence as a structural gate.


## DEC-015: Shared eval-viewer instead of per-skill copies

- **Date:** Phase 4
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md §Phase 4 Workstream E`](plan.md), [`spec-index.md SPEC-030`](spec-index.md), [`tasks.md T4-18`](tasks.md)

### Context

Each SDD skill produces an eval run that a reviewer needs to inspect. The `persona-creator`
reference had its viewer bundled inside the skill directory. As Phase 4 extends evals to three
skills (`sdd-docs`, `rotate-phase-sdd`, `status-sdd`), three per-skill viewer copies would
diverge immediately — any fix to the viewer template would require three identical patches.

### Decision

A single shared viewer lives at `scripts/eval-viewer/` (two files: `generate_review.py` and
`viewer.html`). Each skill's `references/testing-workflow.md` documents the path to the shared
viewer. Per-skill `scripts/validate_skill.py` wrappers delegate to `scripts/validate-skill.sh`
but do not embed viewer logic.

### Alternatives Considered

- **Per-skill viewer copies** — Rejected; immediately creates three divergence points with no
  functional benefit. Any bug or template improvement requires three identical edits.
- **Viewer as a standalone installable CLI** — Rejected; over-engineering for a local-review
  tool that is not part of the CI gate.

### Consequences

- All reviewer docs must reference `scripts/eval-viewer/` rather than a skill-local path.
- The shared viewer is the single source of truth; all three skills benefit from any improvement
  without additional patching.
- Phase 5 new skills will also use the shared viewer by convention.

---

## DEC-016: `grading.json` uses flat per-case records with a `pass` boolean

- **Date:** Phase 4
- **Status:** Accepted
- **Scope:** Data model
- **Related Docs:** [`plan.md §Phase 4 Workstream B`](plan.md), [`spec-index.md SPEC-027`](spec-index.md), [`tasks.md T4-07`](tasks.md)

### Context

`scripts/grade-skill-evals.py` needs to emit results in a format that is both human-readable
and machine-parseable by the eval-viewer and CI. Two competing shapes were considered: a summary
object (aggregate pass rate + list of failures) and a flat array of per-case records.

### Decision

`grading.json` is a flat JSON array where every element is a per-case record:

```json
{
  "id": "string",
  "prompt": "string",
  "pass": true,
  "score": 0.0,
  "rationale": "string"
}
```

A top-level `summary` object (total cases, passed, failed, pass rate) is appended as the final
element with `"id": "__summary__"` so the file remains a single valid JSON array.

### Alternatives Considered

- **Summary object at top level + cases array nested inside** — Rejected; makes the file
  harder to stream and requires two separate parse passes for most consumers.
- **One JSON file per case** — Rejected; multiplies the number of files and complicates the
  viewer's file-discovery logic.

### Consequences

- The eval-viewer and any future CI integration can consume `grading.json` with a single
  `json.load()`.
- Adding new fields to case records is backward-compatible; readers ignore unknown keys.
- The `__summary__` sentinel ID is reserved and must not be used as a real case ID.

---

## DEC-017: Subagent delegation strategy for SDD skills

- **Date:** Phase 5
- **Status:** Superseded (by DEC-P31-01)
- **Scope:** Architecture — subagent integration
- **Related Docs:** [`plan.md §Phase 5 Workstream B`](plan.md), [`spec-index.md SPEC-033`](spec-index.md), [`tasks.md T5-03–T5-04`](tasks.md)

### Context

Phase 5 activates real `spawn_subagent` calls in `rotate-phase-sdd` and `status-sdd`. The agent
personas were drafted as stubs in Phase 3 but never wired up. Two design questions arose:
(1) when should the skill spawn rather than execute inline, and (2) what context must be passed
to give the subagent enough signal to succeed without duplicating the parent's full conversation
history.

### Decision

A skill spawns a subagent when **all** of the following apply:

1. The work is self-contained — the subagent can complete it with the description alone (no
   back-and-forth with the parent is needed).
2. The work is non-trivial — the subagent output would add significant irrelevant content to
   the parent context if done inline.
3. A summary of the result is sufficient for the parent to continue — the parent does not need
   raw intermediate data.

Context passed to a subagent must include: the target file paths, the operation to perform, and
any key invariants (e.g., destination directory, file name conventions). It must **not** include
the full parent conversation history unless `fork_context: true` is justified by a shared
decision the subagent must honour.

Failure handling: if a subagent returns a non-zero exit code or an error summary, the parent
skill surfaces the error to the user and stops — it does not silently retry.

### Alternatives Considered

- **Always fork context** — Rejected; passes unnecessary tokens to every subagent and inflates
  cost even for purely mechanical file operations.
- **Inline execution always** — Rejected; defeats the purpose of subagents for long snapshot or
  analysis tasks that would clog the parent context.

### Consequences

- Subagent invocations are predictable: callers know exactly when a spawn will happen and what
  information is needed.
- The rule is conservative — when in doubt, execute inline. Subagents are an optimisation, not
  the default.
- Both `rotate-phase-sdd` and `status-sdd` document their spawn calls in the per-skill
  `references/subagent-guide.md` companion files.

---

## DEC-018: New SDD skill scope boundaries (`sdd-validate`, `sdd-plan-next-phase`)

- **Date:** Phase 5
- **Status:** Superseded (by DEC-P32-01)
- **Scope:** Skill design — new skill scope
- **Related Docs:** [`plan.md §Phase 5 Workstream A`](plan.md), [`spec-index.md SPEC-032`](spec-index.md), [`tasks.md T5-01–T5-02`](tasks.md), [`specs/new-skill-candidates.md`](new-skill-candidates.md)

### Context

Phase 4 gap analysis (`specs/new-skill-candidates.md`) identified two high-value skills for
Phase 5. Before authoring began, the scope of each skill needed to be bounded so they did not
overlap with existing skills (`sdd-docs`, `status-sdd`) or grow unbounded.

### Decision

**`sdd-validate`** is scoped exclusively to structural validation of the `specs/` document set:

- Checks presence of required sections in each SDD document (per `constitution.md` §4–§5).
- Reports gaps and policy violations in a structured checklist; it does not fix them.
- Does not re-implement `ci-validate.sh` checks (frontmatter lint, line counts) — those belong
  to the CI layer.

**`sdd-plan-next-phase`** is scoped to scaffolding the next-phase section in `specs/plan.md`:

- Reads only `specs/tasks.md` and `specs/validation.md` to determine current phase exit status.
- Produces a structured draft (objectives, deliverables, exit criteria) for human review.
- Does not modify `specs/plan.md` directly — output is presented for the user to paste or apply.
- Does not plan across multiple future phases; scope is exactly one phase forward.

### Alternatives Considered

- **Merged into `sdd-docs`** — Rejected; `sdd-docs` covers creation and rotation of the five
  core documents. Validation and planning are distinct activation patterns with different trigger
  conditions and different output formats.
- **`sdd-validate` as an auto-fix tool** — Rejected; auto-fixing structural violations risks
  overwriting intentional deviations. Report-only is safer and sufficient for the target use case.
- **`sdd-plan-next-phase` writing directly to `plan.md`** — Rejected; the skill produces a draft
  that a human must review. Writes would skip the review gate and could corrupt multi-phase
  roadmap history.

### Consequences

- Both skills remain under 500 lines because their scope is bounded.
- Neither skill overlaps with `sdd-docs`, `status-sdd`, or `rotate-phase-sdd`.
- Users who want to act on validation findings or apply the draft plan must do so manually — this
  is a feature, not a limitation.

---

## DEC-019: Copy eval-viewer files into each release skill directory

- **Date:** Phase 5
- **Status:** Accepted
- **Scope:** Eval infrastructure — per-skill viewer distribution
- **Related Docs:** [`plan.md §Phase 5 Workstream B`](plan.md), [`tasks.md T7-11`](tasks.md), [`DEC-015`](#dec-015-shared-eval-viewer-instead-of-per-skill-copies)

### Context

DEC-015 established a single shared eval-viewer at `scripts/eval-viewer/` for the Phase 4 SDD
skills (`sdd-docs`, `rotate-phase-sdd`, `status-sdd`), relying on reviewer docs to reference the
shared path. Phase 5 adds eval infrastructure to three release skills (`release-prepare`,
`release-publish`, `release-run`). The same distribution question arises: share via the single
`scripts/eval-viewer/` path, or place copies inside each skill directory.

### Decision

Copy `generate_review.py` and `viewer.html` from `scripts/eval-viewer/` into each release skill's
own `eval-viewer/` subdirectory. The release skills are designed as self-contained teaching and
reference units — a practitioner working from within `release-prepare/` should find all relevant
scripts alongside that skill without navigating to a repo-level `scripts/` directory.

Symlinks were rejected because:

- Symlinks break silently in ZIP archives, some container environments, and CI systems that do
  shallow checkouts or cross-platform copies — reducing portability without any benefit.
- Copies are discovered by `find`, `ls`, and standard file-listing tools without symlink
  resolution, making the presence of the viewer obvious from a directory listing alone.

The performance of DEC-015 is not contradicted: the `scripts/eval-viewer/` source remains the
authoritative template. When the viewer is updated, all three skill `eval-viewer/` directories
must be re-synced — documented as a maintenance step in each skill's `testing-workflow.md`.

### Alternatives Considered

- **Shared `scripts/eval-viewer/` path only (no per-skill copy)** — Rejected; the release skill
  directories are meant to be navigable independently. A reviewer working through
  `release-prepare/` references would need to know to look in `scripts/eval-viewer/` rather than
  finding the viewer alongside the skill they are evaluating.
- **Symlinks** — Rejected; see portability concerns above.

### Consequences

- Each release skill `eval-viewer/` is a verbatim copy of `scripts/eval-viewer/` at the time
  it is created.
- `testing-workflow.md` in each release skill must note that `eval-viewer/` is a copy and must
  be re-synced when `scripts/eval-viewer/` changes.
- No new machinery is needed; `cp -r scripts/eval-viewer/ <skill>/eval-viewer/` is the sync
  command.

---

## DEC-020: Subagent persona disposition for release skill candidates

- **Date:** Phase 8
- **Status:** Accepted
- **Scope:** Architecture — subagent persona creation
- **Related Docs:** [`plan.md §Phase 8 Workstream A`](plan.md), [`tasks.md T8-01`](tasks.md), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills)

### Context

Phase 8 Workstream A requires a go/no-go verdict for three candidate subagent personas before
any agent YAML files or parent SKILL.md modifications are authored. The three candidates were
identified during Phase 7 planning and are each associated with one or more release skills:

| Persona | Delegated From | Rationale Summary |
|---------|---------------|-------------------|
| `release-changelog-validator` | `release-prepare`, `cleanup.sh` | Validates `RELEASE_NOTES.md` format against `references/changelog-format.md`; returns structured pass/fail with line-level errors |
| `release-notes-formatter` | `release-prepare` | Given a raw commit log or partial notes, drafts a conforming `RELEASE_NOTES.md` section |
| `release-qa-reviewer` | `release-run` | Post-publish QA check: verifies tag pushed, GitHub release visible, `CHANGELOG.md` updated, install scripts reference the new version |

Evaluation uses the three-criterion framework from DEC-017:

1. **Isolation benefit** — work is self-contained; a summary-back is sufficient for the parent to continue.
2. **Context size savings** — delegating reduces parent-skill context length meaningfully.
3. **Idempotency** — the subagent can be retried on failure without side effects.

Phase 7 eval corpus used as evidence: `release-prepare/evals/evals.json` (6 cases),
`release-run/evals/evals.json` (6 cases). `release-publish` had `train.json` only at Phase 7
close; its eval cases were incorporated into `release-run` coverage (eval cases 2 and 5 test
the publish subagent path directly).

### Decision

#### Disposition Table

| Persona | Isolation | Context Savings | Idempotency | Verdict | Evidence |
|---------|-----------|----------------|-------------|---------|----------|
| `release-changelog-validator` | ✅ Pass | ✅ Pass | ✅ Pass | **Go** | `release-prepare` eval cases 2–4 each require a correctly formatted changelog entry; no automated format gate existed in the skill prior to Phase 8; absence is a measurable quality gap. |
| `release-notes-formatter` | ❌ Fail | ❌ Fail | ✅ Pass | **Deferred** | Formatting release notes is structurally integral to `release-prepare` Steps 1–5; the subagent would require deep context re-injection (git log, `PROJECT_TYPE`, completed tasks, version) and the parent would need to re-integrate output into its own write step — no clean isolation boundary exists. Context savings are negligible because the parent already holds the commit log and task history in memory. |
| `release-qa-reviewer` | ✅ Pass | ✅ Pass | ✅ Pass | **Go** | `release-run` eval cases 1 and 2 end after the publish step with no subsequent validation that the tag is visible on GitHub and `CHANGELOG.md` was updated; absence creates a correctness gap in the post-publish QA path. |

#### Criterion-by-Criterion Detail

**`release-changelog-validator`**

- *Isolation benefit:* The validator reads exactly two inputs (`release-notes/RELEASE_NOTES.md`
  and `references/changelog-format.md`) and returns a structured pass/fail report with
  line-level errors. The parent skill (`release-prepare` Step 5) needs only the pass/fail
  result to decide whether to proceed — no raw file content from the subagent is needed.
- *Context size savings:* Delegating prevents the parent from loading `changelog-format.md`
  rule text and running format-check logic inline. The parent receives a compact summary
  (pass/fail + error list). For skills already near the 500-line eval complexity limit, this
  is a meaningful reduction.
- *Idempotency:* The validator is read-only. Re-running it after fixing a format error returns
  a fresh result with no state accumulated from the prior run.

**`release-notes-formatter`**

- *Isolation benefit:* Failed. The formatter would need the full git log, `PROJECT_TYPE`,
  the resolved version string, completed task IDs, and the Keep a Changelog format rules to
  produce a usable draft. This is the same context the parent already consumed in Steps 1–4.
  Spawning a subagent would duplicate that context injection, and the parent must then
  integrate the subagent's draft into its own file-write step — no clean summary-back boundary.
  `release-prepare` Step 2 already notes an optional inline parallelization pattern (spawning
  subagents to read `specs/tasks.md` and `specs/plan.md`) as the correct granularity for that
  skill; formatting itself is not separable.
- *Context size savings:* Failed. No meaningful reduction — the parent already holds the
  commit log and task/plan summaries in memory. A formatter subagent would consume the same
  tokens plus spawn overhead.
- *Idempotency:* Passed. The formatter writes a single file and could be retried. This is
  insufficient to override both failed criteria.

**`release-qa-reviewer`**

- *Isolation benefit:* The reviewer checks post-publish state: git tag reachable from remote,
  GitHub release API responds with the expected version, `CHANGELOG.md` head entry matches
  the new version, install scripts reference the new version. All inputs are deterministic
  read-only checks; the summary (pass/fail per check) is all `release-run` needs.
- *Context size savings:* The parent (`release-run`) would otherwise need to run and
  interpret multiple shell commands inline after Phase 2 completes. Delegating keeps Phase 2
  completion clean and surfaces any QA gaps as a single structured report.
- *Idempotency:* Fully read-only. Safe to re-run any number of times.

### Alternatives Considered

- **All three as Go** — Rejected for `release-notes-formatter`; the isolation-benefit
  criterion exists precisely to prevent fragmenting a coherent skill step into a subagent
  that requires duplicated context and tight output coupling.
- **All three as Deferred** — Rejected; `release-changelog-validator` and `release-qa-reviewer`
  pass all three criteria cleanly and their absence creates measurable eval gaps documented in
  Phase 7 eval results.
- **Conditional Go for `release-notes-formatter`** — Rejected; Conditional Go requires two of
  three criteria to pass. Only idempotency passes here (one of three). The decision rule
  requires Deferred when isolation benefit fails.

### Consequences

- `agent_personas/release-changelog-validator.yaml` and `agent_personas/release-qa-reviewer.yaml` are created
  in T8-02, along with corresponding `references/subagent-guide.md` files and parent SKILL.md
  updates.
- `release-notes-formatter` is deferred with no agent YAML created. It is recorded here for
  audit completeness. It may be re-evaluated in a future phase if `release-prepare` is
  refactored to separate the commit-log ingestion step from the markdown-formatting step.
- T8-03 creates no `references/subagent-guide.md` files because no Conditional Go verdicts
  were issued. T8-03 is effectively a no-op for this disposition set.

---

## DEC-021: `quick-commit` main-branch guard — advisory warning vs. hard stop

- **Date:** Phase 9
- **Status:** Superseded (Phase 33, DEC-P33-05 — advisory warning retained inside unified `skills/git-workflows/`)
- **Scope:** Architecture — `quick-commit` SKILL.md behaviour on protected branches
- **Related Docs:** [`plan.md §Phase 9 Workstream A`](plan.md), [`tasks.md T9-01`](tasks.md)

### Context

The current `quick-commit/SKILL.md` is hard-coded to `main` and unconditionally blocks
pushes to any other branch by design. Phase 9 elevates the skill to work on any branch
detected via `git branch --show-current`. When the detected branch is `main` (or another
typically protected branch), the skill must decide whether to block the push entirely or
allow it after explicit user confirmation.

Two options were evaluated:

1. **Hard stop** — refuse to push to `main`; require the user to switch branches or use
   `task-commit` / `task-run` instead.
2. **Advisory warning** — surface a clearly worded confirmation prompt, document the
   rationale, and proceed only after the user explicitly accepts.

### Decision

**Advisory warning (option 2).**

When `git branch --show-current` returns `main` (or `master`), the skill:

1. Prints a clearly marked warning block explaining that this is a protected branch at most
   remotes and that direct pushes bypass PR review.
2. Asks the user to confirm intent (yes/no).
3. Proceeds only if the user responds affirmatively; exits with a summary on decline.

The design rationale: `quick-commit` is explicitly scoped to *unrelated / miscellaneous*
changes that do not belong to any tracked task. For such changes, teams that permit direct
main-branch commits (small teams, single-contributor repos, documentation-only repos) should
not be forced to create a PR. The advisory warning makes the risk visible without blocking a
legitimate use case.

`references/branch-strategy.md` (Workstream B) documents that remote branch protection rules
are the authoritative gate; the advisory in the skill is a best-effort guardrail only.

### Alternatives Considered

- **Hard stop** — Rejected. Forces all users to create a PR for trivially small changes
  (e.g., bumping a `VERSION` line, fixing a typo in `README`), which creates unnecessary PR
  noise and defeats the stated purpose of `quick-commit`.

### Consequences

- `quick-commit/SKILL.md` must include a confirmation step whenever the detected branch is
  a known-protected branch pattern (`main`, `master`, `develop`).
- `quick-commit/references/branch-strategy.md` must note that remote branch protection is
  the authoritative gate and that the skill's advisory warning is supplementary.

---

## DEC-022: `quick-commit-agent` persona — headless commit delegate

- **Date:** Phase 9
- **Status:** Superseded (Phase 33, DEC-P33-05 — `quick-commit-agent.md` deprecated; subagent-free skills per DEC-P31-01)
- **Scope:** Architecture — agent persona creation
- **Related Docs:** [`plan.md §Phase 9 Workstream E`](plan.md), [`tasks.md T9-05`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files)

### Context

Phase 9 Workstream E requires an agent persona (`agent_personas/quick-commit-agent.yaml`) that
parent skills (e.g., `task-commit`, `task-run`) can delegate commit-and-push operations to
without carrying the full `quick-commit` SKILL.md into their own context.

The three-criterion framework from DEC-017 was applied:

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts a branch, staged file list, and change summary; returns commit SHA, pushed branch, and push outcome. Parent needs only the structured result to continue. |
| Context size savings | ✅ Pass — keeps `quick-commit` logic outside parent skills; particularly valuable for `task-run` which already carries `tasks.md` content. |
| Idempotency | ✅ Pass — if push fails, the agent reports the failure without partial state; parent can retry or abort cleanly. |

**Verdict: Go.**

### Decision

Create `agent_personas/quick-commit-agent.yaml` as a Go-verdict headless persona. The persona:

- Accepts: `branch` (string), `staged_files` (list), `change_summary` (string).
- Runs: conventional commit message generation → `git commit` → `git push`.
- Returns structured result: `{ "commit_sha": "…", "pushed_branch": "…", "push_outcome": "success|failed", "error": "…|null" }`.
- Activates `persona-creator` skill before authoring (per DEC-008 and `constitution.md §7.6`).

The main-branch advisory warning from DEC-021 applies within the agent persona as well:
if `branch` is `main` or `master`, the agent must surface the warning and require explicit
confirmation in the `change_summary` payload before proceeding.

### Alternatives Considered

- **Inline logic in each parent skill** — Rejected; duplicates commit-message generation
  and push-error-handling logic across `task-commit`, `task-run`, and any future task
  pipeline skill.

### Consequences

- `agent_personas/quick-commit-agent.yaml` is created in T9-05.
- A `quick-commit/references/subagent-guide.md` file documents how parent skills invoke the
  agent and handle the structured result.
- `ci-validate.sh` must pass after the persona is created (T9-08 adds `quick-commit` to the
  eval validation pass).

---

## DEC-023: `go-qa-runner` agent persona — headless Go QA delegate

- **Date:** Phase 10
- **Status:** Accepted
- **Scope:** Architecture — agent persona creation
- **Related Docs:** [`plan.md §Phase 10 Workstream E`](plan.md), [`tasks.md T10-10`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills)

### Context

Phase 10 Workstream E requires an agent persona (`agent_personas/go-qa-runner.yaml`) that the
`go-qa` skill can delegate QA execution to without carrying full check-runner logic in the
parent skill context. The agent wraps `go-qa/scripts/run_checks.sh` and returns a structured
QA report.

The three-criterion framework from DEC-017 was applied:

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `module_root` and `scope`; returns `test_results`, `lint_findings`, `coverage`, `recommendations`, and `blocking_issues`. Parent needs only the structured result to decide next steps. |
| Context size savings | ✅ Pass — keeps check-runner logic and output parsing outside parent skills; reduces context pressure when `go-qa` SKILL.md is already loaded alongside project files. |
| Idempotency | ✅ Pass — `run_checks.sh` is read-only; if it exits non-zero the agent reports the failure without partial state; caller can retry or abort cleanly. |

**Verdict: Go.**

### Decision

Create `agent_personas/go-qa-runner.yaml` as a Go-verdict headless persona. The persona:

- Accepts: `module_root` (string), `scope` (string — `unit | lint | all`).
- Runs: `bash go-qa/scripts/run_checks.sh --project-dir <module_root> --scope <scope>`.
- Returns structured result:
  ```json
  {
    "test_results": "…",
    "lint_findings": "…",
    "coverage": "…",
    "recommendations": ["…"],
    "blocking_issues": "…"
  }
  ```
- Constrains against all destructive operations: no `go mod tidy --force`, no file deletion,
  no `git` commands of any kind.

### Alternatives Considered

- **Inline logic in `go-qa` SKILL.md** — Rejected; embedding check-runner parsing in the skill
  inflates the SKILL.md body and violates the 500-line limit (DEC-013). Agent delegation keeps
  each file focused.

### Consequences

- `agent_personas/go-qa-runner.yaml` is created in T10-10.
- The agent can be invoked via `spawn_subagent` from `go-qa` skill to run checks concurrently
  with other work.
- `scripts/validate_agent.py` must exit 0 after the persona is created.

---

## DEC-024: `rust-qa-runner` agent persona — headless Rust QA delegate

- **Date:** Phase 11
- **Status:** Accepted
- **Scope:** Architecture — agent persona creation
- **Related Docs:** [`plan.md §Phase 11 Workstream E`](plan.md), [`tasks.md T11-12`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills)

### Context

Phase 11 Workstream E requires an agent persona (`agent_personas/rust-qa-runner.yaml`) that the
`rust-qa` skill can delegate QA execution to without carrying full check-runner logic in the
parent skill context. The agent wraps `rust-qa/scripts/run_checks.sh` and returns a structured
QA report. This mirrors the pattern established in DEC-023 for the Go QA runner.

The three-criterion framework from DEC-017 was applied:

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `workspace_root` and `scope`; returns `test_results`, `clippy_findings`, `format_issues`, `coverage`, `unsafe_usage`, and `blocking_issues`. Parent needs only the structured result to decide next steps. |
| Context size savings | ✅ Pass — keeps check-runner logic and output parsing outside parent skills; reduces context pressure when `rust-qa` SKILL.md is already loaded alongside project files. |
| Idempotency | ✅ Pass — `run_checks.sh` is read-only (no `cargo clean`, no file writes); if it exits non-zero the agent reports the failure without partial state; caller can retry or abort cleanly. |

**Verdict: Go.**

### Decision

Create `agent_personas/rust-qa-runner.yaml` as a Rust-verdict headless persona. The persona:

- Accepts: `workspace_root` (string), `scope` (string — `unit | clippy | all`).
- Runs: `bash rust-qa/scripts/run_checks.sh --workspace <workspace_root> --scope <scope>`.
- Returns structured result:
  ```json
  {
    "test_results": "...",
    "clippy_findings": "...",
    "format_issues": "...",
    "coverage": "...",
    "unsafe_usage": "...",
    "blocking_issues": "..."
  }
  ```
- Constrains against all destructive operations: no `cargo clean --release`, no file deletion,
  no `git` commands of any kind.

### Alternatives Considered

- **Inline logic in `rust-qa` SKILL.md** — Rejected; embedding check-runner parsing in the skill
  inflates the SKILL.md body and violates the 500-line limit (DEC-013). Agent delegation keeps
  each file focused.

### Consequences

- `agent_personas/rust-qa-runner.yaml` is created in T11-12.
- The agent can be invoked via `spawn_subagent` from `rust-qa` skill to run checks concurrently
  with other work.
- `scripts/validate_agent.py` must exit 0 after the persona is created.

---

## DEC-025: `python-qa-runner` agent persona — headless Python QA delegate

- **Date:** Phase 12
- **Status:** Accepted
- **Scope:** Architecture — agent persona creation
- **Related Docs:** [`plan.md §Phase 12 Workstream E`](plan.md), [`tasks.md T12-12`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-023`](#dec-023-go-qa-runner-agent-persona-headless-go-qa-delegate)

### Context

Phase 12 Workstream E requires an agent persona (`agent_personas/python-qa-runner.yaml`) that the
`python-qa` skill can delegate QA execution to without carrying full check-runner logic in the
parent skill context. The agent wraps `python-qa/scripts/run_checks.sh` and returns a structured
QA report. This mirrors the pattern established in DEC-023 for the Go QA runner and DEC-024 for
the Rust QA runner.

The three-criterion framework from DEC-017 was applied:

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `project_root` and `scope`; returns `test_results`, `ruff_findings`, `type_errors`, `format_issues`, `coverage`, and `blocking_issues`. Parent needs only the structured result to decide next steps. |
| Context size savings | ✅ Pass — keeps check-runner logic and output parsing outside parent skills; reduces context pressure when `python-qa` SKILL.md is already loaded alongside project files. |
| Idempotency | ✅ Pass — `run_checks.sh` is read-only (no venv modification, no file writes); if it exits non-zero the agent reports the failure without partial state; caller can retry or abort cleanly. |

**Verdict: Go.**

### Decision

Create `agent_personas/python-qa-runner.yaml` as a Python-verdict headless persona. The persona:

- Accepts: `project_root` (string), `scope` (string — `unit | lint | types | all`).
- Runs: `bash python-qa/scripts/run_checks.sh --project-dir <project_root> --scope <scope>`.
- Returns structured result:
  ```json
  {
    "test_results": "...",
    "ruff_findings": "...",
    "type_errors": "...",
    "format_issues": "...",
    "coverage": "...",
    "blocking_issues": "..."
  }
  ```
- Constrains against all destructive operations: no venv activation/destruction, no file
  deletion, no pip commands of any kind, no `git` commands of any kind.

### Alternatives Considered

- **Inline logic in `python-qa` SKILL.md** — Rejected; embedding check-runner parsing in the
  skill inflates the SKILL.md body and violates the 500-line limit (DEC-013). Agent delegation
  keeps each file focused.

### Consequences

- `agent_personas/python-qa-runner.yaml` is created in T12-12.
- The agent can be invoked via `spawn_subagent` from `python-qa` skill to run checks
  concurrently with other work.
- `scripts/validate_agent.py` must exit 0 after the persona is created.
 
 ---
 
## DEC-026: Persona Architecture Decision — Two Focused Git/GH Personas

- **Date:** Phase 13
- **Status:** Accepted
- **Scope:** Architecture — agent persona creation and boundaries
- **Related Docs:** [`plan.md §Phase 13 Workstream E`](plan.md), [`tasks.md T13-10`](tasks.md), [`tasks.md T13-11`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files)

### Context

Phase 13 Workstream E requires the creation of automated runner personas to support Git and GitHub workflows. During design, we must choose whether to build a single monolithic agent that handles both local Git and GitHub remote commands, or to split them into focused specialist sub-agents.

A three-criterion framework was applied:

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — Separating local git and remote GitHub commands ensures clear division of responsibilities. Local runner accepts `repository_path` and `scope` and runs only local scripts. GitHub runner accepts `repository` and `scope` and relies entirely on GitHub API / `gh` CLI. |
| Context size savings | ✅ Pass — By splitting, each agent only carries the specific rules and instructions for its respective domain, saving tokens and keeping focus narrow. |
| Idempotency & Safety | ✅ Pass — Local Git operations are kept separate from API-writing remote actions. Hard boundaries prevent unintended state changes on remote servers when local validation is all that is requested. |

**Verdict: Go (with two focused personas).**

### Decision

Create two dedicated agent personas with a hard boundary:

1. **`git-workflows-runner`** (created in T13-10) — Headless agent scoped exclusively to local Git operations (no `gh` dependency). Invokes local scripts from `git-workflows/scripts/`.
2. **`gh-workflows-runner`** (created in T13-11) — Headless agent scoped exclusively to GitHub remote operations (no raw local `git` dependency). Delegates all operations to the `github-cli` skill.

**Boundary Rule:**
- `git-workflows-runner` must never invoke `gh` commands or use GitHub CLI features.
- `gh-workflows-runner` must never invoke raw `git` commands.
- If a task requires both layers, the orchestrator invokes the two personas in sequence.

### Alternatives Considered

- **Monolithic Git/GitHub runner** — Rejected. A single agent would violate the single-responsibility principle, increase the risk of accidental remote pushes, and require complex system prompts to prevent boundary violations.

### Consequences

- `agent_personas/git-workflows-runner.yaml` is created in T13-10.
- `agent_personas/gh-workflows-runner.yaml` is created in T13-11.
- Both agents are validated with `scripts/validate_agent.py` to ensure they meet the structural standards.

---

## DEC-027: `quick-commit` delegation strategy — when to spawn `quick-commit-agent`

- **Date:** Phase 13
- **Status:** Superseded (Phase 33, DEC-P33-05 — `quick-commit` skill and `quick-commit-agent.md` retired; subagent-free skills per DEC-P31-01)
- **Scope:** Architecture — skill-to-agent delegation
- **Related Docs:** [`tasks.md T13-11`](tasks.md), [`DEC-022`](#dec-022-quick-commit-agent-persona-headless-commit-delegate), [`quick-commit/SKILL.md`](../skills/quick-commit/SKILL.md)

### Context

`quick-commit/SKILL.md` handles ad-hoc commits directly in the main agent context. With the introduction of `agent_personas/quick-commit-agent.yaml` in DEC-022, a question arises: when should the `quick-commit` skill delegate to the headless agent subagent vs. running commit steps inline?

The three-criterion framework from DEC-017 was applied:

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — Delegating to `quick-commit-agent` isolates commit side-effects (staging, committing, pushing) from the parent context. If the agent errors, the parent context is unaffected. |
| Context size savings | ✅ Pass — Offloading the commit loop to a subagent frees the parent context from tracking intermediate git output when the user only needs the final commit SHA and push result. |
| Idempotency | ✅ Pass — The agent performs a single atomic commit + push and returns a structured result. Re-running is safe as long as the working tree state is the same. |

**Verdict: Delegate to `quick-commit-agent` for non-interactive, single-shot commit-and-push operations.**

### Decision

The `quick-commit` skill MUST delegate to `agent_personas/quick-commit-agent.yaml` via `spawn_subagent` when **all** of the following conditions are met:

1. The user invokes `/quick-commit` explicitly (or an equivalent trigger phrase).
2. The working tree has changes that are clearly unambiguous — no unexpected artefacts or secrets flagged.
3. The push target is a non-protected branch (or the user has already confirmed the protected-branch advisory).

When any condition is not met (ambiguous changes, secrets detected, protected-branch advisory pending), the skill runs inline to preserve interactive confirmation capability.

### Alternatives Considered

- **Always delegate** — Rejected. Delegation removes the ability to surface interactive confirmations (e.g., protected-branch advisory, flagged artefacts) before staging.
- **Never delegate** — Rejected. Inline execution inflates the parent context with git output when the user only needs the commit result.

### Consequences

- `quick-commit` skill uses `spawn_subagent` with `agent_personas/quick-commit-agent.yaml` for clean, single-shot commit-and-push operations.
- Interactive confirmation steps (protected-branch advisory, artefact flagging) remain inline in the skill.
- `scripts/validate_agent.py` must continue to exit 0 for `agent_personas/quick-commit-agent.yaml`.

---

## DEC-028: `task-run` persona reuse evaluation — orchestrator vs. delegate strategy

- **Date:** Phase 14
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `task-run` pipeline
- **Related Docs:** [`plan.md §Phase 14 Workstream D`](plan.md), [`tasks.md T14-08`](tasks.md), [`tasks.md T14-09`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills)

### Context

Phase 14 Workstream D requires evaluating whether existing agent personas can be reused
in the `task-run` pipeline (specifically in Phase 2 Verify and Phase 3 Commit), and whether
a new `task-run-orchestrator` persona would add meaningful value.

Candidate personas to evaluate:
- `agent_personas/git-workflows-runner.yaml` — local Git operations (setup hooks, validate commit, clean branches)
- `agent_personas/gh-workflows-runner.yaml` — GitHub remote operations (PR creation, CI status, review)
- `agent_personas/quick-commit-agent.yaml` — headless commit + push delegate
- `agent_personas/go-qa-runner.yaml`, `agent_personas/rust-qa-runner.yaml`, `agent_personas/python-qa-runner.yaml` — language-specific QA runners

The three-criterion framework from DEC-017 was applied to each candidate and to the proposed
`task-run-orchestrator` persona:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

### Evaluation

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `task-run` — scoped exclusively to local git checks (commit-lint, branch-audit, pre-merge); explicitly forbidden from writing, committing, or pushing. Cannot fulfil Phase 3 Commit responsibilities. |
| Context size savings | ❌ Not applicable — Phase 2 Verify requires language-aware QA execution, not git-linting. No meaningful context savings for the `task-run` pipeline. |
| Idempotency | ✅ Pass — read-only operations are inherently idempotent. |

**Verdict for Phase 2 / Phase 3 reuse: No-go.** `git-workflows-runner` is not suited to either phase of `task-run`. Its read-only git-check scope does not overlap with what `task-run` needs.

---

#### `agent_personas/gh-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `task-run` — scoped exclusively to GitHub remote read queries (PR list, CI status, issue audit, release check); explicitly forbidden from creating PRs, pushing code, or writing anything. Cannot fulfil Phase 3 PR-creation responsibilities. |
| Context size savings | ❌ Not applicable — `task-run` Phase 3 requires PR creation, not repository health reporting. The output schema (`open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`) has no role in the `task-run` commit pipeline. |
| Idempotency | ✅ Pass — read-only queries are inherently idempotent. |

**Verdict for Phase 2 / Phase 3 reuse: No-go.** `gh-workflows-runner` is read-only and cannot create PRs or push commits. It has no role in the `task-run` pipeline.

---

#### `agent_personas/quick-commit-agent.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `branch`, `staged_files`, and `change_summary`; performs commit + push as a self-contained operation; returns `commit_sha`, `pushed_branch`, `push_outcome`, and `error`. The parent skill needs only the structured result to proceed to PR creation. Commit side-effects are isolated from parent context. |
| Context size savings | ✅ Pass — offloading commit-and-push logic (including git command output, SHA capture, and error handling) keeps the parent skill free from intermediate git noise. Particularly valuable when `task-run` SKILL.md, `tasks.md`, and project files are all loaded concurrently. |
| Idempotency | ✅ Pass — performing a git commit is atomic; if push fails with non-fast-forward the agent surfaces the error without partial state, and the parent can abort cleanly. The protected-branch guard (`confirmed_main_push`) ensures the Phase 0 feature-branch invariant is respected. |

**Verdict: Go.** `quick-commit-agent` is directly reusable for Phase 3 Commit — specifically the commit + push step (before PR creation). The `task-run` SKILL.md SHOULD delegate the commit-and-push sub-step to `agent_personas/quick-commit-agent.yaml` via `spawn_subagent` when the working tree is clean and the push target is a non-protected branch (following the delegation rules already established in DEC-027). PR creation via `create_pull_request` (or `gh pr create`) must remain inline because it is not within the agent's scope.

---

#### `agent_personas/go-qa-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `module_root` and `scope`; runs `run_checks.sh` in isolation; returns structured `test_results`, `lint_findings`, `coverage`, `recommendations`, and `blocking_issues`. Parent skill needs only the report to decide whether Phase 2 passes. |
| Context size savings | ✅ Pass — Go test output can be verbose (many package lines, coverage lines); keeping it in a subagent prevents it from flooding the parent context when project files and SKILL.md are already loaded. |
| Idempotency | ✅ Pass — `run_checks.sh` is read-only for Go modules (`go vet`, `go test`, `golangci-lint`); retrying is safe. |

**Verdict: Go.** `go-qa-runner` is directly reusable for Phase 2 Verify when the project under test is a Go module. The `task-run` SKILL.md tip to spawn parallel subagents for independent test suites aligns perfectly with this agent.

---

#### `agent_personas/rust-qa-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `workspace_root` and `scope`; runs `run_checks.sh` in isolation; returns structured `test_results`, `clippy_findings`, `format_issues`, `coverage`, `unsafe_usage`, and `blocking_issues`. Parent skill needs only the report. |
| Context size savings | ✅ Pass — Cargo output is verbose (compilation units, test output per crate); subagent isolation prevents context inflation. |
| Idempotency | ✅ Pass — read-only (`cargo test`, `cargo clippy`, `cargo fmt --check`); no `cargo clean` or file writes; retrying is safe. |

**Verdict: Go.** `rust-qa-runner` is directly reusable for Phase 2 Verify when the project under test is a Rust workspace. Parallel subagent invocation alongside `go-qa-runner` or `python-qa-runner` is supported by the existing agent contracts.

---

#### `agent_personas/python-qa-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `project_root` and `scope`; runs `run_checks.sh` in isolation; returns structured `test_results`, `ruff_findings`, `type_errors`, `format_issues`, `coverage`, and `blocking_issues`. Parent skill needs only the report. |
| Context size savings | ✅ Pass — pytest output and mypy type-check output can be extensive; subagent isolation prevents context inflation when `task-run` SKILL.md and project files are loaded. |
| Idempotency | ✅ Pass — read-only (no venv modification, no pip installs, no file writes); retrying is safe. |

**Verdict: Go.** `python-qa-runner` is directly reusable for Phase 2 Verify when the project under test is a Python project. Parallel invocation alongside other QA runners is supported.

---

#### Proposed `agent_personas/task-run-orchestrator.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — the `task-run` pipeline requires an interactive **Confirmation Pause** between Phase 2 and Phase 3 where the user must explicitly approve the commit. A headless subagent persona cannot surface this confirmation to the user; it must run to completion without interruption. Wrapping the whole pipeline in an orchestrator persona eliminates the user's veto point and violates the fundamental safety contract of `task-run`. |
| Context size savings | ❌ Fail — the orchestrator would need to receive the full task definition, file change list, verification results, and commit message as inputs, then relay all of those back as outputs. There is no meaningful context reduction compared to running inline. |
| Idempotency | ❌ Fail — the pipeline includes `git commit` and `git push`, which are not safely repeatable without coordination; the orchestrator persona would have no mechanism to detect whether a prior run partially succeeded. |

**Verdict: No-go.** A `task-run-orchestrator` persona is not warranted. The `task-run` pipeline is not self-contained (requires user confirmation mid-run), does not benefit from context isolation (the parent needs all intermediate results to present the Confirmation Pause summary), and is not safely idempotent end-to-end. This is a textbook case where the DEC-017 rule "when in doubt, execute inline — subagents are an optimisation, not the default" applies.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/quick-commit-agent.yaml`** — ✅ **Reuse in Phase 3 Commit.** The `task-run` skill SHOULD delegate the commit-and-push sub-step to this agent via `spawn_subagent` (following DEC-027 delegation conditions: non-interactive, clean working tree, non-protected branch). PR creation remains inline.

2. **`agent_personas/go-qa-runner.yaml`** — ✅ **Reuse in Phase 2 Verify** for Go projects. The `task-run` skill SHOULD spawn this agent to run `go test ./...` and `go vet ./...` concurrently when the project toolchain is Go.

3. **`agent_personas/rust-qa-runner.yaml`** — ✅ **Reuse in Phase 2 Verify** for Rust projects. Parallel spawning alongside `go-qa-runner` or `python-qa-runner` is supported.

4. **`agent_personas/python-qa-runner.yaml`** — ✅ **Reuse in Phase 2 Verify** for Python projects. Parallel spawning alongside other QA runners is supported.

5. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse.** Read-only git-check scope does not overlap with any `task-run` phase responsibility.

6. **`agent_personas/gh-workflows-runner.yaml`** — ❌ **No reuse.** Read-only GitHub query scope; cannot create PRs or push commits.

**New persona verdict:** ❌ **No-go for `agent_personas/task-run-orchestrator.yaml`.** The pipeline's mandatory Confirmation Pause makes end-to-end orchestration via a headless persona incompatible with the safety contract. Task T14-09 is **marked N/A**.

### Alternatives Considered

- **Reuse `git-workflows-runner` for Phase 3 pre-commit validation** — Rejected. The agent's `pre-merge` scope is useful for lint and hook-check but it cannot perform the commit itself. Adding a pre-commit lint pass via this agent would add overhead without meaningful value given that `quick-commit-agent` already validates the commit subject via `validate_commit.py`.
- **Reuse `gh-workflows-runner` for post-push PR status check** — Rejected. Checking PR CI status after push is outside the scope of `task-run`'s Confirmation Pause summary. The PR URL returned by `create_pull_request` is sufficient.
- **New `task-run-orchestrator` persona** — Rejected (see full evaluation above). The Confirmation Pause makes end-to-end orchestration via a headless subagent incompatible with the safety contract of `task-run`.

### Consequences

- T14-09 (`agent_personas/task-run-orchestrator.yaml`) is **N/A** — no new orchestrator persona will be created.
- `task-run/SKILL.md` guidance on Phase 2 Verify SHOULD reference `agent_personas/go-qa-runner.yaml`, `agent_personas/rust-qa-runner.yaml`, and `agent_personas/python-qa-runner.yaml` as the preferred parallel subagent delegates for language-specific QA suites.
- `task-run/SKILL.md` guidance on Phase 3 Commit SHOULD reference `agent_personas/quick-commit-agent.yaml` for the commit-and-push step, following the delegation conditions from DEC-027.
- No new agent persona files are created as part of this decision.

## DEC-029: `task-merge` persona reuse evaluation — reviewer vs. delegate strategy

- **Date:** Phase 15
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `task-merge` pipeline
- **Related Docs:** [`plan.md §Phase 15 Workstream D`](plan.md), [`tasks.md T15-09`](tasks.md), [`tasks.md T15-10`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-028`](#dec-028-task-run-persona-reuse-evaluation--orchestrator-vs-delegate-strategy)

### Context

Phase 15 Workstream D requires evaluating whether existing agent personas can be reused
in the `task-merge` pipeline (specifically in the Phase 2 review or Phase 3 merge execution
phases), and whether a new `task-merge-reviewer` persona would add meaningful value.

Candidate personas to evaluate (as specified in T15-09):

- `agent_personas/git-workflows-runner.yaml` — local Git operations (commit-lint, branch-audit, pre-merge checks)
- `agent_personas/gh-workflows-runner.yaml` — GitHub remote operations (PR list, CI status, issue audit, release check)

The three-criterion framework from DEC-017 was applied to each candidate and to the proposed
`task-merge-reviewer` persona:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

### Evaluation

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `task-merge` — scoped exclusively to local git checks (commit-lint, branch-audit, pre-merge lint). Explicitly forbidden from writing, committing, pushing, or merging. Cannot fulfil Phase 2 diff-review or Phase 3 rebase/merge responsibilities. |
| Context size savings | ❌ Not applicable — Phase 2 requires five-dimension code review of the PR diff (Correctness, Tests, Naming & Style, Security, Architecture). The agent's `commit_lint_results`, `branch_hygiene`, and `pre_merge_checklist` output fields have no role in that analysis. No meaningful context savings. |
| Idempotency | ✅ Pass — read-only operations are inherently idempotent. |

**Verdict for Phase 2 / Phase 3 reuse: No-go.** `git-workflows-runner` is a pre-merge lint tool. Its read-only git-check scope (commit message validation, stale branch detection) does not overlap with any `task-merge` phase responsibility. The merge execution it explicitly forbids is exactly what Phase 3 requires.

---

#### `agent_personas/gh-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `task-merge` — scoped exclusively to GitHub remote read queries (PR list, CI status, issue audit, release readiness). Explicitly forbidden from merging, closing PRs, writing files, pushing code, or editing anything. Cannot fulfil Phase 3 merge or cleanup responsibilities. |
| Context size savings | ❌ Not applicable — `task-merge` Phase 2 requires a detailed code review of the PR diff, not a repository health dashboard. The agent's output schema (`open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`) is repository-health oriented and has no role in the per-PR review or merge workflow. |
| Idempotency | ✅ Pass — read-only queries are inherently idempotent. |

**Verdict for Phase 2 / Phase 3 reuse: No-go.** `gh-workflows-runner` is a repository health reporter. It cannot review diff content, perform rebases, execute merges, or confirm PR state post-merge in the structured way the `task-merge` pipeline requires. Its read-only constraint makes it incompatible with every write step in Phase 3.

---

#### Proposed `agent_personas/task-merge-reviewer.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — the `task-merge` pipeline requires an interactive **user confirmation step** between Phase 2 (review) and Phase 3 (merge) where the user must explicitly approve before any merge is executed. A headless subagent persona cannot surface this confirmation gate to the user; it must run to completion without interruption. Wrapping either phase in a reviewer persona eliminates or bypasses the user's veto point, violating the fundamental safety contract of `task-merge`. |
| Context size savings | ❌ Fail — the reviewer would need to receive the full diff, the five-dimension evaluation rubric, and all file contents under review as inputs, then relay a full structured verdict (`review_dimensions`, `verdict`, `blocking_issues`, `next_step`) back to the parent. There is no meaningful context reduction; the parent must re-read these same inputs to present the Confirmation summary and decide whether to proceed. |
| Idempotency | ❌ Fail — Phase 3 includes `git rebase`, `git merge`, and branch deletion operations that are not safely repeatable without coordination. A reviewer persona has no mechanism to detect whether a prior run partially succeeded (e.g., rebase applied, merge not yet pushed). |

**Verdict: No-go.** A `task-merge-reviewer` persona is not warranted. The pipeline's mandatory user confirmation gate makes end-to-end delegation via a headless persona incompatible with the safety contract. The five-dimension review produces a verdict the parent context must immediately present to the user — there is no round-trip savings from subagent delegation. This is a direct parallel to the DEC-028 no-go verdict for `task-run-orchestrator`: both pipelines require interactive mid-run confirmation that a headless persona cannot support.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse.** Read-only commit-lint and branch-audit scope does not overlap with any `task-merge` phase responsibility. Phase 2 requires diff analysis; Phase 3 requires rebase/merge execution. Neither is within this agent's scope.

2. **`agent_personas/gh-workflows-runner.yaml`** — ❌ **No reuse.** Read-only GitHub query scope (PR list, CI status, issue audit, release check). Cannot review diff content, execute merges, or perform post-merge cleanup. Incompatible with every write step in Phase 3.

**New persona verdict:** ❌ **No-go for `agent_personas/task-merge-reviewer.yaml`.** The pipeline's mandatory user confirmation gate between Phase 2 and Phase 3 makes delegation via a headless persona incompatible with the safety contract of `task-merge`. Task T15-10 is **marked N/A**.

### Alternatives Considered

- **Reuse `git-workflows-runner` for pre-merge lint in Phase 2** — Rejected. Running commit-lint on the target branch tip adds overhead without meaningful value in the context of a full five-dimension code review. The review rubric already covers naming and style; a separate commit-message lint pass via this agent is redundant.
- **Reuse `gh-workflows-runner` for post-merge PR status confirmation** — Rejected. While the agent can query `gh pr view` for PR state, this is a single inline command that does not warrant the overhead of subagent delegation. The merge step itself already returns the PR status as a side-effect of `gh pr merge`.
- **New `task-merge-reviewer` persona** — Rejected (see full evaluation above). The user confirmation gate makes end-to-end delegation incompatible with the safety contract.

### Consequences

- T15-10 (`agent_personas/task-merge-reviewer.yaml`) is **N/A** — no new reviewer persona will be created.
- `task-merge/SKILL.md` does not need updating for persona delegation; the existing inline review and merge steps are correct.
- No new agent persona files are created as part of this decision.


---

## DEC-030: `task-commit` persona reuse evaluation — commit delegate strategy

- **Date:** Phase 16
- **Status:** Superseded (Phase 33, DEC-P33-05 — `task-commit` skill and `quick-commit-agent.md` retired; subagent-free skills per DEC-P31-01)
- **Scope:** Architecture — agent persona evaluation for `task-commit` pipeline
- **Related Docs:** [`plan.md §Phase 16 Workstream D`](plan.md), [`tasks.md T16-10`](tasks.md), [`tasks.md T16-12`](tasks.md), [`tasks.md T16-16`](tasks.md), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-026`](#dec-026-persona-architecture-decision--two-focused-gitgh-personas), [`DEC-028`](#dec-028-task-run-persona-reuse-evaluation--orchestrator-vs-delegate-strategy), [`DEC-029`](#dec-029-task-merge-persona-reuse-evaluation--reviewer-vs-delegate-strategy)

### Context

Phase 16 Workstream D requires evaluating whether existing agent personas can be reused in
the `task-commit` pipeline (specifically in the commit + push steps or PR creation step), or
whether a new `task-commit`-specific persona is warranted.

Candidate personas to evaluate (as specified in T16-12):

- `agent_personas/quick-commit-agent.yaml` — headless commit + push delegate
- `agent_personas/git-workflows-runner.yaml` — local Git hygiene

The three-criterion framework from DEC-017 is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

### Pipeline structure relevant to evaluation

`task-commit` is a **nine-step linear pipeline** ending in an interactive confirmation (Step 5:
show commit message before committing) followed by writes (Steps 6–9: commit, push, PR, report).
Unlike `task-run` and `task-merge`, there is no hard multi-phase confirmation gate blocking
execution mid-stream. The Step 5 message-preview is a single-shot check that can be completed
before any subagent is spawned. This makes partial delegation of Steps 6–7 (commit + push) to a
headless persona structurally compatible with the pipeline, provided the commit message has
already been approved and staging is complete.

### Evaluation

#### `agent_personas/quick-commit-agent.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — accepts `branch`, `staged_files`, and `change_summary`; performs commit + push as a self-contained operation; returns `commit_sha`, `pushed_branch`, `push_outcome`, and `error`. The `task-commit` skill needs only the structured result to proceed to Step 8 (PR creation). Commit side-effects are isolated from the parent context: all git command output, SHA capture, and error handling remain inside the subagent. |
| Context size savings | ✅ Pass — offloading the commit-and-push sub-steps keeps the parent skill context free from intermediate `git commit` and `git push` output. This is particularly valuable when `task-commit/SKILL.md`, `tasks.md`, and modified project files are all loaded in the same context window. The `quick-commit-agent` already encapsulates the `validate_commit.py` subject validation loop, eliminating that complexity from the parent. |
| Idempotency | ✅ Pass — the agent performs an atomic git commit; if push fails with non-fast-forward the agent surfaces the error without partial state, and the parent can abort cleanly. The protected-branch guard (`confirmed_main_push`) respects the Phase 0 feature-branch invariant that `task-commit` establishes. Re-running after a push failure is safe: the commit exists locally and push can be retried. |

**Verdict: Go.** `quick-commit-agent` is directly reusable for Steps 6–7 of `task-commit`
(commit + push). The skill SHOULD delegate these two steps to `agent_personas/quick-commit-agent.yaml`
via `spawn_subagent` when: (a) the commit message has been approved in Step 5, (b) staging is
complete from Step 4, and (c) the push target is a feature branch (non-protected). Step 5
(message preview) must remain inline. Step 8 (PR creation via `create_pull_request`) must remain
inline because PR creation is outside the agent's scope.

---

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `task-commit` — scoped exclusively to local git checks (commit-lint, branch-audit, pre-merge lint). Explicitly forbidden from writing, committing, pushing, or creating PRs. Cannot fulfil Steps 6, 7, or 8 of the `task-commit` pipeline. |
| Context size savings | ❌ Not applicable — adding a pre-commit lint pass via this agent before Step 6 would add a round-trip subagent invocation for functionality already covered inline: `quick-commit-agent` validates the commit subject via `validate_commit.py`, making a separate `commit-lint` scope pass redundant. No meaningful context savings. |
| Idempotency | ✅ Pass — read-only operations are inherently idempotent. |

**Verdict: No-go.** `git-workflows-runner` cannot commit, push, or create PRs. Its read-only
git-check scope does not overlap with any step in the `task-commit` pipeline. Using it as a
pre-commit lint delegate adds overhead without value given that `quick-commit-agent` already
validates the commit subject. This is the same conclusion reached in DEC-028 and DEC-029 for the
same agent.

---

#### Proposed `agent_personas/task-commit-agent.yaml`

A new persona would need to accept a task ID and branch name as inputs and execute the full
nine-step workflow including staging, committing, pushing, and PR creation.

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — the nine-step pipeline includes Step 2 (confirm `task-verify` passed), Step 5 (show commit message and await approval), and Step 8 (PR creation), all of which require either user input or tool calls that must return to the parent context. Wrapping the full workflow in a headless persona eliminates these user-facing touch points, violating the interactive safety contract of the skill. |
| Context size savings | ❌ Fail — the persona would need to receive the full task definition, the staged file list, the diff summary, and the approved commit message as inputs, then relay all results (`commit_sha`, `pushed_branch`, `pr_url`, `pr_number`) back. There is no meaningful context reduction over running Steps 6–7 inline (or delegating only those steps to `quick-commit-agent`). |
| Idempotency | ❌ Fail — the pipeline includes `git commit`, `git push`, and PR creation, none of which is safely repeatable end-to-end without coordination. A full-pipeline persona has no mechanism to detect partial success (e.g., commit applied but push failed; push succeeded but PR already exists). |

**Verdict: No-go.** A `task-commit`-specific full-pipeline persona is not warranted. Partial
delegation of Steps 6–7 to the existing `quick-commit-agent` achieves all available context
savings without sacrificing the interactive touch points (Step 5 message preview, Step 8 PR
creation) that must remain inline. Task T16-16 is **marked N/A**.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/quick-commit-agent.yaml`** — ✅ **Reuse in Steps 6–7 (commit + push).** The
   `task-commit` skill SHOULD delegate the commit-and-push sub-steps to this agent via
   `spawn_subagent` when the commit message is approved (Step 5), staging is complete (Step 4),
   and the push target is a feature branch (following DEC-027 delegation conditions). Step 5
   (message preview) and Step 8 (PR creation) must remain inline.

2. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse.** Read-only commit-lint and
   branch-audit scope does not overlap with any `task-commit` step. Adding a pre-commit lint
   pass is redundant given `quick-commit-agent`'s built-in `validate_commit.py` validation.

**New persona verdict:** ❌ **No-go for `agent_personas/task-commit-agent.yaml`.** A full-pipeline
persona cannot support the interactive Step 5 message preview or Step 8 PR creation that must
remain in the parent context. Task T16-16 is **marked N/A**.

### Alternatives Considered

- **Reuse `git-workflows-runner` for pre-commit lint in Step 5** — Rejected. `quick-commit-agent`
  already validates the commit subject via `validate_commit.py`; a separate lint pass via
  `git-workflows-runner` is redundant and adds a subagent round-trip with no context savings.
- **Reuse `gh-workflows-runner` for Step 8 PR creation** — Not evaluated; `gh-workflows-runner`
  is explicitly read-only (forbidden from creating PRs). Using the inline `create_pull_request`
  tool or `gh pr create` is the correct approach per the existing `task-commit` SKILL.md.
- **New `task-commit-agent` persona covering the full nine-step pipeline** — Rejected (see full
  evaluation above). Interactive touch points (Step 5, Step 8) are incompatible with a headless
  delegate.

### Consequences

- T16-16 (`agent_personas/task-commit-agent.yaml`) is **N/A** — no new `task-commit`-specific persona
  will be created.
- `task-commit/SKILL.md` guidance on Steps 6–7 MAY reference `agent_personas/quick-commit-agent.yaml`
  as an optional subagent delegate for commit + push, following DEC-027 delegation conditions.
- No new agent persona files are created as part of this decision.

## DEC-031: `task-implement` persona reuse evaluation — implementation assistant strategy

- **Date:** Phase 17
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `task-implement` pipeline
- **Related Docs:** [`plan.md §Phase 17 Workstream D`](plan.md), [`tasks.md T17-10`](tasks.md), [`tasks.md T17-12`](tasks.md), [`tasks.md T17-16`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-028`](#dec-028-task-run-persona-reuse-evaluation--orchestrator-vs-delegate-strategy), [`DEC-029`](#dec-029-task-merge-persona-reuse-evaluation--reviewer-vs-delegate-strategy), [`DEC-030`](#dec-030-task-commit-persona-reuse-evaluation--commit-delegate-strategy)

### Context

Phase 17 Workstream D requires evaluating whether existing agent personas can be reused in the
`task-implement` pipeline, or whether a new `task-implement-assistant` persona is warranted.

Candidate personas to evaluate (as specified in T17-12):

- `agent_personas/sdd-snapshot-agent.yaml` — can it read task state or dependency status?
- `agent_personas/sdd-status-analyzer.yaml` — can it determine whether predecessor tasks are complete?

The three-criterion framework from DEC-017 is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

### Pipeline structure relevant to evaluation

`task-implement` is an interactive **six-step implementation workflow**:
1. Locate and read the task definition from `specs/tasks.md` (or specified tasks file).
2. Check dependencies — verify predecessor tasks are `[x]` complete.
3. Read target files before editing to understand context and existing patterns.
4. Set up an implementation plan and maintain progress via `update_todo_list`.
5. Apply surgical edits (`apply_diff`, `search_and_replace`, `write_file`) and run verification commands.
6. Present completion report and mark the task `[x]` complete in `specs/tasks.md`.

Step 5 requires full access to workspace editing tools and interactive problem solving, while Steps 1–2 require fast, direct lookups in `specs/tasks.md`.

### Evaluation

#### `agent_personas/sdd-snapshot-agent.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `task-implement` — `sdd-snapshot-agent` is a write-only snapshot specialist designed exclusively for freezing SDD artifacts into `specs/phases/phase-XX/`. It does not parse task blocks, extract task goals/steps/verification commands, or check dependency chains. |
| Context size savings | ❌ Not applicable — using a snapshot agent to inspect task state is an architectural mismatch. It provides no context savings for task reading or dependency validation. |
| Idempotency | ❌ Not applicable — snapshot writes have side-effects (`specs/phases/phase-XX/` directory writes) and cannot be used as a read query. |

**Verdict for `task-implement` reuse: No-go.** `sdd-snapshot-agent` is strictly a phase snapshot creator. It has no capability to read task status, evaluate dependencies, or assist implementation.

---

#### `agent_personas/sdd-status-analyzer.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — while `sdd-status-analyzer` is read-only and parses `tasks.md`, its canonical output schema produces aggregate status counts and a task status list (`id`, `title`, `status`, `workstream`). It does NOT parse dependency fields (`Depends on: ...`), extract task Steps, parse file targets, or extract Verification commands. Finding a specific task block and checking whether its named dependencies are `[x]` complete is done faster and with zero subagent overhead using direct `grep` and `read_file` in the parent context. |
| Context size savings | ❌ Fail — spawning a subagent just to read `tasks.md` and return an entire JSON array of all tasks adds extra round-trip latency and token overhead compared to a single targeted `grep` / `read_file` call for the specific task block. |
| Idempotency | ✅ Pass — read-only inspection is inherently idempotent. |

**Verdict for `task-implement` reuse: No-go.** `sdd-status-analyzer` provides whole-file aggregate status summaries, not per-task dependency resolution or step extraction. Spawning it during `task-implement` Step 1 or Step 2 adds latency without providing dependency graph analysis. Step 1 and Step 2 are best performed directly inline using `grep` and `read_file`.

---

#### Proposed `agent_personas/task-implement-assistant.yaml`

A proposed implementation assistant persona would accept a task ID and `tasks.md` path, parse the task block, verify predecessor task checkboxes, and return a structured JSON implementation plan (file list, ordered steps, expected verification commands).

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — the parent `task-implement` agent must perform the actual code edits, maintain the active `update_todo_list`, handle compilation or test errors dynamically, and edit files across the workspace. A subagent that only extracts a plan creates an artificial boundary without isolating side-effects: the parent still needs to read the target source files, understand the context, and execute the edits. Extracting task details is a trivial single `read_file` call for the parent agent. |
| Context size savings | ❌ Fail — the task block in `tasks.md` is typically 15–40 lines. Spawning a subagent to read those 15–40 lines and return a JSON structured plan consumes more tokens in subagent prompt overhead and schema round-trip than simply reading the lines directly into the parent context. |
| Idempotency | ✅ Pass — read-only extraction and plan generation is idempotent. |

**Verdict: No-go.** A `task-implement-assistant` persona is not warranted. In accordance with DEC-017 ("subagents are an optimisation, not the default; when in doubt, execute inline"), extracting task information and checking dependencies is a lightweight read operation that is optimal inline. Furthermore, the core editing work in Step 5 cannot be offloaded to a headless read-only assistant.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/sdd-snapshot-agent.yaml`** — ❌ **No reuse.** Scoped exclusively to phase snapshot directory creation; cannot read task state or evaluate dependencies.
2. **`agent_personas/sdd-status-analyzer.yaml`** — ❌ **No reuse.** Produces whole-file aggregate summaries and does not parse `Depends on` dependency fields or task execution blocks.

**New persona verdict:** ❌ **No-go for `agent_personas/task-implement-assistant.yaml`.** A task extraction persona adds latency and subagent overhead without meaningful context savings or isolation benefit. Inline execution of Steps 1–6 via `task-implement` is the optimal, robust architecture.

**Verdict for T17-16:** **No-go.** Task T17-16 is **marked N/A**.

### Alternatives Considered

- **Use `sdd-status-analyzer` to verify all predecessor tasks before starting** — Rejected. `sdd-status-analyzer` returns a flat list of statuses but does not inspect task dependency expressions (`Depends on: T17-10`). Inline parsing via `read_file` is simpler, faster, and more accurate.
- **Create `task-implement-assistant` as a read-only task planner** — Rejected (see full evaluation above). The subagent invocation overhead exceeds the cost of reading the task block directly.
- **Create an implementation executor subagent that performs code edits** — Rejected. Code implementation requires full context of the repository, interactive feedback loops, and error recovery, which belongs in the main agent thread with user visibility.

### Consequences

- Task T17-16 (`agent_personas/task-implement-assistant.yaml`) is **N/A** — no new `task-implement`-specific persona will be created.
- `task-implement/SKILL.md` retains inline task lookup, dependency checking, and execution steps without requiring persona delegation.
- No new agent persona files are created as part of this decision.

## DEC-032: `task-verify` persona reuse evaluation — verification coordinator strategy

- **Date:** Phase 18
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `task-verify` pipeline
- **Related Docs:** [`plan.md §Phase 18 Workstream D`](plan.md), [`tasks.md T18-10`](tasks.md), [`tasks.md T18-11`](tasks.md), [`tasks.md T18-15`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-028`](#dec-028-task-run-persona-reuse-evaluation--orchestrator-vs-delegate-strategy), [`DEC-031`](#dec-031-task-implement-persona-reuse-evaluation--implementation-assistant-strategy)

### Context

Phase 18 Workstream D requires evaluating whether existing agent personas can be reused in the
`task-verify` pipeline, or whether a new `task-verify-coordinator` persona is warranted.

Candidate personas to evaluate (as specified in T18-11):

- `agent_personas/go-qa-runner.yaml` — can it be directly delegated to from `task-verify` Phase 4 (Broader Test Suite) for Go projects?
- `agent_personas/rust-qa-runner.yaml` — same assessment for Rust projects
- `agent_personas/python-qa-runner.yaml` — same assessment for Python projects
- `agent_personas/git-workflows-runner.yaml` — can it handle pre-verify branch hygiene checks?

The three-criterion framework from DEC-017 is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

The verdict determines whether T18-15 (author `agent_personas/task-verify-coordinator.yaml`) is executed
or marked N/A.

### Evaluation

#### `agent_personas/go-qa-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — runs `run_checks.sh` in an isolated subagent execution context. Never modifies source files, `go.mod`, or `go.sum`. Test failures and verbose compiler/linter output are contained within the subagent. |
| Context size savings | ✅ Pass — parses verbose `go test`, `go vet`, and `golangci-lint` output and collapses hundreds of lines of test/linter logs into a compact 5-field JSON schema (`test_results`, `lint_findings`, `coverage`, `recommendations`, `blocking_issues`). Saves significant context in the parent coordinator. |
| Idempotency | ✅ Pass — read-only QA execution against a Go module root is fully idempotent. |

**Verdict for `task-verify` Step 4 reuse: Go.** Directly delegatable from `task-verify` Step 4 (Broader Test Suite) when `go.mod` is detected. Supports parallel execution alongside other language runners in polyglot repositories.

---

#### `agent_personas/rust-qa-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — executes `cargo test`, `cargo clippy`, and `cargo fmt` via `run_checks.sh` in subagent isolation without mutating source files or workspace configuration. |
| Context size savings | ✅ Pass — condenses extensive Cargo and Clippy build/test output into a 6-field structured JSON summary (`test_results`, `clippy_findings`, `format_issues`, `coverage`, `unsafe_usage`, `blocking_issues`). |
| Idempotency | ✅ Pass — read-only verification checks against a Rust workspace are fully idempotent. |

**Verdict for `task-verify` Step 4 reuse: Go.** Directly delegatable from `task-verify` Step 4 (Broader Test Suite) when `Cargo.toml` is detected. Supports parallel execution in polyglot projects.

---

#### `agent_personas/python-qa-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — executes `pytest`, `ruff check`, `mypy`, and `ruff format` via `run_checks.sh` in subagent isolation. Forbidden from altering virtual environments, package installations, or source code. |
| Context size savings | ✅ Pass — condenses multi-tool test, lint, and type-check logs into a 6-field JSON summary (`test_results`, `ruff_findings`, `type_errors`, `format_issues`, `coverage`, `blocking_issues`). |
| Idempotency | ✅ Pass — read-only execution of test suites and linters is fully idempotent. |

**Verdict for `task-verify` Step 4 reuse: Go.** Directly delegatable from `task-verify` Step 4 (Broader Test Suite) when Python project indicators (`pyproject.toml`, `setup.py`, `requirements.txt`) are detected. Supports parallel execution.

---

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — `git-workflows-runner` is scoped specifically to commit message linting (`validate_commit.sh`) and branch cleanup audits (`clean_branches.sh`). In `task-verify`, the focus is verifying task changes, expected files, and test suites *before* committing. Pre-commit branch hygiene checks are post-verification concerns that belong to post-verify / commit workflows (`git-workflows` / `task-commit`), not the verification pipeline itself. |
| Context size savings | ❌ Fail — verifying working tree status or expected file presence in `task-verify` (Steps 1 & 2) is accomplished with direct `read_file` / `execute_command` checks in 1–2 calls. Invoking `git-workflows-runner` for pre-verify branch hygiene adds subagent latency and overhead with no relevant context reduction. |
| Idempotency | ✅ Pass — read-only git checks are idempotent. |

**Verdict for `task-verify` reuse: No-go.** `git-workflows-runner` is not suitable for reuse within `task-verify`. Its domain (commit message validation and branch cleanup audits) belongs in post-verification or commit phases (`git-workflows`, `task-commit`), not test and file verification.

---

#### Proposed `agent_personas/task-verify-coordinator.yaml`

A proposed language-agnostic verification coordinator persona would detect the workspace toolchain and dispatch to the appropriate QA runner subagents, then aggregate the results into a consolidated report.

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — nested subagent delegation (coordinator subagent spawning runner subagents) is unsupported and architecturally redundant. The primary orchestrating agent executing `task-verify` already holds toolchain detection heuristics (`task-verify/references/toolchain-detection.md`) and direct parallel subagent dispatch capability (`task-verify/references/parallel-verification.md`). Introducing an intermediate coordinator persona adds an extra layer of subagent indirection without additional isolation benefits. |
| Context size savings | ❌ Fail — toolchain detection requires simple, fast checks (`test -f go.mod`, `test -f Cargo.toml`, etc.) that cost negligible tokens inline. Offloading detection and orchestration to a coordinator persona adds round-trip token overhead, increases latency, and complicates failure reporting and interactive diagnosis. |
| Idempotency | ✅ Pass — coordination and dispatching read-only runners is idempotent. |

**Verdict: No-go.** A `task-verify-coordinator` persona is not warranted. The `task-verify` skill itself serves as the coordinator in the main agent context: it detects the active toolchains using `task-verify/references/toolchain-detection.md`, spawns the language-specific QA runner personas (`go-qa-runner`, `rust-qa-runner`, `python-qa-runner`) directly in parallel per `task-verify/references/parallel-verification.md`, and compiles the final report using `task-verify/templates/verification-report.md`. Direct delegation to focused runner personas avoids unnecessary nesting and aligns with DEC-017.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/go-qa-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from `task-verify` Step 4 for Go projects; returns structured test, lint, and coverage results.
2. **`agent_personas/rust-qa-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from `task-verify` Step 4 for Rust projects; returns structured test, clippy, formatting, and coverage results.
3. **`agent_personas/python-qa-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from `task-verify` Step 4 for Python projects; returns structured test, ruff, mypy, and formatting results.
4. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse (No-go).** Scoped to commit message validation and branch cleanup audits; out of scope for test and artifact verification. Post-verify branch hygiene is deferred to companion skills.

**New persona verdict:** ❌ **No-go for `agent_personas/task-verify-coordinator.yaml`.** The `task-verify` skill directly orchestrates toolchain detection and parallel dispatch to existing QA runners without requiring an intermediate coordinator subagent.

**Verdict for T18-15:** **No-go.** Task T18-15 is **marked N/A**.

### Alternatives Considered

- **Author `task-verify-coordinator` as an all-in-one verification wrapper** — Rejected. Nested subagent dispatch is complex, slower, and provides no advantage over direct dispatch from the `task-verify` skill.
- **Reuse `git-workflows-runner` for pre-verify git state checks** — Rejected. Direct git status inspection in Step 1/2 is trivial and faster inline; `git-workflows-runner` checks commit messages which is irrelevant before verification is complete.
- **Run all language tests inline without QA runner agents** — Rejected. Spawning `go-qa-runner`, `rust-qa-runner`, and `python-qa-runner` in parallel isolates large test output and saves tokens when running broader test suites.

### Consequences

- Task T18-15 (`agent_personas/task-verify-coordinator.yaml`) is **N/A** — no new verification coordinator persona will be created.
- `task-verify/references/parallel-verification.md` and `task-verify/references/companion-skills.md` document direct delegation to `go-qa-runner`, `rust-qa-runner`, and `python-qa-runner`.
- `task-verify/SKILL.md` retains direct toolchain detection and runner dispatch without an intermediate coordinator persona.
- No new agent persona files are created as part of this decision.

---

## DEC-033: `sdd-docs` persona reuse evaluation — orchestrator strategy for SDD documentation skill

- **Date:** Phase 19
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `sdd-docs` pipeline
- **Related Docs:** [`plan.md §Phase 19 Workstream D`](plan.md), [`tasks.md T19-10`](tasks.md), [`tasks.md T19-11`](tasks.md), [`tasks.md T19-15`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-032`](#dec-032-task-verify-persona-reuse-evaluation--verification-coordinator-strategy)

### Context

Phase 19 Workstream D requires evaluating whether existing agent personas can be reused in the
`sdd-docs` pipeline, or whether a new `sdd-docs-coordinator` persona is warranted.

Candidate personas to evaluate (as specified in T19-11):

- `agent_personas/sdd-snapshot-agent.yaml` — can it be directly delegated to from `sdd-docs` phase-close workflows for snapshot creation?
- `agent_personas/sdd-status-analyzer.yaml` — can it be directly delegated to from `sdd-docs` for progress reporting and status analysis?
- `agent_personas/git-workflows-runner.yaml` — can it handle phase-close commit delegation from `sdd-docs` workflows?
- `agent_personas/gh-workflows-runner.yaml` — can it handle PR creation and remote workflow checks as part of `sdd-docs` phase-close delegation?

The three-criterion framework from DEC-017 is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

The verdict determines whether T19-15 (author `agent_personas/sdd-docs-coordinator.yaml`) is executed
or marked N/A.

### Evaluation

#### `agent_personas/sdd-snapshot-agent.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — writes exclusively to `specs/phases/phase-<NN>/` with hard-coded path restrictions. Snapshot file writes are isolated from root `specs/` files, which the agent is forbidden from modifying. Delegating this to a subagent prevents accidental root spec mutation during phase-close. |
| Context size savings | ✅ Pass — in Mode A, the caller passes source content inline and the agent returns a compact 3-field JSON schema (`files_written`, `notes_summary`, `warnings`). This offloads four file-write operations and replaces them with a single structured summary, saving tokens when the parent context already holds the snapshot content. |
| Idempotency | ✅ Pass — if the snapshot directory already exists, the agent writes warnings but proceeds without aborting. Re-running produces the same output files and is safe. |

**Verdict for `sdd-docs` phase-close reuse: Go.** Directly delegatable from the `sdd-docs` skill phase-snapshot step. Passes all three criteria. The `rotate-phase-sdd` and `sdd-docs` skills should invoke `sdd-snapshot-agent` via `spawn_subagent` with content passed inline (Mode A) during phase-close operations.

---

#### `agent_personas/sdd-status-analyzer.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — strictly read-only; never writes, modifies, or deletes any file. Delegating progress analysis to a subagent keeps large `tasks.md` parse output out of the parent context. |
| Context size savings | ✅ Pass — condenses an arbitrarily large `tasks.md` (which can contain hundreds of lines of task blocks, dependency tables, and prose) into a compact JSON array plus a 3-line plain-text summary. Avoids loading and parsing the full file in the primary agent context. |
| Idempotency | ✅ Pass — read-only file analysis is fully idempotent. |

**Verdict for `sdd-docs` status reporting reuse: Go.** Directly delegatable from `sdd-docs` or `sdd-status` skill workflows for progress analysis. Passes all three criteria. The `sdd-docs` skill should invoke `sdd-status-analyzer` via `spawn_subagent` whenever a structured status summary is needed.

---

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — executes `validate_commit.sh` and `clean_branches.sh --dry-run` in subagent isolation. Read-only checks; never writes source files or commits code. |
| Context size savings | ✅ Pass — condenses verbose `git log`, branch listing, and commit-message lint output into a 5-field JSON schema (`commit_lint_results`, `branch_hygiene`, `pre_merge_checklist`, `blocking_issues`, `recommendations`). For phase-close operations, this offloads commit message validation and branch hygiene checks from the parent `sdd-docs` context. |
| Idempotency | ✅ Pass — commit-lint and branch-audit (`--dry-run`) are fully read-only and idempotent. |

**Verdict for `sdd-docs` phase-close reuse: Go.** Directly delegatable from `sdd-docs` phase-close steps for commit message linting (`scope: commit-lint`) and branch hygiene audits (`scope: branch-audit`). The `sdd-docs` skill should invoke `git-workflows-runner` via `spawn_subagent` as a pre-commit gate during phase-close.

---

#### `agent_personas/gh-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — strictly read-only GitHub remote queries via the `gh` CLI. Never writes source files, creates commits, pushes code, or modifies PRs. Delegating release checks and PR status queries to a subagent isolates remote network operations from the parent context. |
| Context size savings | ✅ Pass — condenses `gh pr list`, `gh run list`, `gh issue list`, and `gh release list` output into a 6-field JSON schema (`open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`, `blocking_issues`, `recommendations`). For `sdd-docs` phase-close, this offloads PR status and release readiness checks from the parent context. |
| Idempotency | ✅ Pass — all queries are read-only remote state checks and fully idempotent. |

**Verdict for `sdd-docs` phase-close reuse: Go.** Directly delegatable from `sdd-docs` phase-close steps for PR status verification (`scope: pr-status`) and release readiness checks (`scope: release-check`). The `sdd-docs` skill should invoke `gh-workflows-runner` via `spawn_subagent` when checking remote CI and release state after a phase snapshot.

---

#### Proposed `agent_personas/sdd-docs-coordinator.yaml`

A proposed `sdd-docs-coordinator` persona would orchestrate the full `sdd-docs` phase-close pipeline: snapshot, commit-lint, git hygiene, PR creation, and remote status checks.

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Fail — nested subagent delegation (coordinator subagent spawning `sdd-snapshot-agent`, `git-workflows-runner`, and `gh-workflows-runner` subagents) is unsupported and architecturally redundant. The primary orchestrating agent executing `sdd-docs` already holds all phase-close sequencing logic and can spawn the focused runner personas directly. Introducing an intermediate coordinator persona adds an extra layer of subagent indirection without additional isolation benefits. |
| Context size savings | ❌ Fail — the `sdd-docs` skill's phase-close orchestration is inherently sequential (snapshot → commit-lint → commit → PR → release-check) and requires interactive decisions at each step (e.g., confirming the commit message, verifying snapshot completeness). An intermediate coordinator persona would need to relay these interactive decision points back to the user, adding round-trip token overhead and complicating error recovery. |
| Idempotency | ✅ Pass — coordinating idempotent read/write operations is itself idempotent. |

**Verdict: No-go.** An `sdd-docs-coordinator` persona is not warranted. The `sdd-docs` skill itself serves as the coordinator in the main agent context: it invokes `sdd-snapshot-agent` for phase snapshots, `sdd-status-analyzer` for progress reporting, `git-workflows-runner` for pre-commit linting and branch hygiene, and `gh-workflows-runner` for post-push remote state checks — all as direct `spawn_subagent` calls without an intermediate coordinator. This aligns with DEC-017's principle of avoiding unnecessary nesting.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/sdd-snapshot-agent.yaml`** — ✅ **Reuse (Go).** Direct delegation from `sdd-docs` phase-close for snapshot creation; returns `files_written`, `notes_summary`, and `warnings`.
2. **`agent_personas/sdd-status-analyzer.yaml`** — ✅ **Reuse (Go).** Direct delegation from `sdd-docs` / `sdd-status` for progress analysis; returns a JSON task array and plain-text summary.
3. **`agent_personas/git-workflows-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from `sdd-docs` phase-close for commit message linting and branch hygiene; returns a 5-field structured JSON report.
4. **`agent_personas/gh-workflows-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from `sdd-docs` phase-close for PR status and release readiness checks; returns a 6-field structured JSON report.

**New persona verdict:** ❌ **No-go for `agent_personas/sdd-docs-coordinator.yaml`.** The `sdd-docs` skill directly orchestrates all phase-close delegation to the four existing personas without requiring an intermediate coordinator subagent.

**Verdict for T19-15:** **No-go.** Task T19-15 is **marked N/A**.

### Alternatives Considered

- **Author `sdd-docs-coordinator` as an all-in-one phase-close wrapper** — Rejected. Nested subagent dispatch is unsupported, adds latency, and complicates interactive decision points (commit message confirmation, snapshot completeness verification) that must remain in the parent context.
- **Reuse only `sdd-snapshot-agent` and skip the runner personas** — Rejected. All four candidates pass the DEC-017 three-criterion framework independently; there is no architectural reason to exclude the runner personas from `sdd-docs` phase-close delegation.
- **Run all phase-close steps inline without subagent delegation** — Rejected. `sdd-snapshot-agent` and `sdd-status-analyzer` provide meaningful context savings for large phase archives; `git-workflows-runner` and `gh-workflows-runner` isolate verbose CLI output effectively.

### Consequences

- Task T19-15 (`agent_personas/sdd-docs-coordinator.yaml`) is **N/A** — no new coordinator persona will be created.
- `sdd-docs/SKILL.md` (T19-13) must document direct `spawn_subagent` delegation to all four personas: `sdd-snapshot-agent`, `sdd-status-analyzer`, `git-workflows-runner`, and `gh-workflows-runner`.
- `sdd-docs/references/companion-skills.md` (T19-02) must list all four personas with their delegation scopes.
- No new agent persona files are created as part of this decision.

## DEC-034: `sdd-plan-next-phase` persona reuse evaluation — Git and GitHub delegate strategy

- **Date:** Phase 20
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `sdd-plan-next-phase` pipeline
- **Related Docs:** [`plan.md §Phase 20 Workstream D`](plan.md), [`tasks.md T20-10`](tasks.md), [`tasks.md T20-11`](tasks.md), [`tasks.md T20-15`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-026`](#dec-026-persona-architecture-decision--two-focused-gitgh-personas), [`DEC-033`](#dec-033-sdd-docs-persona-reuse-evaluation--orchestrator-strategy-for-sdd-documentation-skill)

### Context

Phase 20 Workstream D requires evaluating whether existing agent personas can be reused in the
`sdd-plan-next-phase` workflow, or whether a new `sdd-plan-next-phase-drafter` persona is warranted.

The plan-next-phase skill produces a new phase section inside `plan.md` and, optionally, commits and
pushes it to the repository. The workflow therefore involves two distinct delegation candidates:

- `agent_personas/git-workflows-runner.yaml` — can it be delegated to for local Git checks (commit-lint,
  branch hygiene) before committing the updated `plan.md`?
- `agent_personas/gh-workflows-runner.yaml` — can it be delegated to for post-push remote checks (PR status,
  workflow run health) after committing the updated `plan.md`?

A secondary question is whether a new dedicated `sdd-plan-next-phase-drafter` persona would add
meaningful value as an orchestrator for the plan-drafting workflow itself.

The three-criterion framework from DEC-017 is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

The verdict determines whether T20-15 (author `agent_personas/sdd-plan-next-phase-drafter.yaml`) is
executed or marked N/A.

### Evaluation

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — executes `validate_commit.sh` and `clean_branches.sh --dry-run` in subagent isolation. Pre-commit lint and branch hygiene checks are strictly read-only; they do not write source files or stage commits. Delegating this gate to a subagent prevents verbose lint output from polluting the parent `sdd-plan-next-phase` context during plan.md commit preparation. |
| Context size savings | ✅ Pass — condenses `git log`, branch listing, and commit-message lint output into a compact 5-field JSON schema (`commit_lint_results`, `branch_hygiene`, `pre_merge_checklist`, `blocking_issues`, `recommendations`). For the plan-next-phase commit step, this offloads commit-message validation and branch hygiene output from the parent context. |
| Idempotency | ✅ Pass — commit-lint (`validate_commit.sh`) and branch-audit (`--dry-run`) are fully read-only and safe to re-run any number of times without side-effects. |

**Verdict for `sdd-plan-next-phase` pre-commit delegation: Go.** Directly delegatable from the
`sdd-plan-next-phase` skill for the pre-commit gate when the skill stages a `plan.md` update.
Passes all three criteria. The skill should invoke `git-workflows-runner` via `spawn_subagent`
with `scope: pre-merge` before committing the updated plan section.

---

#### `agent_personas/gh-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Pass — executes `gh pr list`, `gh run list`, and `gh release list` in subagent isolation. All operations are remote-read-only; the agent never writes files, commits code, merges PRs, or deletes branches. Post-push remote health checks are cleanly delegatable without risk of side-effects in the parent context. |
| Context size savings | ✅ Pass — condenses verbose `gh` CLI output (PR lists, workflow run tables, release listings) into a compact 6-field JSON schema (`open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`, `blocking_issues`, `recommendations`). For the post-push step, this offloads remote PR and workflow status output from the parent `sdd-plan-next-phase` context. |
| Idempotency | ✅ Pass — all GitHub remote read operations (`gh pr list`, `gh run list`, `gh release list`) are fully idempotent and safe to re-run. |

**Verdict for `sdd-plan-next-phase` post-push delegation: Go.** Directly delegatable from the
`sdd-plan-next-phase` skill for post-push remote checks after the updated `plan.md` is pushed.
Passes all three criteria. The skill should invoke `gh-workflows-runner` via `spawn_subagent`
with `scope: pr-status` (or `scope: all`) to verify the push landed cleanly and no CI workflows
are failing.

---

#### New `sdd-plan-next-phase-drafter` persona — necessity evaluation

The question is whether an intermediate `sdd-plan-next-phase-drafter` persona would provide
coordination value that the `sdd-plan-next-phase` skill itself cannot provide directly.

**Assessment:**

The `sdd-plan-next-phase` skill's primary action — generating the next phase section in `plan.md`
— is a single, sequential LLM drafting step. It reads the current phase state, generates prose,
and writes it to disk. This is inherently a main-context operation: it requires interactive
decision points (does the user want to review and edit before committing?), depends on the
parent context's understanding of the current phase's exit criteria, and produces a deliverable
that the user may want to inspect before any commit is staged.

Wrapping this drafting step in a subagent persona would:

1. **Break interactive review** — the user would lose the ability to inspect and edit the draft
   before commit, since subagent output is returned as a summary rather than an in-context
   document for interactive editing.
2. **Add unnecessary nesting** — the `sdd-plan-next-phase` skill already delegates the
   pre-commit gate to `git-workflows-runner` and the post-push check to `gh-workflows-runner`.
   Adding a drafter persona above these would nest subagent calls two levels deep, violating
   DEC-017's principle of avoiding unnecessary nesting.
3. **Provide no context savings** — the drafting output (the new phase section) must be visible
   in the parent context for the user to review and approve. Summarising it via a subagent
   would defeat the purpose.

**Verdict: No-go.** A dedicated `sdd-plan-next-phase-drafter` persona is not warranted. The
`sdd-plan-next-phase` skill handles phase section drafting directly in the main context,
delegates the pre-commit gate to `git-workflows-runner`, and delegates post-push checks to
`gh-workflows-runner` — all without requiring an intermediate drafter persona.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/git-workflows-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from
   `sdd-plan-next-phase` pre-commit gate for commit message linting and branch hygiene;
   returns a 5-field structured JSON report.
2. **`agent_personas/gh-workflows-runner.yaml`** — ✅ **Reuse (Go).** Direct delegation from
   `sdd-plan-next-phase` post-push step for PR status and CI workflow health checks;
   returns a 6-field structured JSON report.

**New persona verdict:** ❌ **No-go for `agent_personas/sdd-plan-next-phase-drafter.yaml`.** The
`sdd-plan-next-phase` skill drafts the plan section directly in the main context and delegates
Git/GitHub operations to the two existing runner personas, without requiring an intermediate
drafter subagent.

**Verdict for T20-15:** **No-go.** Task T20-15 is **marked N/A**.

### Alternatives Considered

- **Author `sdd-plan-next-phase-drafter` as a drafting orchestrator** — Rejected. Phase section
  drafting is inherently interactive and must remain in the parent context to support user review
  before commit. Subagent wrapping would break the review step and add latency without benefit.
- **Reuse only `git-workflows-runner` and skip `gh-workflows-runner`** — Rejected. Both runner
  personas pass the DEC-017 three-criterion framework independently. Post-push CI and PR health
  checks are meaningful quality gates for a skill that modifies a project's primary planning
  document.
- **Run all plan-next-phase steps inline without subagent delegation** — Rejected. `git-workflows-runner`
  and `gh-workflows-runner` isolate verbose CLI output effectively, keeping the parent context
  focused on the plan-drafting content rather than git and GitHub operational noise.

### Consequences

- Task T20-15 (`agent_personas/sdd-plan-next-phase-drafter.yaml`) is **N/A** — no new drafter persona
  will be created.
- `sdd-plan-next-phase/SKILL.md` (T20-01) must document `spawn_subagent` delegation to
  `git-workflows-runner` (pre-commit gate) and `gh-workflows-runner` (post-push check).
- `sdd-plan-next-phase/references/companion-skills.md` (T20-05) must list both runner personas
  with their delegation scopes and example invocation patterns.
- No new agent persona files are created as part of this decision.

## DEC-035: `sdd-populate-tasks` persona reuse evaluation — Git and GitHub delegate strategy

### Context

The `sdd-populate-tasks` skill translates a `plan.md` phase section into a fully populated `tasks.md` file. It enforces task ordering rules (such as dependency-order tiering) and handles file writing.
This decision evaluates whether a dedicated agent persona (e.g. `agent_personas/sdd-populate-tasks-populator.yaml`) is required to perform the population workflow, or if we can reuse the existing local Git workflows runner (`agent_personas/git-workflows-runner.yaml`) and remote GitHub workflows runner (`agent_personas/gh-workflows-runner.yaml`).
Specifically, we assess:
1. Whether a dedicated populator persona adds value under the DEC-017 three-criterion framework (distinct role, distinct toolset, distinct output schema).
2. Whether the existing runners can be reused to handle git and GitHub checks for commit, push, and PR processes during task population.

### Evaluation

We apply the DEC-017 three-criterion framework to assess potential candidate personas for the `sdd-populate-tasks` workflow:

#### Existing Persona: `agent_personas/git-workflows-runner.yaml`
- **Distinct Role:** Local Git checks and linting (commit message verification, branch audits). It is designed to validate repository state headless. It does not write files, create commits, or modify source code.
- **Distinct Toolset:** local Git operations checks via CLI tools (`git`, custom shell scripts).
- **Distinct Output Schema:** Returns a five-field JSON report.
- **Applicability to `sdd-populate-tasks`:** This runner is read-only and explicitly barred from editing or committing source files. It cannot be used to write the populated `tasks.md`. However, it can be reused for local pre-commit checks (e.g. linting the commit message) to ensure branch hygiene.

#### Existing Persona: `agent_personas/gh-workflows-runner.yaml`
- **Distinct Role:** Remote GitHub operations runner (PR status, remote workflow health, issue audits).
- **Distinct Toolset:** GitHub CLI (`gh`).
- **Distinct Output Schema:** Returns a six-field JSON report.
- **Applicability to `sdd-populate-tasks`:** This runner is also read-only and cannot write or commit files. It cannot perform the task population itself. However, it can be reused to perform post-push CI and PR health checks once the tasks are pushed.

#### Proposed Persona: `agent_personas/sdd-populate-tasks-populator.yaml`
- **Distinct Role:** Translating a `plan.md` phase section into a formatted `tasks.md` list and writing it to disk.
- **Distinct Toolset:** File operations, text formatting.
- **Distinct Output Schema:** A populated `tasks.md` markdown file or list of tasks.
- **Evaluation under DEC-017:**
  1. *Distinct Role:* The role of translating plan sections and writing markdown tasks is extremely similar to other core drafting tasks, and matches the parent agent's (Bob's) capabilities perfectly.
  2. *Distinct Toolset:* Only basic file operations are needed, which are standard and do not warrant an isolated toolset.
  3. *Distinct Output Schema:* The output is a standard `tasks.md` format rather than a specialized structured JSON schema requiring isolated parsing.
- **Verdict: No-go.** Creating a dedicated populator persona adds unnecessary delegation latency and token overhead. The parent agent can perform the population directly in the main context, ensuring high-fidelity instruction-following and permitting immediate user review before files are written.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/git-workflows-runner.yaml`** — ✅ **Reuse.** Direct delegation from `sdd-populate-tasks` pre-commit gate for commit message validation and branch health.
2. **`agent_personas/gh-workflows-runner.yaml`** — ✅ **Reuse.** Direct delegation from `sdd-populate-tasks` post-push stage for CI workflow health and PR status checking.

**New persona verdict:** ❌ **No-go for `agent_personas/sdd-populate-tasks-populator.yaml`.** The `sdd-populate-tasks` skill will execute task parsing and formatting directly within the parent context, and delegate local and remote Git/GitHub check operations to the existing runners.

**Verdict for T21-15:** **No-go.** Task T21-15 is **marked N/A** and no dedicated persona file will be created.

### Alternatives Considered

- **Author a dedicated `sdd-populate-tasks-populator` persona to isolate LLM reasoning** — Rejected. Isolating the translation logic into a subagent would make error handling harder to coordinate and add significant latency, with no meaningful gain in safety or reliability.
- **Enable `git-workflows-runner` to write and commit `tasks.md`** — Rejected. Modifying the local Git runner to perform file writes and commits would violate its read-only check-only design principle, significantly expanding its security footprint and risk of unintended side-effects.
- **Run all `sdd-populate-tasks` stages (including git/GitHub audits) inline in the parent context** — Rejected. Reusing the runners is highly beneficial because it isolates verbose shell command output, enforces strict validation schemas, and maintains consistency with the architecture of companion skills (such as `sdd-plan-next-phase` and `task-run`).

### Consequences

- Task T21-15 (`agent_personas/sdd-populate-tasks-populator.yaml`) is **N/A** — no new populator persona will be created.
- `sdd-populate-tasks/SKILL.md` (T21-13) will document `spawn_subagent` delegation to `git-workflows-runner` (pre-commit gate) and `gh-workflows-runner` (post-push check).
- `sdd-populate-tasks/references/companion-skills.md` (T21-02) will document both runner personas, their delegation scopes, and example patterns.
- No new agent persona files are created as part of this decision.

---

## DEC-036: `sdd-validate` persona reuse evaluation — validation-reporter delegate strategy

- **Date:** Phase 22
- **Status:** Accepted
- **Scope:** Architecture — agent persona design
- **Related Docs:** [`plan.md §Phase 22 Workstream D`](plan.md), [`tasks.md T22-10, T22-11, T22-15`](tasks.md)

### Context

The `sdd-validate` skill reads `specs/` documents, runs structural checks against `specs/constitution.md`,
and reports gaps and policy violations in a structured checklist. As Phase 22 enriches the skill with
supporting files, eval infrastructure, and a potential fix-commit step, the question arises whether a
dedicated agent persona (`agent_personas/sdd-validate-reporter.yaml`) is needed to report validation findings
or to commit doc fixes after a validation run — or whether the existing `agent_personas/git-workflows-runner.yaml`
and `agent_personas/gh-workflows-runner.yaml` personas already cover the delegation need.

Specifically, this decision assesses:

1. Whether `agent_personas/git-workflows-runner.yaml` could commit doc fixes after a `sdd-validate` run
   without a dedicated validation-reporter persona.
2. Whether any other existing persona can cover the reporting or commit-after-validation step.
3. Whether a new `agent_personas/sdd-validate-reporter.yaml` persona adds meaningful value under the
   DEC-017 three-criterion framework (distinct role, distinct toolset, distinct output schema).

### Evaluation

We apply the DEC-017 three-criterion framework to each candidate persona:

#### Existing Persona: `agent_personas/git-workflows-runner.yaml`

- **Distinct Role:** Local Git hygiene checks — commit message validation (`validate_commit.sh`),
  stale branch cleanup audits (`clean_branches.sh`), and pre-merge state inspection. Explicitly
  scoped to read-only checks; it does not write files or apply content fixes.
- **Distinct Toolset:** Local Git CLI operations via custom shell scripts.
- **Distinct Output Schema:** Returns a five-field structured JSON report.
- **Applicability to `sdd-validate`:**
  - **As a doc-fix committer:** `git-workflows-runner` is a read-only check-only agent. It cannot
    write corrected spec files, stage content changes, or author commits that include file edits.
    Extending it to commit doc fixes would violate its read-only design principle and expand its
    security footprint — the same rejection applied in DEC-035 for `sdd-populate-tasks`.
  - **As a pre-commit gate:** `git-workflows-runner` could be reused from `sdd-validate` as a
    pre-commit lint gate if the user triggers a manual fix-and-commit step after validation. However,
    `sdd-validate` is a report-only skill by design (DEC-018) — it does not drive a commit workflow.
    A pre-commit delegation would only be relevant if the skill scope were widened, which DEC-018
    explicitly rejected.
- **Verdict: No-go for doc-fix committing.** `git-workflows-runner` cannot write or commit file
  content. It cannot serve as a validation-reporter delegate.

#### Existing Persona: `agent_personas/gh-workflows-runner.yaml`

- **Distinct Role:** Remote GitHub operations — PR status, CI workflow health, issue audits.
- **Distinct Toolset:** GitHub CLI (`gh`).
- **Distinct Output Schema:** Returns a six-field structured JSON report.
- **Applicability to `sdd-validate`:** This runner handles post-push remote checks. `sdd-validate`
  is a local validation skill that does not push any changes. There is no post-push CI gate to
  monitor during a validation-only run.
- **Verdict: No-go.** Entirely out of scope for a report-only validation skill.

#### Proposed Persona: `agent_personas/sdd-validate-reporter.yaml`

A dedicated validation-reporter persona would be responsible for presenting the structured
validation findings to the user (or writing them to disk), potentially triggering downstream
fix workflows.

Evaluation under DEC-017:

1. *Distinct Role:* The role of reading validation results and formatting a structured checklist
   report is identical to what the parent agent (Bob) already performs during `sdd-validate`
   execution. The parent reads files, applies rules, and emits a checklist — no subprocess isolation
   is gained by extracting this into a subagent. There is no meaningful boundary to enforce.
2. *Distinct Toolset:* Only `read_file` and basic text operations are needed — the same set
   already available inline. No specialized tool group justifies subagent isolation.
3. *Distinct Output Schema:* The validation report is a Markdown checklist, not a specialized
   structured JSON payload that a downstream agent parses. The format is human-facing by design;
   it does not benefit from a fixed machine-readable schema enforced by a separate persona.

**Verdict: No-go.** A dedicated `sdd-validate-reporter` persona fails all three DEC-017 criteria.
The reporting step is not self-contained enough to isolate, does not require a distinct toolset,
and does not produce a schema distinct from the parent's natural output. Creating this persona
would add unnecessary subagent round-trip latency and token overhead with zero architectural benefit.

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse.** Read-only commit-lint and branch-audit
   scope does not apply to a report-only validation skill. Cannot write or commit doc fixes.
2. **`agent_personas/gh-workflows-runner.yaml`** — ❌ **No reuse.** Remote GitHub operations are out of
   scope for a local-only, report-only validation workflow.

**New persona verdict:** ❌ **No-go for `agent_personas/sdd-validate-reporter.yaml`.** The `sdd-validate`
skill will execute validation checks and report findings directly in the parent context. No
subagent delegation is warranted for the reporting step.

**Verdict for T22-15:** **No-go.** Task T22-15 is **marked N/A** and no dedicated
validation-reporter persona file will be created.

### Alternatives Considered

- **Reuse `git-workflows-runner` as a post-validation commit delegate** — Rejected. `git-workflows-runner`
  is explicitly read-only; extending it to commit doc fixes would violate its design scope established
  in DEC-026 and expanded in DEC-033 through DEC-035.
- **Author `sdd-validate-reporter` to isolate LLM reasoning about validation findings** — Rejected.
  Validation logic is procedural and deterministic; it does not benefit from the reasoning isolation
  that motivated personas like `sdd-snapshot-agent` or `sdd-status-analyzer`. The findings are
  emitted directly as the primary skill output.
- **Extend `sdd-validate` scope to include a fix-and-commit step, then delegate to existing runners** — Rejected.
  DEC-018 explicitly bounded `sdd-validate` to report-only operation to avoid overwriting intentional
  deviations. Adding a fix-commit phase would contradict that decision.

### Consequences

- Task T22-15 (`agent_personas/sdd-validate-reporter.yaml`) is **N/A** — no new validation-reporter persona
  will be created.
- `sdd-validate/SKILL.md` (T22-13) documents that all validation and reporting runs inline in the
  parent context with no subagent delegation.
- `sdd-validate/references/companion-skills.md` (T22-01) notes that `git-workflows-runner` and
  `gh-workflows-runner` are not delegation targets for this skill.
- No new agent persona files are created as part of this decision.

---

## DEC-037: Rename skill `status-sdd` → `sdd-status`

- **Date:** Phase 23 (Workstream A)
- **Status:** Accepted
- **Scope:** Cosmetic / naming
- **Related Docs:** [`tasks.md`](tasks.md) (T23-02, T23-05), [`plan.md`](plan.md), [`spec-index.md`](spec-index.md)

### Context

The skill directory and all associated identifiers (frontmatter `name`, trigger phrase `/status-sdd`,
cross-references in install scripts, README, constitution, and SDD documents) currently use the name
`status-sdd`. This name is inconsistent with the naming convention used by its sibling skills:

| Skill | Convention |
|---|---|
| `sdd-docs` | `sdd-<action>` |
| `rotate-phase-sdd` | `<action>-phase-sdd` |
| `sdd-validate` | `sdd-<action>` |
| `status-sdd` | `<action>-sdd` ← inverted |

The inverted prefix (`status-sdd` instead of `sdd-status`) makes the skill harder to discover via
name-prefix autocomplete and breaks the alphabetical grouping of `sdd-*` skills in listings and the
spec index. The inconsistency was noted during the Phase 23 planning review.

### Decision

**Rename `status-sdd` to `sdd-status` across the entire repository.**

The rename covers:

1. **Directory:** `status-sdd/` → `sdd-status/`
2. **Frontmatter:** `name: status-sdd` → `name: sdd-status` in `sdd-status/SKILL.md`
3. **Trigger phrase:** `/status-sdd` → `/sdd-status` in `sdd-status/SKILL.md`
4. **All active cross-references** — install scripts (`install.sh`, `install.ps1`), `README.md`,
   `CONTRIBUTING.md`, `specs/spec-index.md`, `specs/plan.md`, `specs/constitution.md`, and any
   other file that contains an active reference to `status-sdd`.
5. **Frozen historical snapshots** — references inside completed phase snapshots (e.g.,
   `specs/phase-snapshots/`) that record executed history **must not** be rewritten; any such
   occurrences are intentionally left unchanged and must be documented inline.

### Scope and Behavior Impact

This rename is **purely cosmetic**. The skill's workflow behavior, pipeline steps, document
structure, and integration contracts are unchanged:

- All `update_project_status` logic, commit helpers, and SDD status-update procedures remain
  identical.
- The trigger phrase is updated but no underlying capability is added or removed.
- No version bump is required beyond the standard cross-reference update pass.

### Alternatives Considered

1. **Keep `status-sdd`** — Rejected. The inverted prefix actively harms discoverability and breaks
   the alphabetical `sdd-*` grouping. The cost of correcting it grows with each new cross-reference
   added, so earlier is better.
2. **Rename to `sdd-update-status`** — Rejected. The word `update` adds no disambiguation value
   since all SDD status operations go through this skill. `sdd-status` is concise and consistent
   with sibling skills like `sdd-docs` and `sdd-validate`.
3. **Alias only (keep both names)** — Rejected. Dual-naming creates maintenance overhead and
   ambiguity in the spec index. A clean cut is preferable for a cosmetic rename with no behavior
   change.

### Consequences

- Task T23-05 implements the directory move and all cross-reference updates.
- Frozen phase snapshots that reference `status-sdd` are intentionally preserved; any such
  occurrences are noted in T23-05's execution log.
- After T23-05 merges, `status-sdd` has no active references and the rename is complete.
- `specs/spec-index.md` is updated in T23-05 to reflect the new skill name.

---

## DEC-038: `sdd-status` persona reuse evaluation — status-commit delegate strategy

- **Date:** Phase 23 (Workstream E)
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `sdd-status` pipeline
- **Related Docs:** [`plan.md §Phase 23 Workstream E`](plan.md), [`tasks.md T23-03`](tasks.md), [`tasks.md T23-16`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-026`](#dec-026-persona-architecture-decision--two-focused-gitgh-personas), [`DEC-036`](#dec-036-sdd-validate-persona-reuse-evaluation--validation-reporter-delegate-strategy)

### Context

Phase 23 Workstream E requires evaluating whether existing agent personas can handle the local
commit and remote push steps in the `sdd-status` workflow (Step 3 of `sdd-status/SKILL.md`), and
whether a dedicated `status-commit` persona adds value.

The `sdd-status` commit pipeline is a **four-step linear workflow** within a larger skill:

1. **Step 3.1** — Stage all pending changes (`git add .`).
2. **Step 3.2** — Generate or accept a conventional commit message.
3. **Step 3.3** — Commit (`git commit -m "<message>"`).
4. **Step 3.4** — Push (`git push`), optionally followed by a PR via `github-cli`.

Unlike `task-commit`, there is no hard interactive confirmation gate embedded inside Step 3. The
user invokes `sdd-status` (or `/sdd-status`) knowing a commit will be made; the commit message
may be supplied upfront or derived by the skill. The pipeline is designed for lightweight,
in-progress checkpoints — not full-task-complete verification.

Candidate personas evaluated (as specified in T23-03):

- `agent_personas/git-workflows-runner.yaml` — headless local Git hygiene
- `agent_personas/gh-workflows-runner.yaml` — headless GitHub remote operations

The DEC-017 three-criterion framework is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

Additionally, a new `agent_personas/status-commit-agent.yaml` persona is evaluated against the
DEC-017 prerequisite criteria: **distinct role, distinct tool set, and distinct output schema**.

---

### Evaluation

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to `sdd-status` commit steps — `git-workflows-runner` is a read-only check-only persona. It runs `validate_commit.sh` and `clean_branches.sh --dry-run`; it cannot stage files, write a commit, or push. Using it as a pre-commit lint delegate before Step 3.3 would add a subagent round-trip without providing the actual commit side-effect. The benefit of context isolation applies only when the subagent performs the write — not when it audits before a write that must still happen inline. |
| Context size savings | ❌ Minimal. The `sdd-status` commit step is short (three `execute_command` calls: `git add`, `git commit`, `git push`). The output volume of these commands is not large enough to justify a separate subagent context. `quick-commit-agent` already encapsulates commit-subject validation internally when called by `task-commit`; if `sdd-status` were to reuse it, the same savings would apply — but `git-workflows-runner` is not `quick-commit-agent`. |
| Idempotency | ✅ Pass — `git-workflows-runner` is read-only; all its operations are inherently idempotent. However, idempotency alone does not justify delegation when isolation benefit and context savings are both absent. |

**Verdict: No-go.** `git-workflows-runner` is scoped to local Git hygiene checks and is
explicitly forbidden from writing, staging, committing, or pushing. It cannot fulfil any step in
the `sdd-status` commit sub-workflow. Adding it as a pre-commit lint gate would be redundant:
`sdd-status` already validates the commit message format inline, and the checkpoint-style nature
of the skill makes a blocking validation pass unnecessary overhead. This is consistent with the
same verdict reached in DEC-030, DEC-033, DEC-034, DEC-035, and DEC-036 for this persona.

---

#### `agent_personas/gh-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable — `gh-workflows-runner` is an explicitly read-only remote status reporter. It cannot push code, create branches, or issue a `git push` equivalent. The only post-push GitHub action in `sdd-status` is optionally opening a PR via `github-cli`, which is an inline tool call, not a GitHub monitoring query. |
| Context size savings | ❌ None. The `sdd-status` skill does not perform PR audits, CI run checks, or release readiness queries during a status commit. None of `gh-workflows-runner`'s six output fields (`open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`, `blocking_issues`, `recommendations`) map to any step in the `sdd-status` workflow. |
| Idempotency | ✅ Pass — read-only operations are inherently idempotent. Again, idempotency alone does not justify delegation when there is no overlap with the skill workflow. |

**Verdict: No-go.** `gh-workflows-runner` is entirely out of scope for the `sdd-status` commit
pipeline. It monitors the remote repository state but cannot perform any write operation that
`sdd-status` requires. This is consistent with DEC-033, DEC-034, DEC-035, and DEC-036.

---

#### Proposed `agent_personas/status-commit-agent.yaml`

A new persona would be responsible for accepting a staged file list, a commit message (or summary
for generation), and a branch name, then performing the `git add` + `git commit` + `git push`
sequence on behalf of the `sdd-status` skill.

Evaluation against DEC-017 prerequisites (distinct role, distinct tool set, distinct output
schema) and the three delegation criteria:

**Distinct role assessment:**

`quick-commit-agent` already performs exactly this job: it accepts `branch`, `staged_files`, and
`change_summary`; generates or validates a conventional commit subject; runs `git add`, `git
commit`, and `git push`; and returns a four-field structured result. A `status-commit-agent`
would be functionally identical. The only candidate differentiator is that `sdd-status` commits
are in-progress checkpoints rather than task-complete commits — but this distinction is a
semantic labeling concern, not a role boundary. The underlying Git operations are identical.
**No distinct role.**

**Distinct tool set assessment:**

Both `quick-commit-agent` and a hypothetical `status-commit-agent` require only `execute` tools
for `git add`, `git commit`, `git push`, and `git log`. There is no tool group or capability
that a status-commit persona would need that `quick-commit-agent` does not already have.
**No distinct tool set.**

**Distinct output schema assessment:**

`quick-commit-agent` returns `commit_sha`, `pushed_branch`, `push_outcome`, and `error` — exactly
the four fields `sdd-status` would need to construct its Step 4 report. No additional schema
fields are needed for a status-commit context; the same four fields suffice.
**No distinct output schema.**

**Delegation criteria:**

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Conditional pass — delegating `git add` + `git commit` + `git push` to a headless agent does isolate the commit side-effects from the parent context. However, `quick-commit-agent` already provides this isolation with an identical interface. A new persona would duplicate `quick-commit-agent` rather than provide new isolation value. |
| Context size savings | ✅ Conditional pass — offloading the three git commands keeps the parent free from intermediate command output. Again, `quick-commit-agent` already provides this. A new persona offers no additional savings. |
| Idempotency | ✅ Pass — the same atomic commit-then-push pattern applies. Push failures leave the commit in a recoverable local state; re-running is safe. `quick-commit-agent`'s non-fast-forward guard already handles this correctly. |

**Verdict: No-go.** A `status-commit-agent` persona fails the three DEC-017 preconditions
(distinct role, distinct tool set, distinct output schema) because `agent_personas/quick-commit-agent.yaml`
already covers the identical operation. Creating a second persona for the same job would produce
an unmaintainable duplicate. If `sdd-status` chooses to delegate Steps 3.1–3.4 to a subagent,
it SHOULD reuse `quick-commit-agent` directly (following the DEC-017 delegation conditions) rather
than introducing a new persona. Task T23-16 is **marked N/A**.

---

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse.** Read-only commit-lint and
   branch-audit scope does not overlap with any write step in the `sdd-status` commit pipeline.
   Adding it as a pre-commit lint gate is redundant and adds subagent overhead with no benefit.

2. **`agent_personas/gh-workflows-runner.yaml`** — ❌ **No reuse.** Remote GitHub monitoring operations
   are entirely out of scope for a local status-commit workflow.

**Reuse verdict for `agent_personas/quick-commit-agent.yaml`:**

3. **`agent_personas/quick-commit-agent.yaml`** — ✅ **Optional reuse for Steps 3.1–3.4 (stage + commit
   + push).** The `sdd-status` skill MAY delegate these steps to `quick-commit-agent` via
   `spawn_subagent` when: (a) the commit message has been determined (generated or user-supplied),
   and (b) the staged files are known. This delegation is **optional**: the three git commands are
   short enough to execute inline without meaningful context inflation. Skill authors implementing
   `sdd-status/SKILL.md` (T23-14) may document this as an optional optimization.

**New persona verdict:** ❌ **No-go for `agent_personas/status-commit-agent.yaml`.** The persona fails
all three DEC-017 preconditions. `quick-commit-agent` already covers the role, tool set, and
output schema without modification. Task T23-16 is **marked N/A**.

### Alternatives Considered

- **Reuse `git-workflows-runner` as a pre-commit validation gate** — Rejected. `sdd-status`
  validates commit message format inline; the checkpoint nature of the skill makes a blocking
  external validation pass unnecessary overhead with no context savings.
- **Reuse `gh-workflows-runner` to verify remote push succeeded** — Rejected. Post-push remote
  state verification is outside the scope of a status-commit workflow. `git push` exit codes
  provide sufficient success/failure signal inline.
- **New `status-commit-agent` with a lighter input schema than `quick-commit-agent`** — Rejected.
  A lighter schema would reduce input flexibility without eliminating the functional duplication.
  `quick-commit-agent`'s optional `confirmed_main_push` field does not add overhead for the typical
  `sdd-status` feature-branch case.
- **New `status-commit-agent` with in-progress commit conventions baked in** — Rejected. Commit
  message conventions are configuration, not architecture. Encoding them in a persona instead of
  in `sdd-status/references/` creates a separate maintenance surface with no runtime benefit.

### Consequences

- Task T23-16 (`agent_personas/status-commit-agent.yaml`) is **N/A** — no new status-commit persona will
  be created.
- `sdd-status/SKILL.md` (T23-14) MAY document an optional subagent delegation of Steps 3.1–3.4
  to `agent_personas/quick-commit-agent.yaml`, following DEC-017 delegation conditions and DEC-030's
  established precedent for `task-commit`.
- `sdd-status/references/companion-skills.md` (T23-06) SHOULD document `quick-commit-agent` as
  an optional delegation target for the commit sub-steps, alongside the rationale for why
  `git-workflows-runner` and `gh-workflows-runner` are not delegation targets.
- No new agent persona files are created as part of this decision.

## DEC-039: Rename skill `rotate-phase-sdd` → `sdd-rotate-phase`

- **Date:** Phase 24 (Workstream A)
- **Status:** Accepted
- **Scope:** Cosmetic / naming
- **Related Docs:** [`tasks.md`](tasks.md) (T24-02, T24-05), [`plan.md`](plan.md), [`spec-index.md`](spec-index.md)

### Context

The skill directory and all associated identifiers (frontmatter `name`, trigger phrase
`/rotate-phase-sdd`, cross-references in install scripts, README, constitution, and SDD documents)
currently use the name `rotate-phase-sdd`. This name is inconsistent with the `sdd-<action>`
convention adopted by its sibling skills:

| Skill | Convention |
|---|---|
| `sdd-docs` | `sdd-<action>` |
| `sdd-status` | `sdd-<action>` |
| `sdd-validate` | `sdd-<action>` |
| `rotate-phase-sdd` | `<action>-phase-sdd` ← inverted |

The inverted prefix (`rotate-phase-sdd` instead of `sdd-rotate-phase`) makes the skill harder to
discover via name-prefix autocomplete and breaks the alphabetical grouping of `sdd-*` skills in
listings and the spec index. The inconsistency was noted during the Phase 24 planning review,
following the successful precedent set by DEC-037 (`status-sdd` → `sdd-status`).

### Decision

**Rename `rotate-phase-sdd` to `sdd-rotate-phase` across the entire repository.**

The rename covers:

1. **Directory:** `rotate-phase-sdd/` → `sdd-rotate-phase/`
2. **Frontmatter:** `name: rotate-phase-sdd` → `name: sdd-rotate-phase` in `sdd-rotate-phase/SKILL.md`
3. **Trigger phrase:** `/rotate-phase-sdd` → `/sdd-rotate-phase` in `sdd-rotate-phase/SKILL.md`
4. **All active cross-references** — install scripts (`install.sh`, `install.ps1`), `README.md`,
   `CONTRIBUTING.md`, `specs/spec-index.md`, `specs/plan.md`, `specs/constitution.md`, and any
   other file that contains an active reference to `rotate-phase-sdd`.
5. **Frozen historical snapshots** — references inside completed phase snapshots (e.g.,
   `specs/phase-snapshots/`) that record executed history **must not** be rewritten; any such
   occurrences are intentionally left unchanged and must be documented inline.

### Scope and Behavior Impact

This rename is **purely cosmetic**. The skill's workflow behavior, pipeline steps, document
structure, and integration contracts are unchanged:

- All phase rotation workflow steps (snapshot creation, plan trimming, branch/PR operations) remain
  identical.
- The sub-steps added for plan snapshot format and root plan trimming are preserved verbatim.
- The trigger phrase is updated but no underlying capability is added or removed.
- No version bump is required beyond the standard cross-reference update pass.

### Alternatives Considered

1. **Keep `rotate-phase-sdd`** — Rejected. The inverted prefix actively harms discoverability and
   breaks the alphabetical `sdd-*` grouping. The cost of correcting it grows with each new
   cross-reference added, so earlier is better. The DEC-037 precedent for `status-sdd` makes this
   the natural next correction.
2. **Rename to `sdd-phase-rotate`** — Rejected. The word order `sdd-phase-rotate` is less natural
   than `sdd-rotate-phase` and diverges from the verb-first pattern used in sibling skills
   (`sdd-docs`, `sdd-status`, `sdd-validate`). `sdd-rotate-phase` is concise, consistent, and
   immediately communicates the action.
3. **Alias only (keep both names)** — Rejected. Dual-naming creates maintenance overhead and
   ambiguity in the spec index. A clean cut is preferable for a cosmetic rename with no behavior
   change, consistent with the approach taken in DEC-037.

### Consequences

- Task T24-05 implements the directory move and all cross-reference updates.
- Frozen phase snapshots that reference `rotate-phase-sdd` are intentionally preserved; any such
  occurrences are noted in T24-05's execution log.
- After T24-05 merges, `rotate-phase-sdd` has no active references and the rename is complete.
- `specs/spec-index.md` is updated in T24-05 to reflect the new skill name.

---

## DEC-040: `sdd-rotate-phase` persona reuse evaluation — snapshot commit and PR creation delegate strategy

- **Date:** Phase 24 (Workstream E)
- **Status:** Accepted
- **Scope:** Architecture — agent persona evaluation for `sdd-rotate-phase` pipeline
- **Related Docs:** [`plan.md §Phase 24 Workstream E`](plan.md), [`tasks.md T24-03`](tasks.md), [`tasks.md T24-18`](tasks.md), [`DEC-008`](#dec-008-mandatory-persona-creator-consultation-for-agent-persona-files), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-022`](#dec-022-quick-commit-agent-persona--headless-commit-delegate), [`DEC-026`](#dec-026-persona-architecture-decision--two-focused-gitgh-personas), [`DEC-038`](#dec-038-sdd-status-persona-reuse-evaluation--status-commit-delegate-strategy), [`DEC-039`](#dec-039-rename-skill-rotate-phase-sdd--sdd-rotate-phase)

### Context

Phase 24 Workstream E requires evaluating whether existing agent personas can handle the snapshot
commit and PR creation steps in the `sdd-rotate-phase` workflow, and whether a dedicated
phase-rotation persona adds value.

The `sdd-rotate-phase` commit pipeline occurs at **Step 5** of `sdd-rotate-phase/SKILL.md` and is
a **four-step sequence** that follows snapshot creation (Step 3) and root-file rotation (Step 4):

1. **Step 5.1** — Stage all rotation changes: `git add specs/ CHANGELOG.md`.
2. **Step 5.2** — Commit: `git commit -m "chore(phase-XX): complete phase XX — rotate to phase NN+1"`.
3. **Step 5.3** — Optionally tag: `git tag -a v<version> -m "..."` + `git push origin v<version>`.
4. **Step 5.4** — Push: `git push origin <branch>`; optionally open a phase-completion PR via
   `github-cli`.

The snapshot file writes in Step 3 are already delegated to `agent_personas/sdd-snapshot-agent.yaml`.
The evaluation here is scoped to the **Step 5 commit, push, and optional PR operations only**.

Candidate personas evaluated (as specified in T24-03):

- `agent_personas/git-workflows-runner.yaml` — headless local Git hygiene checker
- `agent_personas/gh-workflows-runner.yaml` — headless GitHub remote operations reporter

The DEC-017 three-criterion framework is applied to each candidate:

1. **Isolation benefit** — does delegation isolate side-effects from the parent context?
2. **Context size savings** — does offloading save meaningful context tokens?
3. **Idempotency** — is re-running the delegated operation safe?

Additionally, a new `agent_personas/sdd-rotate-phase-agent.yaml` persona is evaluated against the
DEC-017 prerequisite criteria: **distinct role, distinct tool set, and distinct output schema**.

---

### Evaluation

#### `agent_personas/git-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable to Step 5 — `git-workflows-runner` is a read-only check persona scoped to `validate_commit.sh` and `clean_branches.sh --dry-run`. It cannot stage files, write a commit, push to a remote, or create a version tag. No Step 5 side-effect can be delegated to it. |
| Context size savings | ❌ None. The three `execute_command` calls for `git add`, `git commit`, and `git push` produce minimal output. A pre-commit lint pass via `git-workflows-runner` would add a full subagent round-trip without performing the write operations that Step 5 requires. |
| Idempotency | ✅ Pass — all `git-workflows-runner` operations are inherently idempotent (read-only). However, idempotency alone does not justify delegation when isolation benefit and context savings are both absent and the persona cannot perform the required work. |

**Verdict: No-go.** `git-workflows-runner` is scoped to local Git hygiene checks and is
explicitly forbidden from writing, staging, committing, pushing, or tagging. It cannot fulfil
any Step 5 operation in the `sdd-rotate-phase` workflow. This verdict is consistent with the
same finding reached in DEC-030, DEC-033, DEC-034, DEC-035, DEC-036, and DEC-038.

---

#### `agent_personas/gh-workflows-runner.yaml`

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ❌ Not applicable — `gh-workflows-runner` is an explicitly read-only remote status reporter. It runs `gh pr list`, `gh issue list`, `gh run list`, and `gh release list`. It cannot push code, create branches, open PRs with content, or issue any write command to GitHub. The optional PR creation at Step 5.4 is an inline `gh pr create` call, not a repository-audit query. |
| Context size savings | ❌ None. The `sdd-rotate-phase` Step 5 does not perform PR audits, CI run checks, issue backlog queries, or release readiness assessments. None of `gh-workflows-runner`'s six output fields (`open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`, `blocking_issues`, `recommendations`) map to any Step 5 operation. |
| Idempotency | ✅ Pass — all `gh-workflows-runner` operations are read-only and inherently idempotent. Idempotency alone does not justify delegation when the persona is entirely out of scope. |

**Verdict: No-go.** `gh-workflows-runner` is entirely out of scope for the `sdd-rotate-phase`
Step 5 pipeline. It monitors remote repository state but cannot perform any write operation that
Step 5 requires. This verdict is consistent with DEC-033, DEC-034, DEC-035, DEC-036, and DEC-038.

---

#### Proposed `agent_personas/sdd-rotate-phase-agent.yaml`

A new persona would be responsible for accepting a phase number, commit message, optional version
tag, and branch name, then performing `git add specs/ CHANGELOG.md`, `git commit`, optional
`git tag` + `git push origin <tag>`, `git push origin <branch>`, and optional `gh pr create` on
behalf of the `sdd-rotate-phase` skill.

Evaluation against DEC-017 prerequisites (distinct role, distinct tool set, distinct output
schema) and the three delegation criteria:

**Distinct role assessment:**

`quick-commit-agent` already performs `git add` + `git commit` + `git push` and returns a
four-field structured result (`commit_sha`, `pushed_branch`, `push_outcome`, `error`). The
Step 5.1–5.2–5.4 sequence (stage → commit → push) is functionally identical to what
`quick-commit-agent` does. The only candidate differentiator for a phase-rotation persona is
the **optional `git tag` step** (Step 5.3) and the **optional `gh pr create` call** (Step 5.4).

However:

- The version tag is conditional on `specs/plan.md` designating a release tag for this phase.
  Most phase rotations do not produce a version tag. Encoding this conditional logic into a
  dedicated persona adds complexity without providing a distinct role boundary; the parent skill
  already holds the plan context needed to decide whether tagging applies.
- The `gh pr create` call is an optional inline `github-cli` invocation already documented in
  `sdd-rotate-phase/SKILL.md §Step 5.4`. It is a single command, not a monitoring workflow,
  and does not benefit from subagent isolation.
- The combined workload (stage + commit + tag? + push + pr?) describes an optional pipeline
  variation, not a stable distinct role. **No distinct role.**

**Distinct tool set assessment:**

A phase-rotation commit persona would require `execute` tools — identical to `quick-commit-agent`.
The optional tag push uses `git push origin <tag>`, which is within the same `execute` tool scope.
The optional PR creation uses `gh pr create`, which is also an `execute` call. No tool group or
capability beyond `execute` is needed that `quick-commit-agent` does not already hold.
**No distinct tool set.**

**Distinct output schema assessment:**

`quick-commit-agent` returns `commit_sha`, `pushed_branch`, `push_outcome`, and `error` — the
four fields the `sdd-rotate-phase` skill needs to confirm Step 5 completion and build its Step 6
report. The optional tag push result could be appended as a fifth field, but this is a minor
schema extension, not a fundamentally distinct schema. A thin wrapper adding one optional field
does not satisfy the "distinct output schema" criterion.
**No distinct output schema.**

**Delegation criteria:**

| Criterion | Assessment |
|-----------|-----------|
| Isolation benefit | ✅ Conditional pass — delegating stage + commit + push to a headless agent does isolate commit side-effects from the parent context. However, `quick-commit-agent` already provides this isolation with an identical interface for the core step. A new persona would duplicate `quick-commit-agent` rather than provide new isolation value. |
| Context size savings | ✅ Conditional pass — offloading three git commands keeps the parent free from intermediate command output. Again, `quick-commit-agent` already provides this. A new persona offers no additional savings. |
| Idempotency | ✅ Pass — the same atomic commit-then-push pattern applies. The optional tag push is also idempotent if the tag does not yet exist. `quick-commit-agent`'s non-fast-forward guard handles push failures correctly. |

**Verdict: No-go.** A `sdd-rotate-phase-agent` persona fails all three DEC-017 preconditions
(distinct role, distinct tool set, distinct output schema). `agent_personas/quick-commit-agent.yaml`
already covers the stage + commit + push role, tool set, and output schema without modification.
The optional tag and PR steps are thin conditional additions that do not justify a new persona.
Creating a second persona for substantively the same job would produce an unmaintainable duplicate,
consistent with the same verdict reached in DEC-038 for `status-commit-agent`. Task T24-18 is
**marked N/A**.

---

### Decision

**Reuse verdict for existing personas:**

1. **`agent_personas/git-workflows-runner.yaml`** — ❌ **No reuse.** Read-only commit-lint and
   branch-audit scope does not overlap with any write operation in the `sdd-rotate-phase` Step 5
   pipeline. Adding it as a pre-commit lint gate is redundant overhead with no benefit.

2. **`agent_personas/gh-workflows-runner.yaml`** — ❌ **No reuse.** Remote GitHub monitoring operations
   are entirely out of scope for a phase-rotation commit workflow.

**Reuse verdict for `agent_personas/quick-commit-agent.yaml`:**

3. **`agent_personas/quick-commit-agent.yaml`** — ✅ **Optional reuse for Steps 5.1–5.2–5.4 (stage +
   commit + push).** The `sdd-rotate-phase` skill MAY delegate these steps to `quick-commit-agent`
   via `spawn_subagent` when: (a) the commit message has been determined (typically the fixed
   `chore(phase-XX): ...` format), and (b) the staged files are known (`specs/` and `CHANGELOG.md`).
   This delegation is **optional**: the three git commands are short enough to execute inline
   without meaningful context inflation. When tagging is required, the tag commands MUST be
   executed inline by the parent skill before or after the `quick-commit-agent` subagent call,
   since `quick-commit-agent` does not support `git tag` operations.

**New persona verdict:** ❌ **No-go for `agent_personas/sdd-rotate-phase-agent.yaml`.** The persona fails
all three DEC-017 preconditions. `quick-commit-agent` already covers the role, tool set, and
output schema for the core commit-and-push steps. The optional tag and PR-creation steps are
handled inline by the parent skill without requiring a dedicated persona. Task T24-18 is
**marked N/A**.

### Alternatives Considered

- **Reuse `git-workflows-runner` as a pre-commit validation gate** — Rejected. `sdd-rotate-phase`
  derives the commit message from a fixed template (`chore(phase-XX): ...`); format validation
  is trivially satisfied inline. A blocking external validation pass adds subagent overhead with
  no context savings.
- **Reuse `gh-workflows-runner` to verify remote push succeeded** — Rejected. Post-push remote
  state verification is outside the scope of a phase-rotation commit workflow. `git push` exit
  codes provide sufficient success/failure signal inline.
- **New `sdd-rotate-phase-agent` with tag support added to `quick-commit-agent`'s schema** —
  Rejected. Encoding the optional tag step into a persona (whether new or as an extension to
  `quick-commit-agent`) adds interface complexity for a step that is conditional on plan metadata
  the parent skill already holds. Inline execution of the tag commands is clearer and simpler.
- **New `sdd-rotate-phase-agent` with PR-creation baked in** — Rejected. PR creation is a
  single `gh pr create` call that the parent skill can issue inline after the push. Delegating a
  single CLI command to a subagent provides no context savings and introduces an extra failure
  surface.

### Consequences

- Task T24-18 (`agent_personas/sdd-rotate-phase-agent.yaml` or equivalent) is **N/A** — no new
  phase-rotation persona will be created.
- `sdd-rotate-phase/SKILL.md` (T24-05) MAY document an optional subagent delegation of
  Steps 5.1–5.2–5.4 to `agent_personas/quick-commit-agent.yaml`, following DEC-017 delegation conditions
  and DEC-030/DEC-038's established precedent.
- When a version tag is required, the parent skill handles the `git tag` + `git push origin <tag>`
  commands inline, before or after delegating the main commit-and-push to `quick-commit-agent`.
- No new agent persona files are created as part of this decision.

---

## DEC-041: Repository rename — `sdd-workflow` → `sdd-workflower-agent`

- **Date:** Phase 25
- **Status:** Accepted
- **Scope:** Repository / Infrastructure
- **Related Docs:** [`tasks.md`](tasks.md), [`plan.md`](plan.md), [`specs/phases/README.md`](phases/README.md)

### Context

The repository has accumulated a set of skills centred on the `sdd-workflower` agent mode identity.
The current name `sdd-workflow` is generic and no longer reflects the product scope: the repository
now houses the full suite of skills and personas that power the `sdd-workflower` agent. Aligning the
GitHub remote name with the mode identity makes the repository easier to discover, cite, and
cross-reference in external documentation.

### Decision

Rename the GitHub remote repository from `sdd-workflow` to `sdd-workflower-agent`.

- **Old name:** `sdd-workflow`
- **New name:** `sdd-workflower-agent`
- **Scope of change:**
  - GitHub remote repository name (T25-02)
  - Local `.git/config` remote URL (T25-03)
  - All active in-repo string references — `README.md`, `CHANGELOG.md`, live `specs/` docs,
    skill `SKILL.md` files, agent YAML files, shell scripts, and CI configuration (T25-04)
- **Intentionally excluded from the string update:**
  - Frozen phase snapshots under `specs/phases/phase-XX/` — these are historical records and
    must not be retroactively modified. A note is added to `specs/phases/README.md` documenting
    the rename so readers understand why snapshots still reference the old name.

### Alternatives Considered

1. **Keep `sdd-workflow`** — Rejected. The name is misleading; the repository ships agent skills
   and personas, not a generic workflow library.
2. **Rename to `sdd-workflower`** (without `-agent` suffix) — Rejected. The `-agent` suffix
   distinguishes the skill/persona repository from a hypothetical future package of the same name
   and is consistent with the existing `sdd-workflower` mode identifier.
3. **Rename to `sdd-skills`** — Rejected. Too broad; does not communicate the `sdd-workflower`
   identity or the SDD-specific scope.

### Consequences

- GitHub automatically creates a redirect from the old URL for an unspecified period; dependent
  users with remotes pointing at `sdd-workflow` will continue to work until the redirect expires.
- CI badge URLs embedded in `README.md` break immediately after the rename and must be updated in
  the same workstream (T25-04).
- Any external documentation or bookmarks pointing to the old GitHub URL will eventually stop
  resolving and must be updated separately.
- Frozen `specs/phases/` snapshots permanently retain the old repository name; `specs/phases/README.md`
  carries an explanatory note so auditors are not confused.
- All active in-repo references are updated as part of the Phase 25 workstream (T25-04).

---

## DEC-042: Source directory rename — `agent_personas/` → `agent_personas/`

- **Date:** Phase 25
- **Status:** Accepted
- **Scope:** Repository / Structure
- **Related Docs:** [`tasks.md`](tasks.md), [`plan.md`](plan.md), [`constitution.md`](constitution.md), [`spec-index.md`](spec-index.md)

### Context

The repository contains a top-level `agent_personas/` directory that stores agent persona YAML definitions.
The directory name `agent_personas/` is ambiguous and easily conflated with executable agents, autonomous
processes, or subagent runners. In reality, the files in this directory are declarative persona
specifications (YAML metadata, system instructions, and tool restrictions) designed to be loaded by Bob.

Renaming `agent_personas/` to `agent_personas/` establishes clear terminology across the codebase, distinguishing
declarative persona definitions from actual agent runtime execution.

### Decision

Rename the top-level repository source directory from `agent_personas/` to `agent_personas/`.

- **Old path:** `agent_personas/`
- **New path:** `agent_personas/`
- **Scope of change:**
  - Git rename of directory and all persona YAML files (`git mv agents agent_personas`)
  - Update repository source path references in `install.sh`, `install.ps1`, `docs/INSTALL.md`
  - Update specifications, documentation, and references across `specs/` and skill companion files
- **Install target explicitly unchanged:**
  - The Bob target directory remains `~/.bob/agents/` (or platform equivalent).
  - The rename applies only to the in-repository source directory name (`agent_personas/`), preserving
    exact compatibility with Bob's persona loading convention at `~/.bob/agents/`.

### Alternatives Considered

1. **Keep `agents/`** — Rejected. Does not convey that the directory houses declarative persona
   definitions and conflicts with standard terminology distinguishing agents from personas.
2. **Rename to `personas/`** — Rejected. Less explicit than `agent_personas/` and diverges from the
   established convention used in skills (`persona-creator`).
3. **Change the install target path as well (`~/.bob/agents/`)** — Rejected. Bob expects
   agent definitions in `~/.bob/agents/`. Changing the target path would break user configurations
   and Bob platform expectations.

### Consequences

- All persona YAML files are located under `agent_personas/` in the repository root.
- Installation scripts (`install.sh`, `install.ps1`) copy from `agent_personas/` to `~/.bob/agents/`.
- All active repository documentation and path references are updated to reference `agent_personas/`.
- Historical snapshot records under `specs/phases/` remain untouched.

---

## DEC-043: Deprecate `task-run` and `release-run` skills — coverage by `sdd-workflower` mode

- **Date:** Phase 25
- **Status:** Accepted
- **Scope:** Skill Deprecation / Architecture
- **Related Docs:** [`plan.md §Phase 25`](plan.md), [`tasks.md T25-43–T25-44`](tasks.md), [`specs/validation.md §Goal 6`](validation.md), [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml)

### Context

The `task-run` and `release-run` skills were originally written as standalone orchestration
pipelines — `task-run` for the implement → verify → confirm → commit + PR workflow, and
`release-run` for the prepare → review pause → publish workflow. Over the course of Phase 25,
the `sdd-workflower` agent mode was introduced and explicitly covers both pipelines.

Before removing the skill directories, the following coverage proof checks must pass:

| Coverage Gate | Evidence Command |
|---------------|-----------------|
| Mode YAML contains explicit `task-run` pipeline steps | `grep -q "task-run" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML contains `task-run` trigger phrases | `grep -q "task-run" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML contains explicit `release-run` pipeline steps | `grep -q "release-run" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML contains `release-run` trigger phrases | `grep -q "release-run" modes/sdd-workflower.yaml && echo pass` |

All four gates are confirmed passing as of the Phase 25 workstream (see `specs/validation.md`
Goal 6 for the full gate set).

### Decision

Remove `skills/task-run/` and `skills/release-run/` from the repository. The `sdd-workflower`
mode (`modes/sdd-workflower.yaml`) provides full functional coverage for both pipelines:

- **`task-run` replacement:** The mode's `whenToUse` section documents the full
  implement → verify → confirm → commit + PR pipeline. Trigger phrases `"task-run"`,
  `"run task T-01 end to end"`, `"implement T-01"` and equivalent phrases are preserved verbatim
  in `modes/sdd-workflower.yaml` for backward compatibility.

- **`release-run` replacement:** The mode's `whenToUse` section documents the full
  prepare → review pause → publish pipeline. Trigger phrases `"release-run"`, `"cut a release"`,
  `"do the full release"`, `"/release-run"` and equivalent phrases are preserved verbatim
  in `modes/sdd-workflower.yaml` for backward compatibility.

Migration path: users who previously invoked `/task-run` or `/release-run` as skills should
activate the `sdd-workflower` mode instead. The mode's trigger phrases are a superset of the
skill trigger phrases.

### Alternatives Considered

- **Retain the skills as thin wrappers that activate the mode** — Rejected. Maintaining two
  separate SKILL.md files whose sole purpose is to redirect to the mode adds maintenance
  surface without adding value. The mode's `whenToUse` and trigger phrases are sufficient
  discovery and migration signals.
- **Keep both skills indefinitely** — Rejected. Retaining deprecated skills alongside their
  mode replacements creates ambiguity about which to use, inflates `install.sh` SKILL_DIRS,
  and adds unnecessary files to every user's `~/.bob/skills/` directory.

### Consequences

- `skills/task-run/` and `skills/release-run/` are deleted via `git rm -r` in T25-44.
- `install.sh` SKILL_DIRS list is updated to remove both entries (T25-45).
- SPEC-008 (`task-run`) and SPEC-011 (`release-run`) in `specs/spec-index.md` are updated to
  status `Removed` (T25-49).
- The `CHANGELOG.md` migration note for Phase 25 documents the deprecation and migration path.
- All four Goal 6 coverage gates in `specs/validation.md` must pass before T25-44 executes.

---

## DEC-044: Repository identity standardization — "sdd-workflower agent for Bob"

- **Date:** Phase 26
- **Status:** Accepted
- **Scope:** Repository Identity / Terminology
- **Related Docs:** [`plan.md §Phase 26 Workstream A`](plan.md), [`tasks.md T26-01–T26-05`](tasks.md), [`audit-t26-01.md`](audit-t26-01.md), [`spec-index.md SPEC-136`](spec-index.md)

### Context

Following the Phase 25 repository rename (`sdd-workflow` → `sdd-workflower-agent`, DEC-041) and the
introduction of the `sdd-workflower` agent mode, the repository contains three distinct layers:

1. **Custom mode** — `modes/sdd-workflower.yaml` — the Bob mode definition that activates SDD
   orchestration behaviours.
2. **Skills collection** — `skills/` — twenty-plus SKILL.md files that Bob loads on demand.
3. **Agent personas** — `agent_personas/` — declarative YAML persona specs for subagents.

Despite this three-layer structure, active files and documentation inconsistently describe the
repository as a "skill set", an "isolated mode", a "workflow library", or a mixture of the above.
The T26-01 audit confirmed that all 168 active-file occurrences of the identity string are
technically correct (`sdd-workflower`, `sdd-workflower-agent`) but that descriptive prose does not
consistently communicate the full bundle identity.

A single, precise identity statement is needed to anchor all downstream terminology work (T26-03
through T26-05) and to give readers a consistent mental model when installing, configuring, or
extending the repository.

### Decision

Standardize the repository identity across all active files as:

> **"the sdd-workflower agent for Bob"** — a coherent bundle of a custom mode, a skills
> collection, and agent personas for subagents.

The three sub-components are always listed in this order (mode → skills → personas) and always
described in project-neutral terms. No file shall introduce a competing characterization (e.g.,
"skill set only", "isolated mode", "workflow library") unless it is a historical snapshot or
explicitly cited as a prior name.

Scope of the standardization:

| Layer | Canonical description |
|-------|-----------------------|
| Whole repository | "the sdd-workflower agent for Bob" |
| Mode component | "custom mode (`modes/sdd-workflower.yaml`)" |
| Skills component | "skills collection (`skills/`)" |
| Personas component | "agent personas for subagents (`agent_personas/`)" |

Files to be updated by downstream tasks: `README.md` (T26-03), `docs/INSTALL.md`, `install.sh`,
`install.ps1`, `skills/release-publish/references/install-script-guide.md` (T26-04),
`specs/spec-index.md`, `specs/requirements.md`, `CHANGELOG.md`, `docs/ARCHITECTURE.md`,
`release-notes/RELEASE_NOTES.md`, and referenced skill companion docs (T26-05).

Historical occurrences of `sdd-workflow` inside DEC-041 decision text are intentionally preserved
as accurate records of the prior repository name and are not subject to this decision.

### Alternatives Considered

1. **Describe the repository as "a skill set"** — Rejected. This omits the custom mode and agent
   personas, which are first-class deliverables. Users who only look at `skills/` will
   misunderstand the scope and miss the full installation.
2. **Describe the repository as "a custom Bob mode"** — Rejected. This omits the skills collection
   and agent personas, causing confusion about what `install.sh` actually deploys.
3. **Use the GitHub repository name (`sdd-workflower-agent`) as the primary identity** — Rejected.
   The GitHub name is a technical identifier; the human-readable description "sdd-workflower agent
   for Bob" is friendlier and matches the mode's display name and purpose.
4. **Allow each document to describe the repository independently** — Rejected. Inconsistency across
   active files (confirmed by T26-01 audit) is the root cause of the alignment workstream; leaving
   each author to choose their own description perpetuates the problem.

### Consequences

- All active non-frozen files updated by T26-03 through T26-05 must comply with the canonical
  description above. Non-compliance is a gate failure for T26-24 (repository-wide consistency check).
- The `README.md` introduction becomes the canonical "source of truth" prose for the identity
  statement; other files may paraphrase but must not contradict it.
- `specs/spec-index.md` SPEC-136 references this decision as the authority for identity alignment.
- Frozen phase snapshots under `specs/phases/` are exempt; they retain whatever language was
  current at the time they were written.
- The validation gate `grep -q "DEC-044" specs/decisions.md && echo pass` (see `specs/validation.md`)
  must pass as part of T26-24 and T26-25.

  ## DEC-045: Agent persona file extension — `.md` required; `.yaml`/`.yml` rejected {

  - **Status:** Accepted
  - **Date:** 2025-07-14
  - **Workstream:** Phase 27 — Agent Persona File Extension Migration (T27-03, T27-04)

  ### Context

  All agent persona files in `agent_personas/` were historically authored with a `.yaml`
  extension, matching the YAML frontmatter they contain. During Phase 27 (T27-03), all
  10 files were renamed from `.yaml` to `.md` to align with Bob's canonical agent-file
  convention (`~/.bob/agents/<name>.md`). Prior to T27-04, `scripts/validate_agent.py`
  accepted `.yaml`, `.yml`, and `.md` extensions, issuing only a soft warning for the
  first two. With the migration complete and no `.yaml` persona files remaining, the
  question was whether to tighten enforcement.

  The rationale for the canonical `.md` extension is:
  - Bob's runtime resolves agent personas by looking for `~/.bob/agents/<name>.md`;
    a `.yaml` file at that path is not loaded.
  - `.md` signals to contributors that the body (system prompt) is the primary content,
    not the frontmatter.
  - Accepting `.yaml` silently in the validator was a migration convenience that is no
    longer needed once all files are renamed.

  ### Decision

  **`scripts/validate_agent.py` must reject `.yaml` and `.yml` files with a hard error
  (exit code 1), not a warning.** The `.md` extension is the sole accepted extension
  for agent persona files in this repository.

  The error message instructs the author to rename the file:
  ```
  ❌ Error: File extension is '.yaml'; agent persona files must use '.md'.
             Rename the file: mv <name>.yaml <name>.md
  ```

  Any other non-`.md` extension continues to produce a warning (not an error), as it
  may represent a test fixture or draft under a temporary name.

  ### Alternatives Considered

  - **Keep `.yaml`/`.yml` as a warning (no code change)** — rejected. The migration is
    complete; a warning that fires on every old-format file provides no benefit and trains
    contributors to ignore warnings.
  - **Accept `.yaml`/`.yml` silently (remove the check entirely)** — rejected. Silent
    acceptance would allow broken personas (Bob cannot load `.yaml` at runtime) to pass
    validation undetected.

  ### Consequences

  - Any contributor who accidentally creates `agent_personas/<name>.yaml` will receive an
    immediate hard validation failure with a clear rename instruction.
  - Existing CI runs that invoke `validate_agent.py` on `.md` files are unaffected.
  - Historical references to `agent_personas/*.yaml` in frozen phase snapshots and
    `CHANGELOG.md` are read-only records and are not validated by this script.
  - The validation gate `grep -q "DEC-045" specs/decisions.md && echo pass` must pass
    as part of T27-16 (migration completeness confirmation).

  }

## DEC-046: T27-05 Audit — Classified `.yaml` persona reference inventory for active specs and docs

- **Status:** Accepted
- **Date:** 2025-07-15
- **Workstream:** Phase 27 — Workstream C (Active Specification and Documentation Reference Audit, T27-05)

### Context

T27-05 required a full scan of all active (non-frozen) files for references to `agent_personas/*.yaml`
or `agents/*.yaml` paths, with each occurrence classified as either a **forward-instruction reference**
(must be updated in T27-06) or a **historical record** (must be preserved).

The five in-scope files are: `README.md`, `specs/spec-index.md`, `specs/tasks.md`,
`specs/decisions.md`, and `docs/ARCHITECTURE.md`.

Frozen phase snapshots under `specs/phases/` and `CHANGELOG.md` are explicitly out of scope for
this audit.

### Decision

The following classified inventory is the authoritative input for T27-06.

---

#### README.md — 10 forward-instruction references

| Line | Occurrence | Classification |
|------|-----------|----------------|
| 72 | `[gh-workflows-runner](agent_personas/gh-workflows-runner.yaml)` | **FORWARD-INSTRUCTION** — live Markdown hyperlink in the Agent Personas table; file has been renamed to `.md` |
| 73 | `[git-workflows-runner](agent_personas/git-workflows-runner.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 74 | `[go-qa-runner](agent_personas/go-qa-runner.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 75 | `[python-qa-runner](agent_personas/python-qa-runner.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 76 | `[rust-qa-runner](agent_personas/rust-qa-runner.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 77 | `[quick-commit-agent](agent_personas/quick-commit-agent.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 78 | `[release-changelog-validator](agent_personas/release-changelog-validator.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 79 | `[release-qa-reviewer](agent_personas/release-qa-reviewer.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 80 | `[sdd-snapshot-agent](agent_personas/sdd-snapshot-agent.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |
| 81 | `[sdd-status-analyzer](agent_personas/sdd-status-analyzer.yaml)` | **FORWARD-INSTRUCTION** — live hyperlink |

Lines 60, 64, 94: references to `modes/sdd-workflower.yaml` — **NOT persona references; preserve unchanged.**

---

#### specs/spec-index.md — 5 forward-instruction references

| Line | Occurrence | Classification |
|------|-----------|----------------|
| 89 | `[agents/quick-commit-agent.yaml](../agents/quick-commit-agent.yaml)` in SPEC-051 row | **FORWARD-INSTRUCTION** — live hyperlink pointing to renamed artifact |
| 95 | `[agents/go-qa-runner.yaml](../agents/go-qa-runner.yaml)` in SPEC-057 row | **FORWARD-INSTRUCTION** — live hyperlink |
| 100 | `[agents/rust-qa-runner.yaml](../agents/rust-qa-runner.yaml)` in SPEC-062 row | **FORWARD-INSTRUCTION** — live hyperlink |
| 105 | `[agents/python-qa-runner.yaml](../agents/python-qa-runner.yaml)` in SPEC-067 row | **FORWARD-INSTRUCTION** — live hyperlink |
| 110 | `[agents/git-workflows-runner.yaml](../agents/git-workflows-runner.yaml)` and `[agents/gh-workflows-runner.yaml](../agents/gh-workflows-runner.yaml)` in SPEC-072 row | **FORWARD-INSTRUCTION** — two live hyperlinks |

Lines 172, 177, 179: references to `modes/sdd-workflower.yaml` — **NOT persona references; preserve unchanged.**
Lines 379, 439: backtick-quoted filenames inside SPEC description prose — **HISTORICAL RECORD; preserve unchanged** (these describe what was implemented in past phases).

---

#### specs/tasks.md — 0 forward-instruction references; all occurrences are historical records or task definitions

| Line | Occurrence | Classification |
|------|-----------|----------------|
| 26 | Overview paragraph: "migrating all persona filenames from `.yaml` to `.md`" | **HISTORICAL RECORD** — describes the migration goal; preserve |
| 108 | T27-03 Files list: the 10 `agent_personas/<name>.yaml` filenames | **HISTORICAL RECORD** — records the source filenames before rename; preserve |
| 113 | T27-03 Step 2: `git mv agent_personas/<name>.yaml agent_personas/<name>.md` | **HISTORICAL RECORD** — completed task step; preserve |
| 118 | T27-03 Verification: `ls agent_personas/*.yaml` returns no matches | **HISTORICAL RECORD** — completed verification criterion; preserve |
| 133 | T27-04 Verification: "No `.yaml` files remain in `agent_personas/`" | **HISTORICAL RECORD** — completed verification criterion; preserve |
| 148 | T27-05 Goal prose referencing `agent_personas/*.yaml` or `agents/*.yaml` | **HISTORICAL RECORD** — this task's own goal statement; preserve |
| 166–167 | T27-06 Verification grep commands | **FORWARD-INSTRUCTION** — these are the post-update verification checks that T27-06 must pass; no path update required (they are shell commands, not Markdown links) |
| 343 | T27-15 Verification: `ls agent_personas/*.yaml` returns no matches | **HISTORICAL RECORD** — future validation criterion referencing absence of `.yaml`; preserve |
| 356–359 | T27-16 Goal and Verification grep commands | **HISTORICAL RECORD** — references absence as the success criterion; preserve |

**Net: 0 Markdown link references requiring update in `specs/tasks.md`.**

---

#### specs/decisions.md — 0 forward-instruction references requiring path update; multiple historical records

The 163 occurrences of `agent_personas/<name>.yaml` in this file are distributed across decision
entries DEC-022 through DEC-045. Each entry documents reasoning and verdicts made when those personas
were first created (as `.yaml` files). All such occurrences fall into one of two sub-categories:

1. **Descriptive/contextual prose** — describes what was created or evaluated in a prior phase.
   Classification: **HISTORICAL RECORD; preserve unchanged.**

2. **Active delegation instructions** (e.g., "MUST delegate to `agent_personas/quick-commit-agent.yaml`
   via `spawn_subagent`") — these appear in DEC-027 (lines 1307, 1322, 1324), DEC-028 (lines 1388,
   1442, 1444, 1446, 1448, 1465, 1466), DEC-033 (line 1600), DEC-039 (line 2539, 2571), and
   DEC-040 (lines 2783, 2805, 2843).
   Classification: **FORWARD-INSTRUCTION** — these still instruct future behavior (delegation).
   However, **the path change is from `agent_personas/<name>.yaml` → `agent_personas/<name>.md`**
   and the surrounding decision prose records historical context. The convention for decision
   entries in this project is **append-only** (new entries supersede; old entries are not edited).
   Therefore, these forward-instruction occurrences inside closed decision entries are treated as
   **HISTORICAL RECORD; preserve unchanged** — the authoritative runtime delegation paths are
   corrected in the owning `SKILL.md` files (covered by T27-08), not by rewriting closed
   decision bodies.

**Net: 0 path edits required in `specs/decisions.md`.**

---

#### docs/ARCHITECTURE.md — 10 forward-instruction references + 2 prose forward-instruction occurrences

| Lines | Occurrence | Classification |
|-------|-----------|----------------|
| 73 | Comment: "10 headless subagent persona YAML files" | **FORWARD-INSTRUCTION** — describes current directory content; must be updated to "Markdown files" |
| 74–83 | Directory tree listing: 10 `<name>.yaml` filenames | **FORWARD-INSTRUCTION** — tree reflects the actual `agent_personas/` directory; all 10 entries must be updated to `.md` |
| 177 | Prose: "headless subagent YAML files located in `agent_personas/`" | **FORWARD-INSTRUCTION** — live architectural description; update "YAML files" to "Markdown files" |
| 181 | Table header: `Persona File (without .yaml)` | **FORWARD-INSTRUCTION** — table header references the old extension convention; update to `Persona File (without extension)` or `Persona File (.md)` |

---

### Summary of T27-06 update scope

| File | Forward-instruction count | Action required |
|------|--------------------------|-----------------|
| `README.md` | 10 | Update 10 Markdown link targets from `.yaml` to `.md` |
| `specs/spec-index.md` | 7 | Update 7 Markdown link targets from `.yaml` to `.md` in 5 table rows (SPEC-051, -057, -062, -067, -072) |
| `specs/tasks.md` | 0 | No Markdown link updates needed |
| `specs/decisions.md` | 0 | No edits; closed decision entries are historical records |
| `docs/ARCHITECTURE.md` | 12 | Update directory tree (10 filenames), update comment on line 73, update prose on line 177, update table header on line 181 |

**Total forward-instruction references to update in T27-06: 29**

### Consequences

- T27-06 may proceed immediately — all update targets are identified and classified.
- No historical records in any in-scope file require modification.
- Frozen phase snapshots under `specs/phases/` are out of scope and must not be edited.
- `CHANGELOG.md` is out of scope and must not be edited.
- The validation gate `grep -q "DEC-046" specs/decisions.md && echo pass` must pass
  as part of T27-16 (migration completeness confirmation).

---

## DEC-P28-01: Create missing `release-preflight-*` agent persona files

- **Date:** Phase 28
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md) WS-5, [`tasks.md`](tasks.md) T28-07, [`skills/release-publish/references/subagent-guide.md`](../skills/release-publish/references/subagent-guide.md)

### Context

`skills/release-publish/references/subagent-guide.md` references three agent persona names in its
`spawn_subagent` description blocks:

- `release-preflight-clean-tree`
- `release-preflight-tag-check`
- `release-preflight-test-suite`

None of these `.md` files existed in `agent_personas/`. This caused the CI opener check (WS-5
goal) to fail because the persona-name validation step requires that every referenced persona
has a corresponding `agent_personas/<name>.md` file.

This was flagged as DEC-NEEDED-P28-01 in `specs/plan.md` and required a resolution decision
before T28-07 could proceed.

### Decision

Create all three missing persona files in `agent_personas/`. Each persona is a focused, read-only
(plus `execute`) subagent that runs a single git or test command and returns a fixed three-section
output schema (Exit Code, Raw Output, Result). The personas match the behavior described in the
subagent guide exactly.

### Alternatives Considered

- **Remove the persona references from the subagent guide** -- Rejected. The guide describes
  real spawned subagents used in Step B2 of the manual release path. Removing them would leave
  the workflow undocumented and break the CI check in the opposite direction.
- **Rename the personas to match existing files** -- Rejected. No existing persona covers the
  narrow preflight-check responsibility; renaming would conflate unrelated concerns.
- **Mark the check as N/A in the subagent guide** -- Rejected. These are actively spawned
  personas; N/A is reserved for skills that genuinely do not use subagents.

### Consequences

- `agent_personas/release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and
  `release-preflight-test-suite.md` now exist and pass `python3 scripts/validate_agent.py`.
- The CI opener check (`scripts/ci-validate-openers.sh`, created in T28-09) can now validate
  `skills/release-publish/references/subagent-guide.md` without a missing-persona failure.
- T28-08 (repair non-compliant canonical openers) and T28-09 (create the CI script) may proceed.

---

## DEC-P29-01: Resolve `quick-commit` `uses_subagents` / `spawn_subagent` mismatch

- **Date:** Phase 29
- **Status:** Superseded (by DEC-P31-01)
- **Scope:** Skill Contract & Subagent Delegation
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md) T29-02 & T29-04, [`t29-01-skill-template-audit.md`](t29-01-skill-template-audit.md), [`skills/quick-commit/SKILL.md`](../skills/quick-commit/SKILL.md), [`skills/quick-commit/references/subagent-guide.md`](../skills/quick-commit/references/subagent-guide.md), [`agent_personas/quick-commit-agent.md`](../agent_personas/quick-commit-agent.md)

### Context

The T29-01 audit flagged a direct contradiction in `quick-commit`:

- Frontmatter declares `uses_subagents: true`.
- `skills/quick-commit/references/subagent-guide.md` (216 lines) defines an active canonical opener for `quick-commit-agent`, matching `agent_personas/quick-commit-agent.md`.
- However, `skills/quick-commit/SKILL.md` contains zero `spawn_subagent` references, states inline-only execution ("`quick-commit` does not spawn dedicated subagents. It operates inline."), and marks `### Subagent Usage Patterns` as `N/A — this skill runs entirely in the main context.`
- Additionally, `skills/quick-commit/references/subagent-guide.md` contains 6 non-compliant `agent_personas/` file path references (lines 147, 168, 212, and 214–216), violating the template rule that personas be referenced by name only.

This mismatch was raised as `DEC-NEEDED-P29-01` and blocks T29-04 alignment work for `quick-commit`.

### Decision

Keep `uses_subagents: true` in `skills/quick-commit/SKILL.md` and add mandatory `spawn_subagent` delegation to `quick-commit-agent` across:

- `## ⚠️ Mandatory Rules` (bold mandatory delegation row)
- The commit/push workflow delegation step
- `## Subagent Delegation` (inline prohibition, canonical `spawn_subagent` call block, persona check, verification, and max-2-attempts fallback)
- `## Companion Skills and Agent Personas` (replacing the `N/A` text in `### Subagent Usage Patterns`)

In addition, clean the 6 `agent_personas/` file path references in `skills/quick-commit/references/subagent-guide.md` so personas are referenced by name only, matching `templates/skills/references/subagent-guide.md` and `agent_personas/quick-commit-agent.md`.

### Alternatives Considered

- **Set `uses_subagents: false` and convert `references/subagent-guide.md` to a `Not applicable` stub** -- Rejected. `agent_personas/quick-commit-agent.md` already exists and is actively referenced by `sdd-status` and `quick-commit`'s subagent guide. Retiring delegated execution would discard an established persona contract and contradict the repository's delegation pattern.
- **Leave the mismatch documented as an exemption in `scripts/validate-skill.sh`** -- Rejected. Per `DEC-P29-02`, Phase 29 targets zero per-skill exemptions in `scripts/validate-skill.sh`.

### Consequences

- `quick-commit` becomes fully consistent across frontmatter (`uses_subagents: true`), `SKILL.md` body, `references/subagent-guide.md`, and `agent_personas/quick-commit-agent.md`.
- All 6 `agent_personas/` path leaks in `skills/quick-commit/references/subagent-guide.md` are removed so portability and template-hygiene checks pass cleanly.
- T29-04 may proceed with `quick-commit` delegation alignment.

### Verification & Exit Gates

- [x] Decision recorded and adoption scope confirmed (T29-02)
- [x] quick-commit SKILL.md delegates to quick-commit-agent via spawn_subagent and passes validate-skill.sh (T29-04)

---

## DEC-P29-02: Phase 29 template adoption scope across all 20 skills (including `persona-creator`, `skill-creator`, `github-cli`)

- **Date:** Phase 29
- **Status:** Partially Superseded (by DEC-P31-01 — subagent/companion rules retired; universal structural invariants remain active)
- **Scope:** Repository-wide Skill Standardization
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md) T29-02 through T29-12, [`t29-01-skill-template-audit.md`](t29-01-skill-template-audit.md), [`templates/skills/README.md`](../templates/skills/README.md)

### Context

The T29-01 audit evaluated all 20 skills under `skills/` against `templates/skills/` — including 3 skills outside the Phase 28 baseline (`github-cli`, `persona-creator`, `skill-creator`). It identified universal gaps (`## ⚠️ Mandatory Rules` 0/20, `ask_followup_question` 3/20, `## Subagent Delegation` 0/13, `## Operating Assumptions` 4/20, `references/*.md` `## Contents` TOCs 23/114), near-500-line headroom pressure on `persona-creator` (498), `skill-creator` (483), and `rust-qa` (475), missing `README.md`/`companion-skills.md`/`troubleshooting.md` files, 9 broken `references/*.md` links in `github-cli`, and a duplicate singular `skills/git-workflows/reference/` directory.

This required an explicit decision (`DEC-NEEDED-P29-02`) on whether all 20 skills adopt universal template invariants, which template variant each skill maps to, which skills receive `references/file-output.md`, and how to handle `skills/git-workflows/reference/`.

### Decision

All 20 skills adopt the universal template invariants so `scripts/validate-skill.sh` requires **zero per-skill exemptions**:

- `## Operating Assumptions`
- `## ⚠️ Mandatory Rules` (with `ask_followup_question`, plus bold mandatory `spawn_subagent` offload row when `uses_subagents: true`)
- Normalized frontmatter (exact `metadata` key order, 3–5 `example_prompts`, trailing newline)
- `SKILL.md` ≤ 500-line budget (achieved via prose extraction into `references/` where needed)
- Bottom-placed `## Companion Skills and Agent Personas`
- Skill `README.md`, `references/companion-skills.md`, and `references/troubleshooting.md`
- `## Contents` TOCs in `references/*.md`

Template-variant assignment across the 20 skills:

- **Core variant (`SKILL.core.md` — `## Position in the Workflow` & `## Hand-off`):** 12 pipeline skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-implement`, `task-verify`, `task-commit`, `task-merge`, `release-prepare`, `release-publish`).
- **Specialized variant (`SKILL.specialized.md` — `## Use When`, `## Do Not Use When`, `## Routed From`):** 5 specialist skills (`go-qa`, `python-qa`, `rust-qa`, `git-workflows`, `github-cli`).
- **Base / Targeted variant (`SKILL.md` base — preserves specialized `STEP 0..N` workflows & bundled `scripts/`/`eval-viewer/`/`agents/` assets while extracting verbose prose to `references/`):** 3 skills (`quick-commit`, `persona-creator`, `skill-creator`).
- **`references/file-output.md` scope:** 4 artifact-writing planning/release skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `release-prepare`).
- **Deferred observation:** Duplicate `skills/git-workflows/reference/` directory (singular) is left untouched in Phase 29 to avoid breaking external references and tracked as a follow-up cleanup candidate.

### Alternatives Considered

- **Exclude `persona-creator` and `skill-creator` via validator exemptions** -- Rejected. External-origin skills can satisfy all universal structural invariants without rewriting their specialized `STEP 0..N` workflows or altering bundled `scripts/`, `eval-viewer/`, or `agents/` assets; keeping zero exemptions simplifies `scripts/validate-skill.sh` and CI maintenance.
- **Apply `references/file-output.md` to every skill that touches files (or copy upstream `~/support/` boilerplate verbatim)** -- Rejected. Only the 4 designated artifact-writing planning/release skills benefit from a dedicated, repo-adapted output contract; copying support-case boilerplate would introduce misleading non-repository conventions.
- **Delete `skills/git-workflows/reference/` during Phase 29** -- Rejected. External consumers or links may still point at the singular path; deferring cleanup keeps Phase 29 blast radius bounded and avoids breaking unverified external references.

### Consequences

- Every skill under `skills/` shares a uniform contract enforced by `scripts/validate-skill.sh` with zero per-skill exemptions.
- `persona-creator`, `skill-creator`, and `rust-qa` extract verbose inline prose to `references/` to accommodate required sections while staying ≤ 500 lines.
- `github-cli` resolves its 9 broken `references/*.md` links, adds missing `README.md` TOC/`companion-skills.md`/`troubleshooting.md`/`## Companion Skills`/trailing newline, and adopts `SKILL.specialized.md` sections.
- `skills/git-workflows/reference/` remains intact in Phase 29 and is recorded as a deferred follow-up cleanup candidate.
- The 20-skill Confirmed Adoption Scope matrix in `specs/t29-01-skill-template-audit.md` serves as the authoritative execution scope for T29-03 through T29-12.

### Verification & Exit Gates

- [x] Decision recorded and 20-skill Confirmed Adoption Scope matrix published (T29-02)
- [x] Mandatory Rules, Operating Assumptions, and Companion Skills applied across github-cli, persona-creator, and skill-creator (T29-05, T29-06)
- [x] Excess prose extracted so all 20 SKILL.md files are <= 500 lines and README/references completed (T29-07, T29-10)

---

## DEC-P29-03: Preserve flat `skills/<name>/` layout and leave `templates/skills/` unmodified in Phase 29

- **Date:** Phase 29
- **Status:** Accepted
- **Scope:** Repository Layout & Template Governance
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md) T29-02, T29-06, T29-11, T29-12, T29-13, [`t29-01-skill-template-audit.md`](t29-01-skill-template-audit.md), [`constitution.md`](constitution.md)

### Context

The canonical templates under `templates/skills/` originate from an upstream repository (`support-troubleshooter-agent`) and reference a tiered directory hierarchy (`skills/<tier>/<name>/` with `skills/core/` and `skills/specialized/`), upstream decision IDs, and support-domain examples. By contrast, `sdd-workflower-agent` uses a flat `skills/<skill-name>/` directory layout across all 20 skills, scripts, documentation, and installation flows.

This mismatch was raised as `DEC-NEEDED-P29-03` to clarify whether Phase 29 should reorganize `skills/` or rewrite `templates/skills/`.

### Decision

Retain the flat `skills/<skill-name>/` directory layout everywhere (never introduce `skills/core/` or `skills/specialized/` paths), leave `templates/skills/` unmodified in Phase 29 (keeping scope focused on `skills/`, `scripts/`, `docs/`, and `specs/`), and codify the flat-layout adaptation rule in `specs/constitution.md` and `skills/AGENT.md`.

### Alternatives Considered

- **Migrate `skills/` into `skills/core/` and `skills/specialized/`** -- Rejected. Moving 20 skill directories would break existing install scripts, documentation links, eval tooling, user invocations, and external references with zero functional benefit.
- **Rewrite `templates/skills/` in Phase 29 to strip upstream wording** -- Rejected. Editing the vendored template set widens Phase 29 scope unnecessarily and obscures upstream provenance when syncing future template revisions.

### Consequences

- All 20 skills remain at `skills/<skill-name>/`; template variants (`SKILL.core.md`, `SKILL.specialized.md`, `SKILL.md`) govern section structure and content only, never filesystem paths.
- `templates/skills/` remains untouched throughout Phase 29.
- `specs/constitution.md` and `skills/AGENT.md` will explicitly document the flat-layout adaptation rule (T29-13).
- Portability checks and CI gates verify zero `skills/core/` or `skills/specialized/` path leaks inside `skills/`.

### Verification & Exit Gates

- [x] Flat skills/<name>/ convention confirmed and templates/skills/ left unmodified in Phase 29 (T29-02)
- [x] Portability & CI checks confirm zero skills/core/ or skills/specialized/ leaks in skills/ (T29-06, T29-11, T29-12)

---

## DEC-P30-01: Standardize on `## Output Constraints` in custom-agent prompts with backward-compatible warning in `validate_agent.py`

- **Date:** Phase 30
- **Status:** Accepted
- **Scope:** Custom-Agent Prompt Format & Validator
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md) T30-03, T30-04, T30-05, T30-07, T30-08, T30-09

### Context

Custom-agent persona files under `agent_personas/*.md` previously ended with `## Canonical output schema`, whereas IBM Bob's `Settings → Agents` editor expects and preserves `## Output Constraints` as the final section heading in custom-agent prompts. Maintaining a divergent heading risks losing or mangling the output contract when personas are inspected or saved through the editor, and creates inconsistency between authoring docs, templates, persona files, and `scripts/validate_agent.py`.

### Decision

Standardize on `## Output Constraints` as the final section heading in every custom-agent persona prompt (embedding each persona's structured JSON/text contract inside it so IBM Bob's `Settings → Agents` editor preserves the section). In `validate_agent.py`, expect `## Output Constraints` (case-insensitive); if `## Output Constraints` is missing but `## Canonical output schema` is present, emit a soft deprecation warning rather than a hard error for backward compatibility.

### Alternatives Considered

- **Keep `## Canonical output schema` across all personas** -- Rejected. Diverges from IBM Bob's `Settings → Agents` editor convention, risking section loss or reformatting during round-trip editing.
- **Hard-fail immediately on `## Canonical output schema` in `validate_agent.py`** -- Rejected. Breaks backward compatibility with unmigrated or external persona files during and after transition when a soft deprecation warning communicates the migration path cleanly.

### Consequences

- `subagent-creator` documentation and templates adopt `## Output Constraints` as the canonical final section heading (T30-04, T30-05).
- All 13 `agent_personas/*.md` files migrate their final section heading to `## Output Constraints` while preserving each persona's structured JSON/text output contract (T30-07, T30-08).
- `scripts/validate_agent.py` accepts `## Output Constraints` (case-insensitive) and emits a soft deprecation warning if only the legacy `## Canonical output schema` heading is present (T30-05, T30-09).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T30-03)
- [x] subagent-creator docs and templates updated to ## Output Constraints (T30-04, T30-05)
- [x] All 13 agent_personas/*.md files migrated to ## Output Constraints (T30-07, T30-08)
- [x] validate_agent.py expects ## Output Constraints and warns on legacy ## Canonical output schema (T30-05, T30-09)

---

## DEC-P30-02: Relax `description` colon rule in `validate_agent.py` to valid YAML parsing

- **Date:** Phase 30
- **Status:** Accepted
- **Scope:** Custom-Agent Validator (`validate_agent.py`)
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md) T30-03, T30-05, T30-09

### Context

`scripts/validate_agent.py` previously enforced a legacy hard error whenever the `description` frontmatter field contained a colon (`:`). That overly broad check rejected completely valid YAML — including quoted strings and folded/literal block scalars (`>`, `>-`, `|`) — that legitimately use colons for clarity and structured routing hints.

### Decision

Relax the legacy hard error on any `:` in `description`. Rely on `yaml.safe_load` to catch genuinely invalid YAML syntax. When YAML parses validly (e.g., quoted string or folded/literal block scalar `>` / `>-` / `|`), do NOT hard-error on `:`; emit a soft warning only if a raw single-line unquoted `description:` line contains a colon after the key separator (which could break naive parsers).

### Alternatives Considered

- **Retain the hard error on any `:` in `description`** -- Rejected. Forces awkward phrasing in valid YAML frontmatter and falsely flags safe quoted strings and block scalars.
- **Remove all colon checks without warning on raw unquoted single-line colons** -- Rejected. Naive line-based parsers can still misparse unquoted single-line values containing `:`, so a soft warning preserves interoperability guidance without blocking valid YAML.

### Consequences

- Genuinely invalid YAML in `description` continues to fail validation via `yaml.safe_load`.
- Valid YAML descriptions containing colons (quoted strings or `>` / `>-` / `|` block scalars) pass without error.
- Raw single-line unquoted `description:` lines containing a colon after the key separator emit a soft warning rather than a hard error.
- Unit tests in `scripts/tests/test_validate_agent.py` cover quoted/block colons and unquoted colon warnings (T30-09).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T30-03)
- [x] validate_agent.py accepts valid YAML descriptions containing colons and warns only on raw unquoted single-line colons (T30-05, T30-09)
- [x] Unit tests in scripts/tests/test_validate_agent.py cover quoted/block colons and unquoted colon warnings (T30-09)

---

## DEC-P30-03: Keep `release-qa-reviewer.md` and `sdd-snapshot-agent.md` standalone (no `skill` group)

- **Date:** Phase 30
- **Status:** Accepted
- **Scope:** Custom-Agent Personas (`release-qa-reviewer.md`, `sdd-snapshot-agent.md`) & Tool Groups
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md) T30-06, T30-08

### Context

During Phase 30 planning, `DEC-NEEDED-P30-03` flagged `agent_personas/release-qa-reviewer.md` and `agent_personas/sdd-snapshot-agent.md` for verification of whether either persona invokes its parent/calling skill (`release-publish`, `github-cli`, or `sdd-rotate-phase`) or depends on skill templates/rules, and therefore whether either should add `skill` to its migrated `groups:` list.

An inspection of both persona definitions alongside `skills/release-publish/SKILL.md` (and `references/subagent-guide.md`), `skills/sdd-rotate-phase/SKILL.md` (and `references/subagent-guide.md`), and `skills/sdd-rotate-phase/templates/` (`notes.md.template`, `phase-snapshot-manifest.md`, `plan-snapshot.md`, `rotation-commit-message.md`) found:

- **`release-qa-reviewer.md`** runs four self-contained shell checks (`git ls-remote --tags origin refs/tags/<VERSION>`, `gh release view <VERSION> --json tagName,publishedAt,url 2>&1`, `grep -m1 '^## \[' CHANGELOG.md`, and `grep -c '<VERSION>'` on `install.sh`/`install.ps1`) using the target `<VERSION>` and project context passed inline by the caller. It never invokes any skill script, template, or reference file. (In addition, `skills/release-publish/SKILL.md` and its `references/subagent-guide.md` currently only delegate to the three `release-preflight-*` personas and do not spawn `release-qa-reviewer`.)
- **`sdd-snapshot-agent.md`** writes four frozen snapshot files (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) into `specs/phases/phase-<NN>/` from inline content in Mode A (primary — zero file reads) or from root `specs/` files in Mode B (interactive). It never reads or invokes any skill template, script, or reference file; `skills/sdd-rotate-phase` owns `templates/` and handles orchestration, plan trimming, and `CHANGELOG.md` updates on the parent thread.

### Decision

Keep both `release-qa-reviewer.md` and `sdd-snapshot-agent.md` **standalone** without adding `skill` to their `groups:` frontmatter during the Phase 30 migration (T30-08):

- `agent_personas/release-qa-reviewer.md` → multi-line `groups:` containing `read` and `execute` only (no `skill` group, no `use_skill(...)` guidance).
- `agent_personas/sdd-snapshot-agent.md` → multi-line `groups:` containing `read` and `edit` only (no `skill` group, no `use_skill(...)` guidance).

### Alternatives Considered

- **Add `skill` to `groups:` for `release-qa-reviewer.md` (invoking `release-publish` or `github-cli`)** -- Rejected. The persona executes four fixed, self-contained shell commands on inline caller context and has no need for skill workflows, expanding its tool surface without benefit.
- **Add `skill` to `groups:` for `sdd-snapshot-agent.md` (invoking `sdd-rotate-phase` templates/rules)** -- Rejected. In its primary Mode A (`spawn_subagent`), the persona performs no reads and writes caller-supplied content directly into `specs/phases/phase-<NN>/`. Template assembly and rotation orchestration belong strictly to the calling `sdd-rotate-phase` skill.

### Consequences

- Both personas migrate in T30-08 with minimal, least-privilege multi-line `groups:` (`[read, execute]` and `[read, edit]`, respectively).
- Neither persona adds `use_skill(...)` instructions or couples its execution context to parent skill bodies.
- Parent skills retain ownership of templates (`skills/sdd-rotate-phase/templates/`), workflow orchestration, and post-return verification.
- Separate note (out of scope for T30-06/T30-08): `skills/release-publish/SKILL.md` and its `references/subagent-guide.md` do not currently reference `release-qa-reviewer`; wiring it into a post-publish verification step can be tracked separately if desired.

### Verification & Exit Gates

- [x] Audited release-qa-reviewer.md, sdd-snapshot-agent.md, and calling skills; decision recorded (T30-06)
- [x] release-qa-reviewer.md and sdd-snapshot-agent.md migrated to standalone multi-line groups per DEC-P30-03 (T30-08)

---

## DEC-047: Use single-line inline strings for frontmatter `description` (no `>-` block scalars)

- **Date:** Post-Phase 30
- **Status:** Accepted
- **Scope:** SKILL.md frontmatter, Custom-Agent Personas (`agent_personas/*.md`), skill templates, `skill-creator`, `subagent-creator`
- **Related Docs:** [`constitution.md`](constitution.md) §1.1, §2.3, §7.6, §9.2 (v1.14); [`DEC-P30-02`](#dec-p30-02-relax-description-colon-rule-in-validate_agentpy-to-valid-yaml-parsing); [`../CONTRIBUTING.md`](../CONTRIBUTING.md)

### Context

`constitution.md` §1.1 and `CONTRIBUTING.md` required SKILL.md `description` values to use the
YAML folded block scalar `>-`, and §2.3 / `DEC-P30-02` recommended `>-` for persona descriptions
containing colons. As a result, every SKILL.md, agent persona, skill template, and the
`skill-creator` / `subagent-creator` guidance and scaffolding used `>-` (or `>`) multi-line
descriptions.

The official IBM Bob documentation for
[agent personas](https://bob.ibm.com/docs/ide/configuration/agent-personas) and
[skills](https://bob.ibm.com/docs/ide/features/skills) shows `description` as a single-line
inline string in all examples. Folded block scalars also add a trailing newline when `>` is used,
and are harder for naive line-based parsers to read.

### Decision

All frontmatter `description` values (and other frontmatter string values such as
`metadata.short_description`) in SKILL.md files, agent personas, and authoring templates are
written as **single-line inline strings**. YAML block scalars (`>-`, `>`, `|`, `|-`) are no longer
used. When a value contains a colon followed by a space, the inline string is wrapped in double
quotes (consistent with `DEC-P30-02`).

`DEC-P30-02` remains in force for validation behaviour: `validate_agent.py` still parses block
scalars for backward compatibility, but its guidance now recommends double-quoted inline strings
instead of `>-`.

### Alternatives Considered

- **Keep `>-` block scalars** -- Rejected. Diverges from the IBM Bob documentation examples and
  keeps the repository inconsistent with the platform's reference format.
- **Reject block scalars in validators (hard error)** -- Deferred. Existing third-party agents and
  skills may still use block scalars; parsing remains supported so validation does not break them.

### Consequences

- All 20 SKILL.md files and 13 agent personas converted to inline `description` values
  (semantically identical after YAML parsing, apart from the dropped trailing newline from `>`).
- `templates/skills/SKILL*.md`, `templates/skills/SKILL.md.doc.md`, and
  `skills/sdd-rotate-phase/templates/plan-snapshot.md` updated to inline placeholders.
  `templates/modes/mode-template.yaml` is intentionally left unchanged for now.
- `skill-creator` and `subagent-creator` guidance, examples, `init_agent.py` scaffold, and the
  `validate_agent.py` warning text (both parity copies) updated to the inline rule.
- `constitution.md` bumped to v1.14; `CONTRIBUTING.md` Code Style updated.

### Verification & Exit Gates

- [x] No `>-` / `>` / `|` block scalars remain in `agent_personas/*.md` or `skills/*/SKILL.md` frontmatter
- [x] `scripts/ci-validate.sh` passes (20/20 skills)
- [x] `scripts/ci-validate-personas.sh` passes (13/13 personas, validator parity)
- [x] `scripts/tests/test_validate_agent.py` passes

---

## DEC-P31-01: Subagent-Free Skill Architecture

- **Date:** Phase 31
- **Status:** Accepted
- **Scope:** Repository-wide Skill Architecture & Authoring Contract
- **Related Docs:** [`plan.md`](plan.md) §Phase 31, [`tasks.md`](tasks.md) T31-03 through T31-11, [`constitution.md`](constitution.md), [`skills/AGENTS.md`](../skills/AGENTS.md), [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-P29-01`](#dec-p29-01-resolve-quick-commit-uses_subagents--spawn_subagent-mismatch), [`DEC-P29-02`](#dec-p29-02-phase-29-template-adoption-scope-across-all-20-skills-including-persona-creator-skill-creator-github-cli)

### Context

Across Phases 5, 27–28, and 29, the repository layered custom delegation metadata (`uses_subagents`), mandatory `## Subagent Delegation` sections, `## Companion Skills and Agent Personas` sections, 14 `references/subagent-guide.md` files, and 20 `references/companion-skills.md` files onto `skills/`.

However, official IBM Bob documentation for [Skills](https://bob.ibm.com/docs/ide/features/skills) defines skills as focused, self-contained procedural instruction bundles without subagent-delegation metadata or mandatory companion matrices, whereas [Custom Agents](https://bob.ibm.com/docs/ide/configuration/agent-personas) are independently configured and invocable personas that can invoke skills via `use_skill`. Coupling every skill to `uses_subagents`, delegation boilerplate, and companion tables inflated skill bodies, duplicated persona contracts, and required custom validator machinery that diverged from Bob's model.

### Decision

Adopt a **subagent-free skill architecture** across all 20 skills under `skills/`:

- Supersede [`DEC-017`](#dec-017-subagent-delegation-strategy-for-sdd-skills), [`DEC-P29-01`](#dec-p29-01-resolve-quick-commit-uses_subagents--spawn_subagent-mismatch), the subagent-delegation and companion-skills portions of [`DEC-P29-02`](#dec-p29-02-phase-29-template-adoption-scope-across-all-20-skills-including-persona-creator-skill-creator-github-cli), and the Phase 27–28 `subagent-guide.md` / `companion-skills.md` conventions.
- Universal structural invariants from `DEC-P29-02` (such as `## Operating Assumptions`, `## ⚠️ Mandatory Rules` with `ask_followup_question`, normalized frontmatter, ≤ 500-line `SKILL.md` budget, skill `README.md`, `references/troubleshooting.md`, and `## Contents` TOCs in `references/*.md`) **remain active**.
- Remove `uses_subagents` frontmatter metadata, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, all 14 `references/subagent-guide.md` files, and all 20 `references/companion-skills.md` files from `skills/`.
- Per **`ASSUMPTION-P31-01`**: removing subagent delegation from `skills/` does **not** remove `agent_personas/*.md` or `skills/subagent-creator/`. Custom agents remain independently invocable in Bob via `@agent:<name>` or `spawn_subagent` from modes/users, and custom agents continue to invoke skills via `use_skill("<skill-name>")`.
- Per **`ASSUMPTION-P31-02`**: removing `## Companion Skills and Agent Personas` and `references/companion-skills.md` does not forbid brief inline cross-references to sibling skills at the exact workflow step where helpful, provided no subagent/persona delegation or `spawn_subagent` call is introduced.

### Alternatives Considered

- **Retain `uses_subagents` and `subagent-guide.md` for the 13 formerly delegating skills** -- Rejected. Continues coupling skills to persona orchestration outside IBM Bob's documented Skills contract and preserves maintenance drift between `SKILL.md`, `references/subagent-guide.md`, and `agent_personas/`.
- **Remove `agent_personas/` alongside skill delegation** -- Rejected. Violates `ASSUMPTION-P31-01`; custom agents are a first-class IBM Bob feature that remains independently useful and invocable.
- **Keep `references/companion-skills.md` as empty or `N/A` stubs** -- Rejected. Boilerplate stub files add noise without value when brief inline cross-references (`ASSUMPTION-P31-02`) cover legitimate sibling links.

### Consequences

- Every skill under `skills/` executes inline as a self-contained procedural workflow aligned with official IBM Bob [Skills](https://bob.ibm.com/docs/ide/features/skills) guidance.
- `agent_personas/*.md` and `skills/subagent-creator/` remain intact and unaffected as independently invocable Bob [Custom Agents](https://bob.ibm.com/docs/ide/configuration/agent-personas) assets.
- `DEC-017` and `DEC-P29-01` are marked `Superseded (by DEC-P31-01)`; `DEC-P29-02` is marked `Partially Superseded (by DEC-P31-01 — subagent/companion rules retired; universal structural invariants remain active)`.
- `scripts/validate-skill.sh`, `specs/constitution.md`, `skills/AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md` will be updated to reflect the subagent-free contract.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T31-03)
- [x] All 14 subagent-guide.md and 20 companion-skills.md files deleted and skills/skill-creator/ updated (T31-04)
- [x] All 19 remaining skills cleaned of uses_subagents, delegation, and companion sections (T31-05, T31-06, T31-07)
- [x] specs/constitution.md, skills/AGENTS.md, README.md, and docs/ARCHITECTURE.md updated to reflect subagent-free skills (T31-10, T31-11)

---

## DEC-P31-02: Retire `scripts/ci-validate-openers.sh`

- **Date:** Phase 31
- **Status:** Accepted
- **Scope:** CI Validation Scripts & Workflows
- **Related Docs:** [`plan.md`](plan.md) §Phase 31 (`DEC-NEEDED-P31-01`), [`tasks.md`](tasks.md) T31-03, T31-08, T31-09, T31-10, [`scripts/AGENTS.md`](../scripts/AGENTS.md), [`.github/workflows/skill-lint.yml`](../.github/workflows/skill-lint.yml)

### Context

`scripts/ci-validate-openers.sh` was introduced to validate canonical delegation openers inside `skills/*/references/subagent-guide.md`. Under [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), all 14 `references/subagent-guide.md` files are deleted, leaving the script with zero files to scan (and failing when no guides match). Phase 31 raised this as `DEC-NEEDED-P31-01`: whether to delete the script or leave a no-op stub.

### Decision

Resolve `DEC-NEEDED-P31-01` by **retiring and deleting `scripts/ci-validate-openers.sh`** and removing its invocation steps and documentation entries from `.github/workflows/skill-lint.yml` and `scripts/AGENTS.md`.

### Alternatives Considered

- **Retain `scripts/ci-validate-openers.sh` as a no-op stub** -- Rejected. Maintaining a dead CI script and workflow step adds misleading maintenance overhead with no remaining artifacts to validate.

### Consequences

- `scripts/ci-validate-openers.sh` is removed from the repository.
- `.github/workflows/skill-lint.yml` and `scripts/AGENTS.md` no longer reference opener validation.
- Subagent-free enforcement is handled directly by `scripts/validate-skill.sh`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T31-03)
- [x] scripts/ci-validate-openers.sh deleted (T31-08)
- [x] References removed from .github/workflows/skill-lint.yml, scripts/AGENTS.md, and CI scripts pass (T31-09, T31-10)

---

## DEC-P31-03: Uniform zero-exemption `spawn_subagent` prohibition across all 20 `SKILL.md` files

- **Date:** Phase 31
- **Status:** Accepted
- **Scope:** Skill Validator (`scripts/validate-skill.sh`) & `skills/subagent-creator/`
- **Related Docs:** [`plan.md`](plan.md) §Phase 31 (`DEC-NEEDED-P31-02`, `ASSUMPTION-P31-03`), [`tasks.md`](tasks.md) T31-03, T31-07, T31-08, T31-09, [`skills/subagent-creator/SKILL.md`](../skills/subagent-creator/SKILL.md), [`skills/subagent-creator/references/tooling-and-evals.md`](../skills/subagent-creator/references/tooling-and-evals.md)

### Context

Under [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), `scripts/validate-skill.sh` forbids `spawn_subagent` in `SKILL.md` bodies. However, `skills/subagent-creator/` is a special case (`ASSUMPTION-P31-03`) because it documents how to author IBM Bob custom agents, whose built-in tool catalogue includes `spawn_subagent` in the `subagent` tool group. Phase 31 raised `DEC-NEEDED-P31-02` on whether to add a validator exemption for `skills/subagent-creator/SKILL.md` or isolate tool-catalogue details in `references/`.

### Decision

Resolve `DEC-NEEDED-P31-02` by keeping Bob's built-in tool-catalogue listing (including `spawn_subagent`) **exclusively in `skills/subagent-creator/references/tooling-and-evals.md`** per `ASSUMPTION-P31-03`. Consequently, the `spawn_subagent` prohibition in `scripts/validate-skill.sh` applies **uniformly across all 20 `SKILL.md` files with zero exemptions**.

### Alternatives Considered

- **Add a per-skill exemption for `skills/subagent-creator/SKILL.md` in `scripts/validate-skill.sh`** -- Rejected. Breaks the repository's zero-exemption validator standard and risks masking accidental delegation instructions inside `skills/subagent-creator/SKILL.md`.
- **Strip `spawn_subagent` from `skills/subagent-creator/references/tooling-and-evals.md` as well** -- Rejected. `tooling-and-evals.md` must accurately document IBM Bob's real custom-agent tool catalogue so authors can configure agent personas correctly.

### Consequences

- `scripts/validate-skill.sh` remains simpler and enforces a single uniform check across all 20 skills with zero per-skill exemptions.
- `skills/subagent-creator/SKILL.md` and `skills/subagent-creator/README.md` contain zero `spawn_subagent` mentions while pointing readers to `references/tooling-and-evals.md` for exhaustive tool details.
- `skills/subagent-creator/references/tooling-and-evals.md` retains accurate documentation of Bob's built-in tool catalogue, including `spawn_subagent`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T31-03)
- [x] scripts/validate-skill.sh enforces uniform zero-exemption spawn_subagent prohibition (T31-08)
- [x] skills/subagent-creator/SKILL.md and README.md contain zero spawn_subagent mentions while references/tooling-and-evals.md retains tool catalogue (T31-07)
- [x] validate-skill.sh exits 0 on all 20 skills including subagent-creator (T31-09)

---

## DEC-P31-04: Remove `uses_subagents` inspection clause from `modes/sdd-workflower.yaml`

- **Date:** Phase 31
- **Status:** Accepted
- **Scope:** Custom Bob Mode (`modes/sdd-workflower.yaml`)
- **Related Docs:** [`plan.md`](plan.md) §Phase 31 (`DEC-NEEDED-P31-03`, `ASSUMPTION-P31-01`), [`tasks.md`](tasks.md) T31-03, T31-10, [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml)

### Context

Line 64 of `modes/sdd-workflower.yaml` currently instructs Bob to inspect `uses_subagents` metadata in `SKILL.md` files. With `uses_subagents` removed from all 20 skills under [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), that clause becomes obsolete and misleading. Phase 31 raised `DEC-NEEDED-P31-03` to confirm removing the clause without stripping mode-level awareness of standalone custom agents.

### Decision

Resolve `DEC-NEEDED-P31-03` by **removing the `uses_subagents` metadata inspection clause** from `modes/sdd-workflower.yaml` (line 64) while **preserving mode-level awareness of `agent_personas/` and `~/.bob/agents`** so custom agents remain discoverable and usable at the mode level per `ASSUMPTION-P31-01`.

### Alternatives Considered

- **Leave the `uses_subagents` inspection clause in place** -- Rejected. References a deleted frontmatter key and causes the mode prompt to contradict the subagent-free skill contract.
- **Remove all `agent_personas/` and `~/.bob/agents` awareness from `modes/sdd-workflower.yaml`** -- Rejected. Contradicts `ASSUMPTION-P31-01`; standalone custom agents remain supported and independently invocable in Bob.

### Consequences

- `modes/sdd-workflower.yaml` no longer instructs Bob to check nonexistent `uses_subagents` metadata in skills.
- Mode-level discovery and awareness of `agent_personas/` and `~/.bob/agents` remain intact.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T31-03)
- [x] uses_subagents inspection clause removed from modes/sdd-workflower.yaml while preserving agent_personas/ awareness (T31-10)

---

## DEC-P32-01: 8-Skill SDD Lifecycle & Deprecation of 4 Legacy Skills

- **Date:** 2026-12-23 (Phase 32)
- **Status:** Accepted
- **Scope:** SDD Skill Architecture & Repository Skill Inventory
- **Related Docs:** [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-01, T32-03–T32-11, [`spec-index.md`](spec-index.md) SPEC-169–SPEC-172, [`DEC-018`](#dec-018-new-sdd-skill-scope-boundaries-sdd-validate-sdd-plan-next-phase), [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture)

### Context

The legacy 6-skill SDD lifecycle (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`, `sdd-status`, `sdd-rotate-phase`) combined five distinct core documents inside the monolithic `sdd-docs` skill while splitting planning, task population, and validation across overlapping skills with inconsistent phase-path assumptions. As the repository matured to enforce subagent-free skills (`DEC-P31-01`) and permanent phase directories (`DEC-P32-02`), these boundaries created redundant templates, ambiguous routing, and drift between documentation creators and validators.

### Decision

Replace the legacy 6-skill SDD lifecycle with a focused **8-skill SDD lifecycle** (all subagent-free per `DEC-P31-01`, passing `scripts/validate-skill.sh` Checks 1–10), bringing total repository skills from 20 to **22** (`20 − 4 + 6 = 22`):

- **5 Core Spec Skills (each owning Create · Update · Validate for its target doc(s)):**
  1. `sdd-constitution` — owns `specs/constitution.md`.
  2. `sdd-requirements` — owns `specs/requirements.md`.
  3. `sdd-plan` — owns root `specs/plan.md` roadmap/architecture and `specs/phases/phase-<NN>/plan.md` (absorbs `sdd-plan-next-phase`).
  4. `sdd-tasks` — owns `specs/phases/phase-<NN>/tasks.md` derivation from `plan.md`, topological ordering, and schema (absorbs `sdd-populate-tasks`).
  5. `sdd-validation` — owns `specs/phases/phase-<NN>/validation.md` gate mapping (`V<NN>-*` ↔ `EC-<NN>-*` ↔ `T<N>-*`).
- **1 Governance Skill:** `sdd-governance` — owns optional repo-wide `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`.
- **1 Consolidated Auditor & Progress Skill:** `sdd-status` (absorbs `sdd-validate`) — read-only-by-default cross-document consistency audit across the 5 core specs, governance docs, ≤ 1,000-line ceiling, and phase progress report, with optional gated checkpointing.
- **1 Freeze-in-Place Rotation Skill:** `sdd-rotate-phase` — validates completion, freezes `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), writes 7-section `notes.md`, updates root `specs/plan.md`, `specs/phases/README.md`, and `CHANGELOG.md`, and optionally scaffolds `phase-<NN+1>/`.
- **Deprecate and remove 4 legacy skills** once replacements pass validation: `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, and `sdd-validate`.
- Supersede [`DEC-018`](#dec-018-new-sdd-skill-scope-boundaries-sdd-validate-sdd-plan-next-phase).

### Alternatives Considered

- **Keep monolithic `sdd-docs` and patch it for permanent phase paths** — Rejected. Leaves all 5 core documents and 3 governance documents bundled in one overloaded skill, pushing prose into dense references and keeping validation/creation ownership blurred.
- **Retain `sdd-validate` separately from `sdd-status`** — Rejected. Every phase audit needs both structural/cross-document checks and task/gate progress counts; consolidating `sdd-validate` into read-only-by-default `sdd-status` provides a single entry point.
- **Keep deprecated skills as redirect stubs** — Rejected. Stale stubs bloat the skill inventory UI, trigger ambiguous skill matching, and diverge from the `v1.26.0` clean-break design.

### Consequences

- Every core SDD document has exactly one owning skill supporting Create, Update, and Validate.
- `DEC-018` is marked `Superseded (by DEC-P32-01)`.
- Repository skill count changes from 20 to 22 (`sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance` added; `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate` removed).
- Downstream task skills, `modes/sdd-workflower.yaml`, `specs/constitution.md`, `AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md` must update to the 8-skill names.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T32-01)
- [x] Six new skills created and pass scripts/validate-skill.sh Checks 1–10 (T32-03–T32-08)
- [x] sdd-status consolidated and sdd-rotate-phase refactored (T32-09, T32-10)
- [x] Four legacy skills removed and 22/22 skills pass scripts/ci-validate.sh (T32-11)

---

## DEC-P32-02: Permanent `specs/phases/phase-<NN>/` Freeze-in-Place Layout & 3-Step Phase Resolution

- **Date:** 2026-12-23 (Phase 32)
- **Status:** Accepted
- **Scope:** Repository Specification Layout & Phase Resolution Protocol
- **Related Docs:** [`constitution.md`](constitution.md) §2.6, [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-01, T32-05–T32-07, T32-09–T32-10, T32-12, T32-14, [`spec-index.md`](spec-index.md) SPEC-173

### Context

Historically, active phase artifacts lived at root `specs/tasks.md` and `specs/validation.md` and were copied into `specs/phases/phase-<NN>/` at rotation time, then wiped and trimmed from root `specs/plan.md`. That copy-and-wipe model caused merge conflicts across concurrent branches, risked losing execution history during resets, and broke relative links whenever files moved from `specs/` into `specs/phases/phase-<NN>/`.

### Decision

Adopt a **permanent freeze-in-place phase layout** (codified in `specs/constitution.md` §2.6):

- **Repo-wide living documents (`specs/` root):** `constitution.md`, `requirements.md`, `plan.md` (Architecture, Roadmap Overview table, and Phase Dependencies only), `decisions.md`, `risk-register.md`, and `spec-index.md`.
- **Phase-scoped documents (`specs/phases/phase-<NN>/`):** `plan.md`, `tasks.md`, `validation.md`, and `notes.md` (written at phase close). Created at their permanent path from day one and never moved.
- **Freeze-in-place rotation:** At phase close, status headers transition `Status: 🔵 Active` → `Status: 🔒 Frozen` in place; root `specs/tasks.md` and `specs/validation.md` are retired and remain absent.
- **Historical immutability:** Frozen snapshots `specs/phases/phase-01/` through `specs/phases/phase-31/` are never modified.
- **Deterministic 3-step phase resolution** across all phase-aware `sdd-*` and `task-*` skills:
  1. Explicit `--phase <NN>` argument or task-ID prefix (`T<N>-XX` → `specs/phases/phase-<NN>/`).
  2. Active status header scan across `specs/phases/phase-*/tasks.md` (or `plan.md`) matching `Status: 🔵 Active` or `🔵 In Progress` (prompting via `ask_followup_question` if ambiguous).
  3. Legacy fallback to root `specs/tasks.md` when no active phase directory exists, emitting a migration hint.

### Alternatives Considered

- **Move completed phases to `specs/frozen/`** — Rejected. Still moves files on disk and breaks every link recorded during active execution.
- **Keep root `specs/tasks.md` and `specs/validation.md` as symlinks** — Rejected. Breaks cross-platform portability (Windows) and adds confusing dual paths in git diffs.
- **Require `--phase` on every task invocation with no fallback** — Rejected. Adds unnecessary friction for single-active-phase repos and breaks compatibility with older legacy repos still using root `specs/tasks.md`.

### Consequences

- Relative links inside and across phase documents remain permanently valid.
- Rotation eliminates copy-and-wipe and root `plan.md` trimming (`references/plan-md-trimming-guide.md` is removed in `T32-10`).
- Legacy repositories adopting updated skills continue to function via Step 3 fallback with clear migration guidance.
- All phase-aware skills and task skills (`task-implement`, `task-verify`, `task-commit`, `task-merge`) must implement the 3-step resolution order.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T32-01)
- [x] Phase-aware SDD skills and 4 task-* skills implement 3-step resolution (T32-05–T32-07, T32-09–T32-10, T32-12)
- [x] Legacy root specs/tasks.md and specs/validation.md verified absent (T32-14)
- [x] Frozen phases phase-01..phase-31 confirmed unmodified (T32-15)

---

## DEC-P32-03: `phase-file-examples/` Canonical Formatting Standard

- **Date:** 2026-12-23 (Phase 32)
- **Status:** Accepted
- **Scope:** Phase Document Templates & Schemas (`plan.md`, `tasks.md`, `validation.md`, `notes.md`)
- **Related Docs:** [`phase-file-examples/`](../phase-file-examples/), [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-01, T32-05–T32-07, T32-10, [`spec-index.md`](spec-index.md) SPEC-173

### Context

Prior phase snapshots varied in header format, exit-criteria labeling, task-index ordering, gate tables, and retrospective structure. The repository now contains canonical reference examples under `phase-file-examples/` (`plan.md`, `tasks.md`, `validation.md`, `notes.md`), providing a proven, scannable template for consistent phase authoring and automated checks.

### Decision

Adopt **`phase-file-examples/`** as the read-only canonical formatting standard for all Phase 32+ phase-scoped SDD documents:

- **`plan.md`:** Header metadata (`Project`, `Phase`, `Status`, `Target Release`, `Planned On`, `Baseline`), lifecycle notice, Objectives, Deliverables table, Workstreams, Non-Goals, Specs Update Tracker, Dependencies, `EC-<NN>-*` Exit Criteria, and Maintainer Decisions.
- **`tasks.md`:** Header metadata, lifecycle notice, Overview with workstream counts, dependency-tiered Task Index, Conventions, and workstream-grouped task blocks (`- [ ] **Complete**`, Objective, Expected changes, Dependencies, Implementation Steps, Validation, Gate, `**Task record:**`).
- **`validation.md`:** Header status summary, lifecycle notice, baseline ref, two marking points (pre-tag vs. release), bracket-form evidence check convention (`"✅ PAS[S]"`), `V<NN>-*` gate tables mapped to `EC-<NN>-*`, Evidence Section (`re-run` / `cited`), and Gate Coverage Summary.
- **`notes.md`:** 7-section retrospective matching `phase-file-examples/notes.md`.
- `phase-file-examples/` itself remains read-only and is never modified during Phase 32 execution.

### Alternatives Considered

- **Allow each phase or skill to define freeform markdown layouts** — Rejected. Prevents reliable automated auditing in `sdd-status`, breaks consistency for reviewers, and obscures traceability from `EC-<NN>-*` to `V<NN>-*`.
- **Copy `phase-file-examples/` verbatim into every skill directory without parameterization** — Rejected. Skills require parameterized templates (`templates/*.template`) derived from the canonical format, keeping `phase-file-examples/` as the single reference baseline.

### Consequences

- `sdd-plan`, `sdd-tasks`, `sdd-validation`, and `sdd-rotate-phase` share uniform schemas across their templates and validation rules.
- `sdd-status` can mechanically verify cross-document traceability (`EC-<NN>-*` ↔ `T<N>-*` ↔ `V<NN>-*`).
- Phase 32 artifacts (`specs/phases/phase-32/{plan,tasks,validation}.md`) serve as the first live Phase 32+ implementation of this standard.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T32-01)
- [x] sdd-plan, sdd-tasks, sdd-validation, and sdd-rotate-phase templates aligned to phase-file-examples/ (T32-05–T32-07, T32-10)
- [x] phase-file-examples/ confirmed unmodified against baseline 98d71a4 (T32-15)

---

## DEC-P32-04: Mandatory ≤ 1,000-Line Ceiling on `specs/phases/phase-<NN>/{plan,tasks}.md` for Phase 32+

- **Date:** 2026-12-23 (Phase 32)
- **Status:** Accepted
- **Scope:** Phase Specification Size Governance & CI Enforcement
- **Related Docs:** [`constitution.md`](constitution.md) §2.6, [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-01, T32-05, T32-06, T32-09, T32-14, T32-15, [`spec-index.md`](spec-index.md) SPEC-174

### Context

Several earlier phase specification files grew overly large, reducing readability for humans and consuming excessive context windows for agents working across tasks. Setting an explicit, mechanically enforced ceiling ensures phases stay modular, scannable, and right-sized without rewriting historical frozen snapshots.

### Decision

Enforce a **hard ≤ 1,000-line ceiling (`wc -l <= 1000`)** on both `specs/phases/phase-<NN>/plan.md` and `specs/phases/phase-<NN>/tasks.md` for **Phase 32 and all subsequent phases (`NN >= 32`)**:

- Historical frozen snapshots (`phase-01` through `phase-31`) are grandfathered and remain untouched.
- If a phase's `plan.md` or `tasks.md` would exceed 1,000 lines, authors must tighten prose/tables or **split the work into two sequential phases** rather than waiving the limit.
- Enforced procedurally by `sdd-plan`, `sdd-tasks`, `sdd-status`, `sdd-phase-planner`, and `sdd-spec-validator`, and automatically by `scripts/ci-lint.sh` (exiting non-zero on violation).

### Alternatives Considered

- **Advisory soft guideline only (no CI failure)** — Rejected. Soft limits erode steadily over consecutive phases; CI enforcement keeps every phase sustainably bounded.
- **Retroactively trim `phase-01` through `phase-31` to fit under 1,000 lines** — Rejected. Violates frozen-history immutability and risks distorting historical audit records.
- **500-line cap matching `SKILL.md`** — Rejected. `SKILL.md` files are reusable agent instructions with `references/` extraction; phase `plan.md` and `tasks.md` carry self-contained task specs, validation commands, and exit criteria where 1,000 lines is the practical balance.

### Consequences

- Phase planning and task decomposition stay tightly scoped and easy to inspect in a single read.
- `scripts/ci-lint.sh` deterministically fails PRs introducing `phase-32+/{plan,tasks}.md` over 1,000 lines.
- Oversized initiatives split cleanly across sequential phases.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T32-01)
- [x] sdd-plan, sdd-tasks, and sdd-status document and enforce ≤ 1,000-line cap (T32-05, T32-06, T32-09)
- [x] scripts/ci-lint.sh enforces wc -l <= 1000 for phase-32+/{plan,tasks}.md (T32-14)
- [x] Phase 32 plan.md and tasks.md verified <= 1000 lines (T32-15)

---

## DEC-P32-05: SDD Spec Subagent Persona Architecture

- **Date:** 2026-12-23 (Phase 32)
- **Status:** Accepted
- **Scope:** Standalone Custom Agents (`agent_personas/`) for SDD Specification Workflows
- **Related Docs:** [`constitution.md`](constitution.md) §7.6, [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-01, T32-02, T32-13, [`agent_personas/AGENTS.md`](../agent_personas/AGENTS.md), [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), [`spec-index.md`](spec-index.md) SPEC-175

### Context

Under [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), skills under `skills/` are strictly subagent-free, while independently invocable custom agents under `agent_personas/` remain a first-class IBM Bob capability that can invoke skills via `use_skill(...)`. Previously, only `sdd-status-analyzer.md` and `sdd-snapshot-agent.md` covered SDD workflows; dedicated personas were missing for authoring living specs, planning bounded phases, and performing read-only cross-doc validation.

### Decision

Establish a **5-persona SDD custom-agent suite** within the 16-persona `agent_personas/` directory (all compliant with official IBM Bob schema and `scripts/ci-validate-personas.sh`):

- **`sdd-spec-author.md`** — authors and updates living specification documents via `use_skill("sdd-constitution")`, `use_skill("sdd-requirements")`, and `use_skill("sdd-governance")`.
- **`sdd-phase-planner.md`** — plans bounded phases directly at `specs/phases/phase-<NN>/` (`<= 1,000` lines) via `use_skill("sdd-plan")`, `use_skill("sdd-tasks")`, and `use_skill("sdd-validation")`.
- **`sdd-spec-validator.md`** — performs read-only cross-document integrity, traceability, and line-count audits via `use_skill("sdd-status")`.
- **`sdd-status-analyzer.md`** (aligned) — updated for 3-step `specs/phases/phase-<NN>/tasks.md` resolution with legacy root fallback.
- **`sdd-snapshot-agent.md`** (aligned) — updated for freeze-in-place rotation (`Status: 🔒 Frozen`) and 7-section `notes.md`.
- All personas remain decoupled from skill internals (skills never delegate to personas; modes and users may invoke personas independently via `@agent:<name>` or `spawn_subagent`).

### Alternatives Considered

- **Embed persona delegation back into SDD `SKILL.md` files** — Rejected. Directly violates `DEC-P31-01` and reintroduces tightly coupled subagent boilerplate inside skills.
- **Create one monolithic `sdd-agent` persona for all SDD tasks** — Rejected. Mixes write privileges for specs, phase planning, and read-only auditing, undermining least-privilege tool scoping (`groups:` / `allowTools:` / `denyTools:`).

### Consequences

- `agent_personas/` expands cleanly from 13 to 16 validated custom agents.
- Users and `modes/sdd-workflower.yaml` gain least-privilege specialists for authoring, planning, auditing, progress analysis, and freeze-in-place rotation.
- Zero regression against the subagent-free `skills/` invariant (`DEC-P31-01`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T32-01)
- [x] All 16 personas aligned and pass scripts/ci-validate-personas.sh (T32-02)
- [x] modes/sdd-workflower.yaml registers the 3 new SDD spec personas (T32-13)

---

## DEC-P32-06: `MINOR` Version Bump to `v1.26.0` with `--clean` Upgrade Guidance

- **Date:** 2026-12-23 (Phase 32)
- **Status:** Accepted
- **Scope:** Release Versioning & Upgrade Communication (`v1.26.0`)
- **Related Docs:** [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-01, T32-13, T32-17, T32-18, [`CONTRIBUTING.md`](../CONTRIBUTING.md), [`risk-register.md`](risk-register.md) RSK-P32-01

### Context

Phase 32 adds 6 new SDD skills, consolidates/removes 4 legacy SDD skills, introduces 3 new SDD custom-agent personas, adopts permanent `specs/phases/phase-<NN>/` freeze-in-place paths (retaining legacy root `specs/tasks.md` fallback), and enforces a ≤ 1,000-line ceiling on Phase 32+ `plan.md` / `tasks.md`. Under repository versioning policy (`CONTRIBUTING.md`), we needed to decide between a `MINOR` (`1.26.0`) or `MAJOR` (`2.0.0`) release bump and specify upgrade handling for existing installs containing the 4 retired skills.

### Decision

Publish Phase 32 as **`v1.26.0` (`1.25.0` → `1.26.0`, `MINOR` bump)** with explicit `--clean` upgrade guidance:

- Legacy repositories using root `specs/tasks.md` remain supported via the Step 3 resolution fallback (`DEC-P32-02`), preserving backward compatibility for end users' projects.
- `install.sh` and `install.ps1` `--clean` behavior is verified to flag/clean the 4 retired skill directories (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) from `~/.bob/skills/`.
- `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` prominently document the 8-skill lifecycle, permanent phase layout, ≤ 1,000-line rule, 3 new spec personas, and the recommended `--clean` reinstall (or manual removal of the 4 retired directories) to prevent stale skill triggers (`RSK-P32-01`).

### Alternatives Considered

- **`MAJOR` bump to `v2.0.0`** — Rejected. Consistent with prior skill consolidations (`v1.19.0` removing `task-run` / `release-run`, `v1.24.0` renaming `persona-creator`), backward-compatible fallback keeps this repository on the `1.x` minor cadence.
- **`PATCH` bump to `v1.25.1`** — Rejected. Phase 32 adds significant new capabilities (6 skills, 3 personas, new layout and CI enforcement), exceeding patch scope.

### Consequences

- `VERSION` bumps `1.25.0` → `1.26.0` and all 22 `skills/*/SKILL.md` files sync to `"1.26.0"` in `T32-17`.
- Release notes give existing users clear, actionable `--clean` upgrade instructions mitigating `RSK-P32-01`.
- Annotated tag `v1.26.0` is created only after all 14 pre-tag gates (`V32-01`–`V32-14`) pass.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T32-01)
- [x] install.sh and install.ps1 --clean behavior verified for the 4 retired skills (T32-13, T32-15)
- [x] VERSION set to 1.26.0, 22 skills synced, and CHANGELOG.md / RELEASE_NOTES.md validated (T32-17)
- [x] Tag v1.26.0 and GitHub release published (T32-18)

---

## DEC-P33-01: Branch-per-Phase Execution, Configurable `--base <branch>`, and Merge Strategy Override

- **Date:** 2026-12-24 (Phase 33)
- **Status:** Accepted
- **Scope:** Git Workflow Model, Branching & PR Merge Strategy
- **Related Docs:** [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-01, T33-02, T33-04, T33-06, [`spec-index.md`](spec-index.md) SPEC-176, [`risk-register.md`](risk-register.md) RSK-P33-04

### Context

Prior SDD workflows assumed single-branch, task-per-PR execution targeting a hardcoded `main` / `origin/main` branch with rebase-only merges. While suitable for linear solo work, that model forces premature PRs for tightly coupled tasks in a phase, blocks teams using `develop` or release integration branches, and causes repeated rebase conflicts on divergent multi-commit phase branches.

### Decision

Support both per-task PRs (default) and **branch-per-phase execution** across the SDD workflow:

- **Branch naming:** Permit `feature/<task-id-lowercase>` (per-task PR) alongside `phase/<NN>-<slug>` and `feature/phase-<NN>` (branch-per-phase PR).
- **Commit-only task commits (`--no-pr`):** Allow `skills/git-workflows/` to commit and push completed tasks onto a shared phase branch without opening a PR per task.
- **Configurable base branch (`--base <branch>`):** Replace hardcoded `main` / `origin/main` targets across `skills/git-workflows/` and `skills/task-merge/` with `--base <branch>` (defaulting to the repository's default branch / `main` when omitted).
- **Merge strategy override (`--strategy rebase|squash|merge`):** Keep `rebase` as the default for short-lived task PRs, while supporting explicit `squash` or `merge` overrides — recommending `squash` or `merge` for multi-commit phase PRs.
- **Phase-completion PR gate:** Before merging a phase-branch PR, `skills/task-merge/` verifies that all phase tasks are marked `[x]` and pre-merge validation gates pass.

### Alternatives Considered

- **Retain task-per-PR targeting `main` only** — Rejected. Prevents parallel phase development on non-`main` integration branches and adds review churn for cohesive multi-task phases.
- **Force `squash` or `merge` globally for all PRs** — Rejected. Short-lived task PRs benefit from linear `rebase` history; an explicit `--strategy` override handles both workflows cleanly.

### Consequences

- Teams can run concurrent phase branches against any integration branch without fighting hardcoded `main` assumptions.
- `rules/sdd-rules.md` (`S-25`, `D-03`, `D-06`, `D-23`) and `specs/constitution.md` must update to authorize both branching and merge-strategy models.
- `skills/git-workflows/` and `skills/task-merge/` must document and implement `--no-pr`, `--base <branch>`, and `--strategy rebase|squash|merge`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T33-01)
- [x] `rules/sdd-rules.md` and `specs/constitution.md` authorize branch-per-phase, `--base`, and `--strategy` (T33-02, T33-03)
- [x] `skills/git-workflows/` implements `--no-pr`, `--base <branch>`, and `phase/<NN>-*` support (T33-04)
- [x] `skills/task-merge/` implements `--base <branch>`, `--strategy rebase|squash|merge`, and phase-PR verification (T33-06)

---

## DEC-P33-02: Branch-Name Phase Inference (Step 1.5) & Two-Stage `sdd-rotate-phase` Closeout

- **Date:** 2026-12-24 (Phase 33)
- **Status:** Accepted
- **Scope:** Phase Resolution Protocol & Freeze-in-Place Rotation Lifecycle
- **Related Docs:** [`constitution.md`](constitution.md) §2.6, [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-01, T33-07, T33-08, [`DEC-P32-02`](#dec-p32-02-permanent-specsphasesphase-nn-freeze-in-place-layout--3-step-phase-resolution), [`spec-index.md`](spec-index.md) SPEC-178

### Context

Under `DEC-P32-02`, phase-aware skills resolve the active phase via (1) explicit `--phase <NN>` / `T<N>-XX`, (2) active status header scan, and (3) legacy root `specs/tasks.md` fallback. When multiple phase branches are active concurrently, Step 2 header scanning risks ambiguity if two phases carry `Status: 🔵 Active`. In addition, single-stage `sdd-rotate-phase` writes to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`) at the same time as phase-local freeze edits, creating guaranteed merge conflicts when two phase PRs close concurrently.

### Decision

Extend `DEC-P32-02` with **branch-name phase inference (Step 1.5)** and **two-stage `sdd-rotate-phase` closeout**:

- **Step 1.5 — Branch-name inference:** Insert branch inspection between Step 1 (explicit `--phase <NN>` / `T<N>-XX`) and Step 2 (status header scan). When the current git branch matches `phase/<NN>-*` or `feature/phase-<NN>*`, resolve directly to `specs/phases/phase-<NN>/`. Explicit arguments always take precedence; ambiguous Step 2 scans still halt and ask via `ask_followup_question`.
- **Two-stage `sdd-rotate-phase` closeout:**
  1. `--stage phase-branch` (pre-PR, executed on the phase branch): validates completion, freezes `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), and writes the 7-section `specs/phases/phase-<NN>/notes.md` — touching **zero** shared root living files.
  2. `--stage post-merge` (post-PR, executed on the base/integration branch after merge): updates shared root living files (`specs/plan.md`, `specs/phases/README.md`, and `CHANGELOG.md` entry notes as applicable) and confirms clean integration.
- **Backward compatibility:** Running `sdd-rotate-phase` with no `--stage` flag retains the existing single-stage closeout as the default for linear single-branch workflows.

### Alternatives Considered

- **Require `--phase <NN>` on every command on phase branches** — Rejected. Error-prone and repetitive when the branch name (`phase/33-...`) unambiguously encodes the phase number.
- **Replace single-stage rotation outright** — Rejected. Solo linear workflows benefit from one-shot closeout when concurrent phase PRs are not in flight.

### Consequences

- Phase-aware SDD skills (`sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `sdd-status`, `sdd-rotate-phase`) and `skills/git-workflows/` resolve phases deterministically on `phase/<NN>-*` / `feature/phase-<NN>*` branches.
- Concurrent phase PRs can freeze their own `specs/phases/phase-<NN>/` directory before merge without conflicting on root living documents.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T33-01)
- [x] Branch-name phase inference (Step 1.5) documented in `git-workflows`, `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-status`, and aligned personas (T33-04, T33-07)
- [x] `sdd-rotate-phase` and `sdd-snapshot-agent.md` implement `--stage phase-branch` and `--stage post-merge` with single-stage default preserved (T33-08)

---

## DEC-P33-03: Branch-per-Phase Conflict-Avoidance Guardrails & `git worktree` Recipes

- **Date:** 2026-12-24 (Phase 33)
- **Status:** Accepted
- **Scope:** Multi-Branch Collaboration Guardrails & Local Worktree Isolation
- **Related Docs:** [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-01, T33-02, T33-03, T33-04, T33-07, [`spec-index.md`](spec-index.md) SPEC-177, [`risk-register.md`](risk-register.md) RSK-P33-05

### Context

Allowing concurrent phase branches without clear collaboration guardrails trades premature PR overhead for expensive merge conflicts — especially on shared root living files, colliding task/decision IDs, overlapping module edits, and long-lived divergent branch histories.

### Decision

Codify **six mandatory branch-per-phase conflict-avoidance guardrails** across `specs/constitution.md`, `rules/sdd-rules.md`, `skills/git-workflows/`, `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-status`, and `task-merge`:

1. **Disjoint file/module ownership planning:** During `sdd-plan`, identify files and modules owned by concurrent phases and extract shared prerequisites onto the base branch early.
2. **Pre-allocated phase-scoped IDs:** Reserve unique phase numbers before branching and namespace all phase records (`T<NN>-XX`, `V<NN>-XX`, `DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`).
3. **Shared-root-file deferral:** Defer edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge closeout or integration whenever multiple phases run concurrently.
4. **Periodic base sync:** Periodically merge or rebase updates from `--base <branch>` into active long-lived phase branches to prevent late-stage divergence.
5. **Merge/squash for divergent multi-commit phase PRs:** Prefer `merge` or `squash` over repeating full-history `rebase` when integrating multi-commit phase PRs that have diverged from the base branch.
6. **`git worktree` recipes:** Provide safe, copy-pasteable `git worktree` recipes in `skills/git-workflows/` for isolating simultaneous local multi-branch/multi-phase work without destructive branch switching.

### Alternatives Considered

- **Introduce a custom multi-repo worktree orchestrator daemon** — Rejected (Phase 33 Non-Goal). Lightweight `git worktree` documentation and procedural guardrails deliver immediate value with zero new runtime dependencies.
- **Rely strictly on ad-hoc conflict resolution after PR creation** — Rejected. Preventing predictable conflicts in shared files and ID spaces is dramatically cheaper than resolving them at merge time.

### Consequences

- Phase planning (`sdd-plan`) explicitly checks module overlap and shared-root deferral up front.
- Governance registers use phase-scoped identifiers and avoid concurrent root edits where feasible.
- Engineers switching between active phases locally have documented `git worktree` isolation patterns in `skills/git-workflows/`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T33-01)
- [x] All 6 guardrails codified across `rules/sdd-rules.md` and `specs/constitution.md` (T33-02, T33-03)
- [x] `git worktree` recipes and periodic sync guidance added to `skills/git-workflows/` (T33-04)
- [x] Guardrails added to `sdd-plan`, `sdd-tasks`, `sdd-governance`, `sdd-status`, and `task-merge` (T33-06, T33-07)

---

## DEC-P33-04: Consolidation of `rules/01-critical.md`–`04-documentation.md` into Single `rules/sdd-rules.md`

- **Date:** 2026-12-24 (Phase 33)
- **Status:** Accepted
- **Scope:** Rules Architecture, File Layout & `specs/constitution.md` §2.5 Amendment
- **Related Docs:** [`constitution.md`](constitution.md) §2.5, [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-01, T33-02, T33-03, T33-09, [`spec-index.md`](spec-index.md) SPEC-179, [`risk-register.md`](risk-register.md) RSK-P33-01

### Context

The repository currently splits normative rules across four numbered files under `rules/` (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`). Maintaining four files requires keeping cross-file links, mode loading lists, installer loops, and documentation synchronized, and increases the chance of stale paths (such as root `specs/tasks.md` / `specs/validation.md` surviving Phase 32) lingering across separate files.

### Decision

Consolidate all four numbered rule files into a **single canonical `rules/sdd-rules.md`**, amending `specs/constitution.md` §2.5:

- Preserve every existing rule ID without renumbering across four ordered sections: `## Critical Rules (Highest Precedence)` (`C-00`–`C-19`), `## Code Style Rules` (`S-01`–`S-33`), `## Testing Rules` (`T-01`–`T-15`), and `## Documentation & Process Rules` (`D-01`–`D-23`).
- Update `C-00` to encode **intra-file section precedence** (Critical Rules override Code Style, Testing, and Documentation rules on conflict).
- Refresh stale rule wordings to reflect permanent `specs/phases/phase-<NN>/{tasks,validation}.md` paths (`C-12`, `D-07`, `D-10`, `D-11`, `D-12`, `D-14`), branch-per-phase naming (`S-25`, `D-23`), configurable `<base-branch>` and merge strategies (`D-03`, `D-06`), and unified `git-workflows`.
- Delete `rules/01-critical.md`, `rules/02-code-style.md`, `rules/03-testing.md`, and `rules/04-documentation.md`; update `rules/AGENTS.md` and `modes/sdd-workflower.yaml` to reference only `rules/sdd-rules.md`.
- Update `install.sh --clean` and `install.ps1 -Clean` to detect and remove the 4 retired numbered rule files from existing user installs (`RSK-P33-01`).

### Alternatives Considered

- **Keep 4 numbered rule files and patch stale paths in place** — Rejected. Leaves unnecessary fragmentation across mode config, installers, and docs without improving readability or precedence enforcement.
- **Renumber all rules into a single sequential `R-01`–`R-91` series** — Rejected. Breaks every existing citation (`C-05`, `C-12`, `D-06`, etc.) across specs, skills, and historical frozen phases.

### Consequences

- `rules/` contains exactly two files: `sdd-rules.md` and `AGENTS.md`.
- All existing rule ID citations remain valid across the entire repository and historical snapshots.
- Users upgrading from `v1.26.0` must use `--clean` / `-Clean` (or remove the 4 numbered rule files manually) to prevent duplicate rule loading (`RSK-P33-01`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T33-01)
- [x] `rules/sdd-rules.md` created with all `C-*`/`S-*`/`T-*`/`D-*` IDs preserved; 4 numbered files deleted; `rules/AGENTS.md` updated (T33-02)
- [x] `specs/constitution.md` §2.5 amended to codify single `rules/sdd-rules.md` (T33-03)
- [x] `modes/sdd-workflower.yaml` and `install.sh`/`install.ps1` `--clean` updated for `sdd-rules.md` and retired file cleanup (T33-09)

---

## DEC-P33-05: Unification of `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/`

- **Date:** 2026-12-24 (Phase 33)
- **Status:** Accepted
- **Scope:** Skill & Persona Consolidation (`skills/git-workflows/`, 20 Skills, 15 Personas)
- **Related Docs:** [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-01, T33-04, T33-05, T33-06, T33-09, [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), [`spec-index.md`](spec-index.md) SPEC-180, [`risk-register.md`](risk-register.md) RSK-P33-02, RSK-P33-03, RSK-P33-06

### Context

Git commit, PR creation, branching, syncing, and conflict-resolution workflows were fragmented across three overlapping skills (`quick-commit`, `task-commit`, `git-workflows`), with `git-workflows` also carrying duplicate `reference/` and `references/` directories. Meanwhile, `agent_personas/quick-commit-agent.md` remained a relic of pre-Phase-31 subagent delegation (`DEC-P31-01`), overlapping with `git-workflows-runner.md`. Consolidating these artifacts eliminates duplicate commit validation guidance, ambiguous skill triggers, and stale persona maintenance.

### Decision

Unify `quick-commit`, `task-commit`, and `git-workflows` into **`skills/git-workflows/`** and retire the superseded artifacts:

- **Unified `skills/git-workflows/`:** Absorb tracked task/phase commit & PR workflows (from `task-commit`, plus `--no-pr`, `--base <branch>`, `phase/<NN>-*`, and Step 1.5 phase inference) and ad-hoc commit workflows (from `quick-commit`, retaining `/quick-commit` trigger phrasing, detached-HEAD guard, protected-branch advisory warning, and commit-message validator). Merge duplicate `reference/` into `references/`, keep `SKILL.md` `<= 500` lines (`RSK-P33-03`), and keep it strictly subagent-free (`DEC-P31-01`).
- **Deprecations & removals:** Delete `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` after `skills/git-workflows/` passes `scripts/validate-skill.sh` Checks 1–10.
- **Net repository inventory:** **20 managed skills** (`22 − 2 = 20`) and **15 custom-agent personas** (`16 − 1 = 15`), aligning `agent_personas/git-workflows-runner.md`, `specs/constitution.md` §7.5–§7.6, `modes/sdd-workflower.yaml`, scoped `AGENTS.md` files, and docs.
- **Supersede prior decisions:** Mark [`DEC-021`](#dec-021-quick-commit-main-branch-guard--advisory-warning-vs-hard-stop), [`DEC-022`](#dec-022-quick-commit-agent-persona--headless-commit-delegate), [`DEC-027`](#dec-027-quick-commit-delegation-strategy--when-to-spawn-quick-commit-agent), and [`DEC-030`](#dec-030-task-commit-persona-reuse-evaluation--commit-delegate-strategy) as `Superseded (Phase 33, DEC-P33-05)`.
- **Installer cleanup:** Teach `install.sh --clean` / `install.ps1 -Clean` to detect and remove stale `quick-commit`, `task-commit`, and `quick-commit-agent.md` installs (`RSK-P33-02`).

### Alternatives Considered

- **Retain `quick-commit` and `task-commit` as thin redirect wrapper skills** — Rejected. Keeps overlapping skill triggers, inflates skill count, and repeats the pattern already rejected in `DEC-P32-01`.
- **Keep `agent_personas/quick-commit-agent.md` alongside `git-workflows-runner.md`** — Rejected. Creates redundant local-Git persona overlap once all commit workflows live in `skills/git-workflows/`.

### Consequences

- Exactly one Git workflow skill (`skills/git-workflows/`) owns commits, PRs, branching, syncing, conflict avoidance, and `git worktree` recipes.
- Repository inventory decreases from 22 → 20 skills and 16 → 15 personas.
- All cross-skill references (`task-merge`, `task-implement`, `task-verify`, `github-cli`, `subagent-creator`), eval fixtures, mode config, and docs must remove dangling references to retired artifacts (`RSK-P33-06`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T33-01)
- [x] `skills/git-workflows/` consolidated, `reference/` merged into `references/`, `SKILL.md <= 500` lines, Checks 1–10 passing (T33-04)
- [x] `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` removed; 20 skills & 15 personas pass CI (T33-05)
- [x] Cross-skill refs, `modes/sdd-workflower.yaml`, and docs updated with zero dangling retired references (T33-06, T33-09, T33-10)

---

## DEC-P33-06: `MINOR` Release `v1.27.0` (`1.26.0` → `1.27.0`) with `--clean` Upgrade Notes

- **Date:** 2026-12-24 (Phase 33)
- **Status:** Accepted
- **Scope:** Release Versioning & Upgrade Communication (`v1.27.0`)
- **Related Docs:** [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-01, T33-09, T33-13, T33-14, [`CONTRIBUTING.md`](../CONTRIBUTING.md), [`risk-register.md`](risk-register.md) RSK-P33-01, RSK-P33-02

### Context

Phase 33 adds branch-per-phase workflows, configurable `--base` / `--strategy`, branch-name phase inference, two-stage `sdd-rotate-phase`, and conflict-avoidance guardrails while consolidating 4 rule files into `rules/sdd-rules.md` and retiring 2 skills (`quick-commit`, `task-commit`) plus 1 persona (`quick-commit-agent.md`). Existing users upgrading from `v1.26.0` without `--clean` would retain stale rule files, skills, and persona copies.

### Decision

Publish Phase 33 as **`v1.27.0` (`1.26.0` → `1.27.0`, `MINOR` bump)** with explicit `--clean` upgrade guidance:

- Follow the repository's established `1.x` minor cadence for skill/asset consolidations (consistent with `v1.19.0`, `v1.24.0`, and `v1.26.0`), keeping existing single-branch and single-stage closeout defaults backward compatible.
- Update `install.sh --clean` and `install.ps1 -Clean` to detect and remove all 7 retired artifacts (4 numbered rule files, 2 skills, 1 persona) with replacement hints, and absorb the Phase 32 carryover installer fixes (`install.ps1` `$pyExe` → `$py.Source`; `install.sh` `--system-site-packages`).
- Document the retired assets and recommended `--clean` / `-Clean` reinstall (plus manual removal commands) prominently in `CHANGELOG.md` (`[v1.27.0]`) and `release-notes/RELEASE_NOTES.md`.

### Alternatives Considered

- **`MAJOR` bump to `v2.0.0`** — Rejected. Consistent with `DEC-P32-06` and earlier consolidations, linear task-PR and single-stage rotation defaults remain intact and users get automated `--clean` migration.
- **`PATCH` bump to `v1.26.1`** — Rejected. Phase 33 delivers substantial new multi-branch capabilities and consolidates rules, skills, and personas beyond patch scope.

### Consequences

- `VERSION` bumps `1.26.0` → `1.27.0` and all 20 `skills/*/SKILL.md` files sync to `"1.27.0"` in `T33-13`.
- Upgrade guidance in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` directly mitigates `RSK-P33-01` and `RSK-P33-02`.
- Tag `v1.27.0` is created only after all 12 pre-tag gates (`V33-01`–`V33-12`) pass.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T33-01)
- [x] `install.sh` and `install.ps1` `--clean` / `-Clean` handling verified for all 7 retired artifacts + Phase 32 fixes (T33-09, T33-11)
- [x] `VERSION` set to `1.27.0`, 20 skills synced, and `CHANGELOG.md` / `RELEASE_NOTES.md` validated (T33-13)
- [x] Tag `v1.27.0` and GitHub release published (T33-14)

---

## DEC-P34-01: Narrow `sdd-phase-planner` to `create | update` and Make `sdd-snapshot-agent` Sole Owner of Phase Closeout

- **Date:** 2026-12-24 (Phase 34)
- **Status:** Accepted
- **Scope:** SDD Subagent Persona Boundaries (`sdd-phase-planner.md`, `sdd-snapshot-agent.md`)
- **Related Docs:** [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-01, T34-03, T34-09, T34-10, [`DEC-P32-05`](#dec-p32-05-sdd-spec-subagent-personas-sdd-spec-author-sdd-phase-planner-sdd-spec-validator), [`spec-index.md`](spec-index.md) SPEC-182

### Context

Under `DEC-P32-05`, `agent_personas/sdd-phase-planner.md` was given `operation` modes covering both phase planning (`create | update` for `plan.md`, `tasks.md`, `validation.md`) and phase closeout (`freeze`, writing `notes.md`, and calling `use_skill("sdd-rotate-phase")`). Meanwhile, `agent_personas/sdd-snapshot-agent.md` already owns phase closeout, freeze-in-place rotation, and 7-section `notes.md` creation (including Phase 33's two-stage `--stage phase-branch | post-merge` support). Having two personas overlap on phase freeze creates ambiguous delegation boundaries in `modes/sdd-workflower.yaml` and risks divergent closeout behavior.

### Decision

Establish a strict single-owner boundary between planning and closeout personas:

- **Narrow `agent_personas/sdd-phase-planner.md`:** Limit its `description`, identity, operational modes, and `operation` input contract strictly to `create | update` for `specs/phases/phase-<NN>/{plan,tasks,validation}.md`. Remove all `freeze`, `notes.md`, and `use_skill("sdd-rotate-phase")` instructions, remove `"notes.md"` from `line_counts` in `## Output Constraints`, and explicitly note that phase freeze and `notes.md` belong solely to `sdd-snapshot-agent`.
- **Sole closeout ownership (`sdd-snapshot-agent.md`):** Keep `agent_personas/sdd-snapshot-agent.md` as the sole owner of phase freeze-in-place rotation (`full`, `--stage phase-branch`, `--stage post-merge`) and 7-section `notes.md` generation.
- **Mode & docs alignment:** Wire `sdd-phase-planner` exclusively to SDD Setup/Planning stages and `sdd-snapshot-agent` exclusively to Phase Cadence & Rotation closeout in `modes/sdd-workflower.yaml`, `agent_personas/AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md`.

### Alternatives Considered

- **Merge `sdd-snapshot-agent` into `sdd-phase-planner`** — Rejected. Conflates active planning/editing of `plan.md`/`tasks.md`/`validation.md` with phase-closeout rotation and shared root living-file updates (`--stage post-merge`), weakening least-privilege role clarity.
- **Keep overlapping `freeze` capability in both personas** — Rejected. Perpetuates delegation ambiguity and forces duplicate maintenance whenever rotation workflows evolve.

### Consequences

- Zero responsibility overlap between `sdd-phase-planner` (planning/populating) and `sdd-snapshot-agent` (closing/freezing/rotating).
- `sdd-phase-planner.md` becomes shorter, clearer, and strictly scoped to `sdd-plan`, `sdd-tasks`, and `sdd-validation`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T34-01)
- [x] `agent_personas/sdd-phase-planner.md` narrowed to `create | update` (`plan.md`, `tasks.md`, `validation.md`) with zero `freeze`/`notes.md`/`sdd-rotate-phase` instructions (T34-03)
- [x] `modes/sdd-workflower.yaml` wires `sdd-phase-planner` to planning stages and `sdd-snapshot-agent` exclusively to phase closeout (T34-09)
- [x] `agent_personas/AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md` synchronized to reflect narrowed boundaries (T34-10)

---

## DEC-P34-02: Merge `sdd-status-analyzer` into `sdd-spec-validator` (`scope: "status-only"` + Step 1.5) and Retire `sdd-status-analyzer.md`

- **Date:** 2026-12-24 (Phase 34)
- **Status:** Accepted
- **Scope:** SDD Read-Only Validation & Status Persona Consolidation (`sdd-spec-validator.md`)
- **Related Docs:** [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-01, T34-03, T34-09, T34-10, [`DEC-P32-01`](#dec-p32-01-consolidate-sdd-lifecycle-to-8-core-skills-retiring-4-legacy-skills), [`DEC-P33-02`](#dec-p33-02-branch-name-phase-inference-step-15--two-stage-sdd-rotate-phase-closeout), [`spec-index.md`](spec-index.md) SPEC-182, [`risk-register.md`](risk-register.md) RSK-P34-01, RSK-P34-04, RSK-P34-05

### Context

In Phase 32 (`DEC-P32-01`), `sdd-validate` was absorbed into `skills/sdd-status/`, leaving one consolidated skill owning both spec validation and progress status reporting. However, `agent_personas/` retained two overlapping read-only personas invoking `use_skill("sdd-status")`: `sdd-spec-validator.md` and `sdd-status-analyzer.md`. Furthermore, `sdd-spec-validator.md` lacked Phase 33's Step 1.5 branch-name phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`).

### Decision

Consolidate read-only SDD status and validation into **`agent_personas/sdd-spec-validator.md`** and retire `agent_personas/sdd-status-analyzer.md`:

- **Add `scope: "status-only"`:** Extend `sdd-spec-validator.md`'s `scope` input (`full | phase-only | root-only | status-only`) so callers can request a fast `tasks.md` progress breakdown and plain-text summary without running full 5-spec cross-consistency checks.
- **Preserve full status output schema (`RSK-P34-04`):** Extend `## Output Constraints` in `sdd-spec-validator.md` with a `tasks` array (`id`, `title`, `status`, `workstream`), `in_progress_ids`, and `next_pending_id` so every output capability previously offered by `sdd-status-analyzer.md` is preserved.
- **Add Step 1.5 branch-name phase inference:** Update `sdd-spec-validator.md`'s deterministic phase resolution with Step 1.5 (`^(feature/)?phase[-/]?0*([0-9]+)`), inspecting caller-supplied branch context or read-only `.git/HEAD` (since `sdd-spec-validator` omits the `execute` group).
- **Retire `sdd-status-analyzer.md`:** Delete `agent_personas/sdd-status-analyzer.md`, route all status/validation workflows in `modes/sdd-workflower.yaml` to `sdd-spec-validator`, add `sdd-status-analyzer.md` to `install.sh --clean` / `install.ps1 -Clean` (`RSK-P34-01`), and scrub all active docs (`RSK-P34-05`).

### Alternatives Considered

- **Keep both `sdd-spec-validator.md` and `sdd-status-analyzer.md` as separate personas** — Rejected. Both are read-only personas wrapping `use_skill("sdd-status")`, duplicating tool permissions, phase-resolution logic, and mode routing without adding least-privilege separation.
- **Rename `sdd-spec-validator.md` to `sdd-status-analyzer.md`** — Rejected. `sdd-spec-validator` accurately conveys both cross-spec auditing and status verification and aligns with existing Phase 32–33 naming (`sdd-spec-author`, `sdd-phase-planner`, `sdd-spec-validator`).

### Consequences

- One authoritative read-only SDD persona (`sdd-spec-validator`) aligns 1:1 with the consolidated `sdd-status` skill.
- Zero capability loss for per-task workstream progress reporting (`RSK-P34-04`).
- Existing users upgrading to `v1.28.0` clean stale `sdd-status-analyzer.md` installs via `--clean` / `-Clean` (`RSK-P34-01`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T34-01)
- [x] `agent_personas/sdd-spec-validator.md` adds `scope: "status-only"`, `tasks`/`in_progress_ids`/`next_pending_id` output fields, and Step 1.5 branch-name inference; `agent_personas/sdd-status-analyzer.md` deleted (T34-03)
- [x] `modes/sdd-workflower.yaml` routes status/validation stages to `sdd-spec-validator` and `install.sh` / `install.ps1` `--clean` removes stale `sdd-status-analyzer.md` (T34-09)
- [x] `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` updated with zero dangling active references (T34-10)

---

## DEC-P34-03: Consolidate `release-preflight-{clean-tree,tag-check,test-suite}` into Language-Agnostic `release-preflight-checker`

- **Date:** 2026-12-24 (Phase 34)
- **Status:** Accepted
- **Scope:** Release Preflight Subagent Consolidation (`release-preflight-checker.md`)
- **Related Docs:** [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-01, T34-04, T34-09, T34-10, [`spec-index.md`](spec-index.md) SPEC-183, [`risk-register.md`](risk-register.md) RSK-P34-01, RSK-P34-05

### Context

Release preflight verification was previously fragmented across three single-command personas (`release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md`), all sharing the exact same `groups:` (`read`, `execute`). Spawning three separate subagents for three read-only shell checks adds unnecessary orchestration latency and token overhead. Worse, `release-preflight-test-suite.md` carried a hardcoded `go test ./...` fallback, violating Rule `D-22` (language-agnostic dynamic project discovery).

### Decision

Replace the three legacy preflight personas with a single consolidated, language-agnostic **`agent_personas/release-preflight-checker.md`**:

- **Frontmatter & least-privilege groups:** `name: release-preflight-checker`, single-line `description`, multi-line `groups:` (`read`, `execute`). Strictly read-only on repository files and git refs.
- **Inputs:** `version` (required for `tag-check` and `all`), optional `scope` (`clean-tree | tag-check | test-suite | all`, default `all`), and optional `test_command`.
- **Language-agnostic checks:** Executes `clean-tree` (`git status --short`), `tag-check` (`git tag --list "<VERSION>"`), and `test-suite` (using explicit `test_command` or dynamic manifest/test-runner discovery per Rule `D-22` — never hardcoding `go test ./...`), truncating test output to the last 20 lines.
- **Structured output:** Final `## Output Constraints` section returns structured JSON (`overall_status`, `version`, `checks`, `blocking_issues`, `summary`).
- **Retire 3 legacy personas:** Delete `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md`; add all 3 to `install.sh --clean` / `install.ps1 -Clean` (`RSK-P34-01`); update `modes/sdd-workflower.yaml` and all active docs (`RSK-P34-05`).

### Alternatives Considered

- **Keep 3 separate preflight personas and patch `go test ./...` in `release-preflight-test-suite.md`** — Rejected. Retains 3x subagent spawn overhead for trivial read-only checks that share identical tool groups and always run together in Release Pipeline Stage 1.
- **Merge preflight checks into `release-changelog-validator.md`** — Rejected. `release-changelog-validator` is a read-only document/changelog validator (`read`, `skill` / changelog validation) distinct from git-state and test-suite execution (`execute`).

### Consequences

- Release Pipeline Stage 1 invokes one unified preflight checker (with optional per-check `scope` filtering) instead of three single-command wrappers.
- Eliminates Go-specific fallback leakage across non-Go repositories (`D-22`).
- Frees two persona slots in the 15-persona roster while reducing orchestration overhead.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T34-01)
- [x] `agent_personas/release-preflight-checker.md` created (language-agnostic, zero `go test ./...`) and 3 legacy `release-preflight-*.md` files deleted; passes `ci-validate-personas.sh` (T34-04)
- [x] `modes/sdd-workflower.yaml` wires `release-preflight-checker` into Release Pipeline Stage 1 and `install.sh` / `install.ps1` `--clean` removes the 3 retired preflight personas (T34-09)
- [x] `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` updated with zero dangling active references (T34-10)

---

## DEC-P34-04: Introduce `task-reviewer`, `task-verifier`, and `task-implementer` Personas with Least-Privilege `groups:`

- **Date:** 2026-12-24 (Phase 34)
- **Status:** Accepted
- **Scope:** Task Execution, Verification & Review Personas (`task-reviewer.md`, `task-verifier.md`, `task-implementer.md`)
- **Related Docs:** [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-01, T34-05, T34-06, T34-07, T34-09, T34-10, [`constitution.md`](constitution.md) §7.6, [`spec-index.md`](spec-index.md) SPEC-184, [`risk-register.md`](risk-register.md) RSK-P34-02

### Context

After consolidating SDD (`DEC-P34-01`, `DEC-P34-02`) and release preflight (`DEC-P34-03`) personas, the repository had specialist subagents for SDD planning/auditing, Git/GitHub workflows, language QA, and releases — but **zero** dedicated personas for the core Task Execution Pipeline (`task-implement`, `task-verify`, `task-merge` review). Consequently, `sdd-workflower` had to run implementation, verification, and PR review inline, bloating the orchestrator's context window and mixing author and reviewer contexts.

### Decision

Introduce three purpose-built task lifecycle personas aligned with IBM Bob custom-agent standards (`skills/subagent-creator`) and least-privilege `groups:` scoping, maintaining the net repository total at **15 personas** (`15 − 4 + 4 = 15`):

1. **`agent_personas/task-reviewer.md`** — Independent, strictly read-only 5-dimension PR/diff reviewer aligned with `use_skill("task-merge")`, `specs/constitution.md`, `rules/sdd-rules.md`, and active `tasks.md`:
   - `groups:` (`read`, `execute`, `skill`) — `execute` restricted strictly to read-only `git diff`, `git log`, `gh pr view`, and `gh pr diff`. Never modifies files, commits, pushes, or merges.
2. **`agent_personas/task-verifier.md`** — Language-agnostic task verification and test-suite runner aligned with `use_skill("task-verify")`:
   - `groups:` (`read`, `execute`, `skill`) — resolves active `specs/phases/phase-<NN>/tasks.md` via Step 1 / Step 1.5 / Step 2 / Step 3, discovers project test toolchains dynamically per Rule `D-22`, runs `**Validation:**` commands and tests without modifying files, and returns structured JSON evidence ready for `**Task record:**` and `validation.md`.
3. **`agent_personas/task-implementer.md`** — Full single-task implementation specialist aligned with `use_skill("task-implement")` (plus task-mandated skills such as `skill-creator`, `subagent-creator`, `qa-*`, `sdd-*`):
   - `groups:` (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`) — supports all single-task implementation scenarios (source code, tests, scripts, docs, skills, personas, MCP-backed lookups, and multi-step todo tracking).
   - **Explicitly excludes** `mode`, `subagent`, `subtask`, and `workflow` to prevent recursive orchestration, runaway subagent spawning, or unauthorized mode switching (`RSK-P34-02`).
   - **Confirmation-gate safety:** Strictly forbids running `git commit`, `git push`, `git tag`, or PR creation/merge — those mutating git/GitHub actions remain exclusively behind `sdd-workflower`'s mandatory `ask_followup_question` confirmation gates.

### Alternatives Considered

- **Also create mutating `task-merger` or `release-publisher` personas** — Rejected (Phase 34 Non-Goal). Commits, PR merges, and release tags require explicit user confirmation gates in the parent `sdd-workflower` orchestrator.
- **Give `task-implementer` unrestricted tool groups (including `subagent`, `mode`, `workflow`)** — Rejected. Risks recursive subagent delegation and breaks single-task bounded execution (`RSK-P34-02`).
- **Omit `mcp` and `todo` from `task-implementer`** — Rejected. Single-task implementation frequently requires MCP-backed documentation/tool lookups and structured multi-step progress tracking.

### Consequences

- Every stage of the Task Execution Pipeline (`task-implementer` → `task-verifier` → `git/gh-workflows-runner` → `task-reviewer`) has a dedicated, context-isolated persona.
- Independent read-only review (`task-reviewer`) eliminates author bias without risking accidental file or git mutations.
- `task-implementer` carries the exact minimum privilege needed for arbitrary single-task implementation while blocking recursive orchestration and unconfirmed git mutations (`RSK-P34-02`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T34-01)
- [x] `agent_personas/task-reviewer.md` created (`read`, `execute`, `skill`; read-only 5-dimension reviewer) and passes `ci-validate-personas.sh` (T34-05)
- [x] `agent_personas/task-verifier.md` created (`read`, `execute`, `skill`; language-agnostic verification runner) and passes `ci-validate-personas.sh` (T34-06)
- [x] `agent_personas/task-implementer.md` created (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`; excludes `mode`/`subagent`/`subtask`/`workflow`; confirmation-gate safe) and passes `ci-validate-personas.sh` (T34-07)
- [x] `modes/sdd-workflower.yaml` registers all 3 `task-*` personas in `allowedSubagents:` and assigns them across Code Review and Task Execution Pipeline workflows (T34-09)
- [x] `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` synchronized (T34-10)

---

## DEC-P34-05: Official IBM Bob `allowedSubagents:` Flat List, Mandatory Per-Workflow Subagent Delegation & `MINOR` Release `v1.28.0`

- **Date:** 2026-12-24 (Phase 34)
- **Status:** Accepted
- **Scope:** Mode Configuration (`modes/sdd-workflower.yaml`), Delegation Contract & Release `v1.28.0`
- **Related Docs:** [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-01, T34-02, T34-09, T34-10, T34-13, T34-14, [`templates/modes/mode-template.yaml`](../templates/modes/mode-template.yaml), [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), [`spec-index.md`](spec-index.md) SPEC-186, SPEC-187, [`risk-register.md`](risk-register.md) RSK-P34-01, RSK-P34-03, RSK-P34-05

### Context

`modes/sdd-workflower.yaml` previously listed its 15 personas only as a prose block (`**SDD LIFECYCLE AGENT PERSONAS (15):**`) inside `roleDefinition`, without declaring IBM Bob's native `allowedSubagents:` mode-level YAML key, and without consistently wiring specific subagents into every defined workflow in `customInstructions`. Meanwhile, `templates/modes/mode-template.yaml` establishes a stronger mandatory subagent delegation contract (with explicit failure-fallback rules, trivial-read exception, mandatory opener sentence, and closing reminder). Additionally, retiring 4 personas and adding 4 personas requires a clean upgrade path and release version selection.

### Decision

Upgrade `modes/sdd-workflower.yaml` to official IBM Bob `allowedSubagents:` configuration and mandatory per-workflow delegation, and publish Phase 34 as **`v1.28.0` (`1.27.0` → `1.28.0`, `MINOR` bump)**:

- **Native `allowedSubagents:` flat YAML block-list:** Remove the prose `**SDD LIFECYCLE AGENT PERSONAS (15):**` section from `roleDefinition` and declare `allowedSubagents:` at the mode entry level using flat multi-line YAML block-list syntax (`- <persona-name>` per line, no inline `[...]` lists — matching `RSK-P34-03`) listing all 15 active personas in `agent_personas/`.
- **Mandatory delegation contract (subagent-free skills preserved):** Adopt `templates/modes/mode-template.yaml`'s mandatory subagent delegation contract (`**SUBAGENT DELEGATION — MANDATORY:**`, mandatory `spawn_subagent` offload with inline execution permitted only as a reported failure fallback, scoped exception for trivial single-tool reads/searches, mandatory opener sentence, and closing reminder) anchored to `allowedSubagents:` and workflow definitions — strictly preserving subagent-free `skills/` (`DEC-P31-01`; never re-introducing retired `uses_subagents` skill metadata).
- **Explicit per-workflow subagent wiring:** Explicitly name the mandatory subagent persona(s) inside **every workflow in `customInstructions`** (Code & Configuration Review plus all 5 Structured SDD Workflows and their Complete Flow Examples) so all 15 personas in `allowedSubagents:` are wired to their owning workflow stages.
- **`MINOR` release `v1.28.0` & `--clean` upgrade path:** Publish `v1.28.0` (`1.27.0` → `1.28.0`, consistent with the `1.x` minor cadence in `DEC-P32-06` and `DEC-P33-06`), update `install.sh --clean` and `install.ps1 -Clean` to detect and remove the 4 retired personas (`sdd-status-analyzer.md`, `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md`) with replacement hints (`RSK-P34-01`), and document the `--clean` upgrade steps prominently in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`.

### Alternatives Considered

- **Keep prose persona listing inside `roleDefinition` without `allowedSubagents:`** — Rejected. Does not leverage IBM Bob's native mode-level subagent allowlist and drifts easily from `agent_personas/`.
- **Re-introduce `uses_subagents` frontmatter in `skills/*/SKILL.md` to match `mode-template.yaml` verbatim** — Rejected. Directly violates `DEC-P31-01` (subagent-free skills architecture).
- **`MAJOR` bump to `v2.0.0`** — Rejected. Skill inventory (20), persona count (15), and single-rule-file architecture remain backward compatible with automated `--clean` migration for retired personas.

### Consequences

- IBM Bob receives an authoritative, machine-readable `allowedSubagents:` allowlist matching `agent_personas/` 15/15.
- Every workflow in `modes/sdd-workflower.yaml` deterministically specifies which specialist subagent(s) to spawn, reducing orchestrator context bloat.
- `specs/constitution.md` §7.6 must be amended (v1.19) to govern the updated 15-persona roster and `allowedSubagents:` parity.
- Users upgrading to `v1.28.0` get automated `--clean` / `-Clean` removal of the 4 retired personas (`RSK-P34-01`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T34-01)
- [x] `specs/constitution.md` §7.6 amended to v1.19 documenting updated 15-persona roster and `allowedSubagents:` governance (T34-02)
- [x] `modes/sdd-workflower.yaml` declares `allowedSubagents:` (15/15 parity), adopts mandatory delegation, wires all 15 personas in `customInstructions`, and `install.sh` / `install.ps1` `--clean` handles 4 retired personas (T34-09)
- [x] Scoped `AGENTS.md` files, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` synchronized (T34-10)
- [x] `VERSION` bumped to `1.28.0`, 20 skills synced, and `CHANGELOG.md` / `RELEASE_NOTES.md` validated with `--clean` upgrade guidance (T34-13)
- [x] Tag `v1.28.0` and GitHub release published and Phase 34 frozen in place (T34-14)

---

## DEC-P34-06: Mode-to-Rules Consolidation (`C-20`, `D-24`–`D-26`) & Canonical `- (Letter-##)` Prefix Rule Format

- **Date:** 2026-12-24 (Phase 34)
- **Status:** Accepted
- **Scope:** Rules Architecture (`rules/sdd-rules.md`, `rules/AGENTS.md`, `modes/sdd-workflower.yaml`, `specs/constitution.md` §2.5)
- **Related Docs:** [`constitution.md`](constitution.md) §2.5, [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-01, T34-02, T34-08, T34-09, T34-10, [`DEC-P33-04`](#dec-p33-04-consolidation-of-rules01-criticalmd04-documentationmd-into-single-rulessdd-rulesmd), [`spec-index.md`](spec-index.md) SPEC-185, [`risk-register.md`](risk-register.md) RSK-P34-06

### Context

Even after consolidating the four numbered rule files into `rules/sdd-rules.md` in Phase 33 (`DEC-P33-04`), `modes/sdd-workflower.yaml` still embedded a large block of operating rules (`OPERATING MODEL`, `ORCHESTRATOR OPERATING RULES` 0–11, `DOCUMENTATION SEARCH WORKFLOW` Rules), duplicating or fragmenting normative policies across two files and inflating the mode prompt on every turn. In addition, `rules/sdd-rules.md` formatted rule identifiers as trailing suffixes (`- <Rule-definition> (Letter-##)`), making rules harder to scan visually and mechanically by ID.

### Decision

Establish `rules/sdd-rules.md` as the single comprehensive rules store with canonical leading-prefix rule IDs, and trim `modes/sdd-workflower.yaml` to critical orchestrator rules only:

- **Trim inline rules in `modes/sdd-workflower.yaml`:** Retain only the most critical orchestrator rules inline (mandatory confirmation gates, mandatory subagent delegation & opener, mandatory rule-file loading referencing `~/.bob/rules-sdd-workflower/sdd-rules.md`, and mandatory timestamp & no-fabrication guard). Remove duplicated or non-critical operating and search rules once consolidated into `rules/sdd-rules.md`.
- **Consolidate remaining rules into `rules/sdd-rules.md` without renumbering:** Preserve all 91 existing rule IDs (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) verbatim in ID assignment, deduplicate overlapping mode rules, and append net-new consolidated rules at the end of their sections (`C-20` and `D-24`–`D-26`) bringing the total to **95 rules** (`RSK-P34-06`).
- **Standardize prefix bullet format:** Reformat 100% of rule bullets in `rules/sdd-rules.md` from trailing suffix (`- <Rule-definition> (Letter-##)`) to leading prefix **`- (Letter-##) <Rule-definition>`** (zero trailing suffix IDs remaining).
- **Codify in governance & docs:** Amend `specs/constitution.md` §2.5 (v1.19) and `rules/AGENTS.md` to document the 95-rule ranges (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`), canonical prefix bullet format, and critical-only inline mode rule policy.

### Alternatives Considered

- **Move every rule out of `modes/sdd-workflower.yaml` (zero inline rules)** — Rejected. Critical orchestrator invariants (confirmation gates, mandatory subagent delegation/opener, rule-file loading pointer, timestamp/no-fabrication guard) must remain in the system prompt so Bob enforces them even before reading external rule files.
- **Keep trailing suffix `(Letter-##)` format in `rules/sdd-rules.md`** — Rejected. Prefix formatting (`- (Letter-##) <Rule-definition>`) dramatically improves visual scanning, grep/regex auditing (`^- \([CSTD]-[0-9]{2}\) `), and citation lookup.
- **Renumber rules into a single sequential series when consolidating** — Rejected. Preserving existing IDs maintains 100% backward compatibility with all citations across specs, skills, personas, and frozen phase histories (`DEC-P33-04`).

### Consequences

- `modes/sdd-workflower.yaml` becomes leaner and strictly focused on orchestration, critical guardrails, `allowedSubagents:`, and workflow routing.
- `rules/sdd-rules.md` holds all 95 normative rules (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) in a uniform, mechanically verifiable `- (Letter-##) <Rule-definition>` format.
- Zero existing rule IDs are broken or renumbered (`RSK-P34-06`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T34-01)
- [x] `specs/constitution.md` §2.5 amended to v1.19 documenting prefix format, `C-00`–`C-20` / `D-01`–`D-26` ranges, and critical-only inline mode rules (T34-02)
- [x] `rules/sdd-rules.md` contains all 95 rules (`C-20`, `D-24`–`D-26` appended, 100% `- (Letter-##) ` prefix format, 0 trailing suffixes) and `rules/AGENTS.md` updated (T34-08)
- [x] `modes/sdd-workflower.yaml` trimmed to critical inline rules pointing to `~/.bob/rules-sdd-workflower/sdd-rules.md` (T34-09)
- [x] `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, and `specs/spec-index.md` synchronized with updated rule counts and ranges (T34-10)

---

## DEC-P35-01: Split `task-merge` into Read-Only `task-review` and Merge-Only `task-merge` with Pre-Merge Guardrails

- **Date:** 2026-12-24 (Phase 35)
- **Status:** Accepted
- **Scope:** PR Review & Merge Skills (`skills/task-review/`, `skills/task-merge/`), `agent_personas/task-reviewer.md`, `modes/sdd-workflower.yaml`
- **Related Docs:** [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-01, T35-03, T35-04, T35-10, T35-12, [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), [`DEC-P33-02`](#dec-p33-02-branch-name-phase-inference-step-15--two-stage-sdd-rotate-phase-closeout), [`DEC-P34-04`](#dec-p34-04-introduce-task-reviewer-task-verifier-and-task-implementer-personas-with-least-privilege-groups), [`spec-index.md`](spec-index.md) SPEC-188, SPEC-189, [`risk-register.md`](risk-register.md) RSK-P35-01

### Context

`skills/task-merge/` currently bundles two distinct responsibilities: read-only 5-dimension PR/diff review (including phase-PR completion gate auditing) and mutating git/GitHub merge execution (`rebase`/`merge`, force-with-lease push, `gh pr merge --delete-branch`, local cleanup). As a result, `agent_personas/task-reviewer.md` (which is strictly read-only) must load a skill whose body also describes merge mutations, and orchestrators invoking Stage 5 cannot cleanly separate the read-only review subagent step from the confirmation-gated parent-mode merge step.

### Decision

Split `skills/task-merge/` into two cohesive, subagent-free skills (`DEC-P31-01`) with no new mutating merge persona:

- **Create read-only `skills/task-review/` (1:1 with `task-reviewer`):** Extract the 5-dimension PR/diff review, deterministic base-branch & phase resolution (including Step 1.5 branch-name inference), phase-PR completion gate audit (`tasks.md` all `[x]`, `validation.md` pre-tag `✅ PASS`, zero frozen-phase mutations), and structured verdict (`APPROVED` / `NEEDS CHANGES` / `BLOCKED`) into `skills/task-review/` (migrating `references/review-checklist.md` and `templates/review-report.md`). Re-point `agent_personas/task-reviewer.md` to `use_skill("task-review")`.
- **Refactor `skills/task-merge/` to merge-only with lightweight pre-merge guardrails:** Keep PR sync, push, `gh pr merge <pr> --<strategy> --delete-branch`, local fast-forward, branch cleanup, and parity verification in `skills/task-merge/` without duplicating the 5-dimension diff review. Include lightweight pre-merge guardrails: confirm review status (if unreviewed, prompt via `ask_followup_question` recommending `task-review` first and halt on any `BLOCKED` verdict) and, on phase-branch PRs (`^(feature/)?phase[-/]?0*([0-9]+)`), verify `tasks.md` checkboxes and `validation.md` pre-tag gates before proceeding (`RSK-P35-01`).
- **No new mutating merge persona:** Keep `git-workflows-runner` strictly read-only local git inspection. Merge execution remains in parent orchestrator mode behind Confirmation Gates `C-17` and `C-19`.

### Alternatives Considered

- **Keep review and merge combined in `skills/task-merge/`** — Rejected. Forces the read-only `task-reviewer` persona to consume merge-mutation instructions and blurs the boundary between Stage 5 review and confirmation-gated merge.
- **Add a new mutating `task-merger` / `git-merger` subagent persona** — Rejected. Expands write/remote-mutation privilege into a subagent unnecessarily when `C-17`/`C-19` already require explicit parent-mode user confirmation immediately prior to merging.
- **Drop all pre-merge checks from `skills/task-merge/`** — Rejected. Standalone invocations of `task-merge` could bypass review or merge an incomplete phase PR (`RSK-P35-01`).

### Consequences

- Clean 1:1 pairing between read-only `agent_personas/task-reviewer.md` and `skills/task-review/`.
- Both `SKILL.md` files stay smaller, sharper, and well under the 500-line ceiling (`DEC-P31-01` preserved).
- Lightweight pre-merge guardrails protect standalone `task-merge` calls while keeping remote merges strictly behind parent-mode `C-17`/`C-19` confirmation.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T35-01)
- [x] `skills/task-review/` created and `agent_personas/task-reviewer.md` updated to `use_skill("task-review")` (T35-03)
- [x] `skills/task-merge/` refactored to merge-only with lightweight pre-merge guardrails; duplicated `review-checklist.md` and `review-report.md` removed (T35-04)
- [x] `modes/sdd-workflower.yaml` updated for 23 skills and Stage 5 `task-review` → gate `C-17` → `task-merge` flow (T35-10)
- [x] Scoped `AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `README.md` synchronized (T35-12)

---

## DEC-P35-02: Add `skills/qa-bash/` and `skills/qa-powershell/` Following `qa-{go,python,rust}` Conventions

- **Date:** 2026-12-24 (Phase 35)
- **Status:** Accepted
- **Scope:** QA Skills (`skills/qa-bash/`, `skills/qa-powershell/`)
- **Related Docs:** [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-01, T35-05, T35-06, T35-10, T35-12, [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), [`spec-index.md`](spec-index.md) SPEC-190, SPEC-191, [`risk-register.md`](risk-register.md) RSK-P35-02

### Context

The repository already ships language-specific QA skills for Go (`qa-go`), Python (`qa-python`), and Rust (`qa-rust`), but lacks dedicated QA skills for Bash and PowerShell — even though `sdd-workflower-agent` itself ships and tests `install.sh`, `install.ps1`, and `scripts/*.sh`, and target projects frequently maintain shell automation scripts.

### Decision

Add **`skills/qa-bash/`** and **`skills/qa-powershell/`** mirroring the exact directory layout, script contracts, and quality invariants of `qa-{go,python,rust}`:

- **Shared conventions:** Each skill keeps `SKILL.md <= 500` lines, stays strictly subagent-free (`DEC-P31-01`), includes `README.md`, `references/*.md` (each with `## Contents` TOC), `templates/`, `scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}` (`.sh` executable with `#!/usr/bin/env bash` and `set -euo pipefail`), and `evals/{evals.json,train.json}`.
- **`skills/qa-bash/`:** Covers `bash -n` syntax checks, `shellcheck` static analysis, `shfmt` formatting checks, `bats` (`bats-core`) unit testing, strict mode (`set -euo pipefail`), and quoting/portability patterns. `run_checks.sh` accepts `--project-dir <path>` and `--scope syntax|lint|format|unit|all`, emits `[PASS]`/`[FAIL]` output, handles missing tools cleanly (`RSK-P35-02`), and runs read-only.
- **`skills/qa-powershell/`:** Covers PowerShell AST syntax checking (`[System.Management.Automation.Language.Parser]::ParseFile`), `PSScriptAnalyzer` linting/formatting rules, `Pester` v5 unit testing & mocking, strict mode (`Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`, `#Requires -Version 5.1`), and cross-platform `pwsh` / Windows PowerShell 5.1+ compatibility. `run_checks.sh` accepts `--project-dir <path>` and `--scope syntax|lint|unit|all`, emits `[PASS]`/`[FAIL]` and clean missing-tool errors (`RSK-P35-02`), and runs read-only.

### Alternatives Considered

- **Combine Bash and PowerShell into a single `qa-shell` skill** — Rejected. Breaks 1:1 parity with `qa-{go,python,rust}`, mixes completely different toolchains (`shellcheck`/`bats` vs `PSScriptAnalyzer`/`Pester`), and risks exceeding the 500-line `SKILL.md` cap.
- **Keep shell QA checks ad hoc inside `qa-generic` or CI scripts** — Rejected. Loses reusable `templates/`, `bootstrap_qa.sh`, reference guides, and consistent trigger routing.

### Consequences

- Skill inventory grows from `20` to `23` (`+task-review`, `+qa-bash`, `+qa-powershell`).
- Shell projects — including `sdd-workflower-agent` itself — gain standardized, read-only local QA runners and bootstrap guides.
- Missing optional QA tools degrade cleanly with actionable install hints instead of opaque crashes (`RSK-P35-02`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T35-01)
- [x] `skills/qa-bash/` created, `SKILL.md <= 500`, `scripts/validate-skill.sh skills/qa-bash` exits 0, and `run_checks.sh --scope syntax` smoke-tested (T35-05)
- [x] `skills/qa-powershell/` created, `SKILL.md <= 500`, `scripts/validate-skill.sh skills/qa-powershell` exits 0 (T35-06)
- [x] `modes/sdd-workflower.yaml` wires `qa-bash` and `qa-powershell` (T35-10)
- [x] Scoped `AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `README.md` synchronized (T35-12)

---

## DEC-P35-03: Add `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md`

- **Date:** 2026-12-24 (Phase 35)
- **Status:** Accepted
- **Scope:** Agent Personas (`agent_personas/qa-runner-bash.md`, `agent_personas/qa-runner-powershell.md`)
- **Related Docs:** [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-01, T35-07, T35-08, T35-10, T35-12, [`constitution.md`](constitution.md) §7.6, [`spec-index.md`](spec-index.md) SPEC-190, SPEC-191, [`risk-register.md`](risk-register.md) RSK-P35-02, RSK-P35-04

### Context

Every language-specific QA skill (`qa-go`, `qa-python`, `qa-rust`) pairs with a headless, strictly read-only runner persona (`qa-runner-{go,python,rust}.md`) that keeps verbose linter/test output out of the orchestrator's context window and returns structured JSON findings. Adding `qa-bash` and `qa-powershell` (`DEC-P35-02`) requires matching runner personas.

### Decision

Add **`agent_personas/qa-runner-bash.md`** and **`agent_personas/qa-runner-powershell.md`** following `qa-runner-{go,python,rust}.md`:

- **Bob schema & least-privilege `groups:`:** Single-line inline `description`, flat multi-line YAML block-list `groups:` granting only `read`, `execute`, and `skill` (never inline `[...]` list syntax, matching `scripts/validate_agent.py` and `RSK-25`), and full compliance with `scripts/ci-validate-personas.sh`.
- **Strictly read-only behavior:** Never edit files, never install packages or PowerShell modules (`Install-Module`), and never run `git` commands. Invoke `use_skill("qa-bash")` / `use_skill("qa-powershell")` and delegate checks to `scripts/run_checks.sh`.
- **Structured final `## Output Constraints` JSON schema:**
  - `qa-runner-bash.md`: `syntax_results`, `shellcheck_findings`, `format_issues`, `test_results`, `recommendations`, `blocking_issues`.
  - `qa-runner-powershell.md`: `syntax_results`, `analyzer_findings`, `test_results`, `recommendations`, `blocking_issues`.

### Alternatives Considered

- **Run `qa-bash` / `qa-powershell` inline in parent orchestrator mode without personas** — Rejected. Floods orchestrator context with tool output and breaks parity with `qa-runner-{go,python,rust}.md` and mandatory delegation rule `C-20`.
- **Create a single combined `qa-runner-shell.md`** — Rejected. Breaks 1:1 skill-to-runner parity (`DEC-P35-02`) and forces diverging JSON output schemas into one persona.

### Consequences

- Active persona inventory grows from `15` to `17` (`+qa-runner-bash.md`, `+qa-runner-powershell.md`).
- Dynamic project discovery (`D-22`) can dispatch Bash and PowerShell QA runners cleanly in **Code and Configuration Review** and **Workflow 3 Stage 2**.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T35-01)
- [x] `agent_personas/qa-runner-bash.md` created and passes `scripts/validate_agent.py` (T35-07)
- [x] `agent_personas/qa-runner-powershell.md` created and passes `scripts/validate_agent.py` (T35-08)
- [x] `modes/sdd-workflower.yaml` declares all 17 personas in `allowedSubagents:` and wires both new runners in `customInstructions` (T35-10)
- [x] Scoped `AGENTS.md`, `docs/ARCHITECTURE.md`, and `README.md` synchronized (T35-12)

---

## DEC-P35-04: Align Default Host/Repo to `github.com/jflopez08/sdd-workflower-agent` & Add `scripts/release.sh --dry-run`

- **Date:** 2026-12-24 (Phase 35)
- **Status:** Accepted
- **Scope:** Installers (`install.sh`, `install.ps1`), Release Automation (`scripts/release.sh`), Documentation (`docs/INSTALL.md`, `README.md`)
- **Related Docs:** [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-01, T35-09, T35-12, T35-13, [`spec-index.md`](spec-index.md) SPEC-192, [`risk-register.md`](risk-register.md) RSK-P35-03

### Context

`install.sh`, `install.ps1`, `scripts/release.sh`, and `docs/INSTALL.md` still default to the legacy internal GitHub Enterprise host and repo (`github.ibm.com` / `jfls/sdd-workflower-agent`), while the repository is published publicly on `https://github.com/jflopez08/sdd-workflower-agent`. In addition, Phase 34 Carryover #1 noted that `scripts/release.sh` only supported `DRY_RUN=true` via environment variable rather than a `--dry-run` CLI flag (and lacked `--help`).

### Decision

Align all default remote host/repo references to public GitHub and add CLI flag ergonomics to `scripts/release.sh`:

- **Default host/repo alignment:** Change defaults across `install.sh`, `install.ps1`, `scripts/release.sh`, `docs/INSTALL.md`, and `README.md` to `GH_HOST=github.com` and `REPO=jflopez08/sdd-workflower-agent` (using `https://raw.githubusercontent.com/jflopez08/sdd-workflower-agent/main/install.{sh,ps1}` for quick-start commands).
- **Optional `GH_TOKEN` & retained overrides:** Document `GH_TOKEN` as optional for public GitHub (required for private repos, GHE, or avoiding API rate limits). Preserve `GH_HOST`, `REPO`, and `GH_TOKEN` environment variable overrides so GHE/private-fork users remain fully supported (`RSK-P35-03`).
- **`scripts/release.sh` CLI flags:** Add `--dry-run` CLI flag alias (retaining `DRY_RUN=true` backward compatibility) and `-h`/`--help` usage output, parsing flags and positional `<version>` in any order.

### Alternatives Considered

- **Hard-code `github.com` and remove `GH_HOST`/`REPO` overrides** — Rejected. Breaks internal GHE and private-fork users (`RSK-P35-03`).
- **Keep `DRY_RUN=true` env var only in `scripts/release.sh`** — Rejected. Leaves Phase 34 Carryover #1 open and makes dry-run invocations inconsistent with `install.sh --dry-run` and `bootstrap_qa.sh --dry-run`.

### Consequences

- Out-of-the-box installation and release tooling work directly against public `https://github.com/jflopez08/sdd-workflower-agent`.
- GHE and fork consumers retain full override compatibility via `GH_HOST`, `REPO`, and `GH_TOKEN`.
- `./scripts/release.sh --dry-run <version>` and `./scripts/release.sh --help` provide predictable, self-documenting CLI ergonomics.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T35-01)
- [x] `scripts/release.sh`, `install.sh`, and `install.ps1` updated with `github.com`, `jflopez08/sdd-workflower-agent`, and `--dry-run`/`--help` flags (T35-09)
- [x] `docs/INSTALL.md` and `README.md` updated with public GitHub quick-start and zero `jfls/sdd-workflower-agent` defaults (T35-12)
- [x] `bash install.sh --dry-run` and `./scripts/release.sh --dry-run 1.29.0` verified (T35-13)

---

## DEC-P35-05: Promote Rules Prefix, Mode `allowedSubagents:` Parity & `install.ps1` `pwsh` AST Checks into CI

- **Date:** 2026-12-24 (Phase 35)
- **Status:** Accepted
- **Scope:** CI Scripts (`scripts/ci-lint.sh`, `scripts/ci-validate-personas.sh`, `scripts/ci-test.sh`) & GitHub Actions Workflows (`.github/workflows/skill-lint.yml`, `.github/workflows/agent-persona-lint.yml`)
- **Related Docs:** [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-01, T35-02, T35-11, T35-12, T35-13, [`DEC-P34-05`](#dec-p34-05-official-ibm-bob-allowedsubagents-flat-list-mandatory-per-workflow-subagent-delegation--minor-release-v1280), [`DEC-P34-06`](#dec-p34-06-mode-to-rules-consolidation-c-20-d-24d-26--canonical---letter--prefix-rule-format), [`spec-index.md`](spec-index.md) SPEC-193, [`risk-register.md`](risk-register.md) RSK-P35-04, RSK-P35-05

### Context

In Phase 34, three checks were run ad hoc rather than enforced automatically in CI (Phase 34 Carryover #2 and #3): the canonical `- (Letter-##)` prefix rule format in `rules/sdd-rules.md`, 1:1 `allowedSubagents:` + `customInstructions` parity in `modes/sdd-workflower.yaml`, and PowerShell AST syntax checking on `install.ps1`. Without automated CI gates, future edits can silently introduce drift or PowerShell syntax regressions.

### Decision

Promote all three checks into permanent CI scripts and GitHub Actions workflows:

- **`scripts/ci-lint.sh` (Pass 4 — rules format):** Verify `rules/sdd-rules.md` exists, no stray `rules/[0-9][0-9]-*.md` files exist, every rule bullet matches `^- \([CSTD]-[0-9]{2}\) `, and zero lines end with trailing suffix ` \([CSTD]-[0-9]{2}\)$`.
- **`scripts/ci-validate-personas.sh` (Check 4 — mode parity):** Parse `modes/sdd-workflower.yaml` via PyYAML (reusing its temp venv), assert `allowedSubagents:` matches the exact set of `agent_personas/*.md` stems (excluding `AGENTS.md`), and assert every persona name appears in `customInstructions` (`RSK-P35-04`).
- **`scripts/ci-test.sh` & `.github/workflows/skill-lint.yml` (`install.ps1` AST check):** Include `install.sh` in `bash -n` and add a conditional `pwsh` AST syntax check (`[System.Management.Automation.Language.Parser]::ParseFile`) for `install.ps1` in `scripts/ci-test.sh` (logging `[WARN]` when `pwsh` is absent locally per `RSK-P35-05`), plus an unconditional `pwsh` AST syntax check step in `.github/workflows/skill-lint.yml`.
- **Workflow `paths:` triggers:** Expand `.github/workflows/skill-lint.yml` `paths:` for `rules/**`, `modes/sdd-workflower.yaml`, `install.sh`, and `install.ps1`, and add `modes/sdd-workflower.yaml` to `.github/workflows/agent-persona-lint.yml` `paths:`.

### Alternatives Considered

- **Leave checks as manual commands in `tasks.md` validation blocks** — Rejected. Leaves Phase 34 Carryover #2 and #3 open and permits silent drift across PRs.
- **Fail `scripts/ci-test.sh` hard when `pwsh` is missing on Linux dev hosts** — Rejected. Local Linux environments frequently lack `pwsh`; warning locally while enforcing unconditionally in GitHub Actions balances DX and rigor (`RSK-P35-05`).

### Consequences

- Regressions in `rules/sdd-rules.md` format, `modes/sdd-workflower.yaml` `allowedSubagents:` parity, or `install.ps1` syntax fail CI automatically.
- Changes to `rules/`, `modes/sdd-workflower.yaml`, `install.sh`, or `install.ps1` trigger the relevant GitHub Actions workflows directly.
- Intermediate PRs that add/remove a persona without updating `modes/sdd-workflower.yaml` will fail CI until both land together (`RSK-P35-04`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T35-01)
- [x] `specs/constitution.md` §2.5 and §7.6 amended to v1.20 codifying CI enforcement of prefix format and `allowedSubagents:` parity (T35-02)
- [x] `scripts/ci-lint.sh`, `scripts/ci-validate-personas.sh`, `scripts/ci-test.sh`, `.github/workflows/skill-lint.yml`, and `.github/workflows/agent-persona-lint.yml` updated and passing (T35-11)
- [x] `scripts/AGENTS.md` and `docs/ARCHITECTURE.md` updated to document promoted CI parity gates (T35-12)
- [x] Full CI suite passes on final branch state (T35-13)

---

## DEC-P35-06: `MINOR` Release `v1.29.0` (`1.28.0` → `1.29.0`)

- **Date:** 2026-12-24 (Phase 35)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.29.0`
- **Related Docs:** [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-01, T35-02, T35-13, T35-14, T35-15, T35-16, [`DEC-P34-05`](#dec-p34-05-official-ibm-bob-allowedsubagents-flat-list-mandatory-per-workflow-subagent-delegation--minor-release-v1280), [`spec-index.md`](spec-index.md) SPEC-194, [`risk-register.md`](risk-register.md) RSK-P35-06

### Context

Phase 35 introduces backward-compatible new capabilities (`skills/task-review/`, `skills/qa-bash/`, `skills/qa-powershell/`, `agent_personas/qa-runner-bash.md`, `agent_personas/qa-runner-powershell.md`, `scripts/release.sh --dry-run`, promoted CI parity gates) and updates default remote host/repo pointers while keeping GHE overrides and the single rule-file architecture intact.

### Decision

Publish Phase 35 as **`MINOR` release `v1.29.0` (`1.28.0` → `1.29.0`)** with canonical inventory totals of **23 skills**, **17 agent personas**, and **1 rule file** (`95` rules):

- **SemVer rationale:** Consistent with the `1.x` minor cadence (`DEC-P32-06`, `DEC-P33-06`, `DEC-P34-05`), net-new skills/personas, CI gates, and `--dry-run` CLI ergonomics warrant a `MINOR` bump; no existing skill, persona, or rule ID is removed.
- **Synchronized counts & release artifacts:** Keep all 23 `skills/*/SKILL.md` `metadata.version` fields synced to `1.29.0` via `scripts/sync-skill-versions.sh`, verify zero doc/count drift across `AGENTS.md`, `docs/`, `README.md`, and `modes/sdd-workflower.yaml` (`RSK-P35-06`), validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, and rehearse with `./scripts/release.sh --dry-run 1.29.0` prior to tagging.

### Alternatives Considered

- **`PATCH` bump (`v1.28.1`)** — Rejected. Adds 3 skills, 2 personas, new CI gates, and a new release CLI flag, exceeding patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. No skills or personas are retired, and `GH_HOST`/`REPO`/`DRY_RUN` backward compatibility is retained.

### Consequences

- Version advances cleanly from `1.28.0` to `1.29.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.29.0`.
- Phase 35 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-35/notes.md`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T35-01)
- [x] `specs/constitution.md` amended to v1.20 documenting 23 skills and 17 personas (T35-02)
- [x] Full CI suite, installer dry run, `release.sh --dry-run 1.29.0`, line-count, and frozen-history audits pass (T35-13)
- [x] Pre-tag gates `V35-01`–`V35-13` recorded `✅ PASS` and `RSK-P35-01`–`RSK-P35-06` transitioned to `🟢 Mitigated` (T35-14)
- [x] `VERSION` bumped to `1.29.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated (T35-15)
- [x] Tag `v1.29.0` and GitHub release published, `V35-14`–`V35-16` closed, Phase 35 frozen in place, and `notes.md` created (T35-16)

---

## DEC-P36-01: Workspace-Scoped Installation (`--workspace` / `-Workspace`) with Mode-Scoped Rules & Workspace-First Resolution

- **Date:** 2026-12-24 (Phase 36)
- **Status:** Accepted
- **Scope:** Installers (`install.sh`, `install.ps1`), Mode Configuration (`modes/sdd-assistant.yaml`), Rule Resolution & Documentation (`docs/INSTALL.md`, `README.md`)
- **Related Docs:** [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-03, T36-07, T36-09, T36-10, T36-11, T36-12, [`constitution.md`](constitution.md) §1.4, §2.5, [`spec-index.md`](spec-index.md) SPEC-195, SPEC-200, [`risk-register.md`](risk-register.md) RSK-P36-02, RSK-P36-03

### Context

`install.sh` and `install.ps1` currently install exclusively into the global `~/.bob/` directory (`custom_modes.yaml`, `skills/`, `agents/`, `rules-sdd-workflower/`). Teams that want project-pinned versions of `SDD Assistant`, isolated evaluation workspaces, or per-repository custom modes/rules without modifying their global Bob configuration lack a workspace-scoped installation target.

### Decision

Add workspace-scoped installation to both installers while preserving global `~/.bob/` as the default:

- **Workspace CLI flags:** Support `--workspace <path>` / `-w <path>` in `install.sh` and `-Workspace <path>` in `install.ps1` (mutually validated with existing flags), targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}`.
- **Mode-scoped rules (never `.bob/rules/`):** Always install `sdd-rules.md` into `<ws>/.bob/rules-sdd-assistant/sdd-rules.md` rather than workspace-wide `<ws>/.bob/rules/`, preventing `SDD Assistant` rules from leaking into unrelated Bob modes (`RSK-P36-02`).
- **Workspace-first resolution:** Configure `modes/sdd-assistant.yaml` to resolve rules and agent assets workspace-first (`.bob/rules-sdd-assistant/sdd-rules.md`, then global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`).
- **Backup & trust guidance:** Emit clear backup/overwrite handling warnings (avoiding untracked `.bak.*` clutter in Git-tracked workspace repos via explicit backup notices or `.gitignore` hints, `RSK-P36-03`) and remind users about Bob workspace trust/security prompts when opening a project with `.bob/custom_modes.yaml`.

### Alternatives Considered

- **Install rules into `<ws>/.bob/rules/sdd-rules.md`** — Rejected. Workspace-wide `.bob/rules/` applies to every Bob mode in that workspace, leaking SDD-specific rules outside `sdd-assistant` (`RSK-P36-02`).
- **Replace global `~/.bob/` install entirely with workspace-only install** — Rejected. Breaks existing single-user global workflows and backward compatibility.

### Consequences

- Developers and teams can install `SDD Assistant` into any project workspace independently of `~/.bob/`.
- Mode-scoped `.bob/rules-sdd-assistant/` keeps other Bob modes clean in the same repository.
- Documentation (`docs/INSTALL.md`, `README.md`) and installers provide clear backup, `.gitignore`, and workspace-trust guidance.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T36-01)
- [x] `specs/constitution.md` §1.4 and §2.5 amended for workspace-scoped installation and `rules-sdd-assistant/` (T36-03)
- [x] `modes/sdd-assistant.yaml` implements workspace-first rule resolution (T36-07)
- [x] `install.sh` supports `--workspace`/`-w` targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` (T36-09)
- [x] `install.ps1` supports `-Workspace` with full feature parity (T36-10)
- [x] End-to-end workspace install & backup/trust guidance verified (T36-11, T36-12)

---

## DEC-P36-02: Repository-Wide Apache License 2.0 Unification

- **Date:** 2026-12-24 (Phase 36)
- **Status:** Accepted
- **Scope:** Repository Licensing (`LICENSE`, `skills/skill-creator/LICENSE.txt`, `skills/subagent-creator/LICENSE.txt`, `specs/constitution.md` §9.3)
- **Related Docs:** [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-02, T36-03, T36-11, T36-12, [`spec-index.md`](spec-index.md) SPEC-197

### Context

The repository currently has no root `LICENSE` file, while two individual skill directories (`skills/skill-creator/LICENSE.txt` and `skills/subagent-creator/LICENSE.txt`) contain duplicate Apache License 2.0 copies. This creates ambiguity for downstream adopters, GitHub license detection, and packaging tooling.

### Decision

Unify the entire repository under a single canonical **Apache License, Version 2.0**:

- **Canonical root `LICENSE`:** Create `LICENSE` at the repository root containing the full canonical Apache License 2.0 text (with trailing newline).
- **Retain `skills/skill-creator/LICENSE.txt` only:** Preserve `skills/skill-creator/LICENSE.txt` solely for Apache 2.0 §4(a) standalone upstream skill packaging compliance.
- **Delete duplicate `skills/subagent-creator/LICENSE.txt`:** Remove `skills/subagent-creator/LICENSE.txt` so no redundant license copies remain.
- **Governance tracking:** List root `LICENSE` as a governed top-level entry point in `specs/constitution.md` §9.3 and root `AGENTS.md`.

### Alternatives Considered

- **Leave license files only inside individual skill directories** — Rejected. Leaves repository-level licensing undefined and breaks GitHub's repository license badge/detection.
- **Delete `skills/skill-creator/LICENSE.txt` too** — Rejected. Risks violating Apache 2.0 §4(a) redistribution notice requirements when `skill-creator` is packaged standalone.

### Consequences

- Exactly two license files exist in the repository: `./LICENSE` and `./skills/skill-creator/LICENSE.txt`.
- GitHub and automated tooling cleanly detect Apache License 2.0 at the repository root.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T36-01)
- [x] Root `LICENSE` created, `skills/subagent-creator/LICENSE.txt` deleted, and `skills/skill-creator/LICENSE.txt` retained (T36-02)
- [x] `specs/constitution.md` §9.3 and root `AGENTS.md` / `README.md` updated to reference root `LICENSE` (T36-03, T36-11)
- [x] License file audit confirms exactly `./LICENSE` and `./skills/skill-creator/LICENSE.txt` (T36-12)

---

## DEC-P36-03: Rename `skills/github-cli/` → `skills/gh-cli-workflows/` & Mirror `skills/git-workflows/` Structure

- **Date:** 2026-12-24 (Phase 36)
- **Status:** Accepted
- **Scope:** GitHub CLI Skill (`skills/gh-cli-workflows/`), `agent_personas/gh-workflows-runner.md`, Cross-Skill & Mode References
- **Related Docs:** [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-03, T36-04, T36-05, T36-06, T36-12, [`DEC-P31-01`](#dec-p31-01-subagent-free-skill-architecture), [`DEC-P33-05`](#dec-p33-05-unify-quick-commit-task-commit-and-git-workflows-into-skillsgit-workflows), [`spec-index.md`](spec-index.md) SPEC-198, SPEC-199, [`risk-register.md`](risk-register.md) RSK-P36-01, RSK-P36-04, RSK-P36-06

### Context

Following Phase 33's unification of `skills/git-workflows/`, `skills/github-cli/` remains asymmetrically named compared to its companion persona `agent_personas/gh-workflows-runner.md` and lacks the companion tooling shipped with `git-workflows` (`templates/`, executable `scripts/` with offline tests, `evals/`, `eval-viewer/`, and TOC-compliant `references/`).

### Decision

Rename `skills/github-cli/` → **`skills/gh-cli-workflows/`** and bring it to structural and quality parity with `skills/git-workflows/`:

- **Directory & skill rename:** Rename `skills/github-cli/` to `skills/gh-cli-workflows/` (`name: gh-cli-workflows`, `display_name: GitHub CLI Workflows`), keeping the skill count at **23** and strictly subagent-free (`DEC-P31-01`).
- **`SKILL.md` & `README.md` refactor:** Restructure `SKILL.md` (strictly `<= 500` lines, inline single-line `description` without colons) with `## Workflow Selection`, `## Use When` / `## Do Not Use When` / `## Routed From`, `## Operating Assumptions`, `## ⚠️ Mandatory Rules`, `## Reference Files`, and 4 structured workflows (PRs & Code Reviews; Issues, Labels & Backlog Triage; GitHub Actions & CI Inspection; Releases, Repositories & `gh api` Automation). Mirror `skills/git-workflows/README.md`.
- **Companion tooling parity:** Add/update TOC-compliant `references/` (`## Contents`), `templates/`, `scripts/` (`check_gh_auth.sh`, `pr_status_summary.sh`, `test_gh_scripts.sh`, `validate_skill.py` with `.sh` executable under `set -euo pipefail`), `evals/{evals.json,train.json}`, and `eval-viewer/{generate_review.py,viewer.html}` (`RSK-P36-06`).
- **Active reference migration & legacy cleanup:** Migrate `agent_personas/gh-workflows-runner.md`, all active `skills/`, `modes/sdd-assistant.yaml`, and docs to `gh-cli-workflows`, and add legacy `github-cli` removal to `--clean` / `-Clean` (`RSK-P36-01`, `RSK-P36-04`).

### Alternatives Considered

- **Keep directory name `skills/github-cli/` while adding companion files** — Rejected. Leaves naming asymmetric against `git-workflows` and `gh-workflows-runner.md`.
- **Merge `gh-cli-workflows` into `git-workflows`** — Rejected. Would bloat `git-workflows/SKILL.md` past the 500-line ceiling and conflate local git operations with GitHub API/Actions/PR workflows.

### Consequences

- Consistent sibling pair: `skills/git-workflows/` (`git-workflows-runner.md`) and `skills/gh-cli-workflows/` (`gh-workflows-runner.md`).
- Users upgrading from `v1.29.0` remove stale `github-cli` copies automatically via `--clean` / `-Clean`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T36-01)
- [x] `skills/github-cli/` renamed to `skills/gh-cli-workflows/` with refactored `SKILL.md` (`<= 500` lines) and `README.md` (T36-04)
- [x] Companion `references/` TOCs, `templates/`, `scripts/` (+ offline tests), `evals/`, and `eval-viewer/` added and passing (T36-05)
- [x] `agent_personas/gh-workflows-runner.md` and active `skills/` migrated from `github-cli` to `gh-cli-workflows` (T36-06)
- [x] Full skill validation and rename audit pass with zero dangling active `github-cli` refs (T36-12)

---

## DEC-P36-04: Rebrand `SDD Workflower` → `SDD Assistant` (`sdd-assistant-agent`, Mode `sdd-assistant`, `rules-sdd-assistant/`)

- **Date:** 2026-12-24 (Phase 36)
- **Status:** Accepted
- **Scope:** Brand/Repository Identity, Mode (`modes/sdd-assistant.yaml`), Rules Directory (`rules-sdd-assistant/`), Installers (`--clean`/`-Clean`), Scripts, Workflows & Living Docs
- **Related Docs:** [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-03, T36-07, T36-08, T36-09, T36-10, T36-11, T36-12, [`spec-index.md`](spec-index.md) SPEC-200, [`risk-register.md`](risk-register.md) RSK-P36-01, RSK-P36-04, RSK-P36-05

### Context

The bundle has evolved beyond a rigid workflow runner into a full specification-driven development assistant spanning lifecycle skills, language QA runners, code review, git/GitHub workflows, and release automation. Renaming the public brand, repository slug, mode slug, and mode-scoped rules folder aligns the product identity with its current scope.

### Decision

Rebrand all active repository surfaces while strictly preserving immutable historical records:

- **Canonical new identity:**
  - Display name: **`SDD Assistant`** (replacing `SDD Workflower`)
  - Repository slug / remote default: **`sdd-assistant-agent`** / `jflopez08/sdd-assistant-agent` (replacing `sdd-workflower-agent` / `jflopez08/sdd-workflower-agent`, preserving `GH_HOST`/`REPO`/`GH_TOKEN` overrides)
  - Mode file & slug: **`modes/sdd-assistant.yaml`** with `slug: sdd-assistant` (replacing `modes/sdd-workflower.yaml` / `sdd-workflower`)
  - Mode-scoped rules directory: **`rules-sdd-assistant/`** (replacing `rules-sdd-workflower/`)
- **Frozen historical snapshots untouched:** Do **not** alter `specs/phases/phase-01/`–`phase-35/`, `phase-file-examples/`, `phase-planning-prompts/`, or historical entries in `CHANGELOG.md` and `specs/decisions.md` (`RSK-P36-05`).
- **Automated upgrade migration (`--clean` / `-Clean`):** Extend `install.sh --clean` and `install.ps1 -Clean` to detect and remove legacy `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries with migration hints (`RSK-P36-04`).

### Alternatives Considered

- **Global find-and-replace including frozen phases and historical `CHANGELOG.md` entries** — Rejected. Corrupts immutable historical records and violates `specs/constitution.md` §2.6 (`RSK-P36-05`).
- **Rename display name only while keeping `sdd-workflower` slug and `rules-sdd-workflower/`** — Rejected. Leaves confusing split branding between docs, mode YAML, and installed directories.

### Consequences

- Active repo surfaces uniformly present `SDD Assistant` / `sdd-assistant-agent` / `sdd-assistant` / `rules-sdd-assistant/`.
- Existing users upgrading via `--clean` / `-Clean` cleanly retire legacy `sdd-workflower` mode entries, `rules-sdd-workflower/`, and `github-cli`.
- Historical phase archives and changelogs remain byte-for-byte intact.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T36-01)
- [x] `specs/constitution.md` (v1.21) and `specs/requirements.md` updated to `SDD Assistant` / `sdd-assistant-agent` (T36-03)
- [x] `modes/sdd-workflower.yaml` renamed to `modes/sdd-assistant.yaml` (`slug: sdd-assistant`) and `rules/sdd-rules.md` rebranded (T36-07)
- [x] `scripts/`, `.github/workflows/`, `templates/modes/`, and active `skills/` rebranded (T36-08)
- [x] `install.sh --clean` and `install.ps1 -Clean` retire `github-cli`, `rules-sdd-workflower/`, and `sdd-workflower` mode entries (T36-09, T36-10)
- [x] Living `specs/`, `docs/`, `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` files synchronized with zero frozen-history edits (T36-11, T36-12)

---

## DEC-P36-05: Propagate `--dry-run` in `scripts/release.sh` `run_sync` (Phase 35 Carryover #1)

- **Date:** 2026-12-24 (Phase 36)
- **Status:** Accepted
- **Scope:** Release Automation (`scripts/release.sh`)
- **Related Docs:** [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-08, T36-12, [`DEC-P35-04`](#dec-p35-04-align-default-hostrepo-to-githubcomjflopez08sdd-workflower-agent--add-scriptsreleasesh---dry-run), [`spec-index.md`](spec-index.md) SPEC-201

### Context

Phase 35 Carryover #1 identified that `scripts/release.sh` accepts `--dry-run` (and `DRY_RUN=true`) at the top level, but its `run_sync` helper does not propagate `--dry-run` when invoking `scripts/sync-skill-versions.sh`, creating inconsistent dry-run behavior and risking unintended workspace edits if a dry-run path hits sync directly.

### Decision

Update `run_sync` in `scripts/release.sh` to propagate `--dry-run` to `scripts/sync-skill-versions.sh` whenever `DRY_RUN=true` (while preserving non-dry-run behavior unchanged).

### Alternatives Considered

- **Skip calling `run_sync` entirely during `DRY_RUN=true`** — Rejected. Loses dry-run visibility into which `SKILL.md` files `sync-skill-versions.sh` would modify.

### Consequences

- `./scripts/release.sh --dry-run <version>` and `DRY_RUN=true ./scripts/release.sh <version>` both exercise `sync-skill-versions.sh --dry-run` cleanly without mutating files.
- Closes Phase 35 Carryover #1 permanently.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T36-01)
- [x] `scripts/release.sh` `run_sync` propagates `--dry-run` when `DRY_RUN=true` (T36-08)
- [x] `./scripts/release.sh --dry-run 1.30.0` verified with zero mutated files (T36-12)

---

## DEC-P36-06: `MINOR` Release `v1.30.0` (`1.29.0` → `1.30.0`)

- **Date:** 2026-12-24 (Phase 36)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.30.0`
- **Related Docs:** [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-11, T36-12, T36-13, T36-14, T36-15, [`DEC-P35-06`](#dec-p35-06-minor-release-v1290-1280--1290), [`spec-index.md`](spec-index.md) SPEC-202, [`risk-register.md`](risk-register.md) RSK-P36-04

### Context

Phase 36 delivers workspace-scoped installation, Apache 2.0 root `LICENSE` unification, `github-cli` → `gh-cli-workflows` rename and tooling enhancement, the `SDD Assistant` / `sdd-assistant-agent` rebrand, and the `release.sh` `run_sync --dry-run` fix — while keeping inventory totals at **23 skills**, **17 agent personas**, **1 rule file** (`95` rules), and **1 mode** (`sdd-assistant`) and providing automated `--clean` / `-Clean` migration.

### Decision

Publish Phase 36 as **`MINOR` release `v1.30.0` (`1.29.0` → `1.30.0`)** with canonical inventory totals of **23 skills**, **17 agent personas**, **1 rule file** (`95` rules), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`, `DEC-P33-06`, `DEC-P34-05`, `DEC-P35-06`), pairing new capabilities and renames with automated `--clean`/`-Clean` upgrade migration and prominent upgrade notes in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (`RSK-P36-04`).
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.30.0` via `scripts/sync-skill-versions.sh`, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.30.0`, merge release PR, publish tag `v1.30.0`, freeze Phase 36 in place, and write `specs/phases/phase-36/notes.md`.

### Alternatives Considered

- **`PATCH` bump (`v1.29.1`)** — Rejected. Scope includes workspace installation, root `LICENSE`, skill rename/enhancement, and full rebrand.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Continues the `1.x` minor cadence with preserved global default installs, unchanged inventory counts (`23`/`17`/`1`/`1`), and automated `--clean`/`-Clean` migration.

### Consequences

- Version advances cleanly from `1.29.0` to `1.30.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.30.0`.
- Phase 36 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-36/notes.md`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T36-01)
- [x] Living specs, docs, `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` files synchronized (T36-11)
- [x] Full CI suite, workspace install & `--clean` tests, `release.sh --dry-run`, rename/license/line-count/frozen-history audits pass (T36-12)
- [x] Pre-tag gates `V36-01`–`V36-12` recorded `✅ PASS` and `RSK-P36-01`–`RSK-P36-06` transitioned to `🟢 Mitigated` (T36-13)
- [x] `VERSION` bumped to `1.30.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated (T36-14)
- [x] Tag `v1.30.0` and GitHub release published, `V36-13`–`V36-15` closed, Phase 36 frozen in place, and `notes.md` created (T36-15)

---

## DEC-P37-01: Built-In `explore` and `general` Subagents in `allowedSubagents`, Persona-Named `spawn_subagent` Calls & CI Check 4 Allow-List

- **Date:** 2026-12-25 (Phase 37)
- **Status:** Accepted
- **Scope:** Mode Configuration (`modes/sdd-assistant.yaml`), Critical/Testing Rules (`rules/sdd-rules.md` `C-20`, `T-07`), Persona CI Parity Gate (`scripts/ci-validate-personas.sh` Check 4)
- **Related Docs:** [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-02, T37-03, T37-11, T37-12, [`spec-index.md`](spec-index.md) SPEC-203, [`risk-register.md`](risk-register.md) RSK-P37-01, RSK-P37-04

### Context

GitHub issues `#38` and `#39` identified two delegation defects in `modes/sdd-assistant.yaml` and `rules/sdd-rules.md`: named workflow stages invoked `spawn_subagent` with `name: "general"` (which discards the designated custom persona's tools, constraints, and instructions), and IBM Bob's built-in `explore` and `general` agents were omitted from `allowedSubagents:` (preventing ad-hoc exploration/general delegation when no custom persona applies). Additionally, the generic `spawn_subagent` tool default ("do the work yourself") lacked an explicit precedence statement overriding it for named-persona workflow stages (`#39`).

### Decision

Keep custom personas strictly enforced for named workflow stages while enabling Bob's two built-in agents for ad-hoc delegation:

- **`allowedSubagents:` composition (19 entries):** Retain 1:1 parity with all **17** custom agent personas in `agent_personas/*.md` and add IBM Bob's **2** built-in agents (`explore` and `general`) for ad-hoc exploration or non-persona general delegation only.
- **Persona-named `spawn_subagent` calls:** Switch every named workflow stage, flow example, `C-20`, and `T-07` from `name: "general"` to `name: "<persona>"` matching the designated persona (e.g., `name: "task-reviewer"`), retaining the mandatory `Act as the <agent_persona_name> agent persona.` opener in `description`.
- **Delegation precedence (`#39`):** Add an explicit precedence statement in `modes/sdd-assistant.yaml` (`roleDefinition` and `CRITICAL ORCHESTRATOR RULES` #3) and `rules/sdd-rules.md` (`C-20`) stating that the mode's mandatory delegation overrides the generic `spawn_subagent` default of doing the work yourself for named-persona workflow stages.
- **CI Check 4 allow-list:** Update `scripts/ci-validate-personas.sh` Check 4 to allow-list `BUILTIN_ALLOWED_SUBAGENTS = {"explore", "general"}`, requiring `allowedSubagents` to equal `set(persona_stems) | BUILTIN_ALLOWED_SUBAGENTS` (exact 19 entries, zero duplicates or unknown names), while `customInstructions` coverage continues checking the 17 custom persona stems.

### Alternatives Considered

- **Disallow built-in `explore` and `general` entirely** — Rejected. Prevents Bob from using its native built-in exploration and general-purpose subagents for ad-hoc tasks outside named SDD workflow stages (`#38`).
- **Keep `name: "general"` for named workflow stages and rely on opener prose** — Rejected. Bypasses persona-scoped `groups`, `allowTools`, `denyTools`, and custom instructions, breaking least-privilege delegation.

### Consequences

- Named SDD workflow stages execute under their designated custom persona with explicit precedence over inline execution (`#38`, `#39`).
- Ad-hoc exploration and non-persona delegation can invoke built-in `explore` or `general` cleanly.
- `scripts/ci-validate-personas.sh` Check 4 prevents unknown entries, duplicates, or missing personas while explicitly accounting for the 2 built-in agents (`RSK-P37-01`).

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T37-01)
- [x] `specs/constitution.md` §7.6 amended to v1.22 documenting 17 custom personas + 2 built-in agents in `allowedSubagents` (T37-02)
- [x] `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` (`C-20`, `T-07`), and `scripts/ci-validate-personas.sh` Check 4 updated and passing (T37-03)
- [x] `AGENTS.md`, `agent_personas/AGENTS.md`, and `docs/ARCHITECTURE.md` synchronized with built-in subagent policy (T37-11)
- [x] Issues `#38` and `#39` verified closed citing resolving commit SHAs and full CI passes (T37-12)

---

## DEC-P37-02: Canonical Release Notes Path `release-notes/RELEASE_NOTES.md`

- **Date:** 2026-12-25 (Phase 37)
- **Status:** Accepted
- **Scope:** Mode Configuration (`modes/sdd-assistant.yaml`), Release/Review Skills & Validator Personas (`#43`)
- **Related Docs:** [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-05, T37-06, T37-12, [`spec-index.md`](spec-index.md) SPEC-205, [`risk-register.md`](risk-register.md) RSK-P37-04

### Context

Issue `#43` noted inconsistent release-notes file path references across mode instructions, skills, and validator personas (mixing bare `RELEASE_NOTES.md` with `release-notes/RELEASE_NOTES.md`). Inconsistent paths risk generating or validating release notes at the wrong location during release preparation.

### Decision

Standardize the canonical release notes path on **`release-notes/RELEASE_NOTES.md`** across `modes/sdd-assistant.yaml`, active skills, and validator personas (aligned with the repository root layout documented in `AGENTS.md` and `scripts/validate-changelog.sh`).

### Alternatives Considered

- **Move release notes to root `RELEASE_NOTES.md`** — Rejected. Conflicts with existing repository layout (`release-notes/RELEASE_NOTES.md`), `scripts/release.sh`, and historical release automation conventions.

### Consequences

- Every active mode instruction, skill, and validator persona references a single unambiguous path: `release-notes/RELEASE_NOTES.md`.
- Eliminates path mismatch failures between `release-prepare`, preflight validation, and `validate-changelog.sh`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T37-01)
- [x] `modes/sdd-assistant.yaml` updated to reference `release-notes/RELEASE_NOTES.md` canonically (T37-05)
- [x] Related skill and persona references verified aligned with `release-notes/RELEASE_NOTES.md` (T37-06)
- [x] Issue `#43` verified closed citing resolving commit SHA (T37-12)

---

## DEC-P37-03: Single Consolidated `rules/sdd-rules.md` (`95` Rules) with Conditional 5th Section (`## Skills-Repository Rules`) & Generalized References

- **Date:** 2026-12-25 (Phase 37)
- **Status:** Accepted
- **Scope:** Consolidated Rules (`rules/sdd-rules.md`), Constitution (`specs/constitution.md` §2.5), Rule Linting (`scripts/ci-lint.sh` Pass 4) (`#45`)
- **Related Docs:** [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-02, T37-07, T37-12, [`DEC-P33-04`](#dec-p33-04-consolidation-of-rules01-criticalmd04-documentationmd-into-single-rulessdd-rulesmd), [`DEC-P34-06`](#dec-p34-06-mode-to-rules-consolidation-c-20-d-24d-26--canonical---letter--prefix-rule-format), [`spec-index.md`](spec-index.md) SPEC-206, [`risk-register.md`](risk-register.md) RSK-P37-03

### Context

Issue `#45` identified two usability problems when `rules/sdd-rules.md` is installed into non-skills consumer repositories: (1) rules specific to `SKILL.md`-based skills repositories appeared mixed alongside general engineering rules without clear scoping, and (2) several rules (`C-09`, `T-04`, `S-31`–`S-33`, `T-05`–`T-06`) contained undefined repository-local references (`Gate V-03`, `Workstream A`, `Workstream B`, `§3.1`).

### Decision

Retain the single consolidated `rules/sdd-rules.md` file with all **95 unchanged rule IDs** (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) and leading-prefix bullet format (`- (Letter-##) `):

- **Conditional 5th section:** Add `## Skills-Repository Rules` as a 5th section grouping skills-repo-only rules, clearly marked as active **only when `SKILL.md` files exist** in the target repository (per `D-22`).
- **Preserve all 95 IDs and CI Pass 4 format:** Move/group existing rules without renumbering, deleting, or altering the `- (Letter-##) ` leading-prefix syntax enforced by `scripts/ci-lint.sh` Pass 4 (`RSK-P37-03`).
- **Generalize undefined references:** Replace undefined local labels in `C-09`, `T-04`, `S-31`–`S-33`, and `T-05`–`T-06` with self-contained, repository-agnostic wording.

### Alternatives Considered

- **Split skills-repository rules into a separate `rules/skills-rules.md` file** — Rejected. Violates `DEC-P33-04` single-file consolidation, complicates workspace/global installer rules handling, and breaks `ci-lint.sh` Pass 4 assumptions.
- **Delete skills-repository rules from `rules/sdd-rules.md`** — Rejected. Loses normative safeguards required when operating on `sdd-assistant-agent` itself or other skill repositories.

### Consequences

- Consumer repos without `SKILL.md` files skip the conditional 5th section cleanly while retaining all general rules.
- All 95 rule IDs stay stable and pass `scripts/ci-lint.sh` Pass 4 unchanged.
- Zero dangling undefined references (`Gate V-03`, `Workstream A/B`, `§3.1`) remain in `rules/sdd-rules.md`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T37-01)
- [x] `specs/constitution.md` §2.5 amended to v1.22 documenting the conditional `## Skills-Repository Rules` section (T37-02)
- [x] `rules/sdd-rules.md` reorganized with 95 unchanged rule IDs, `## Skills-Repository Rules`, and generalized `C-09`, `T-04`, `S-31`–`S-33`, `T-05`–`T-06`; `ci-lint.sh` passes (T37-07)
- [x] Issue `#45` verified closed citing resolving commit SHA (T37-12)

---

## DEC-P37-04: Canonical 3-Step `<base-branch>` Resolution (`D-22`), `none (<reason>)` Reporting (`D-15`) & Step 4 Missing-`specs/` Fallback (`D-25`)

- **Date:** 2026-12-25 (Phase 37)
- **Status:** Accepted
- **Scope:** Rules (`rules/sdd-rules.md` `D-15`, `D-22`, `D-25`), Mode (`modes/sdd-assistant.yaml`), Validator Persona (`agent_personas/release-preflight-checker.md`), Constitution (`specs/constitution.md` §2.6) (`#46`, `#48`, `#50`)
- **Related Docs:** [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-02, T37-05, T37-06, T37-07, T37-12, [`spec-index.md`](spec-index.md) SPEC-205, SPEC-207, [`risk-register.md`](risk-register.md) RSK-P37-04

### Context

Issues `#46`, `#48`, and `#50` highlighted three operational ambiguity gaps when `SDD Assistant` runs across diverse repositories: hardcoded `main` branch assumptions during release/preflight checks (`#46`), silent omission of empty/skipped output sections (`#48`), and undefined behavior when a repository has no `specs/` directory yet (`#50`).

### Decision

Standardize all three behaviors canonically across rules, mode instructions, personas, and `specs/constitution.md`:

- **3-step `<base-branch>` resolution (`D-22`, `#46`):** Resolve `<base-branch>` deterministically via: (1) explicit user/flag override, (2) repository default branch (`gh repo view` / `git symbolic-ref refs/remotes/origin/HEAD`), (3) fallback check for `main`, then `master` (reporting ambiguity if unresolved). Propagate `base_branch` handling into `modes/sdd-assistant.yaml` and `agent_personas/release-preflight-checker.md` (removing hardcoded `clean on \`main\`` assumptions).
- **Explicit `none (<reason>)` reporting (`D-15`, `#48`):** Require reporting `none (<reason>)` rather than silently omitting empty/not-applicable sections or checks.
- **Step 4 missing-`specs/` fallback (`D-25`, `specs/constitution.md` §2.6, `#50`):** When deterministic phase resolution finds no `specs/` directory, stop gracefully, report the missing paths, and offer the Setup & Bootstrap workflow rather than failing cryptically or fabricating phase files.

### Alternatives Considered

- **Hardcode `main` and tell non-`main` repos to override manually** — Rejected. Breaks release preflight and branch checks on repos using `master`, `develop`, or release branches (`#46`).
- **Auto-create `specs/` silently when missing** — Rejected. Mutates the user's repository without consent and violates confirmation-gate discipline (`#50`).

### Consequences

- Non-`main` repositories pass preflight and base-branch workflows deterministically.
- Empty/skipped checks remain visibly auditable via `none (<reason>)`.
- Users opening uninitialized repositories receive a clear, actionable Setup & Bootstrap offer.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T37-01)
- [x] `specs/constitution.md` §2.6 amended to v1.22 with Step 4 missing-`specs/` fallback (T37-02)
- [x] `modes/sdd-assistant.yaml` aligned with `<base-branch>` resolution and missing-`specs/` handling (T37-05)
- [x] `agent_personas/release-preflight-checker.md` updated to use `base_branch` (T37-06)
- [x] `rules/sdd-rules.md` updated with `D-15` `none (<reason>)`, `D-22` 3-step `<base-branch>`, and `D-25` Step 4 fallback (T37-07)
- [x] Issues `#46`, `#48`, and `#50` verified closed citing resolving commit SHAs (T37-12)

---

## DEC-P37-05: Surgical `-u` / `--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`)

- **Date:** 2026-12-25 (Phase 37)
- **Status:** Accepted
- **Scope:** Installers (`install.sh`, `install.ps1`), Integration Tests (`scripts/tests/test_install_uninstall.sh`, `scripts/ci-test.sh`), Constitution (`specs/constitution.md` §1.4), Docs (`docs/INSTALL.md`, `README.md`)
- **Related Docs:** [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-02, T37-08, T37-09, T37-10, T37-11, T37-12, [`DEC-P36-01`](#dec-p36-01-workspace-scoped-installation---workspace---workspace-with-mode-scoped-rules--workspace-first-resolution), [`spec-index.md`](spec-index.md) SPEC-208, [`risk-register.md`](risk-register.md) RSK-P37-02

### Context

Users can install `SDD Assistant` globally (`~/.bob/`) or per-workspace (`<ws>/.bob/`) via `install.sh` and `install.ps1`, including `--clean` / `-Clean` migrations for retired assets. However, neither installer offers a symmetric, safe uninstall flag to remove only `sdd-assistant-agent`-owned files without risking unrelated user skills, personas, or custom modes.

### Decision

Implement surgical uninstall support with full Bash/PowerShell parity:

- **CLI flags:** Add `-u` / `--uninstall` in `install.sh` and `-Uninstall` (with `[Alias("u")]`) in `install.ps1`.
- **Surgical ownership boundary:** Remove **only** `sdd-assistant-agent`-owned items (the 23 bundled skills, 17 bundled custom personas, `rules-sdd-assistant/`, and the `sdd-assistant` entry in `custom_modes.yaml` — preserving all unrelated user skills, personas, and modes untouched, `RSK-P37-02`).
- **Full flag & execution parity:** Support `--workspace`/`-w` (`-Workspace`), `--dry-run` (`-DryRun`), `--clean` (`-Clean`, to also remove legacy `sdd-workflower`/`github-cli` leftovers), offline/piped execution (no network calls required for uninstall), and idempotent re-runs (exiting `0` cleanly when already uninstalled).
- **Automated integration testing:** Add `scripts/tests/test_install_uninstall.sh` covering global, workspace, `--dry-run`, preservation of unrelated user assets, idempotency, and offline/piped runs, and wire it into `scripts/ci-test.sh`.

### Alternatives Considered

- **Delete the entire `~/.bob/` or `<ws>/.bob/` directory** — Rejected. Destructive; wipes unrelated user skills, custom personas, and other Bob modes (`RSK-P37-02`).
- **Document manual `rm -rf` commands only** — Rejected. Error-prone, inconsistent across Bash/PowerShell, and lacks `--dry-run` safety and YAML mode-entry surgery.

### Consequences

- Users can cleanly install, migrate, dry-run, and uninstall `SDD Assistant` globally or per workspace using a single symmetric toolset.
- Unrelated Bob customizations remain untouched across installs, upgrades, and uninstalls.
- Automated tests prevent regressions in uninstall safety and idempotency.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T37-01)
- [x] `specs/constitution.md` §1.4 and `specs/requirements.md` updated with surgical uninstall contract (T37-02)
- [x] `install.sh` implements `-u` / `--uninstall` with workspace, dry-run, `--clean`, offline/piped, and idempotent support (T37-08)
- [x] `install.ps1` implements `-Uninstall` (`-u` alias) with full parity (T37-09)
- [x] `scripts/tests/test_install_uninstall.sh` passes and is wired into `scripts/ci-test.sh` (T37-10)
- [x] `AGENTS.md`, `README.md`, and `docs/INSTALL.md` document uninstall usage (T37-11)
- [x] Full CI suite passes including uninstall integration tests (T37-12)

---

## DEC-P37-06: `MINOR` Release `v1.31.0` (`1.30.0` → `1.31.0`)

- **Date:** 2026-12-25 (Phase 37)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.31.0`
- **Related Docs:** [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-11, T37-12, T37-13, T37-14, [`DEC-P36-06`](#dec-p36-06-minor-release-v1300-1290--1300), [`spec-index.md`](spec-index.md) SPEC-209, [`risk-register.md`](risk-register.md) RSK-P37-05

### Context

Phase 37 resolves all 13 open GitHub issues (`#38`–`#50`), adds IBM Bob built-in `explore` and `general` agents to `allowedSubagents` alongside persona-named delegation (`DEC-P37-01`), introduces the conditional `## Skills-Repository Rules` section (`DEC-P37-03`), standardizes `release-notes/RELEASE_NOTES.md`, `<base-branch>`, `none (<reason>)`, and missing-`specs/` handling (`DEC-P37-02`, `DEC-P37-04`), and delivers surgical `-u`/`--uninstall` and `-Uninstall`/`-u` installer capabilities with automated integration tests (`DEC-P37-05`).

### Decision

Publish Phase 37 as **`MINOR` release `v1.31.0` (`1.30.0` → `1.31.0`)** with canonical inventory totals of **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` in `allowedSubagents`, `19` entries total), **1 rule file** (`95` rules), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P36-06`); surgical installer uninstall (`-u`/`--uninstall`, `-Uninstall`/`-u`), built-in subagent support, and the conditional rules section introduce backward-compatible new capabilities without removing any skill, custom persona, or rule ID.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.31.0` via `scripts/sync-skill-versions.sh`, verify all 13 issues (`#38`–`#50`) are closed citing resolving commit SHAs, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.31.0`, merge the release PR, publish tag `v1.31.0`, freeze Phase 37 in place, and author 7-section `specs/phases/phase-37/notes.md`.

### Alternatives Considered

- **`PATCH` bump (`v1.30.1`)** — Rejected. Adds new installer CLI flags (`-u`/`--uninstall`, `-Uninstall`/`-u`), built-in `explore`/`general` `allowedSubagents` support, and a new conditional rules section beyond patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing global and workspace installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.30.0` to `1.31.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.31.0`.
- Phase 37 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-37/notes.md`.

### Verification & Exit Gates

- [x] Decision recorded in specs/decisions.md (T37-01)
- [x] All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T37-11)
- [x] Full CI suite, uninstall integration tests, GitHub issue closure audit (`#38`–`#50`), line-limit & frozen-history audits pass (T37-12)
- [x] Pre-tag gates `V37-01`–`V37-12` recorded `✅ PASS`, `RSK-P37-01`–`RSK-P37-05` mitigated, `VERSION` bumped to `1.31.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.31.0` passes (T37-13)
- [x] Release PR merged, tag `v1.31.0` & GitHub release published, `V37-13`–`V37-15` closed, Phase 37 frozen in place, and 7-section `notes.md` created (T37-14)

---

## DEC-P38-01: DRY Single-Definition Consolidation (Delegation, Rule Loading, 4-State `D-25` Step 4) & `#55` Residual Platform-Prompt ADR

- **Date:** 2026-12-25 (Phase 38)
- **Status:** Accepted
- **Scope:** Mode Configuration (`modes/sdd-assistant.yaml`), Consolidated Rules (`rules/sdd-rules.md` `D-25` Step 4), Constitution (`specs/constitution.md` §2.6) (`#55`, `#56`, `#58`, `#65`, `#66`)
- **Related Docs:** [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-02, T38-03, T38-04, T38-11, [`DEC-P37-01`](#dec-p37-01-built-in-explore-and-general-subagents-in-allowedsubagents-persona-named-spawn_subagent-calls--ci-check-4-allow-list), [`DEC-P37-04`](#dec-p37-04-canonical-3-step-base-branch-resolution-d-22-none-reason-reporting-d-15--step-4-missing-specs-fallback-d-25), [`spec-index.md`](spec-index.md) SPEC-210, SPEC-211, [`risk-register.md`](risk-register.md) RSK-P38-01

### Context

GitHub issues `#55`, `#56`, `#58`, `#65`, and `#66` identified excessive duplication and ambiguity in `modes/sdd-assistant.yaml` and `rules/sdd-rules.md`:

- Delegation policy, built-in `explore`/`general` guidance, and the override statement appeared in five places (`#55`, `#66`).
- Rule-loading instructions appeared in four places without distinguishing context-injected rules from disk reads or providing an actionable install command when rules are absent from both context and disk (`#56`, `#65`).
- Missing-`specs/` handling was duplicated in the mode and only distinguished "present" vs "missing," leaving constitution-only and phase-only partial repositories ambiguous (`#58`).
- Separately, IBM Bob's external `spawn_subagent` platform prompt continues to carry a generic default suggesting the parent agent do work itself (`#55`). Because that platform prompt is outside this repository's control, it cannot be patched here.

### Decision

Establish a single canonical definition for each cross-cutting policy, replacing repeated copies with concise pointers:

- **Delegation (`#55`, `#66`):** Keep the single full policy (mandate, override of generic `spawn_subagent` default, built-in `explore`/`general` note, mandatory opener, citing `C-20`) in `roleDefinition` under `SUBAGENT DELEGATION — MANDATORY (C-20)`. Replace the four repeated copies (`CRITICAL ORCHESTRATOR RULES` #3, General Request Workflow Step 5, Structured Workflows preamble, closing reminder) with short pointers (`Delegate per SUBAGENT DELEGATION — MANDATORY (C-20).`).
- **Residual external platform-prompt acceptance (`#55`):** Explicitly accept IBM Bob's external `spawn_subagent` platform prompt as a documented residual conflict outside repository control, overridden for named SDD workflow stages by `C-20` and `SUBAGENT DELEGATION — MANDATORY (C-20)`. Record this ADR strictly in `specs/decisions.md` — never cite `DEC-P38-01` or repo-only ADR IDs from installed runtime files (`modes/`, `rules/`, `agent_personas/`, `skills/`).
- **Rule loading (`#56`, `#65`):** Define `NORMATIVE RULES — MANDATORY LOADING (C-00)` once in `roleDefinition`: skip redundant `read_file` when `sdd-rules.md` is already injected into context as a project rule; otherwise load workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`; require loading for state-changing, review, commit, or release workflows while allowing read-only questions to proceed with the injected copy; and emit an actionable stop message (only when absent from both context and disk) naming `https://github.com/jflopez08/sdd-assistant-agent` with `install.sh` (`--workspace`, `--clean`) and `install.ps1` commands. Replace the other four copies with `per NORMATIVE RULES — MANDATORY LOADING`.
- **4-state `D-25` Step 4 preconditions (`#58`):** Own the single canonical 4-state Missing-`specs/` precondition (uninitialized, constitution-only, phase-only, both present) plus the canonical list of 4 standalone/read-only exceptions solely in `rules/sdd-rules.md` (`D-25` Step 4). Replace the duplicated block in `modes/sdd-assistant.yaml` with a 1-line pointer.

### Alternatives Considered

- **Keep duplicated inline blocks for visibility** — Rejected. Duplicates drift silently during updates (as demonstrated by `#55`–`#58`, `#65`, `#66`) and bloat the mode system prompt.
- **Cite `DEC-P38-01` inside `modes/sdd-assistant.yaml`** — Rejected. Violates post-install portability (`DEC-P38-05`) because consumer repositories do not contain this repository's `specs/decisions.md`.

### Consequences

- Each policy has exactly one authoritative home with concise pointers elsewhere, cutting drift and prompt bloat.
- The `#55` residual external platform-prompt conflict is transparently governed without leaking repo-only ADR references into installed runtime assets.
- Partial `specs/` states resolve deterministically without erroneously offering full bootstrap over existing phase directories.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` incl. `#55` residual ADR (T38-01)
- [x] `specs/constitution.md` §2.6 (v1.23) and `specs/requirements.md` updated with 4-state `D-25` Step 4 (T38-02)
- [x] `rules/sdd-rules.md` `D-25` Step 4 updated to canonical 4-state model + 4 standalone/read-only exceptions (T38-03)
- [x] `modes/sdd-assistant.yaml` consolidated to single `SUBAGENT DELEGATION` & `NORMATIVE RULES` definitions + 1-line `D-25 Step 4` pointer (T38-04)
- [x] DRYness audit and `#55`, `#56`, `#58`, `#65`, `#66` closure verified with full CI green (T38-11)

---

## DEC-P38-02: Inline 3-Tier + Meta `AVAILABLE SKILLS` Tagging, Count-Free `D-25` References & `C-14` Tool Update

- **Date:** 2026-12-25 (Phase 38)
- **Status:** Accepted
- **Scope:** Mode Configuration (`modes/sdd-assistant.yaml`), Rules (`rules/sdd-rules.md` `C-14`), Skills (`skills/git-workflows/`, 8 SDD/task skills) (`#57`, `#64`, `#70`)
- **Related Docs:** [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-03, T38-04, T38-08, T38-11, [`spec-index.md`](spec-index.md) SPEC-211, [`risk-register.md`](risk-register.md) RSK-P38-04

### Context

Three drift defects affected skill invocation and rule accuracy:

- `AVAILABLE SKILLS` in `modes/sdd-assistant.yaml` listed all 23 skills without indicating which skills run in the parent mode, dual-mode, delegated persona, or meta/ad-hoc context (`#70`).
- Mode instructions and 8 skills still described phase resolution as `"3-step"` (or `"3-step + Step 1.5"`), contradicting Step 1.5 and Step 4 (`#57`).
- `C-14` and `skills/git-workflows/SKILL.md` referenced a non-existent `create_pull_request` tool (`#64`).

### Decision

- **Inline 3-tier + meta execution-tier tagging (`#70`):** Under `AVAILABLE SKILLS` in `modes/sdd-assistant.yaml`, add a 2-line header explaining the `C-20` delegation mandate and reported failure-fallback rule, retain the existing 6 topic categories, and annotate all **23** skills inline with zero duplicated skill lists:
  - `[parent]` for `task-merge`, `release-prepare`, `release-publish`
  - `[dual: <persona> / parent]` for `sdd-status`, `git-workflows`, `gh-cli-workflows`
  - `[delegated: <persona>]` for the 15 delegated skills
  - `[task-implementer / ad-hoc parent]` for `skill-creator`, `subagent-creator`
- **Count-free `D-25` references (`#57`):** Replace `"3-step"` / `"3-step + Step 1.5"` wording with count-free `deterministic phase resolution (D-25)` in `modes/sdd-assistant.yaml` and the 8 affected skills.
- **`C-14` tool update (`#64`):** Reword `C-14` in `rules/sdd-rules.md`, the `modes/sdd-assistant.yaml` summary, and `skills/git-workflows/SKILL.md` (lines 52 & 150) to remove `create_pull_request` and mandate opening PRs through `git-workflows` (or `gh pr create`) only after Gate 2, outputting the equivalent `gh` command if neither can run.

### Alternatives Considered

- **Add a separate skill execution-tier table in `modes/sdd-assistant.yaml`** — Rejected. Duplicates all 23 skill names and increases maintenance drift (`#70`).
- **Update `"3-step"` to `"4-step + Step 1.5"`** — Rejected. Hardcoded step counts go stale again on future amendments; count-free `per D-25` is durable (`#57`).

### Consequences

- Every one of the 23 skills displays its execution tier inline without duplicating lists.
- Phase-resolution references stay accurate regardless of internal step numbering in `D-25`.
- `C-14` and `git-workflows` no longer instruct agents to call a non-existent tool.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T38-01)
- [x] `rules/sdd-rules.md` `C-14` reworded removing `create_pull_request` (T38-03)
- [x] `modes/sdd-assistant.yaml` updated with inline 23-skill tags, count-free `D-25`, and `C-14` summary (T38-04)
- [x] `skills/git-workflows/SKILL.md` and affected SDD/task skills updated with count-free `D-25` and `C-14` (T38-08)
- [x] Issues `#57`, `#64`, and `#70` verified closed citing resolving commit SHAs (T38-11)

---

## DEC-P38-03: Canonical Non-Task Branches (`S-25`), Shared Stage 0, `chore/phase-<NN>-closeout`, Task Gate Ordering & Two-Phase Release Pipeline

- **Date:** 2026-12-25 (Phase 38)
- **Status:** Accepted
- **Scope:** Rules (`rules/sdd-rules.md` `S-25`, `D-23`), Mode (`modes/sdd-assistant.yaml`), Personas (`git-workflows-runner`, `release-preflight-checker`, `sdd-snapshot-agent`), Skills (`sdd-rotate-phase`) (`#59`, `#60`, `#61`, `#62`, `#67`, `#69`)
- **Related Docs:** [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-02, T38-03, T38-05, T38-06, T38-07, T38-08, T38-11, [`spec-index.md`](spec-index.md) SPEC-212, SPEC-213, SPEC-214, [`risk-register.md`](risk-register.md) RSK-P38-02, RSK-P38-04

### Context

Workflow sequencing defects created friction and rule conflicts across non-task edits, task commits, phase closeouts, and releases:

- Non-task workflows (Bootstrap, Planning, Knowledge Capture, Phase Closeout, Release Prep) lacked canonical branch names and a shared branch/landing guard (`#60`).
- `--stage post-merge` closeout conflicted with `C-01` by encouraging direct commits on `<base-branch>` (`#59`).
- Task Execution ran `git-workflows-runner` commit lint after Gate 1 or without inspecting the proposed commit message (`#62`, `#67`), and left Gate 1 → Gate 5 → Gate 2 / `--no-pr` ordering and post-gate failure recovery under-specified (`#62`, `#69`).
- Release preflight failed on files created by the release pipeline itself and coupled mode prose to repo-specific release scripts (`#61`).

### Decision

- **Canonical non-task branches (`S-25` / `D-23`):** Extend `S-25` once (referenced from `D-23`) with:
  - `docs/<slug>` — spec, docs, bootstrap, and knowledge capture edits
  - `chore/phase-<NN>-closeout` — post-merge phase closeout
  - `release/v<X.Y.Z>` — release preparation
- **Compact Shared Stage 0 + 1-line landing pointers (`#60`):** Add one compact `Shared Stage 0 (Branch & Landing Policy — C-01, S-25, D-23)` block above Structured SDD Workflows in `modes/sdd-assistant.yaml` and attach 1-line Stage 0 + landing pointers to Workflows 1, 2, 5, and Knowledge Capture.
- **Post-merge closeout branch (`#59`):** Execute `--stage post-merge` and `--stage full` on `chore/phase-<NN>-closeout` cut from `<base-branch>`, landing via Gates 1/5/2/3 (direct `<base-branch>` commit allowed only with explicit `C-01` approval). Align `modes/sdd-assistant.yaml`, `skills/sdd-rotate-phase/SKILL.md`, and `agent_personas/sdd-snapshot-agent.md`.
- **Task Execution pre-commit lint & gate ordering (`#62`, `#67`, `#69`):** In Workflow 3 Stages 3–4 and Example 3, pass the drafted `commit_message` to `git-workflows-runner` **before** Gate 1 (halting if lint fails per `C-13`), enforce **Gate 1 (`C-15` commit) → Gate 5 (`C-19` push) → `gh-workflows-runner` + conditional Gate 2 (`C-16` PR, omitted when `--no-pr`)**, and require re-opening a gate when any post-gate check fails. Add optional `commit_message` input to `agent_personas/git-workflows-runner.md` (`git log -1` fallback only when omitted).
- **Repo-agnostic Two-Phase Release Pipeline (`#61`):** Reorder Workflow 4 and Example 4 into Stage 0 (baseline clean-tree preflight on `<base-branch>`) → Stage 1 (prep on `release/v<X.Y.Z>`) → Stage 2 (land prep PR via `git-workflows`/`task-merge` per Gates 1/5/2/3 or `C-01`) → Stage 3 (final preflight + Gate 4 `C-18` & Gate 5 `C-19` tag push) → Stage 4 (publish & QA), with zero repo-only `scripts/release.sh` citations. Update `agent_personas/release-preflight-checker.md` to tolerate untracked `release-notes/RELEASE_NOTES.md` during drafting while rejecting modified/staged tracked files or other untracked entries.

### Alternatives Considered

- **Allow `post-merge` closeout to commit directly to `main` by default** — Rejected. Undermines `C-01` and fails on protected base branches (`#59`).
- **Keep single-phase release flow with dirty-tree waiver** — Rejected. Masks real uncommitted edits and fails clean-tree preflight checks (`#61`).

### Consequences

- Every file-editing workflow starts from a canonical non-base branch with a single DRY Stage 0 rule.
- Task commit lint validates the actual proposed commit message prior to Gate 1 confirmation.
- Release preflight runs cleanly both before prep and before tagging on any consumer repository.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T38-01)
- [x] `specs/constitution.md` §2.6 (v1.23) and `specs/requirements.md` updated with `chore/phase-<NN>-closeout` & two-phase release requirements (T38-02)
- [x] `rules/sdd-rules.md` `S-25` & `D-23` updated with canonical non-task branches (T38-03)
- [x] `modes/sdd-assistant.yaml` Workflow 3 Stages 3–4 & Example 3 reordered with `commit_message`, `--no-pr`, and gate re-open rule (T38-05)
- [x] `modes/sdd-assistant.yaml` Shared Stage 0, `chore/phase-<NN>-closeout`, and Two-Phase Release Pipeline added (T38-06)
- [x] `agent_personas/` (`git-workflows-runner`, `release-preflight-checker`, `sdd-snapshot-agent`) updated (T38-07)
- [x] `skills/sdd-rotate-phase/SKILL.md` updated for `chore/phase-<NN>-closeout` (T38-08)
- [x] Issues `#59`, `#60`, `#61`, `#62`, `#67`, `#69` verified closed citing resolving commit SHAs (T38-11)

---

## DEC-P38-04: Universal `<= 1,000`-Line Ceiling on Active/New Phases with Pre-Existing Frozen Exemption (`#63` Option 1)

- **Date:** 2026-12-25 (Phase 38)
- **Status:** Accepted
- **Scope:** Rules (`rules/sdd-rules.md` `D-24`), Constitution (`specs/constitution.md` §2.6), Skills (`skills/sdd-*/SKILL.md`, `sdd-rotate-phase`), CI Linter (`scripts/ci-lint.sh` Pass 3) (`#63`)
- **Related Docs:** [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-02, T38-03, T38-08, T38-09, T38-11, [`spec-index.md`](spec-index.md) SPEC-215, [`risk-register.md`](risk-register.md) RSK-P38-04

### Context

GitHub issue `#63` reported that `D-24` and reusable `skills/sdd-*/SKILL.md` instructions hardcoded `"Phase 32+"` (an artifact of this repository's history), which makes no sense when installed into consumer repositories starting at Phase 1. Meanwhile, this repository's historical frozen phases `phase-01`–`phase-31` predate the cap and cannot be rewritten.

### Decision

Adopt maintainer-selected **Option 1** for `#63`:

- **Universal active/new phase ceiling:** Remove `"Phase 32+"` and `phase-01..phase-31` references from `D-24` in `rules/sdd-rules.md` and across reusable `skills/sdd-*/SKILL.md` files. State a hard `<= 1,000`-line ceiling (`wc -l <= 1000`) on all **active and new** `specs/phases/phase-<NN>/{plan,tasks}.md` files.
- **Pre-existing frozen exemption:** Exempt phase files that already carry `Status: 🔒 Frozen` before the rule was adopted. Document this repository's `phase-01`–`phase-31` grandfather boundary strictly inside repo-local `specs/constitution.md` §2.6 (never inside installed runtime files).
- **CI enforcement (`scripts/ci-lint.sh` Pass 3):** Extend Pass 3 to enforce `wc -l <= 1000` on `specs/phases/phase-<NN>/{plan,tasks}.md` whenever `NN >= 32` **or** the file does not contain `Status:.*🔒 Frozen`.

### Alternatives Considered

- **Apply the cap retroactively to frozen historical phases** — Rejected. Violates the immutable frozen-history rule in `specs/constitution.md` §2.6.
- **Keep `"Phase 32+"` inside `rules/sdd-rules.md` and skills** — Rejected. Leaks repository-specific history into consumer repos starting at Phase 1 (`#63`).

### Consequences

- Consumer repositories enforce `<= 1,000` lines starting from Phase 1 without confusing `"Phase 32+"` wording.
- This repository's frozen `phase-01`–`phase-31` remain untouched while every active, new, and `NN >= 32` phase is enforced automatically by CI.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T38-01)
- [x] `specs/constitution.md` §2.6 (v1.23) updated with universal active/new phase ceiling and repo-local grandfather note (T38-02)
- [x] `rules/sdd-rules.md` `D-24` updated dropping `"Phase 32+"` and `(specs/constitution.md §2.6)` (T38-03)
- [x] Affected `skills/sdd-*/SKILL.md` and `skills/sdd-rotate-phase/SKILL.md` updated to universal `D-24` wording (T38-08)
- [x] `scripts/ci-lint.sh` Pass 3 extended to enforce `NN >= 32` and any non-`🔒 Frozen` phase (T38-09)
- [x] Issue `#63` closed citing resolving commit SHAs and frozen-history diff empty (T38-11)

---

## DEC-P38-05: Post-Install Portability Invariant Across All 4 Installed Asset Classes & `ci-lint.sh` Pass 5

- **Date:** 2026-12-25 (Phase 38)
- **Status:** Accepted
- **Scope:** All 4 installed runtime asset classes (`modes/`, `rules/`, `agent_personas/`, `skills/`), Constitution (`specs/constitution.md` §2.5, §7.6), CI Linter (`scripts/ci-lint.sh` Pass 5)
- **Related Docs:** [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-02, T38-03, T38-04, T38-07, T38-08, T38-09, T38-10, T38-11, [`spec-index.md`](spec-index.md) SPEC-215, [`risk-register.md`](risk-register.md) RSK-P38-03

### Context

Because `install.sh` and `install.ps1` copy `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, and `skills/*/SKILL.md` into consumer repositories (or `~/.bob/`), any citation to source-repository-only files (`specs/constitution.md §*`, `DEC-P*`, `phase-file-examples/`, `specs/root-files-conventions.md`, `docs/INSTALL.md`, `scripts/release.sh`) becomes a dead or misleading link after installation.

### Decision

Adopt a binding **post-install portability invariant** across all 4 installed asset classes (`modes/`, `rules/`, `agent_personas/`, `skills/`):

- **Prohibited repo-only references in installed assets:**
  - `specs/constitution.md §*` (and bare `§2.6`, `§7.5`, `§7.6`) — replace with generic rule IDs (`D-24`, `D-08`, `D-09`) or self-contained prose.
  - `DEC-P*` / `DEC-0*` ADR identifiers — keep internal decision history strictly in `specs/decisions.md`.
  - `phase-file-examples/` — removed in `6c09798`; point to each skill's own bundled `templates/` and `references/`.
  - `specs/root-files-conventions.md` — dead reference removed.
  - `docs/INSTALL.md` and `scripts/release.sh` (as hard-coded repo-only dependencies) — keep workflows repo-agnostic.
- **Automated CI enforcement (`scripts/ci-lint.sh` Pass 5):** Add Pass 5 scanning `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md` (excluding `AGENTS.md`), and `skills/*/SKILL.md`, failing on prohibited repo-only leaks while scoping regexes carefully to avoid false positives (`RSK-P38-03`).

### Alternatives Considered

- **Rely solely on manual review during PRs** — Rejected. Dead repo-only references accumulated repeatedly across Phases 32–37 without automated CI enforcement.
- **Copy `specs/` into consumer repos during install** — Rejected. Pollutes consumer repositories with this project's own historical governance artifacts.

### Consequences

- Installed assets remain fully self-contained in any consumer repository or global `~/.bob/` install.
- Future leaks are caught automatically in CI by `scripts/ci-lint.sh` Pass 5 before merge.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T38-01)
- [x] `specs/constitution.md` §2.5 & §7.6 (v1.23) and `specs/requirements.md` codify the portability invariant (T38-02)
- [x] Portability Correction #2 applied to `rules/sdd-rules.md` (T38-03)
- [x] Portability Correction #1 applied to `modes/sdd-assistant.yaml` (T38-04)
- [x] Portability Correction #3 applied to `agent_personas/*.md` (T38-07)
- [x] Portability Correction #4 applied to `skills/*/SKILL.md` (T38-08)
- [x] `scripts/ci-lint.sh` Pass 5 implemented and green across all 4 asset classes (T38-09)
- [x] Governance docs and all 6 `AGENTS.md` files updated describing Pass 5 (T38-10)
- [x] Full portability audit green in CI (T38-11)

---

## DEC-P38-06: `MINOR` Release `v1.32.0` (`1.31.0` → `1.32.0`)

- **Date:** 2026-12-25 (Phase 38)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.32.0`
- **Related Docs:** [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-10, T38-11, T38-12, T38-13, [`DEC-P37-06`](#dec-p37-06-minor-release-v1310-1300--1310), [`spec-index.md`](spec-index.md) SPEC-216, [`risk-register.md`](risk-register.md) RSK-P38-05

### Context

Phase 38 resolves all 16 open GitHub issues (`#55`–`#70`), consolidates `modes/sdd-assistant.yaml` and `rules/sdd-rules.md` DRYly (`DEC-P38-01`, `DEC-P38-02`), standardizes non-task branching, `chore/phase-<NN>-closeout` post-merge closeout, task gate ordering, and the repo-agnostic Two-Phase Release Pipeline (`DEC-P38-03`), generalizes `D-24` (`DEC-P38-04`), and codifies the post-install portability invariant enforced by `scripts/ci-lint.sh` Pass 5 (`DEC-P38-05`).

### Decision

Publish Phase 38 as **`MINOR` release `v1.32.0` (`1.31.0` → `1.32.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P37-06`); introduces the 4-state `D-25` Step 4 contract, canonical `S-25` non-task branches, optional `commit_message` runner input, inline execution-tier tagging, two-phase release pipeline, and automated `ci-lint.sh` Pass 5 portability guard without removing any skill, custom persona, or rule ID.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.32.0` via `scripts/sync-skill-versions.sh`, verify all 16 issues (`#55`–`#70`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.32.0`, merge the release PR, publish tag `v1.32.0`, and freeze Phase 38 in place with 7-section `specs/phases/phase-38/notes.md` via `chore/phase-38-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.31.1`)** — Rejected. Adds new workflow contracts (4-state `D-25` Step 4, `S-25` non-task branches, `commit_message` input, two-phase release pipeline) and a new CI portability gate beyond patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing global/workspace installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.31.0` to `1.32.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.32.0`.
- Phase 38 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-38/notes.md` landed via `chore/phase-38-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T38-01)
- [x] All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T38-10)
- [x] Full CI suite, `#55`–`#70` closure audit, portability/DRYness audit, line-limit & frozen-history audits pass (T38-11)
- [x] Pre-tag gates `V38-01`–`V38-12` recorded `✅ PASS`, `RSK-P38-01`–`RSK-P38-05` mitigated, `VERSION` bumped to `1.32.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.32.0` passes (T38-12)
- [x] Release PR merged, tag `v1.32.0` & GitHub release published, `V38-13`–`V38-15` closed, Phase 38 frozen in place, and 7-section `notes.md` landed via `chore/phase-38-closeout` (T38-13)

---

## DEC-P39-01: `#74` Portable Delegation Residual, `#75` Global Rules Fallback (Option 1) & `#77` `C-02` `--force-with-lease` (Option 1)

- **Date:** 2026-12-25 (Phase 39)
- **Status:** Accepted
- **Scope:** Mode Configuration (`modes/sdd-assistant.yaml`), Installers (`install.sh`, `install.ps1`, `scripts/tests/test_install_uninstall.sh`), Consolidated Rules (`rules/sdd-rules.md` `C-02`), Constitution (`specs/constitution.md` §1.4, §7), Personas (`git-workflows-runner`, `task-implementer`, `task-reviewer`), Skills (`task-review`, `task-merge`, `git-workflows/references/pull-requests.md`) (`#74`, `#75`, `#77`)
- **Related Docs:** [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-02, T39-03, T39-04, T39-05, T39-06, T39-07, T39-08, T39-12, [`DEC-P38-01`](#dec-p38-01-dry-single-definition-consolidation-delegation-rule-loading-4-state-d-25-step-4--55-residual-platform-prompt-adr), [`spec-index.md`](spec-index.md) SPEC-217, SPEC-218, SPEC-219, [`risk-register.md`](risk-register.md) RSK-P39-01, RSK-P39-02

### Context

Three Phase 39 issues address delegation framing, workspace fallback rule availability, and safe rebase pushes:

- `#74`: While `DEC-P38-01` recorded the residual conflict with IBM Bob's external `spawn_subagent` platform prompt strictly inside `specs/decisions.md`, `modes/sdd-assistant.yaml`'s top-level `description:` did not concisely state that named-persona delegation overrides generic inline defaults.
- `#75`: Workspace-scoped installs (`install.sh --workspace` / `install.ps1 -Workspace`) wrote `sdd-rules.md` only into `<workspace>/.bob/rules-sdd-assistant/sdd-rules.md`, leaving the documented global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) absent on machines that never ran a global install.
- `#77`: `C-02` banned all force-push variants unconditionally, conflicting with legitimate `--force-with-lease` pushes after approved rebases on personal task or phase branches (`task-merge` and `git-workflows/references/pull-requests.md` also diverged in guidance).

### Decision

- **`#74` — Portable 1-sentence delegation acceptance:** Append one concise, repo-agnostic sentence to `modes/sdd-assistant.yaml` `description:` acknowledging that mandatory named-persona delegation overrides generic inline defaults for defined workflow stages. Keep the single canonical full override rule in `roleDefinition` under `SUBAGENT DELEGATION — MANDATORY (C-20)`, preserve `DEC-P38-01` strictly in `specs/decisions.md`, and introduce zero `DEC-P*` or `specs/` references inside installed runtime assets.
- **`#75` — Owner-selected Option 1 (workspace + global rules fallback):** Update `install.sh` (`--workspace` / `-w`) and `install.ps1` (`-Workspace`) to also install `rules/sdd-rules.md` to the global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux; `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows) unless `RULES_DIR` overrides it, respecting `--dry-run` / `-DryRun`. Keep `--workspace --uninstall` / `-Workspace -Uninstall` strictly scoped to the workspace copy so the global fallback stays intact for sibling workspaces. Cover both behaviors in `scripts/tests/test_install_uninstall.sh` and align fallback paths across `modes/sdd-assistant.yaml`, `agent_personas/task-{implementer,reviewer}.md`, and `skills/task-review/SKILL.md`.
- **`#77` — Owner-selected Option 1 (amended `C-02` behind Gate 5):** Amend `C-02` in `rules/sdd-rules.md` (and `specs/constitution.md` §7 per `D-21`, referencing maintainer approval on `#77`) to forbid `--force`/`-f` while permitting `--force-with-lease` on personal task or phase branches only after explicit Gate 5 (`C-19`) approval naming the branch, and never on `<base-branch>`. Align `modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md` (runner stays read-only and never pushes), `skills/task-merge/SKILL.md`, and `skills/git-workflows/references/pull-requests.md` (removing/guarding the gate-bypassing `gpf` alias).

### Alternatives Considered

- **Cite `DEC-P38-01` directly inside `modes/sdd-assistant.yaml` (`#74`)** — Rejected. Violates post-install portability (`DEC-P38-05`) because consumer repositories lack `specs/decisions.md`.
- **Remove the global fallback requirement instead of populating it on workspace installs (`#75`)** — Rejected by owner in favor of Option 1 so both global and workspace-first lookups succeed reliably.
- **Keep `--force-with-lease` completely banned (`#77`)** — Rejected by owner in favor of Option 1 so approved rebases on personal task/phase branches remain safely gated by Gate 5 (`C-19`).

### Consequences

- `modes/sdd-assistant.yaml` `description:` communicates delegation precedence portably without duplicating the full rule block or leaking repo-only ADR IDs.
- Workspace installs reliably seed the global rules fallback while preserving uninstall isolation for sibling workspaces.
- Rebase pushes use a consistent, Gate-5-guarded `--force-with-lease` policy across constitution, rules, mode, runner persona, and skills.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T39-01)
- [x] `specs/constitution.md` §1.4 & §7 (v1.24) and `specs/requirements.md` updated for `#75` and `#77` (T39-02)
- [x] `rules/sdd-rules.md` `C-02` amended per `#77` Option 1 (T39-03)
- [x] `install.sh`, `install.ps1`, and `scripts/tests/test_install_uninstall.sh` updated for `#75` global fallback & uninstall isolation (T39-04)
- [x] `modes/sdd-assistant.yaml` updated for `#74` `description:`, `#75` fallback paths & `#77` `C-02` alignment (T39-05)
- [x] `agent_personas/git-workflows-runner.md` aligned with `#77` (T39-06)
- [x] `agent_personas/task-{implementer,reviewer}.md` aligned with `#75` fallback paths (T39-07)
- [x] `skills/task-review/SKILL.md`, `skills/task-merge/SKILL.md`, and `skills/git-workflows/references/pull-requests.md` aligned for `#75` and `#77` (T39-08)
- [x] Issues `#74`, `#75`, and `#77` verified closed citing resolving commit SHAs (T39-12)

---

## DEC-P39-02: `#79` Read-Only `sdd-spec-validator` Line Counts (Option 1), `#80` 11-Type `S-26` (Option 1) & `#81` Single-Source Skills-Repo Trigger / Always-On `D-08`

- **Date:** 2026-12-25 (Phase 39)
- **Status:** Accepted
- **Scope:** Consolidated Rules (`rules/sdd-rules.md` `C-00`, `S-26`, `D-08`, `D-09`, `T-05`, `T-06`, `## Skills-Repository Rules`), Mode (`modes/sdd-assistant.yaml`), Persona (`agent_personas/sdd-spec-validator.md`), Tests (`skills/git-workflows/scripts/test_validate_commit.sh`, `scripts/ci-test.sh`) (`#79`, `#80`, `#81`)
- **Related Docs:** [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-02, T39-03, T39-05, T39-06, T39-08, T39-10, T39-12, [`spec-index.md`](spec-index.md) SPEC-219, SPEC-220, [`risk-register.md`](risk-register.md) RSK-P39-01

### Context

Three Phase 39 issues address read-only validation boundaries, commit-type drift, and rule-trigger clarity:

- `#79`: `sdd-spec-validator` is intentionally read-only (`groups: [read, skill]`), so it cannot run `wc -l` directly to enforce the `D-24` 1,000-line ceiling on `plan.md` and `tasks.md`.
- `#80`: `S-26` listed fewer Conventional Commits types than `validate_commit.{py,sh}` and `commits.md` already accepted, and `test_validate_commit.sh` was not executed inside `scripts/ci-test.sh`.
- `#81`: The `## Skills-Repository Rules` trigger was repeated in multiple places and did not exclude installed `.bob/` / `~/.bob/` / `$HOME\.bob\` directories, `D-08` (`skill-creator`) lived inside the conditional section instead of alongside `D-09` (`subagent-creator`), and `T-05`/`T-06` `find` commands could accidentally match `.bob/`.

### Decision

- **`#79` — Option 1 (parent-passed `line_counts`, strictly read-only persona):** Keep `agent_personas/sdd-spec-validator.md` strictly `[read, skill]` with `"Never execute shell commands"`. Document an optional caller-supplied `line_counts` input (`plan.md`, `tasks.md` computed by the parent mode via `wc -l` on macOS/Linux or `(Get-Content <file> | Measure-Object -Line).Lines` on Windows PowerShell) required when spawned by `modes/sdd-assistant.yaml` for `scope: "full"` / `"phase-only"`, using it authoritatively for `line_counts`/`within_limit` (`1000` pass, `1001` fail) and emitting a `warnings` note if omitted in interactive Mode B.
- **`#80` — Option 1 (11-type `S-26` + CI-wired unit tests):** Extend `S-26` in `rules/sdd-rules.md` (and `specs/constitution.md` §7 per `D-21`) to all 11 standard Conventional Commits types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. Expand `skills/git-workflows/scripts/test_validate_commit.sh` to cover extended allowed types (e.g. `test:`, `ci:`) and a rejected type (e.g. `wip:`) against both `validate_commit.sh` and `validate_commit.py`, and wire it into `scripts/ci-test.sh`.
- **`#81` — Single canonical Skills-Repository trigger, always-on `D-08` & hardened `T-05`/`T-06`:** Define the conditional trigger **once** under `## Skills-Repository Rules` in `rules/sdd-rules.md`: applies **only** when the target repository owns `SKILL.md` files **outside** installed tool directories (`.bob/`, `~/.bob/`, `$HOME\.bob\`), e.g. `skills/*/SKILL.md`, or when `specs/constitution.md` declares a skills repository. Replace repeated trigger text in the rules header, `C-00`, and `modes/sdd-assistant.yaml` with concise pointers. Move `D-08` into always-on `## Documentation & Process Rules` immediately before `D-09` (preserving all `95` rule IDs) with portable `.bob/skills/` + global fallback + source-repo wording (retaining the `skill-creator` self-edit exception). Add `-not -path './.bob/*'` to `T-05` and `T-06` `find` commands.

### Alternatives Considered

- **Grant `execute` group to `sdd-spec-validator.md` (`#79`)** — Rejected. Weakens least-privilege separation between read-only validation and shell execution.
- **Shrink `validate_commit.{py,sh}` to match old `S-26` (`#80`)** — Rejected. Breaks standard Conventional Commits workflows using `style`, `perf`, `test`, `build`, `ci`, or `revert`.
- **Keep `D-08` inside the conditional section (`#81`)** — Rejected. Authors editing installed `.bob/skills/` or global fallback skills need `D-08` active symmetrically with `D-09`.

### Consequences

- `sdd-spec-validator` stays least-privilege `[read, skill]` while gaining exact, deterministic `D-24` line-count verification from the parent mode.
- Commit validation rules, scripts, references, and CI unit tests share one 11-type contract.
- Consumer repositories with installed `.bob/skills/` no longer trigger skills-repository-only rules falsely, while all `95` rule IDs remain intact.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T39-01)
- [x] `specs/constitution.md` §2.5, §7 & §7.6 (v1.24) and `specs/requirements.md` updated for `#79`, `#80`, `#81` (T39-02)
- [x] `rules/sdd-rules.md` updated (`95` rules preserved): 11-type `S-26`, single Skills-Repo trigger, always-on `D-08`, hardened `T-05`/`T-06` (T39-03)
- [x] `modes/sdd-assistant.yaml` updated with `#81` trigger pointer and `#79` parent line-count handoff (T39-05)
- [x] `agent_personas/sdd-spec-validator.md` updated for caller-supplied `line_counts` while staying `[read, skill]` (T39-06)
- [x] `skills/git-workflows/scripts/test_validate_commit.sh` expanded for allowed + rejected types (T39-08)
- [x] `scripts/ci-test.sh` wired to execute `test_validate_commit.sh` (T39-10)
- [x] Issues `#79`, `#80`, and `#81` verified closed citing resolving commit SHAs (T39-12)

---

## DEC-P39-03: `#76` `"Phase 32+"` Skill Cleanup, `#78` Unified QA Runner Discovery, `#82` Source-Repo Path Relabeling & Extended `ci-lint.sh` Pass 5

- **Date:** 2026-12-25 (Phase 39)
- **Status:** Accepted
- **Scope:** QA Personas (`agent_personas/qa-runner-{bash,go,python,rust,powershell}.md`), Skills (`skills/sdd-{plan,tasks,status,rotate-phase,governance}/`, `skills/{task-review,git-workflows,gh-cli-workflows}/README.md`, `skills/release-publish/`, `skills/release-prepare/references/`), CI Linter (`scripts/ci-lint.sh` Pass 5) (`#76`, `#78`, `#82`)
- **Related Docs:** [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-02, T39-06, T39-08, T39-10, T39-12, [`DEC-P38-04`](#dec-p38-04-universal--1000-line-ceiling-on-active-new-phases-with-pre-existing-frozen-exemption-63-option-1), [`DEC-P38-05`](#dec-p38-05-post-install-portability-invariant-across-all-4-installed-asset-classes--ci-lintsh-pass-5), [`spec-index.md`](spec-index.md) SPEC-221, SPEC-223, [`risk-register.md`](risk-register.md) RSK-P39-04

### Context

Three portability defects escaped Phase 38's initial Pass 5 scan because Pass 5 only checked `SKILL.md` rather than companion support files, and QA runner script lookup differed across language personas:

- `#76`: 13 skill support files (`README.md`, `evals/evals.json`, `references/*.md`, `templates/*.md`) still carried `"Phase 32+"` wording, and `skills/sdd-rotate-phase/templates/plan-snapshot.md` leaked `specs/constitution.md §2.6`.
- `#78`: The 5 `qa-runner-*.md` personas used inconsistent search paths for locating installed `run_checks.sh` (or `.ps1`) helpers.
- `#82`: 7+ skill READMEs and references cited `agent_personas/` or source-repository root scripts/installers without clarifying that those paths do not exist in installed consumer workspaces.

### Decision

- **`#76` — Complete `"Phase 32+"` & `§2.6` cleanup:** Replace `"Phase 32+"` across all 13 affected skill support files with universal active/new phase scope (frozen legacy phases exempt) per `D-24`, update corresponding eval expectations, and replace `specs/constitution.md §2.6` in `skills/sdd-rotate-phase/templates/plan-snapshot.md` with `D-24`.
- **`#78` — Unified 5-runner search order:** Standardize all 5 `agent_personas/qa-runner-{bash,go,python,rust,powershell}.md` personas on one identical discovery order: path returned by `use_skill("qa-<lang>")` first → `.bob/skills/qa-<lang>/scripts/run_checks.sh` → `~/.bob/skills/qa-<lang>/scripts/run_checks.sh` (`$HOME\.bob\skills\qa-<lang>\scripts\run_checks.sh` on Windows) → `skills/qa-<lang>/scripts/run_checks.sh` (source repository) → `scripts/run_checks.sh` (and `.ps1` where applicable for `qa-runner-powershell`), paired with Windows/PowerShell execution instructions.
- **`#82` — Explicit source-repo path relabeling:** Replace unguarded `agent_personas/` references with `.bob/agents/<name>.md` in `task-review`, `git-workflows`, and `gh-cli-workflows` READMEs (naming `agent_personas/` only as source-repository origin), and explicitly label root installer/script paths in `release-publish/{SKILL.md,references/{install-script-guide,troubleshooting}.md}` and `release-prepare/references/script-reference.md` as `"the sdd-assistant-agent source repository root (not present in installed workspaces)"`.
- **Extended `scripts/ci-lint.sh` Pass 5:** Expand Pass 5 scanning beyond `SKILL.md` to also scan installed skill support files (`skills/*/README.md`, `skills/*/references/*.md`, `skills/*/templates/*.md`, `skills/*/evals/*.json`). Add `"Phase 32+"` to prohibited patterns and catch unguarded `agent_personas/` or `"this repository's root"` leaks while permitting explicitly guarded `"source repository"` notes and preserving the `sdd-governance` illustrative `DEC-0*` exemption.

### Alternatives Considered

- **Fix the 13 files and 7+ READMEs without expanding Pass 5** — Rejected. Leaves the exact CI blind spot that let `#76` and `#82` escape into `v1.32.0`.
- **Exclude `evals/evals.json` and `templates/` from Pass 5** — Rejected. Those files ship inside installed skill directories and guide model behavior and generated outputs.

### Consequences

- All 5 QA runners discover installed `run_checks` scripts deterministically in both workspace and global installs.
- Consumer-facing skill documentation and evals no longer leak repository-specific `"Phase 32+"`, `§2.6`, or unguarded source-repo paths.
- Future leaks in skill support files are caught automatically in CI before merge.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T39-01)
- [x] `specs/constitution.md` §2.5 (v1.24) and `specs/requirements.md` codify extended Pass 5 scope (T39-02)
- [x] All 5 `qa-runner-*.md` personas updated with unified search order & Windows/PS execution (T39-06)
- [x] All 13 `#76` skill files (+ `plan-snapshot.md`) and 7+ `#82` READMEs/references remediated (T39-08)
- [x] `scripts/ci-lint.sh` Pass 5 extended across skill support files and passes with `0` leaks (T39-10)
- [x] Issues `#76`, `#78`, and `#82` verified closed citing resolving commit SHAs (T39-12)

---

## DEC-P39-04: DRY Cross-Platform OS-Awareness Standard (Linux/macOS + Windows/PowerShell)

- **Date:** 2026-12-25 (Phase 39)
- **Status:** Accepted
- **Scope:** All 4 installed runtime asset classes (`rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/*.md`, `skills/*/SKILL.md` & companion references)
- **Related Docs:** [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-02, T39-03, T39-05, T39-06, T39-07, T39-09, T39-12, [`spec-index.md`](spec-index.md) SPEC-222, [`risk-register.md`](risk-register.md) RSK-P39-03

### Context

Installed runtime assets frequently prescribed Linux/macOS-only commands (`date +%Y-%m-%d`, `wc -l`, `grep`, `cat`, `find`, `chmod +x`, `mktemp`, `rm -rf`, `python3 -m venv`, `bash`) and POSIX home paths (`~/.bob/`), causing friction or broken invocations for Windows/PowerShell Bob users.

### Decision

Adopt a DRY cross-platform **OS-awareness standard** across all 4 installed runtime asset classes (`rules/`, `modes/`, `agent_personas/`, `skills/`):

- **Canonical equivalents:** Pair every Unix/macOS command and `~/.bob/` path with its Windows/PowerShell equivalent:
  - Date (`C-05`): `date +%Y-%m-%d` ↔ `Get-Date -Format yyyy-MM-dd`
  - Line count (`D-24`): `wc -l <= 1000` ↔ `(Get-Content <path> | Measure-Object -Line).Lines -le 1000`
  - Search / read / list: `grep` ↔ `Select-String`, `cat` ↔ `Get-Content`, `find` ↔ `Get-ChildItem`
  - Temp files / permissions: `mktemp`/`rm -rf` ↔ `New-TemporaryFile`/`Remove-Item -Recurse -Force`; note `chmod +x` is macOS/Linux only
  - Python venv (`S-30`): `python3 -m venv` ↔ `py -3 -m venv` / `.venv\Scripts\python.exe`
  - Scripts / paths: `pwsh -File` or Git Bash / WSL fallback for `.sh` helpers; `~/.bob/...` ↔ `$HOME\.bob\...`
- **DRY & line-budget constraints:** Define canonical OS-aware pairs in `rules/sdd-rules.md` and `modes/sdd-assistant.yaml` `roleDefinition`, use concise inline pairs across affected `agent_personas/*.md` and all 16 Unix-command `skills/*/SKILL.md` files (extracting dense script tables to `references/` where needed), keep every `SKILL.md <= 500` lines (`S-23`), and introduce zero repo-only leaks.
- **Non-goal:** Do not duplicate Bash CI/helper scripts in `scripts/` into parallel PowerShell scripts; OS-awareness applies to runtime instructions.

### Alternatives Considered

- **Port every `scripts/*.sh` helper to PowerShell** — Rejected. Duplicates maintenance surface unnecessarily when runtime instructions can invoke `pwsh`/native PowerShell commands or Git Bash cleanly.
- **Append large OS translation blocks to every `SKILL.md`** — Rejected. Bloats prompts and risks exceeding the `S-23` 500-line ceiling.

### Consequences

- macOS/Linux and Windows/PowerShell users receive accurate, actionable commands and paths across rules, mode, personas, and skills.
- Every `SKILL.md` remains `<= 500` lines (`S-23`) and fully portable after installation.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T39-01)
- [x] `specs/constitution.md` §2.5 & §7.6 (v1.24) and `specs/requirements.md` codify OS-awareness invariant (T39-02)
- [x] `rules/sdd-rules.md` updated with Windows/PowerShell equivalents (`C-05`, `S-16`, `S-30`, `D-08`/`D-09`, `D-24`, `T-05`/`T-06`) (T39-03)
- [x] `modes/sdd-assistant.yaml` updated with canonical OS-aware equivalents (T39-05)
- [x] QA runners, `git-workflows-runner`, and `sdd-spec-validator` include Windows/PowerShell equivalents (T39-06)
- [x] Remaining 8 OS-affected `agent_personas/*.md` include DRY Windows/PowerShell equivalents (T39-07)
- [x] All 16 Unix-command `skills/*/SKILL.md` include DRY Windows/PowerShell equivalents while staying `<= 500` lines (T39-09)
- [x] Cross-platform OS-awareness audit passes across all 4 asset classes (T39-12)

---

## DEC-P39-05: `specs/constitution.md` Amendment v1.23 → v1.24 (§1.4, §2.5, §7 per `D-21`, §7.6)

- **Date:** 2026-12-25 (Phase 39)
- **Status:** Accepted
- **Scope:** Constitution (`specs/constitution.md` §1.4, §2.5, §7, §7.6, Version History `1.24`) and Living Requirements (`specs/requirements.md`)
- **Related Docs:** [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-02, [`DEC-P39-01`](#dec-p39-01-74-portable-delegation-residual-75-global-rules-fallback-option-1--77-c-02---force-with-lease-option-1), [`DEC-P39-02`](#dec-p39-02-79-read-only-sdd-spec-validator-line-counts-option-1-80-11-type-s-26-option-1--81-single-source-skills-repo-trigger--always-on-d-08), [`DEC-P39-03`](#dec-p39-03-76-phase-32-skill-cleanup-78-unified-qa-runner-discovery-82-source-repo-path-relabeling--extended-ci-lintsh-pass-5), [`DEC-P39-04`](#dec-p39-04-dry-cross-platform-os-awareness-standard-linuxmacos--windowspowershell), [`spec-index.md`](spec-index.md) SPEC-218–SPEC-223, [`risk-register.md`](risk-register.md) RSK-P39-01

### Context

Phase 39 introduces binding changes to installer behavior (`#75`), runtime rule policy (`C-02` `#77`, `S-26` `#80`, `D-08` & Skills-Repository trigger `#81`), portability CI scope (extended Pass 5), persona contracts (`sdd-spec-validator` `line_counts` `#79`), and cross-platform OS-awareness. Under `D-21`, edits to `specs/constitution.md` §7 require explicit maintainer approval.

### Decision

Amend `specs/constitution.md` from **v1.23 → v1.24** (and align `specs/requirements.md`) across four sections:

- **§1.4 (Installer contract):** Codify that `--workspace`/`-w`/`-Workspace` also installs `sdd-rules.md` to the global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) unless `RULES_DIR` overrides it, while `--workspace --uninstall` removes only the workspace copy (`#75`).
- **§2.5 (Rules, portability & OS-awareness):** Expand Pass 5 portability scope to installed skill support files (`README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`); add the DRY cross-platform OS-awareness invariant; update the Skills-Repository trigger to exclude `.bob/`/`~/.bob/`/`$HOME\.bob\`; and record that `D-08` resides alongside `D-09` in always-on rules (`95` rule IDs unchanged).
- **§7 (Critical/style rules per `D-21`, maintainer approval on `#77`):** Align `C-02` (`--force-with-lease` on personal task/phase branches only after Gate 5 `C-19`, never on `<base-branch>`) and `S-26` (all 11 standard Conventional Commits types).
- **§7.6 (Persona contract):** Record `sdd-spec-validator` as strictly read-only `[read, skill]` with caller-supplied `line_counts` handoff (`#79`) and OS-aware persona instructions.

### Alternatives Considered

- **Apply `C-02`, `S-26`, and `D-08` changes only in `rules/sdd-rules.md` without amending the constitution** — Rejected. Leaves `specs/constitution.md` (the normative policy authority) out of sync with runtime rules and violates `D-21`.

### Consequences

- `specs/constitution.md` v1.24 remains the single authoritative policy document covering all Phase 39 contracts.
- `specs/requirements.md` reflects every new Phase 39 functional and CI requirement before implementation begins.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T39-01)
- [x] `specs/constitution.md` amended v1.23 → v1.24 (§1.4, §2.5, §7 per `D-21`, §7.6, Version History row `1.24`) and `specs/requirements.md` updated (T39-02)

---

## DEC-P39-06: `MINOR` Release `v1.33.0` (`1.32.0` → `1.33.0`)

- **Date:** 2026-12-25 (Phase 39)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.33.0`
- **Related Docs:** [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-11, T39-12, T39-13, T39-14, [`DEC-P38-06`](#dec-p38-06-minor-release-v1320-1310--1320), [`spec-index.md`](spec-index.md) SPEC-224, [`risk-register.md`](risk-register.md) RSK-P39-05

### Context

Phase 39 resolves all 9 open GitHub issues (`#74`–`#82`), delivers DRY cross-platform OS-awareness (Linux/macOS + Windows/PowerShell) across all 4 installed runtime asset classes, extends `scripts/ci-lint.sh` Pass 5 to scan installed skill support files, wires `test_validate_commit.sh` into `scripts/ci-test.sh`, and updates `specs/constitution.md` to v1.24.

### Decision

Publish Phase 39 as **`MINOR` release `v1.33.0` (`1.32.0` → `1.33.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P38-06`); adds workspace+global fallback installation, Gate-5-guarded `--force-with-lease` (`C-02`), 11-type `S-26`, always-on `D-08` & source-repo Skills-Repository trigger, caller-supplied `line_counts` handoff, unified QA runner discovery, cross-platform OS-awareness parity, extended Pass 5 portability guard, and CI-wired commit-validator tests without removing any skill, custom persona, or rule ID.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.33.0` via `scripts/sync-skill-versions.sh`, verify all 9 issues (`#74`–`#82`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.33.0`, merge the release PR, publish tag `v1.33.0` and GitHub Release, and freeze Phase 39 in place with 7-section `specs/phases/phase-39/notes.md` via `chore/phase-39-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.32.1`)** — Rejected. Introduces new installer behavior (`#75`), amended `C-02`/`S-26`/`D-08` contracts, OS-awareness across all 4 asset classes, and extended Pass 5 CI enforcement beyond patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.32.0` to `1.33.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.33.0`.
- Phase 39 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-39/notes.md` landed via `chore/phase-39-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T39-01)
- [x] All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T39-11)
- [x] Full CI suite, `#74`–`#82` closure audit, OS-awareness & DRY/portability audit, line-limit & frozen-history audits pass (T39-12)
- [x] Pre-tag gates `V39-01`–`V39-13` recorded `✅ PASS`, `RSK-P39-01`–`RSK-P39-05` mitigated, `VERSION` bumped to `1.33.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.33.0` passes (T39-13)
- [x] Release PR merged, tag `v1.33.0` & GitHub release published, `V39-14`–`V39-16` closed, Phase 39 frozen in place, and 7-section `notes.md` landed via `chore/phase-39-closeout` (T39-14)

---

## DEC-P40-01: `#91` Conditional Relocation of 18 Source-Repo Rules, Hybrid `S-15` Fix & `#89` Canonical 5-Step `D-22`

- **Date:** 2026-12-25 (Phase 40)
- **Status:** Accepted
- **Scope:** Consolidated Rules (`rules/sdd-rules.md` `S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`, `D-22`, `## Skills-Repository Rules (Conditional)`), Constitution (`specs/constitution.md` §1.2, §2.5, §6.3), Personas (`task-reviewer`, `release-preflight-checker`), Skills (`git-workflows`, `task-review`, `task-merge`), Bundled Scripts (`skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh`), CI Tests (`scripts/ci-test.sh`) (`#89`, `#91`)
- **Related Docs:** [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01, T40-02, T40-03, T40-06, T40-07, T40-09, T40-10, T40-12, [`spec-index.md`](spec-index.md) SPEC-225, SPEC-226, [`risk-register.md`](risk-register.md) RSK-P40-01, RSK-P40-03

### Context

Two Phase 40 issues address rule-scoping leakage into consumer repositories and diverging `<base-branch>` resolution orders:

- `#91`: Eighteen rules targeting this source repository's own scripts, workflows, or docs (`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) remained inside always-on sections of `rules/sdd-rules.md`, producing false findings on consumer repos during `task-review` Dimension 3. Additionally, 3 single-operation `git-workflows` utility scripts used `set -u` instead of `set -euo pipefail`, 5 multi-check/test-aggregating runners intentionally omit `-e` to aggregate failures, and `test_clean_branches.sh` was not wired into `scripts/ci-test.sh`.
- `#89`: Five separate `<base-branch>` resolution ladders existed across `rules/sdd-rules.md` (`D-22`), `task-reviewer.md`, `release-preflight-checker.md`, `git-workflows`, `task-review`, and `task-merge`, with some personas silently guessing `main` instead of halting when unresolvable.

### Decision

- **`#91` — 18-rule conditional relocation (`95` IDs preserved):** Move `S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, and `D-20` out of the always-on sections into `## Skills-Repository Rules (Conditional)` (resulting in `40` conditional + `55` always-on = `95` rule IDs intact, zero renumbering, zero `scripts/`, `docs/ARCHITECTURE.md`, or `.github/workflows/` refs above the conditional heading).
- **`#91` — Hybrid `S-15` fix & CI-wired tests:** Upgrade the 3 single-operation utility scripts (`skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh`) from `set -u` to `set -euo pipefail` with guarded non-zero probes. Update `S-15` to require `set -euo pipefail` for Bash scripts while explicitly permitting `set -uo pipefail` for multi-check/test-aggregating runners (`qa-{go,python,rust}/scripts/run_checks.sh`, `test_clean_branches.sh`, `test_validate_commit.sh`) that collect multiple failures and exit non-zero, paired with PowerShell `.ps1` equivalents (`$ErrorActionPreference = 'Stop'`, `Set-StrictMode -Version Latest`). Wire `skills/git-workflows/scripts/test_clean_branches.sh` into `scripts/ci-test.sh`.
- **`#89` — Single canonical 5-step `D-22` `<base-branch>` resolution:** Replace the 3-step `D-22` ladder with one canonical 5-step order: (1) explicit `--base <branch>` / caller-supplied `base_branch` / user instruction → (2) existing PR target (`gh pr view [<pr>] --json baseRefName --jq '.baseRefName'`, when PR-scoped) → (3) `specs/constitution.md` (when declared) → (4) `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), falling back to `origin/main` → `origin/master` → local `main` / `master` → (5) halt and ask via `ask_followup_question` (or return `verdict: "comment"` / `status: "blocked"` in read-only subagents) when unresolved. Replace the 5 bespoke ladders across `task-reviewer.md`, `release-preflight-checker.md`, `git-workflows/SKILL.md`, `task-review/SKILL.md`, and `task-merge/SKILL.md` with concise DRY pointers to `D-22`, and align `git-workflows/references/pull-requests.md` with paired Bash + PowerShell commands.

### Alternatives Considered

- **Force `-e` onto the 5 multi-check/test-aggregating runners (`#91`)** — Rejected. Aborts on the first check/test failure and breaks aggregated diagnostic reporting.
- **Delete or renumber the 18 source-repo rules (`#91`)** — Rejected. Breaks rule-ID stability and removes useful governance guardrails when working inside this source repository.
- **Repeat the 5-step `<base-branch>` ladder verbatim in every skill and persona (`#89`)** — Rejected. Recreates the exact multi-file drift `#89` fixes.

### Consequences

- Consumer repositories no longer evaluate source-repo-only rules during reviews while all `95` rule IDs remain intact and enforced in this repository.
- All 3 `git-workflows` utility scripts fail fast on pipeline/command errors while aggregating runners preserve complete failure output under an explicit `S-15` exception.
- Every skill and persona resolves `<base-branch>` consistently via `D-22` and halts/blocks rather than silently guessing `main`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T40-01)
- [x] `specs/constitution.md` §1.2, §2.5 & §6.3 (v1.25) and `specs/requirements.md` updated for `#89` and `#91` (T40-02)
- [x] `rules/sdd-rules.md` updated (`95` rules preserved): 18 rules relocated under `## Skills-Repository Rules (Conditional)`, `S-15` aggregator exception + PowerShell parity, canonical 5-step `D-22` (T40-03)
- [x] `agent_personas/task-reviewer.md` and `agent_personas/release-preflight-checker.md` updated with DRY `D-22` pointers (T40-06)
- [x] `skills/{git-workflows,task-review,task-merge}/SKILL.md` and `skills/git-workflows/references/pull-requests.md` aligned with `D-22` (T40-07)
- [x] `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` upgraded to `set -euo pipefail` and unit tests pass (T40-09)
- [x] `skills/git-workflows/scripts/test_clean_branches.sh` wired into `scripts/ci-test.sh` (T40-10)
- [x] Issues `#89` and `#91` verified closed citing resolving commit SHAs (T40-12)

---

## DEC-P40-02: `#90` `sdd-spec-validator` Allow-Listed `execute` (Option 1) & `#93` Single Task `[x]` Owner

- **Date:** 2026-12-25 (Phase 40)
- **Status:** Accepted
- **Scope:** Constitution (`specs/constitution.md` §7.6), Mode (`modes/sdd-assistant.yaml`), Personas (`agent_personas/sdd-spec-validator.md`, `agent_personas/task-implementer.md`), Skills (`skills/sdd-status/SKILL.md`, `skills/sdd-tasks/SKILL.md`, `skills/git-workflows/SKILL.md`, `skills/git-workflows/references/pull-requests.md`) (`#90`, `#93`)
- **Related Docs:** [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01, T40-02, T40-04, T40-05, T40-06, T40-07, T40-09, T40-12, [`DEC-P39-02`](#dec-p39-02-79-read-only-sdd-spec-validator-line-counts-option-1-80-11-type-s-26-option-1--81-single-source-skills-repo-trigger--always-on-d-08), [`spec-index.md`](spec-index.md) SPEC-227, SPEC-228, [`risk-register.md`](risk-register.md) RSK-P40-02

### Context

Two Phase 40 issues address unnecessary parent pre-computation and ambiguous task-checkbox ownership:

- `#90`: Keeping `sdd-spec-validator.md` strictly `[read, skill]` forced the parent orchestrator in `modes/sdd-assistant.yaml` to pre-compute `wc -l` / `Measure-Object -Line` before 6 separate spawn blocks, adding boilerplate and risking stale or omitted counts in interactive Mode B.
- `#93`: Task checkbox `[x]` and dated `**Task record:**` updates were mentioned across `task-implementer.md`, `modes/sdd-assistant.yaml` Stage 3, and `git-workflows/SKILL.md` Step 2, creating overlapping ownership during Task Execution.

### Decision

- **`#90` — Owner-selected Option 1 (allow-listed OS-aware `execute` on `sdd-spec-validator`):** Supersede the strictly `[read, skill]` constraint from `DEC-P39-02` for `agent_personas/sdd-spec-validator.md` by adding `- execute` to `groups:` (`read`, `execute`, `skill`) paired with an explicit OS-aware read-only allow-list:
  - macOS/Linux: `wc -l`, `grep` (incl. `grep -c "✅ PAS[S]"`), `find`, `date +%Y-%m-%d`, `git branch --show-current`, `git status --short`.
  - Windows PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines`, `Select-String`, `Get-ChildItem`, `Get-Date -Format yyyy-MM-dd`, `git branch --show-current`, `git status --short`.
  - File edits and mutating git commands remain strictly prohibited. Simplify all 6 `sdd-spec-validator` spawn blocks in `modes/sdd-assistant.yaml` (keeping `line_counts` optional as a cross-check) and add a clarifying note in `skills/sdd-status/SKILL.md` (noting it never passes `--sync`).
- **`#93` — Single task `[x]` owner (parent orchestrator in Stage 3):** Assign `[x]` + dated `**Task record:**` sync exclusively to the parent orchestrator in `modes/sdd-assistant.yaml` Stage 3 after Stage 2 verification passes (`C-12`), recorded as an explicit `C-20` scoped exception on `sdd-tasks` in `AVAILABLE SKILLS` (applying `sdd-tasks` Workflow 2 format to both Task Index and body). Keep `agent_personas/task-implementer.md`'s `update_task_checkbox` unset (`false`) in Stage 1 (reserving `true` strictly for standalone Mode B / non-pipeline callers). Update `skills/git-workflows/SKILL.md` Step 2 and `references/pull-requests.md` to confirm `<TASK-ID>` is already `[x]` with dated `**Task record:**` (marking only when invoked standalone after verification passes), and document the Stage 3 inline contract in `skills/sdd-tasks/SKILL.md` Workflow 2.

### Alternatives Considered

- **Keep `sdd-spec-validator.md` `[read, skill]` (`#90`)** — Rejected by owner in favor of Option 1 to eliminate duplicated parent pre-computation across 6 spawn sites while retaining strict read-only command allow-listing.
- **Let `task-implementer` mark `[x]` during Stage 1 (`#93`)** — Rejected. Violates `C-12` because implementation occurs before Stage 2 verification passes.

### Consequences

- `sdd-spec-validator` performs deterministic read-only checks directly across macOS/Linux and Windows PowerShell while `modes/sdd-assistant.yaml` drops repetitive `line_counts` scaffolding.
- Task `[x]` completion has exactly one owner during Task Execution (Stage 3 parent orchestrator), preventing premature Stage 1 marks and redundant Stage 4 rewrites.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T40-01)
- [x] `specs/constitution.md` §7.6 (v1.25, per `D-21`) and `specs/requirements.md` updated for `#90` Option 1 and `#93` single ownership (T40-02)
- [x] `modes/sdd-assistant.yaml` updated with `sdd-tasks` Stage 3 `C-20` exception, Example 3 wording, and 6 simplified `sdd-spec-validator` spawns (T40-04)
- [x] `agent_personas/sdd-spec-validator.md` updated with `execute` + OS-aware read-only allow-list (T40-05)
- [x] `agent_personas/task-implementer.md` updated clarifying Stage 1 `update_task_checkbox` unset (T40-06)
- [x] `skills/git-workflows/SKILL.md` Step 2 & `references/pull-requests.md` aligned to confirm `[x]` (T40-07)
- [x] `skills/sdd-status/SKILL.md` (`#90`) and `skills/sdd-tasks/SKILL.md` (`#93`) updated (T40-09)
- [x] Issues `#90` and `#93` verified closed citing resolving commit SHAs (T40-12)

---

## DEC-P40-03: `#87` Stage 1 Single-Owner `CHANGELOG.md` (Option 1) & `#88` Repo-Agnostic Release Pipeline

- **Date:** 2026-12-25 (Phase 40)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml`), Persona (`agent_personas/release-changelog-validator.md`), Skills (`skills/release-prepare/`, `skills/release-publish/`), Scripts (`scripts/cleanup.sh`) (`#87`, `#88`)
- **Related Docs:** [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01, T40-04, T40-05, T40-08, T40-12, [`spec-index.md`](spec-index.md) SPEC-229, SPEC-230

### Context

Two Phase 40 issues expose duplicate `CHANGELOG.md` ownership and source-repository coupling inside the release pipeline:

- `#87`: Both Stage 1 (`release-prepare`) and Stage 4 (`release-publish`) claimed to update/prepend `CHANGELOG.md`, `release-publish/SKILL.md` duplicated the changelog format block from `release-prepare`, and `scripts/cleanup.sh` failed if the version heading was already prepended.
- `#88`: `release-prepare/references/changelog-format.md` mandated a hard-coded `"SDD Workflow Skills"` preamble, `release-prepare` Step 7 contained a two-part semver bug conflicting with `S-04`/`S-28`, optional source-repo scripts lacked compact consumer-repo fallbacks (Bash + PowerShell), and `release-changelog-validator.md` contradicted itself by forbidding inferred rules while instructing the agent to load rules from `"training knowledge"`.

### Decision

- **`#87` — Option 1 (Stage 1 pre-tag `CHANGELOG.md` ownership & idempotent `cleanup.sh`):** Make Stage 1 (`release-prepare`) the sole owner of updating `CHANGELOG.md` on `release/v<X.Y.Z>` before landing and tagging (validating `RELEASE_NOTES.md` before prepending). Convert `release-publish/SKILL.md` Steps A4 and B8 strictly to post-publish head-entry verification and OS-aware artifact cleanup (`rm -rf dist release` / PowerShell `Remove-Item -Recurse -Force -ErrorAction SilentlyContinue dist, release`) — never prepending into `CHANGELOG.md`. Replace `release-publish`'s duplicated `## CHANGELOG.md Format` block with a concise 2-line pointer to `release-prepare`. Make `scripts/cleanup.sh` idempotent (`T-02`) by skipping cleanly when the `RELEASE_NOTES.md` version heading already matches the `CHANGELOG.md` head entry, and align `release-{prepare,publish}/references/script-reference.md`.
- **`#88` — Repo-agnostic release pipeline & coherent dual-file validator:** Generalize `release-prepare/references/changelog-format.md` to preserve each target project's existing `# Changelog` header (or scaffold a generic Keep a Changelog header) without requiring `"SDD Workflow Skills"`, labeling `validate-changelog.sh`/`cleanup.sh` as optional automation scripts. Add a compact DRY **Optional Scripts & Consumer-Repo Fallbacks** matrix (Bash + PowerShell) in both `release-prepare/SKILL.md` and `release-publish/SKILL.md` (noting docs/skill/source-only repos skip archive steps). Fix `release-prepare/SKILL.md` Step 7 to use quoted three-part semver (`"1.9.0"`, per `S-04`/`S-28`). Extend `agent_personas/release-changelog-validator.md` to validate both `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md`, and remove `"load the embedded rule set from your training knowledge"` in favor of dual-OS path resolution (`use_skill` → `.bob/skills/...` → `~/.bob/skills/...` / `$HOME\.bob\skills\...`) falling back strictly to explicit inline rules.

### Alternatives Considered

- **Move `CHANGELOG.md` prepending into Stage 4 `release-publish` (`#87`)** — Rejected. Leaves `CHANGELOG.md` stale on the `release/v<X.Y.Z>` PR and splits release-prep edits across pre- and post-tag commits.
- **Keep `"training knowledge"` fallback in `release-changelog-validator.md` (`#88`)** — Rejected. Directly contradicts `"Never infer a rule that is not explicitly stated"` in the same persona.

### Consequences

- `CHANGELOG.md` has one unambiguous pre-tag owner (Stage 1), `release-publish` is safe to re-run without duplicate entries, and `scripts/cleanup.sh` is idempotent.
- Release skills and `release-changelog-validator` work cleanly in any consumer repository across macOS/Linux and Windows PowerShell.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T40-01)
- [x] `modes/sdd-assistant.yaml` Stage 1 / Stage 4 release validation wording verified aligned (T40-04)
- [x] `agent_personas/release-changelog-validator.md` updated for dual-file validation and `"training knowledge"` removed (T40-05)
- [x] `skills/release-prepare/`, `skills/release-publish/`, `script-reference.md`, and idempotent `scripts/cleanup.sh` updated and dry-run verified (T40-08)
- [x] Issues `#87` and `#88` verified closed citing resolving commit SHAs (T40-12)

---

## DEC-P40-04: `#86` Canonical Gate 5/`C-02` Force-Push Docs, `#92` Installed Rules Path & Pass 5 Guard, `#94` Strict `S-25` with `Scope` Column

- **Date:** 2026-12-25 (Phase 40)
- **Status:** Accepted
- **Scope:** Skills (`skills/task-merge/{README.md,references/merge-strategies.md,evals/evals.json}`, `skills/git-workflows/{SKILL.md,references/{branching,commits}.md}`, `skills/gh-cli-workflows/SKILL.md`), CI Linter (`scripts/ci-lint.sh` Pass 5) (`#86`, `#92`, `#94`)
- **Related Docs:** [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01, T40-07, T40-10, T40-12, [`spec-index.md`](spec-index.md) SPEC-231, [`risk-register.md`](risk-register.md) RSK-P40-04

### Context

Three residual Phase 40 issues cover force-push wording gaps, installed rules-path leaks, and branch-prefix scoping:

- `#86`: `skills/task-merge/references/merge-strategies.md` retained an outdated `--force` loophole, companion docs (`task-merge/README.md`, `git-workflows/references/{commits,branching}.md`, `git-workflows/SKILL.md`) lacked uniform `C-02`/`C-19` guard parentheticals, and `task-merge/evals/evals.json` Evals 1 & 7 omitted explicit Gate 5 approval expectations.
- `#92`: Four skill files (`git-workflows/SKILL.md:22,41`, `git-workflows/references/branching.md:51`, `gh-cli-workflows/SKILL.md:23`) still referenced source-repo `rules/sdd-rules.md` instead of installed `.bob/rules-sdd-assistant/sdd-rules.md`, and `scripts/ci-lint.sh` Pass 5 did not guard against unguarded `rules/sdd-rules.md` regressions.
- `#94`: `skills/git-workflows/references/branching.md` mixed SDD pipeline prefixes with ad-hoc prefixes (`fix/<slug>`, etc.) without distinguishing scope, and omitted `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout`.

### Decision

- **`#86` — Canonical Gate 5/`C-02` section & evals:** Rewrite `skills/task-merge/references/merge-strategies.md` `## Safe force updates` as the canonical Gate 5 (`C-19`) / `C-02` section (matching `task-merge/SKILL.md` and removing the `--force` loophole). Add concise uniform `C-02`/`C-19` guard parentheticals to `task-merge/README.md`, `git-workflows/references/{commits,branching}.md`, and `git-workflows/SKILL.md`. Update `task-merge/evals/evals.json` Evals 1 & 7 (`expected_output` and `expectations`) to require explicit Gate 5 (`C-19`) approval naming the personal branch before `--force-with-lease`.
- **`#92` — Installed rules path fix & Pass 5 regression guard:** Replace all 4 `rules/sdd-rules.md` occurrences with `.bob/rules-sdd-assistant/sdd-rules.md` (with dual-OS global fallback on first mention in each `SKILL.md`). Extend `scripts/ci-lint.sh` Pass 5 to flag unguarded `rules/sdd-rules.md` references (excluding `.bob/rules-sdd-assistant/sdd-rules.md` and lines explicitly marked `"source repository"`) across all 3 scanned asset classes.
- **`#94` — Keep `S-25` minimal; add `Scope` column in `branching.md`:** Do **not** expand `S-25` in `rules/sdd-rules.md` with ad-hoc prefixes (`fix/`, `hotfix/`, `refactor/`, `test/`). Add a `Scope` column (`SDD Pipeline (S-25)` vs. `Ad-hoc / Non-Pipeline`) to `skills/git-workflows/references/branching.md` (including `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout`), align Branch Lifetime Policies, and clarify `fix/<slug>` as ad-hoc recovery alongside canonical `S-25` prefixes.

### Alternatives Considered

- **Expand `S-25` with ad-hoc prefixes (`#94`)** — Rejected. Dilutes the strict SDD pipeline branch taxonomy required for deterministic phase inference.
- **Fix the 4 `rules/sdd-rules.md` paths without adding a Pass 5 guard (`#92`)** — Rejected. Leaves a CI blind spot allowing future source-path regressions.

### Consequences

- Force-push guidance and eval assertions are aligned uniformly behind `C-02` / Gate 5 (`C-19`) with zero `--force` loophole.
- Installed rules paths are accurate across consumer workspaces and protected automatically by `ci-lint.sh` Pass 5.
- `S-25` stays strict while `branching.md` cleanly documents both SDD pipeline and ad-hoc branch lifecycles.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T40-01)
- [x] `task-merge`, `git-workflows`, and `gh-cli-workflows` updated for `#86`, `#92`, and `#94` (T40-07)
- [x] `scripts/ci-lint.sh` Pass 5 extended with unguarded `rules/sdd-rules.md` guard and negative-tested (T40-10)
- [x] Issues `#86`, `#92`, and `#94` verified closed citing resolving commit SHAs (T40-12)

---

## DEC-P40-05: `specs/constitution.md` Amendment v1.24 → v1.25 (§1.2, §2.5, §6.3, §7.6 per `D-21`)

- **Date:** 2026-12-25 (Phase 40)
- **Status:** Accepted
- **Scope:** Constitution (`specs/constitution.md` §1.2, §2.5, §6.3, §7.6, Version History `1.25`) and Living Requirements (`specs/requirements.md`)
- **Related Docs:** [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01, T40-02, [`DEC-P40-01`](#dec-p40-01-91-conditional-relocation-of-18-source-repo-rules-hybrid-s-15-fix--89-canonical-5-step-d-22), [`DEC-P40-02`](#dec-p40-02-90-sdd-spec-validator-allow-listed-execute-option-1--93-single-task-x-owner), [`DEC-P40-03`](#dec-p40-03-87-stage-1-single-owner-changelogmd-option-1--88-repo-agnostic-release-pipeline), [`DEC-P40-04`](#dec-p40-04-86-canonical-gate-5c-02-force-push-docs-92-installed-rules-path--pass-5-guard-94-strict-s-25-with-scope-column), [`spec-index.md`](spec-index.md) SPEC-232, [`risk-register.md`](risk-register.md) RSK-P40-01

### Context

Phase 40 introduces normative changes to Bash strict-mode policy (`S-15` aggregator exception + PowerShell parity), rule scoping (18 rules relocated into `## Skills-Repository Rules (Conditional)`), Pass 5 portability checks (`rules/sdd-rules.md`), canonical 5-step `<base-branch>` resolution (`D-22`), and persona contracts (`sdd-spec-validator` allow-listed `execute` approved by owner on `#90`, `release-changelog-validator` dual-file validation). Per `D-21`, updates to `specs/constitution.md` §7 require explicit maintainer approval.

### Decision

Amend `specs/constitution.md` from **v1.24 → v1.25** (and align `specs/requirements.md`) across four sections:

- **§1.2 (Shell strictness & PowerShell parity):** Document the deliberate `set -uo pipefail` exception for multi-check/test-aggregating runners alongside PowerShell `.ps1` strict mode (`$ErrorActionPreference = 'Stop'`, `Set-StrictMode -Version Latest`).
- **§2.5 (Rules scoping & Pass 5 guard):** Record relocation of the 18 source-repository rules (`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) under `## Skills-Repository Rules (Conditional)` preserving all `95` rule IDs, and add unguarded `rules/sdd-rules.md` to the Post-Install Portability Invariant enforced by Pass 5.
- **§6.3 (`<base-branch>` resolution):** Align with the canonical 5-step `D-22` ladder including PR `baseRefName` and halt/ask or block terminal behavior.
- **§7.6 (Persona contracts, per `D-21` referencing owner approval on `#90`):** Update `sdd-spec-validator.md` to `[read, execute, skill]` with explicit OS-aware read-only allow-list (`line_counts` optional), and record `release-changelog-validator.md` dual-file scope without the `"training knowledge"` fallback.

### Alternatives Considered

- **Apply `#89`–`#91` changes only in `rules/`, `modes/`, and `agent_personas/` without amending the constitution** — Rejected. Leaves the normative policy document out of sync with runtime assets and violates `D-21`.

### Consequences

- `specs/constitution.md` v1.25 remains the single authoritative policy document covering all Phase 40 contracts.
- `specs/requirements.md` records all `#86`–`#94` invariants before implementation begins.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T40-01)
- [x] `specs/constitution.md` amended v1.24 → v1.25 (§1.2, §2.5, §6.3, §7.6 per `D-21`, Version History row `1.25`) and `specs/requirements.md` updated (T40-02)

---

## DEC-P40-06: `MINOR` Release `v1.34.0` (`1.33.0` → `1.34.0`)

- **Date:** 2026-12-25 (Phase 40)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.34.0`
- **Related Docs:** [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01, T40-11, T40-12, T40-13, T40-14, [`DEC-P39-06`](#dec-p39-06-minor-release-v1330-1320--1330), [`spec-index.md`](spec-index.md) SPEC-232, [`risk-register.md`](risk-register.md) RSK-P40-05

### Context

Phase 40 resolves all 9 open GitHub issues (`#86`–`#94`), relocates 18 source-repository rules under `## Skills-Repository Rules (Conditional)` (`95` rules preserved), consolidates `<base-branch>` resolution into canonical 5-step `D-22`, grants allow-listed OS-aware `execute` to `sdd-spec-validator`, establishes single ownership for `CHANGELOG.md` (Stage 1) and task `[x]` sync (Stage 3), makes the release pipeline repo-agnostic, closes residual force-push/path/branch-prefix gaps, hardens `ci-lint.sh` Pass 5 and `ci-test.sh`, and updates `specs/constitution.md` to v1.25.

### Decision

Publish Phase 40 as **`MINOR` release `v1.34.0` (`1.33.0` → `1.34.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P39-06`); introduces conditional scoping of 18 source-repo rules, canonical 5-step `D-22`, allow-listed `execute` on `sdd-spec-validator`, Stage 1/3 single ownership contracts, repo-agnostic release fallbacks, idempotent `cleanup.sh`, hardened Pass 5 `rules/sdd-rules.md` guard, and CI-wired `test_clean_branches.sh` without removing any skill, custom persona, or rule ID.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.34.0` via `scripts/sync-skill-versions.sh`, verify all 9 issues (`#86`–`#94`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.34.0`, merge the release PR, publish tag `v1.34.0` and GitHub Release, and freeze Phase 40 in place with 7-section `specs/phases/phase-40/notes.md` via `chore/phase-40-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.33.1`)** — Rejected. Introduces new persona capabilities (`sdd-spec-validator` `execute`), amended `D-22`/`S-15` contracts, single-owner lifecycle changes, and new CI regression guards beyond patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing global/workspace installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.33.0` to `1.34.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.34.0`.
- Phase 40 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-40/notes.md` landed via `chore/phase-40-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T40-01)
- [x] All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T40-11)
- [x] Full CI suite, `#86`–`#94` closure audit, DRY/portability/OS-awareness audit, line-limit & frozen-history audits pass (T40-12)
- [x] Pre-tag gates `V40-01`–`V40-13` recorded `✅ PASS`, `RSK-P40-01`–`RSK-P40-05` mitigated, `VERSION` bumped to `1.34.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.34.0` passes (T40-13)
- [x] Release PR merged, tag `v1.34.0` & GitHub release published, `V40-14`–`V40-16` closed, Phase 40 frozen in place, and 7-section `notes.md` landed via `chore/phase-40-closeout` (T40-14)

---

## DEC-P41-01: `#98` Caller-Supplied `date`, `#99` Strict Single `CHANGELOG.md` Writer & `#100` Publish-Only `release-publish`

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml`), Personas (`agent_personas/sdd-spec-author.md`, `agent_personas/sdd-snapshot-agent.md`), Skills (`skills/sdd-governance/SKILL.md`, `skills/sdd-rotate-phase/`, `skills/sdd-status/`, `skills/release-prepare/SKILL.md`, `skills/release-publish/SKILL.md`) (`#98`, `#99`, `#100`)
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-04, T41-05, T41-09, T41-10, T41-13, [`spec-index.md`](spec-index.md) SPEC-233, SPEC-234, [`risk-register.md`](risk-register.md) RSK-P41-06

### Context

Three Phase 41 issues eliminate date-fabrication risks on least-privilege authoring personas, duplicate `CHANGELOG.md` write paths across lifecycle skills, and publish-time mutation/amend logic:

- `#98`: Write-capable `sdd-spec-author` and `sdd-snapshot-agent` intentionally omit `execute` (`groups: [read, edit, skill]`), so they cannot run `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd` directly and require an explicit caller-supplied `date` parameter to satisfy `C-05` without fabricating timestamps.
- `#99`: Residual `CHANGELOG.md` edit instructions remained in `sdd-rotate-phase`, `sdd-snapshot-agent`, `sdd-status --sync`, and `modes/sdd-assistant.yaml` Example 5 despite `DEC-P40-03` establishing `release-prepare` as the single pre-tag `CHANGELOG.md` writer.
- `#100`: `skills/release-publish/SKILL.md` still contained a duplicate `VERSION`/`README.md` commit and `git commit --amend` section, treated `README.md`'s `Current Version` row as mandatory in `release-prepare`, and described inline post-publish QA even when invoked under `sdd-assistant`.

### Decision

- **`#98` — Option 1 (caller-supplied `date`; keep `execute` omitted):** Keep `execute` omitted from `agent_personas/sdd-spec-author.md` and `agent_personas/sdd-snapshot-agent.md` (preserving least-privilege `[read, edit, skill]`). The parent orchestrator in `modes/sdd-assistant.yaml` computes the date once via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd` and passes `date: "<YYYY-MM-DD>"` in every dated spawn; both personas halt with a blocking error/warning (writing no dated entries or `notes.md`) if dated content is requested without `date`.
- **`#99` — Option 1 (strict single `CHANGELOG.md` writer):** Keep `release-prepare` as the sole `CHANGELOG.md` writer. Remove all `CHANGELOG.md` write instructions from `sdd-rotate-phase`, `sdd-snapshot-agent`, `sdd-status --sync`, and `modes/sdd-assistant.yaml` Example 5, leaving a concise 1-line pointer to `release-prepare`.
- **`#100` — Clean publish-only `release-publish`:** Delete the duplicate `VERSION`/`README.md` commit and `git commit --amend` section in `skills/release-publish/SKILL.md`, replacing it with a read-only OS-aware `VERSION`/clean-tree verification (`cat VERSION` / `Get-Content VERSION`, `git status --short`). Mark `README.md`'s `Current Version` row optional (when present) in `release-prepare/SKILL.md` for consumer-repo portability. Under `sdd-assistant`, delegate post-publish QA to `release-qa-reviewer` (running inline only when standalone), and clarify mode Stage 4 wording.

### Alternatives Considered

- **Grant `execute` to `sdd-spec-author` / `sdd-snapshot-agent` (`#98`)** — Rejected. Unnecessarily expands write-capable authoring personas beyond least-privilege `[read, edit, skill]`.
- **Keep `[Unreleased]` / `[Phase NN Complete]` writes in `sdd-rotate-phase` or `sdd-status --sync` (`#99`)** — Rejected. Violates single-writer `CHANGELOG.md` ownership (`DEC-P40-03`).
- **Keep `git commit --amend` recovery in `release-publish` (`#100`)** — Rejected. Mutates release commits post-PR and conflicts with Stage 1 release-prep ownership.

### Consequences

- Authoring personas stay least-privilege while strictly preventing fabricated dates (`C-05`).
- `CHANGELOG.md` has exactly one writer (`release-prepare`) across all modes, skills, and personas.
- `release-publish` is strictly publish-only, OS-aware, and safe to re-run without mutating release commits or duplicating QA.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] `modes/sdd-assistant.yaml` updated for caller-supplied `date`, Example 5 `CHANGELOG.md` removal, and Stage 4 wording (T41-04)
- [x] `agent_personas/{sdd-spec-author,sdd-snapshot-agent}.md` updated keeping `execute` omitted and enforcing `date` halt + `CHANGELOG.md` removal (T41-05)
- [x] `skills/release-{prepare,publish}/SKILL.md` updated for `#100` (T41-09)
- [x] `skills/sdd-rotate-phase/`, `skills/sdd-status/`, and `skills/sdd-governance/SKILL.md` updated for `#98` and `#99` (T41-10)
- [x] Issues `#98`, `#99`, and `#100` verified closed citing resolving commit SHAs (T41-13)

---

## DEC-P41-02: `#101` Gate Pre-Approval Handoff, `#104` Runner Input Derivation, `#107` `D-06` Concurrency Pre-Check & `#108` Headless Delegated Execution

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml`), Persona (`agent_personas/sdd-spec-author.md`), Skills (`skills/{git-workflows,task-merge,release-publish,sdd-status,sdd-rotate-phase,sdd-governance,sdd-constitution,sdd-requirements,sdd-plan,sdd-tasks,sdd-validation,task-implement,task-verify,task-review}/SKILL.md`) (`#101`, `#104`, `#107`, `#108`)
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-04, T41-05, T41-08, T41-09, T41-10, T41-11, T41-13, [`spec-index.md`](spec-index.md) SPEC-235, SPEC-236, [`risk-register.md`](risk-register.md) RSK-P41-05

### Context

Four Phase 41 issues eliminate double-prompting at confirmation gates, ambiguous subagent runner invocations, concurrent-phase root-file conflicts during Task Planning, and inconsistent headless behavior across delegated skills:

- `#101`: Skills invoked under `sdd-assistant` repeated confirmation prompts already approved at parent Gates 1–5 without an explicit exact-payload handoff and change-invalidation contract.
- `#104`: Mode runner spawns omitted required named inputs (`repository`, `repository_path`, `*_root`, valid `scope`, `run_full_suite: true`) and referenced `"non-zero exit"` instead of actual runner JSON failure fields.
- `#107`: Task Planning did not check for concurrent unmerged phase branches before spawning Stage 1 `sdd-spec-author` root updates (`D-06`), and `sdd-spec-author.md` lacked a defense-in-depth `defer_root_edits` guard.
- `#108`: Delegated skills lacked a single canonical headless-execution rule separating parent-owned approvals/git mutations from delegated persona execution, risking `ask_followup_question` stalls inside subagents.

### Decision

- **`#101` — Option 1 (parent-owned Gates 1–5 with exact-payload pre-approval handoff):** Keep Gates 1–5 owned exclusively by the parent orchestrator with one DRY **Gate Pre-Approval Handoff** block in `modes/sdd-assistant.yaml` (specifying exact approved payload per gate and invalidating approval on payload change). Add one uniform exact-payload pre-approval rule in `git-workflows`, `task-merge`, `release-publish`, and `sdd-status` (`--sync`) while retaining standalone prompts.
- **`#104` — DRY Runner Input Derivation & JSON failure fields:** Add one DRY **Runner Input Derivation** note in `modes/sdd-assistant.yaml` and pass all required named inputs explicitly across runner spawns (`repository`, `repository_path`, `module_root`/`workspace_root`/`project_root`, `scope: "pre-merge"` for `git-workflows-runner`, `scope: "all"` for `gh-workflows-runner` & `qa-runner-*`, `run_full_suite: true` for `task-verifier`). Replace `"non-zero exit"` checks with actual runner JSON failure fields (`overall_status != "pass"`, non-null `blocking_issues`, failing `test_results`/lint findings).
- **`#107` — OS-aware `D-06` concurrency pre-check & `defer_root_edits` guard:** Add an OS-aware unmerged-phase-branch concurrency check (`git branch -a --no-merged <base-branch>` + optional `gh pr list`) in Task Planning Stage 0/1; skip Stage 1 `sdd-spec-author` root updates when another phase branch is open (recording deferred updates in phase `plan.md`/`tasks.md`), make completion criteria conditional per `D-06`, and add defense-in-depth `defer_root_edits: true|false` to `agent_personas/sdd-spec-author.md`.
- **`#108` — Single canonical Headless Delegated Execution rule:** Add one canonical **Headless Delegated Execution** block under `SUBAGENT DELEGATION — MANDATORY` in `modes/sdd-assistant.yaml` (parent owns pre-spawn approvals incl. `D-21`/scope/overwrite/`stage`/`date` and post-delegation git/PR/merge; delegated personas return unresolved questions as structured blockers). Add compact Check-8-safe headless notes across all 10 delegated skills (`sdd-rotate-phase` [Step 7.2 standalone/parent-only], `sdd-governance`, `sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `task-implement`, `task-verify`, `task-review`).

### Alternatives Considered

- **Duplicate full gate tables or headless paragraphs in every skill (`#101`, `#108`)** — Rejected. Violates DRYness and risks pushing `SKILL.md` files toward the `500`-line limit (`S-23`).
- **Rely solely on orchestrator discipline without `defer_root_edits` in `sdd-spec-author.md` (`#107`)** — Rejected. Defense-in-depth prevents accidental shared-root-file conflicts on concurrent phase branches.

### Consequences

- Interactive users approve Gates 1–5 once with exact payload integrity; standalone skill invocations retain their native prompts.
- Every runner spawn carries valid explicit inputs and deterministic JSON failure handling.
- Concurrent phase branches respect `D-06` root deferral automatically, and all 10 delegated skills run cleanly headless without stalling on prompts or breaking Checks 8–9.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] `modes/sdd-assistant.yaml` updated for `#101`, `#104`, `#107`, and `#108` (T41-04)
- [x] `agent_personas/sdd-spec-author.md` updated with `defer_root_edits` guard (T41-05)
- [x] All 10 delegated skills and parent-run gate skills updated with uniform pre-approval / Check-8-safe headless notes (T41-08, T41-09, T41-10, T41-11)
- [x] Issues `#101`, `#104`, `#107`, and `#108` verified closed citing resolving commit SHAs (T41-04, T41-05, T41-13)

---

## DEC-P41-03: `#102` Lossless Review Verdict Mapping, `#103` 5-Input Review Scope, `#105`/`#110` DRY `D-22` Alignment & `#106` All-5 `S-25` Branches

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Rules (`rules/sdd-rules.md` `D-03`), Mode (`modes/sdd-assistant.yaml`), Personas (`agent_personas/task-reviewer.md`, `agent_personas/git-workflows-runner.md`), Skills (`skills/task-review/`, `skills/task-merge/SKILL.md`, `skills/git-workflows/`) (`#102`, `#103`, `#105`, `#106`, `#110`)
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-03, T41-04, T41-06, T41-08, T41-13, [`spec-index.md`](spec-index.md) SPEC-237, SPEC-238, [`risk-register.md`](risk-register.md) RSK-P41-03, RSK-P41-04

### Context

Five Phase 41 issues fix semantic drift in review verdicts, narrow review input scope, hardcoded `main` defaults, stale `D-22` summaries, and incomplete `S-25` / protected-branch coverage:

- `#102`: `task-review` and `task-reviewer` used divergent dimension labels and ambiguous verdict mappings where `"comment"` risked being treated as soft approval.
- `#103`: `task-reviewer.md` and `task-review/SKILL.md` accepted only 3 inputs (`task_id`, `phase`, `pr_number`), lagging behind `modes/sdd-assistant.yaml` Code & Configuration Review needs for file/diff reviews and standalone no-`specs/` repos.
- `#105` & `#110`: Hardcoded `(default: main)` remained in Release Pipeline / Example 4 (`modes/sdd-assistant.yaml`), `rules/sdd-rules.md` (`D-03`), and `branching.md:74`, while `task-review/SKILL.md:54` and `task-merge/SKILL.md:71` carried stale one-line `<base-branch>` summaries.
- `#106`: `git-workflows` Workflow 1 and `task-merge` did not cover all 5 `S-25` branch families cleanly (missing non-task `docs/`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` classification), and protected-branch lists were hardcoded instead of protecting `<base-branch> ∪ {main, master, develop}`.

### Decision

- **`#102` — Unified 5 dimension titles & lossless verdict mapping:** Unify all 5 dimension titles across `task-review` and `task-reviewer` on the persona's JSON-aligned labels (`Correctness & Spec Adherence`, `Tests & Verification`, `Naming & Code Style`, `Security & Secrets`, `Architecture & Maintainability`). Enforce lossless verdict mapping: `"approve"` strictly requires all 5 `"pass"` + `blocking_findings: []`; `"comment"` maps to `NEEDS CHANGES` (warnings-only, `blocking_findings: []`) or incomplete/unresolved halt (non-empty `blocking_findings`); `"request-changes"` maps to `BLOCKED`. Keep ONE canonical mapping table in `skills/task-review/references/review-checklist.md` with DRY 1-line pointers across `task-review`, `task-reviewer`, `task-merge`, and `modes/sdd-assistant.yaml`.
- **`#103` — Option 1 (5-input `task-reviewer` & `task-review`):** Extend `agent_personas/task-reviewer.md` and `skills/task-review/SKILL.md` with optional `paths` and `diff_range` (`--paths`, `--diff`; `scope.review_type`: `"task | phase | pr | diff | files"`), full-file `read_file` fallback when no diff exists, and standalone no-`specs/` support per `D-25` Step 4, aligned 1:1 with Code & Configuration Review in `modes/sdd-assistant.yaml`.
- **`#105` & `#110` — DRY `D-22` alignment:** Remove hardcoded `(default: main)` from `modes/sdd-assistant.yaml` Release Pipeline & Example 4, `rules/sdd-rules.md` (`D-03`), and `skills/git-workflows/references/branching.md:74`, resolving `<base-branch>` once per `D-22` and passing `base_branch` to `release-preflight-checker`. Replace stale summaries at `task-review/SKILL.md:54` and `task-merge/SKILL.md:71` with concise 1-line `D-22` pointers.
- **`#106` — All-5 `S-25` branch families & dynamic protected branches:** Generalize `git-workflows` Workflow 1 to all 5 `S-25` branches (non-task `docs/`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` skip Step 2 `tasks.md` check while keeping Steps 3–6 commit/push/PR; Workflow 2 remains strictly ad-hoc no-PR). Add non-task `S-25` classification + strategy default to `task-merge`. Protect `<resolved-base-branch> (D-22) ∪ {main, master, develop}` dynamically across `git-workflows`, `branching.md`, `task-merge`, `task-review`, and `git-workflows-runner.md`.

### Alternatives Considered

- **Treat `"comment"` as conditional approval (`#102`)** — Rejected. Masks warnings and incomplete reviews behind a green merge gate.
- **Create a separate ad-hoc review persona for file/diff reviews (`#103`)** — Rejected. Duplicates `task-reviewer` logic and grows `allowedSubagents` unnecessarily.
- **Keep fixed `main`/`master`/`develop` protected-branch lists (`#106`)** — Rejected. Misses repositories whose resolved `D-22` `<base-branch>` is custom (e.g., `trunk`, `release`).

### Consequences

- Review verdicts and all 5 dimension titles stay lossless and consistent across persona, checklist, skills, and mode.
- `task-reviewer` covers task, phase, PR, diff, and file reviews including standalone repos without `specs/`.
- Zero hardcoded `default: main` or stale `D-22` summaries remain, and all 5 `S-25` branch families and custom `<base-branch>` protections work cleanly end to end.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] `rules/sdd-rules.md` (`D-03`) updated to reference `D-22` (T41-03)
- [x] `modes/sdd-assistant.yaml` updated for `#102`, `#103`, and `#105` (T41-04)
- [x] `agent_personas/{task-reviewer,git-workflows-runner}.md` updated for `#102`, `#103`, and `#106` (T41-06)
- [x] `skills/{task-review,task-merge,git-workflows}/` updated for `#102`, `#103`, `#105`, `#106`, and `#110` (T41-08)
- [x] Issues `#102`, `#103`, `#105`, `#106`, and `#110` verified closed citing resolving commit SHAs (T41-08, T41-13)

---

## DEC-P41-04: `#109` Standardized `Validation` Block, `task-verifier` Task Record, `D-25` Step 1.5 & Conditional `S-20`–`S-24` (`50/45 = 95`)

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Constitution (`specs/constitution.md` §2.5), Rules (`rules/sdd-rules.md` `S-20`–`S-24`, `T-10`), Persona (`agent_personas/task-verifier.md`), Skills (`skills/task-verify/`, `skills/task-implement/`) (`#109`)
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-02, T41-03, T41-06, T41-11, T41-13, [`spec-index.md`](spec-index.md) SPEC-239, [`risk-register.md`](risk-register.md) RSK-P41-01

### Context

Issue `#109` collected five residual terminology, scoping, and template-alignment mismatches across rules, personas, and task-execution skills: `"Verification block"` conflicted with `"Validation block"` (`**Validation:**`), `task-verifier.md`'s `suggested_task_record` prefixed `"Verified "` unlike `sdd-tasks`, `task-verify` and `task-implement` lacked concise `D-25` Step 1.5 branch-name inference, `S-20`–`S-24` (skill-authoring rules) remained in always-on `## Code Style Rules`, and `task-implement:117` did not qualify its instruction as standalone use.

### Decision

- **Standardized `Validation` block:** Replace `"Verification block"` with `"Validation block"` (`**Validation:**`) across `T-10`, `task-verify`, `task-implement`, and related templates/docs, keeping `(or legacy **Verification:**)` tolerance strictly at parse sites.
- **Aligned `suggested_task_record`:** Drop `"Verified "` from `agent_personas/task-verifier.md` `suggested_task_record` so it matches `sdd-tasks` verbatim: `**Task record:** YYYY-MM-DD — <commands run, key outputs/counts, exit codes> (<gate> PASS).`.
- **DRY `D-25` Step 1.5 & standalone qualifier:** Add concise Step 1.5 (`git branch --show-current` matching `^(feature/)?phase[-/]?0*([0-9]+)`) to `task-verify` and `task-implement`, and qualify `task-implement:117` as standalone use (under `sdd-assistant`, the parent advances to Stages 2–4).
- **Relocate `S-20`–`S-24` conditional (`50` always-on + `45` conditional = `95` unchanged IDs):** Move `S-20`–`S-24` from always-on `## Code Style Rules` into `## Skills-Repository Rules (Conditional)` in `rules/sdd-rules.md` (between `S-19` and `S-28`, keeping `S-22` advisory `"where practical"`). Leave `S-25`, `S-26`, `S-27`, and `S-30` always-on; zero rule IDs added, deleted, or renumbered.

### Alternatives Considered

- **Delete or renumber `S-20`–`S-24`** — Rejected. Breaks rule-ID stability and loses skill-authoring guardrails inside this repository.
- **Remove legacy `**Verification:**` tolerance immediately** — Rejected. Risks breaking pre-existing phase task files in consumer repos during upgrades.

### Consequences

- Consumer repositories no longer evaluate skill-authoring rules `S-20`–`S-24` while all `95` rule IDs remain intact.
- Task verification and `sdd-tasks` record formats align verbatim with zero `"Verified "` drift.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] `specs/constitution.md` §2.5 (v1.26) and `specs/requirements.md` updated for `50/45 = 95` conditional `S-20`–`S-24` (T41-02)
- [x] `rules/sdd-rules.md` updated (`S-20`–`S-24` conditional, `T-10` `Validation` block, `95` IDs preserved) (T41-03)
- [x] `agent_personas/task-verifier.md` `suggested_task_record` aligned (T41-06)
- [x] `skills/{task-verify,task-implement}/` updated and issue `#109` closed citing resolving commit SHAs (T41-11, T41-13)

---

## DEC-P41-05: `gh-cli-workflows` Issue-to-Plan Workflow, `gh-workflows-runner` `issue_numbers` & Mode Integration

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Skill (`skills/gh-cli-workflows/`), Persona (`agent_personas/gh-workflows-runner.md`), Mode (`modes/sdd-assistant.yaml`)
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-04, T41-05, T41-07, T41-12, [`spec-index.md`](spec-index.md) SPEC-240, [`risk-register.md`](risk-register.md) RSK-P41-02

### Context

Users frequently start SDD planning or ad-hoc remediation from one or more GitHub issues that contain both clear bugs and ambiguous design proposals. Previously, `gh-cli-workflows` and `gh-workflows-runner` lacked a structured workflow for fetching full issue bodies/comments, classifying ambiguity grounded in the codebase, generating a portable remediation plan ready for phase planning, and enforcing the `in-progress` → close-with-SHA lifecycle.

### Decision

- **`skills/gh-cli-workflows/` enhancement:** Add OS-aware (paired Bash + PowerShell) single/multi-issue reading (`gh issue view` / `gh issue list --json` + comments), codebase-grounded ambiguity classification (Clear vs. Ambiguous + repo-grounded recommendations), structured remediation plan generation via a new portable `templates/issue-remediation-plan.md`, updated `references/issues.md`, `README.md`, and `evals/evals.json`, and explicit `in-progress` → close-with-SHA lifecycle recipes — while keeping `SKILL.md <= 500` lines (`S-23`), Check-8 compliant, and Pass-5 portable (`227` scanned files).
- **`agent_personas/gh-workflows-runner.md` `issue_numbers` support:** Add optional `issue_numbers` input and full issue body/comment retrieval under `scope: "issue-audit"` (preserving all 6 existing output fields) so read-only issue ingestion delegates cleanly under `C-20`.
- **`modes/sdd-assistant.yaml` GitHub Issue-to-Plan integration:** Update `whenToUse`, `AVAILABLE SKILLS`, and `customInstructions` with an explicit **GitHub Issue-to-Plan** workflow/option linking `gh-workflows-runner` / `gh-cli-workflows` into Task Planning (`sdd-phase-planner` + `sdd-spec-author` + `sdd-spec-validator`) when `specs/` exists or standalone remediation otherwise.

### Alternatives Considered

- **Create a brand-new `gh-issue-planner` skill** — Rejected. Fragments GitHub CLI workflows and increases skill inventory beyond the canonical **23 skills**.
- **Embed full issue-reading recipes directly in `modes/sdd-assistant.yaml`** — Rejected. Bloats the mode file and violates DRYness with `skills/gh-cli-workflows/`.

### Consequences

- Single/multi-issue intake flows seamlessly from GitHub into structured SDD phase plans or standalone execution without adding new skills or custom personas.
- Pass 5 portability scan expands from `226` to `227` files to cover `skills/gh-cli-workflows/templates/issue-remediation-plan.md`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] `modes/sdd-assistant.yaml` updated with **GitHub Issue-to-Plan** workflow/option & triggers (T41-04)
- [x] `agent_personas/gh-workflows-runner.md` updated with optional `issue_numbers` & full issue detail retrieval (T41-05)
- [x] `skills/gh-cli-workflows/` enhanced (`SKILL.md <= 500L`, `templates/issue-remediation-plan.md`, `references/issues.md`, `README.md`, `evals/evals.json`) and validated (T41-07)
- [x] Full CI Pass 5 (`227` files) and governance docs synced (T41-12, T41-13)

---

## DEC-P41-06: `specs/constitution.md` Amendment v1.25 → v1.26 (§2.5, §7.6 per `D-21`)

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Constitution (`specs/constitution.md` §2.5, §7.6, Version History `1.26`) and Living Requirements (`specs/requirements.md`)
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-02, [`DEC-P41-01`](#dec-p41-01-98-caller-supplied-date-99-strict-single-changelogmd-writer--100-publish-only-release-publish), [`DEC-P41-02`](#dec-p41-02-101-gate-pre-approval-handoff-104-runner-input-derivation-107-d-06-concurrency-pre-check--108-headless-delegated-execution), [`DEC-P41-03`](#dec-p41-03-102-lossless-review-verdict-mapping-103-5-input-review-scope-105110-dry-d-22-alignment--106-all-5-s-25-branches), [`DEC-P41-04`](#dec-p41-04-109-standardized-validation-block-task-verifier-task-record-d-25-step-15--conditional-s-20s-24-5045--95), [`DEC-P41-05`](#dec-p41-05-gh-cli-workflows-issue-to-plan-workflow-gh-workflows-runner-issue_numbers--mode-integration), [`spec-index.md`](spec-index.md) SPEC-241

### Context

Phase 41 modifies normative rule scoping (`S-20`–`S-24` relocated to conditional giving `50` always-on + `45` conditional = `95` rules) and persona contracts (`task-reviewer`, `sdd-spec-author`, `sdd-snapshot-agent`, `gh-workflows-runner`). Per `D-21`, updates to `specs/constitution.md` §7 require explicit maintainer approval.

### Decision

Amend `specs/constitution.md` from **v1.25 → v1.26** (and align `specs/requirements.md`) across two sections:

- **§2.5 (Rules scoping):** Record relocation of `S-20`–`S-24` into `## Skills-Repository Rules (Conditional)` (**50 always-on** + **45 conditional** = **95 unchanged rule IDs**; zero renumbering).
- **§7.6 (Persona contracts, per `D-21`):** Record `task-reviewer.md` 5-input scope (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`) & lossless verdict contract (`approve`/`comment`/`request-changes`), `sdd-spec-author.md` caller-supplied `date` & `defer_root_edits` guard, `sdd-snapshot-agent.md` `CHANGELOG.md` removal & date halt, and `gh-workflows-runner.md` optional `issue_numbers` issue-audit support.

### Alternatives Considered

- **Apply Phase 41 rule and persona updates without amending `specs/constitution.md`** — Rejected. Leaves the authoritative policy document out of sync with runtime assets and violates `D-21`.

### Consequences

- `specs/constitution.md` v1.26 stays authoritative for all Phase 41 rule-scoping and persona contracts.
- `specs/requirements.md` captures `#98`–`#110` invariants and the `gh-cli-workflows` issue-to-plan workflow before implementation.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] `specs/constitution.md` amended v1.25 → v1.26 (§2.5, §7.6 per `D-21`, Version History row `1.26`) and `specs/requirements.md` updated (T41-02)

---

## DEC-P41-07: `MINOR` Release `v1.35.0` (`1.34.0` → `1.35.0`)

- **Date:** 2026-12-29 (Phase 41)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.35.0`
- **Related Docs:** [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-12, T41-13, T41-14, T41-15, [`DEC-P40-06`](#dec-p40-06-minor-release-v1340-1330--1340), [`spec-index.md`](spec-index.md) SPEC-242, [`risk-register.md`](risk-register.md) RSK-P41-06

### Context

Phase 41 resolves all 13 open GitHub issues (`#98`–`#110`), relocates `S-20`–`S-24` conditional (`50/45 = 95`), aligns review verdicts/5-input scope/all-5 `S-25` branches/dynamic protected branches/Gate Pre-Approval Handoff/Headless Delegated Execution/single `CHANGELOG.md` ownership/publish-only `release-publish`, adds the OS-aware **GitHub Issue-to-Plan** workflow across `gh-cli-workflows`, `gh-workflows-runner`, and `modes/sdd-assistant.yaml`, and amends `specs/constitution.md` to v1.26.

### Decision

Publish Phase 41 as **`MINOR` release `v1.35.0` (`1.34.0` → `1.35.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P40-06`); adds the new `gh-cli-workflows` issue-to-plan workflow (`templates/issue-remediation-plan.md`), `gh-workflows-runner` `issue_numbers`, 5-input `task-reviewer`, and `sdd-assistant` GitHub Issue-to-Plan mode option alongside runtime contract fixes without breaking existing installs or removing any skill, custom persona, or rule ID.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.35.0` via `scripts/sync-skill-versions.sh`, verify all 13 issues (`#98`–`#110`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.35.0`, merge the release PR, publish tag `v1.35.0` and GitHub Release, and freeze Phase 41 in place with 7-section `specs/phases/phase-41/notes.md` via `chore/phase-41-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.34.1`)** — Rejected. Introduces new user-facing capability (GitHub Issue-to-Plan workflow and `templates/issue-remediation-plan.md`), 5-input `task-reviewer`, and updated conditional rule scoping beyond patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing global/workspace installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.34.0` to `1.35.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.35.0`.
- Phase 41 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-41/notes.md` landed via `chore/phase-41-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T41-01)
- [x] All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T41-12)
- [x] Full CI suite (Pass 5 across `227` files), `#98`–`#110` closure audit, DRY/portability/OS-awareness audit, line-limit & frozen-history audits pass (T41-13)
- [x] Pre-tag gates `V41-01`–`V41-14` recorded `✅ PASS`, `RSK-P41-01`–`RSK-P41-06` mitigated, `VERSION` bumped to `1.35.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.35.0` passes (T41-14)
- [x] Release PR merged, tag `v1.35.0` & GitHub release published, `V41-15`–`V41-17` closed, Phase 41 frozen in place, and 7-section `notes.md` landed via `chore/phase-41-closeout` (T41-15)

---

## DEC-P42-01: `#116` Split `task-verifier` vs. `qa-runner-*` Fail-Fast/Completion Criteria & `#119` Conditional Gate 5 (`C-19`) for `--strategy rebase`

- **Date:** 2026-12-29 (Phase 42)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml`) (`#116`, `#119`)
- **Related Docs:** [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-01, T42-02, T42-07, [`spec-index.md`](spec-index.md) SPEC-243, [`risk-register.md`](risk-register.md) RSK-P42-04

### Context

Two post-Phase-41 orchestration contract mismatches remain in `modes/sdd-assistant.yaml`:

- `#116`: Stage 2 (`L560`) and Completion Criteria (`L584`) reference `overall_status` uniformly across both `task-verifier` and the 5 `qa-runner-*` personas, even though `qa-runner-*.md` schemas report `blocking_issues` (`string | null`) plus `test_results`/lint/type/format/syntax findings without an `overall_status` field.
- `#119`: Task Execution Stage 5 and Example 3 (`L739`) invoke `task-merge` with Gate 3 (`C-17`) only, without explicitly pairing Gate 5 (`C-19`, naming the personal branch for `--force-with-lease`) when `--strategy rebase` (default) rewrites history and pushes `--force-with-lease`.

### Decision

- **`#116` — Mode-only split (zero persona schema churn):** Leave all 5 `agent_personas/qa-runner-*.md` JSON schemas untouched. Split `modes/sdd-assistant.yaml` Stage 2 and Completion Criteria so `task-verifier` checks `overall_status` + non-empty `blocking_issues`, while `qa-runner-*` checks non-`null` `blocking_issues` (`string | null`) or any failing `test_results`, lint, type, format, or syntax finding per `T-09`.
- **`#119` — Conditional Gate 5 (`C-19`) paired with Gate 3 (`C-17`) for `--strategy rebase`:** Update `modes/sdd-assistant.yaml` Task Execution Stage 5 and Example 3 to pair Gate 5 (`C-19`, naming the personal branch for `--force-with-lease`) with Gate 3 (`C-17`) **specifically when `--strategy rebase` (default)** pushes `--force-with-lease` (not required for `--strategy merge`/`squash` when no history rewrite occurs). Pass both approved payloads verbatim per **Gate Pre-Approval Handoff**.

### Alternatives Considered

- **Add `overall_status` to all 5 `qa-runner-*.md` personas (`#116`)** — Rejected. Unnecessary persona schema churn when `modes/sdd-assistant.yaml` can consume the existing `qa-runner-*` JSON contract directly.
- **Require Gate 5 (`C-19`) unconditionally on all merge strategies (`#119`)** — Rejected. Adds needless confirmation friction to `--strategy merge` and `--strategy squash`, which do not force-push rewritten history.

### Consequences

- Fail-fast and completion criteria accurately match both `task-verifier` and all 5 `qa-runner-*` JSON outputs without modifying persona schemas.
- `--strategy rebase` strictly enforces `C-02` / `C-19` Gate 5 approval naming the branch before `--force-with-lease`, while `merge`/`squash` stay friction-free.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T42-01)
- [x] `modes/sdd-assistant.yaml` updated for `#116` (Stage 2 & Completion Criteria split) and `#119` (Stage 5 & Example 3 conditional Gate 5 `C-19`) (T42-02)
- [x] Full CI suite and `#116`/`#119` issue lifecycle closure audit verified (T42-07)

---

## DEC-P42-02: `#118` Optional `scaffold_next` in `sdd-snapshot-agent.md` & `#120` Optional/Self-Discovered `project context` in `release-qa-reviewer.md`

- **Date:** 2026-12-29 (Phase 42)
- **Status:** Accepted
- **Scope:** Personas (`agent_personas/sdd-snapshot-agent.md`, `agent_personas/release-qa-reviewer.md`) (`#118`, `#120`)
- **Related Docs:** [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-01, T42-03, T42-07, [`spec-index.md`](spec-index.md) SPEC-244, [`risk-register.md`](risk-register.md) RSK-P42-02

### Context

Two persona input/behaviour contracts need tightening without expanding schemas or mode payloads:

- `#118`: `agent_personas/sdd-snapshot-agent.md` lacks a contract for optional next-phase scaffolding (`scaffold_next`), leaving ambiguity about when placeholder `specs/phases/phase-<NN+1>/{plan,tasks,validation}.md` headers may be created, how existing directories are protected, and whether dates may be fabricated.
- `#120`: `agent_personas/release-qa-reviewer.md` describes `project context` (`PROJECT_TYPE`, script presence, install script presence) as expected caller input even though the persona already performs paired Bash/PowerShell self-discovery and marks absent scripts `[SKIP]`.

### Decision

- **`#118` — Optional `scaffold_next` with strict safety guards:** Document optional `scaffold_next` (boolean, default `false`) in `agent_personas/sdd-snapshot-agent.md` Mode A/B — permitted **only** in `full` and `post-merge` (strictly skipped in `phase-branch` with a warning if `true`). Update Behaviour rule (`L68`) to permit creating `Status: 🔲 Planned` placeholder headers at `specs/phases/phase-<NN+1>/{plan,tasks,validation}.md`; enforce no-overwrite when `phase-<NN+1>/` already exists (record skip in `warnings`); reuse the existing `files_written` array (no new JSON top-level key); do not invent a snapshot date for placeholders.
- **`#120` — Optional / self-discovered `project context`:** Update `agent_personas/release-qa-reviewer.md` (`L3`, `L13–L14`, `L65`) to mark `project context` (`PROJECT_TYPE`, script presence, install script presence) optional / self-discovered. Keep `modes/sdd-assistant.yaml` Stage 4 and Example 4 (`L769`) unchanged for standalone and post-install portability.

### Alternatives Considered

- **Add a new `scaffolded_files` top-level JSON key in `sdd-snapshot-agent.md` (`#118`)** — Rejected. Reusing `files_written` preserves backward compatibility with existing callers and avoids schema churn.
- **Require `modes/sdd-assistant.yaml` Stage 4 to pre-compute and pass `project context` (`#120`)** — Rejected. Duplicates `release-qa-reviewer`'s existing cross-platform self-discovery logic and weakens standalone invocation.

### Consequences

- Next-phase placeholder scaffolding is safe, opt-in, overwrite-proof, restricted to `full`/`post-merge`, and date-honest (`C-05`).
- `release-qa-reviewer` works cleanly both standalone and under `sdd-assistant` with zero redundant mode pre-computation.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T42-01)
- [x] `agent_personas/sdd-snapshot-agent.md` (`#118`) and `agent_personas/release-qa-reviewer.md` (`#120`) updated and pass `ci-validate-personas.sh` (T42-03)
- [x] Full CI suite and `#118`/`#120` issue lifecycle closure audit verified (T42-07)

---

## DEC-P42-03: `#117` `D-22` Alignment in `pr-body.md` Templates, Script-Level Fallback in `clean_branches.sh` & `git-workflows-runner.md`

- **Date:** 2026-12-29 (Phase 42)
- **Status:** Accepted
- **Scope:** Persona (`agent_personas/git-workflows-runner.md`), Skills (`skills/git-workflows/templates/pr-body.md`, `skills/gh-cli-workflows/templates/pr-body.md`, `skills/git-workflows/scripts/clean_branches.sh`, `skills/git-workflows/scripts/test_clean_branches.sh`) (`#117`)
- **Related Docs:** [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-01, T42-03, T42-04, T42-07, [`spec-index.md`](spec-index.md) SPEC-245, [`risk-register.md`](risk-register.md) RSK-P42-01

### Context

Residual hardcoded `main` defaults remained in both `pr-body.md` templates and `skills/git-workflows/scripts/clean_branches.sh` after Phase 41's `D-22` cleanup (`#105`, `#110`). Additionally, `clean_branches.sh` did not handle remote-only default branch refs (e.g., `origin/trunk`) or emit an explicit `--base` exit-`1` error when unresolvable, and `agent_personas/git-workflows-runner.md` needed wording aligned with the updated script-level fallback.

### Decision

- **Templates (`pr-body.md`):** Replace `*(default: \`main\`)*` with `*(resolved per \`D-22\`)*` in both `skills/git-workflows/templates/pr-body.md:10` and `skills/gh-cli-workflows/templates/pr-body.md:10`. Leave `skills/git-workflows/evals/evals.json:86,89` intact (explicitly asks for `main`).
- **`clean_branches.sh` script-level `D-22` fallback:** Update `skills/git-workflows/scripts/clean_branches.sh` (`L3`, `L43`, `L63–L77`) to resolve `--base` when omitted in script-checkable `D-22` order: `origin/HEAD` → `origin/main` → `origin/master` → local `main` → local `master` → exit `1` asking for `--base`. Support remote-only refs (e.g., `origin/trunk`). Keep `specs/constitution.md` parsing strictly out of shell scripts (handled in persona/skill layers for post-install portability). Preserve `--dry-run`, exit codes, and `set -euo pipefail`. Add unit tests in `skills/git-workflows/scripts/test_clean_branches.sh`.
- **Persona alignment:** Update `agent_personas/git-workflows-runner.md` (`L25`, `L37`) so its description matches `clean_branches.sh`'s script-level `D-22` fallback when `--base` is omitted (after persona-level `D-22` resolution).

### Alternatives Considered

- **Parse `specs/constitution.md` inside `clean_branches.sh`** — Rejected. Couples standalone shell utilities to consumer repo Markdown layout and degrades post-install portability.
- **Fall back silently to `main` when no ref matches** — Rejected. Masks misconfigured repositories and risks deleting unmerged or wrong-base branches.

### Consequences

- Zero residual `default: \`main\`` strings remain in `skills/` templates.
- `clean_branches.sh` resolves remote-only and non-`main` default branches cleanly, failing explicitly with exit `1` and a `--base` hint when unresolvable.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T42-01)
- [x] `agent_personas/git-workflows-runner.md` aligned and passes `ci-validate-personas.sh` (T42-03)
- [x] Both `pr-body.md` templates, `clean_branches.sh`, and `test_clean_branches.sh` updated and pass validation (T42-04)
- [x] Full CI suite and `#117` issue lifecycle closure audit verified (T42-07)

---

## DEC-P42-04: `#114` Secondary-Doc/Template/Eval `CHANGELOG.md` Cleanup & `#115` `"Architecture & Maintainability"` Rename

- **Date:** 2026-12-29 (Phase 42)
- **Status:** Accepted
- **Scope:** Skills (`skills/sdd-rotate-phase/`, `skills/sdd-status/`, `skills/task-review/`) (`#114`, `#115`)
- **Related Docs:** [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-01, T42-04, T42-05, T42-07, [`spec-index.md`](spec-index.md) SPEC-246, [`risk-register.md`](risk-register.md) RSK-P42-03

### Context

Two residual Phase 41 documentation/eval inconsistencies survived in secondary skill files:

- `#114`: After `DEC-P41-01` established `release-prepare` as the sole `CHANGELOG.md` writer, secondary files in `skills/sdd-rotate-phase/` (`README.md`, `templates/`, `references/`, `evals/evals.json`) and `skills/sdd-status/` (`templates/status-report.md`, `references/`, `evals/evals.json`, `evals/train.json` `L23`/`L27`, `references/commit-patterns.md:122`, and `references/troubleshooting.md` §9) still referenced `CHANGELOG.md` edits or `## [Unreleased]` guidance.
- `#115`: `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` retained the old dimension 5 label `"Architecture & Alignment"` instead of `"Architecture & Maintainability"` established by `DEC-P41-03`.

### Decision

- **`#114` — Complete secondary `CHANGELOG.md` write cleanup:** Remove all stale `CHANGELOG.md` write instructions across `skills/sdd-rotate-phase/` (`README.md`, `templates/`, `references/`, `evals/evals.json`) and `skills/sdd-status/` (`templates/status-report.md`, `references/`, `evals/evals.json`, and **`evals/train.json`** `L23`/`L27`). Replace `skills/sdd-status/references/commit-patterns.md:122` with a 1-line `release-prepare` owner pointer. Update `skills/sdd-status/references/troubleshooting.md` §9 to remove `## [Unreleased]` guidance and use read-only OS-aware conflict verification (Bash `grep` / PowerShell `Select-String`). Retain the read-only guard at `skills/sdd-rotate-phase/references/rotation-checklist.md:181`.
- **`#115` — Unified dimension 5 name:** Replace `"Architecture & Alignment"` with `"Architecture & Maintainability"` across `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` and verify all 5 dimension titles match `SKILL.md` and `agent_personas/task-reviewer.md`.

### Alternatives Considered

- **Skip `evals/train.json` or `troubleshooting.md` §9 as non-runtime docs (`#114`)** — Rejected. Stale eval fixtures and troubleshooting recipes re-introduce contradictory single-writer guidance during testing and support.

### Consequences

- Single-writer `CHANGELOG.md` ownership (`release-prepare`) is consistent across every primary and secondary file, template, reference, and eval fixture.
- All 5 review dimension titles match verbatim across `task-reviewer.md`, `task-review/SKILL.md`, README, troubleshooting guide, and evals.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T42-01)
- [x] `skills/task-review/` updated (`#115`, zero `"Architecture & Alignment"` hits) and validated (T42-04)
- [x] `skills/sdd-rotate-phase/` and `skills/sdd-status/` (incl. `evals/train.json`, `commit-patterns.md:122`, `troubleshooting.md` §9) cleaned (`#114`, `rotation-checklist.md:181` guard retained) and validated (T42-05)
- [x] Full CI suite and `#114`/`#115` issue lifecycle closure audit verified (T42-07)

---

## DEC-P42-05: `MINOR` Release `v1.36.0` (`1.35.0` → `1.36.0`)

- **Date:** 2026-12-29 (Phase 42)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.36.0`
- **Related Docs:** [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-01, T42-06, T42-07, T42-08, T42-09, [`DEC-P41-07`](#dec-p41-07-minor-release-v1350-1340--1350), [`spec-index.md`](spec-index.md) SPEC-247, [`risk-register.md`](risk-register.md) RSK-P42-04

### Context

Phase 42 closes all 7 open post-Phase-41 GitHub issues (`#114`–`#120`), tightening mode fail-fast/completion and conditional Gate 5 (`C-19`) orchestration, persona contracts (`scaffold_next` in `sdd-snapshot-agent.md`, optional/self-discovered `project context` in `release-qa-reviewer.md`, `git-workflows-runner.md` `D-22` alignment), script/template `D-22` fallback (`clean_branches.sh` + both `pr-body.md`), secondary `CHANGELOG.md` single-writer cleanup (incl. `evals/train.json`), and `"Architecture & Maintainability"` naming parity.

### Decision

Publish Phase 42 as **`MINOR` release `v1.36.0` (`1.35.0` → `1.36.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P41-07`); introduces opt-in `scaffold_next` placeholder scaffolding in `sdd-snapshot-agent.md`, script-level `D-22` remote-only base-branch resolution in `clean_branches.sh`, and conditional Gate 5 (`C-19`) orchestration alongside contract cleanups without breaking existing installs or changing skill/persona/rule counts.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.36.0` via `scripts/sync-skill-versions.sh`, verify all 7 issues (`#114`–`#120`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.36.0`, merge the release PR, publish tag `v1.36.0` and GitHub Release, and freeze Phase 42 in place with 7-section `specs/phases/phase-42/notes.md` via `chore/phase-42-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.35.1`)** — Rejected. Adds new opt-in `scaffold_next` capability in `sdd-snapshot-agent.md` and new remote-only `D-22` resolution behaviour in `clean_branches.sh` beyond pure typo/doc fixes.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing global/workspace installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.35.0` to `1.36.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.36.0`.
- Phase 42 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-42/notes.md` landed via `chore/phase-42-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T42-01)
- [x] Relevant `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T42-06)
- [x] Full CI suite (Pass 5 across `227` files), `#114`–`#120` closure audit (`7/7` closed citing SHAs), DRY/portability/OS-awareness audit, line-limit & frozen-history audits pass (T42-07)
- [x] Pre-tag gates `V42-01`–`V42-08` recorded `✅ PASS`, `RSK-P42-01`–`RSK-P42-04` mitigated, `VERSION` bumped to `1.36.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.36.0` passes (T42-08)
- [x] Release PR merged, tag `v1.36.0` & GitHub release published, `V42-09`–`V42-11` closed, Phase 42 frozen in place, and 7-section `notes.md` landed via `chore/phase-42-closeout` (T42-09)

---

## DEC-P43-01: `rules/sdd-rules.md` Updates — Bounded `C-20` Exception (`#124`), `D-25` Step 1.5 Note (`#125`), Numeric `T<NN>-<XX>` Grammar (`#126`) & Lookup Table/Structure (`#136`)

- **Date:** 2026-12-29 (Phase 43)
- **Status:** Accepted
- **Scope:** Normative Rules (`rules/sdd-rules.md`) (`#124`, `#125`, `#126`, `#136`)
- **Related Docs:** [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-02, T43-03, T43-09, [`spec-index.md`](spec-index.md) SPEC-248, [`risk-register.md`](risk-register.md) RSK-P43-01

### Context

Four Phase 43 issues affect `rules/sdd-rules.md` directly while requiring strict preservation of all **95 rule IDs** (`50` always-on + `45` conditional), Pass 4 bullet format (`- (Letter-##) ` with zero trailing ` (X-NN)` suffixes and zero extra `- ` bullets), and Pass 5 post-install portability:

- `#124`: `C-20` requires subagent delegation without explicitly documenting the bounded parent-orchestrator small-edit exception (Task Execution Stage 3 `[x]` + dated `**Task record:**` sync) already active on `sdd-tasks`.
- `#125`: `D-25` Step 1.5 infers phase from `^(feature/)?phase[-/]?0*([0-9]+)` branch names, which does not cover non-phase branches (`chore/`, `docs/`). Guidance is needed to pass explicit `--phase <NN>` without widening the regex.
- `#126`: `D-03` and task-ID grammar references still include letter-suffix variants rather than strictly zero-padded numeric `T<NN>-<XX>` (with `D-03` using `T02-01`).
- `#136`: Navigating 95 rules across always-on vs. conditional sections is harder without a compact Pass-4-safe Markdown lookup table, an explicit `D-08`/`D-09` vs. `D-01`/`D-02` boundary statement, and `###` sub-headings inside `## Skills-Repository Rules (Conditional)`.

### Decision

Update `rules/sdd-rules.md` while keeping **exactly 95 rules** (`50` always-on + `45` conditional), zero extra `- ` bullets outside rule lines, zero trailing ` (X-NN)` suffixes, and Pass 5 portability:

- **`#124` — Bounded `C-20` small-edit exception:** Clarify inside `C-20` that the parent orchestrator may perform the bounded Stage 3 `[x]` checkbox and dated `**Task record:**` update inline (aligned with `modes/sdd-assistant.yaml` and `sdd-tasks`).
- **`#125` — `D-25` Step 1.5 explicit `--phase <NN>` note:** Add concise guidance instructing callers on `chore/` or `docs/` branches to pass explicit `--phase <NN>`, leaving the `^(feature/)?phase[-/]?0*([0-9]+)` regex unchanged.
- **`#126` — Purely numeric zero-padded `T<NN>-<XX>` grammar & `D-03` `T02-01`:** Standardize task-ID grammar to purely numeric zero-padded `T<NN>-<XX>` and update `D-03`'s example ID to `T02-01`.
- **`#136` — Pass-4-safe lookup table, boundary & `###` sub-headings:** Add a compact header Markdown lookup table (no `- ` list items), document the `D-08`/`D-09` (always-on rule triggers) vs. `D-01`/`D-02` (conditional source-repo governance) boundary, and group the 45 conditional rules under `###` sub-headings.

### Alternatives Considered

- **Widen `D-25` Step 1.5 regex to match `chore/`/`docs/` branches (`#125`)** — Rejected. Risks matching unrelated closeout or doc branches and breaking `task-review`/`task-merge` phase-PR completion gates.
- **Use bulleted TOC instead of a Markdown table (`#136`)** — Rejected. Violates `scripts/ci-lint.sh` Pass 4, which forbids `- ` bullets outside the 95 rule lines.

### Consequences

- `rules/sdd-rules.md` stays at **95 unchanged rule IDs** (`50` always-on + `45` conditional) and passes `scripts/ci-lint.sh` Passes 4–5.
- `C-20`, `D-25` Step 1.5, `D-03`, and the conditional rule layout are clear, unambiguous, and aligned with runtime orchestration.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T43-01)
- [x] `rules/sdd-rules.md` updated for `#124`, `#125`, `#126`, `#136` retaining `95` rules (`50/45`) and passing `ci-lint.sh` Passes 4–5 (T43-02)
- [x] `modes/sdd-assistant.yaml` `C-20` and `T<NN>-<XX>` parity verified against `rules/sdd-rules.md` (T43-03)
- [x] Full CI suite and `#124`–`#126`/`#136` issue lifecycle closure audit verified (T43-09)

---

## DEC-P43-02: `modes/sdd-assistant.yaml` Task Execution Pipeline Contracts (`#124`, `#127`, `#132`, `#133`)

- **Date:** 2026-12-29 (Phase 43)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml` — Task Execution Pipeline) (`#124`, `#127`, `#132`, `#133`)
- **Related Docs:** [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-03, T43-09, [`spec-index.md`](spec-index.md) SPEC-249, [`risk-register.md`](risk-register.md) RSK-P43-04

### Context

Four Task Execution pipeline contract gaps exist in `modes/sdd-assistant.yaml`:

- `#124`: Mode `C-20` prose must mirror the bounded Stage 3 small-edit exception (`[x]` + dated `**Task record:**`) added to `rules/sdd-rules.md`.
- `#127`: Task Execution lacks explicit `--no-pr` and `--base` Inputs declarations and Stage 5 `diff_range` / deferred-merge behavior when `--no-pr` skips PR creation.
- `#132`: Stage 3 pre-commit lint delegates to `git-workflows-runner` without explicitly naming `scope: "commit-lint"` or specifying that `blocking_issues` / `FAIL` halts before Gate 1.
- `#133`: Stage 2 invokes `task-verifier` and `qa-runner-*` with `run_full_suite: true` uniformly rather than pairing `task-verifier` `run_full_suite: false` with `qa-runner-*` `scope: "all"` and a `run_full_suite: true` fallback when no matching `qa-runner-*` runs — avoiding redundant double suite execution without modifying any `qa-runner-*.md` schema.

### Decision

Update `modes/sdd-assistant.yaml` Task Execution pipeline with zero `qa-runner-*` persona schema churn:

- **`#124` — `C-20` parity:** Align `SUBAGENT DELEGATION` / Stage 3 `C-20` wording with the bounded Stage 3 `[x]` + dated `**Task record:**` exception in `rules/sdd-rules.md`.
- **`#127` — `--no-pr`/`--base` Inputs & Stage 5 deferred merge:** Declare `--no-pr` and `--base` in Task Execution Inputs and document Stage 5 `diff_range` review and deferred merge handling when `--no-pr` is active.
- **`#132` — Stage 3 `scope: "commit-lint"` Gate 1 block:** Explicitly pass `scope: "commit-lint"` to `git-workflows-runner` before Gate 1 and halt Gate 1 progression whenever `blocking_issues` is non-empty or status is `FAIL`.
- **`#133` — Stage 2 `run_full_suite: false` + fallback:** Pass `run_full_suite: false` to `task-verifier` when a matching `qa-runner-*` executes with `scope: "all"`, falling back to `run_full_suite: true` when no language `qa-runner-*` applies. Keep all 5 `agent_personas/qa-runner-*.md` files untouched.

### Alternatives Considered

- **Add mode-specific suite flags inside all 5 `qa-runner-*.md` personas (`#133`)** — Rejected. Unnecessary persona churn; `modes/sdd-assistant.yaml` already controls both `task-verifier` and `qa-runner-*` inputs.
- **Skip Stage 5 review entirely on `--no-pr` runs (`#127`)** — Rejected. Loses pre-merge code quality checks; `diff_range` review keeps local commits verified even when PR creation is deferred.

### Consequences

- Task Execution eliminates double test-suite runs when a language `qa-runner-*` is present while preserving full coverage via fallback.
- `--no-pr`, `--base`, `scope: "commit-lint"`, and bounded `C-20` behavior are explicit, unambiguous, and Pass-5-clean.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T43-01)
- [x] `modes/sdd-assistant.yaml` Task Execution updated for `#124`, `#127`, `#132`, `#133` (and `#126` numeric `T<NN>-<XX>` refs) and passes `ci-validate-personas.sh` + `ci-lint.sh` Pass 5 (T43-03)
- [x] Full CI suite and `#124`, `#127`, `#132`, `#133` issue lifecycle closure audit verified (T43-09)

---

## DEC-P43-03: `modes/sdd-assistant.yaml` Release Pipeline & Purpose Alignment (`#130`, `#131`, `#135`)

- **Date:** 2026-12-29 (Phase 43)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml` — Purpose & Release Pipeline) (`#130`, `#131`, `#135`)
- **Related Docs:** [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-05, T43-09, [`spec-index.md`](spec-index.md) SPEC-250, [`risk-register.md`](risk-register.md) RSK-P43-04

### Context

Three orchestration consistency gaps affect the Release Pipeline and top-level Purpose text in `modes/sdd-assistant.yaml`:

- `#130`: Release Pipeline Stage 2 does not explicitly pair conditional Gate 5 (`C-19`, naming the personal branch for `--force-with-lease`) with Gate 3 (`C-17`) when `--strategy rebase` rewrites history — diverging from Task Execution Stage 5 (`DEC-P42-01`).
- `#131`: Release Pipeline lacks an optional `phase` input, explicit active/frozen/no-`specs/` prerequisites, and conflict-free release-vs.-rotation ordering rules.
- `#135`: Top-level Purpose text still omits accurate Bootstrap and five-stage/two-phase Release Pipeline wording.

### Decision

Align `modes/sdd-assistant.yaml` Purpose and Release Pipeline:

- **`#130` — Stage 2 conditional Gate 5 (`C-19`):** Pair Gate 5 (`C-19`, naming the branch for `--force-with-lease`) with Gate 3 (`C-17`) in Release Pipeline Stage 2 specifically when `--strategy rebase` pushes rewritten history (not required for `merge`/`squash`).
- **`#131` — Optional `phase` input, prerequisites & ordering:** Add optional `phase` input, document active/frozen/no-`specs/` prerequisite handling, and record conflict-free release/rotation orderings (preventing overlapping `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout` mutations).
- **`#135` — Purpose wording alignment:** Update top-level Purpose wording to accurately describe the Bootstrap workflow and the five-stage / two-phase Release Pipeline.

### Alternatives Considered

- **Mandate Gate 5 (`C-19`) on all release merges (`#130`)** — Rejected. Adds unnecessary friction to `merge`/`squash` release PRs that do not rewrite history or force-push.
- **Keep release and phase-rotation ordering implicit (`#131`)** — Rejected. Leads to avoidable PR conflicts between `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout`.

### Consequences

- Release Pipeline Gate 5 (`C-19`) safety matches Task Execution Stage 5 symmetrically.
- Operators have clear `phase` scoping, prerequisite states, and conflict-free release/rotation ordering in `modes/sdd-assistant.yaml`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T43-01)
- [x] `modes/sdd-assistant.yaml` Purpose and Release Pipeline updated for `#130`, `#131`, `#135` and pass `ci-validate-personas.sh` + `ci-lint.sh` Pass 5 (T43-05)
- [x] Full CI suite and `#130`, `#131`, `#135` issue lifecycle closure audit verified (T43-09)

---

## DEC-P43-04: `modes/sdd-assistant.yaml` Standalone Operations, Knowledge Capture & Examples Alignment (`#128`, `#129`, `#134`)

- **Date:** 2026-12-29 (Phase 43)
- **Status:** Accepted
- **Scope:** Mode (`modes/sdd-assistant.yaml` — Standalone Operations, Knowledge Capture & Examples) (`#128`, `#129`, `#134`)
- **Related Docs:** [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-05, T43-09, [`spec-index.md`](spec-index.md) SPEC-250, [`risk-register.md`](risk-register.md) RSK-P43-04

### Context

Three usability and accuracy gaps affect `modes/sdd-assistant.yaml` outside the core Task and Release pipelines:

- `#128`: Standalone Operations lacks a compact dispatch table mapping common one-off operations directly to the right skill/persona and approval rule.
- `#129`: Knowledge Capture does not list explicit owners for skills (`D-08`), personas (`D-09`), constitution (`sdd-spec-author` + `D-21`), and OS-aware portable `sdd-rules.md` sync (avoiding unguarded source-repo paths per Pass 5).
- `#134`: Examples 1, 2, and 4 drifted from current pipeline contracts (missing authoritative banner note, Stage 0 pointer, `D-06` concurrency pre-check, OS-aware `date` command, and prerequisite states).

### Decision

Update `modes/sdd-assistant.yaml` Standalone Operations, Knowledge Capture, and Examples (keeping all lines Pass-5-clean — never putting `specs/constitution.md` and `§7`/`§8` on the same line, and guarding any `rules/sdd-rules.md` source-repo mention with `source repository`/`source tree` or using `.bob/rules-sdd-assistant/sdd-rules.md`):

- **`#128` — Compact 5-row Standalone Operations dispatch table:** Add a concise 5-row table mapping standalone requests to skill/persona, scope, and confirmation/gate requirements.
- **`#129` — Explicit Knowledge Capture owners:** Name owners explicitly for skills (`D-08`), personas (`D-09`), constitution (`sdd-spec-author` + `D-21`), and OS-aware portable `sdd-rules.md` synchronization.
- **`#134` — Examples 1, 2, 4 alignment:** Add the authoritative contract banner and fix Stage 0 pointers, `D-06` concurrency pre-check, OS-aware `date` commands, and prerequisite notes in Examples 1, 2, and 4.

### Alternatives Considered

- **Expand Standalone Operations into full prose subsections (`#128`)** — Rejected. Bloats `modes/sdd-assistant.yaml` and duplicates skill definitions; a 5-row dispatch table stays DRY and scannable.
- **Delete worked examples (`#134`)** — Rejected. Examples materially aid operator orientation when kept synchronized with the authoritative pipeline sections.

### Consequences

- Operators can dispatch standalone tasks and knowledge-capture updates to the exact right owner and rule trigger without guessing.
- Examples 1, 2, and 4 accurately reflect current Stage 0, `D-06`, OS-aware `date`, and prerequisite contracts while staying Pass-5-portable.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T43-01)
- [x] `modes/sdd-assistant.yaml` Standalone Operations, Knowledge Capture, and Examples 1, 2, 4 updated for `#128`, `#129`, `#134` and pass `ci-validate-personas.sh` + `ci-lint.sh` Pass 5 (T43-05)
- [x] Full CI suite and `#128`, `#129`, `#134` issue lifecycle closure audit verified (T43-09)

---

## DEC-P43-05: Cross-Persona & Cross-Skill Alignment — `D-25` Step 1 Explicit `--phase <NN>` (`#125`) & 21-File `T<NN>-<XX>` Cleanup (`#126`)

- **Date:** 2026-12-29 (Phase 43)
- **Status:** Accepted
- **Scope:** Personas & Skills (`agent_personas/*.md`, `skills/**`) (`#125`, `#126`)
- **Related Docs:** [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-04, T43-06, T43-07, T43-09, [`spec-index.md`](spec-index.md) SPEC-251, SPEC-252, [`risk-register.md`](risk-register.md) RSK-P43-02, RSK-P43-03

### Context

Two cross-cutting changes span both `agent_personas/` and `skills/` in Phase 43:

- `#125`: In addition to `rules/sdd-rules.md`, 4 runtime files need minimal `D-25` Step 1 cross-references clarifying explicit `--phase <NN>` on `chore/`/`docs/` branches — strictly preserving the `^(feature/)?phase[-/]?0*([0-9]+)` regex used by `task-review`/`task-merge` phase-PR completion gates.
- `#126`: Legacy letter-suffix task IDs (`T<N><Letter>-XX`) and matching lowercase branch examples survive across 21 files total (1 rule file, 1 mode, 1 persona `task-verifier.md`, and 18 files across 6 remaining skills, including `evals/*.json`), conflicting with the canonical purely numeric zero-padded `T<NN>-<XX>` grammar.

### Decision

- **`#125` — Minimal 4-file `D-25` Step 1 cross-references:** Add concise explicit `--phase <NN>` notes across the 4 targeted persona/skill files (`T43-04`, `T43-06`) without altering or widening the `task-review`/`task-merge` phase-PR gate regex.
- **`#126` — Full 21-file `T<NN>-<XX>` cleanup:** Replace remaining non-canonical `T<N><Letter>-XX` IDs and corresponding branch examples with zero-padded numeric `T<NN>-<XX>` across `agent_personas/task-verifier.md` (`T43-04`) and the 6 remaining skills (`T43-07`, `19` files alongside `rules/sdd-rules.md` in `T43-02` and `modes/sdd-assistant.yaml` in `T43-03` = `21` total). Validate every touched `evals/*.json` with `python3 -m json.tool` and every touched skill with `scripts/validate-skill.sh`.

### Alternatives Considered

- **Widen `task-review`/`task-merge` regex to accept `chore/`/`docs/` (`#125`)** — Rejected. Risks false-positive phase-PR gate triggers on non-phase branches.
- **Leave legacy `T<N><Letter>-XX` examples in `evals/` or `references/` (`#126`)** — Rejected. Re-introduces inconsistent task-ID formatting into automated grading and author guidance.

### Consequences

- Explicit `--phase <NN>` guidance is consistent across rules, personas, and skills while phase-PR completion gates stay strict and regression-free.
- All 21 targeted files use canonical zero-padded numeric `T<NN>-<XX>` IDs with valid JSON evals and passing skill/persona validation.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T43-01)
- [x] Persona updates for `#125` and `#126` (`task-verifier.md`) applied and pass `ci-validate-personas.sh` (T43-04)
- [x] Skill `D-25` Step 1 `#125` cross-references applied preserving `task-review`/`task-merge` regex and pass `validate-skill.sh` (T43-06)
- [x] 6-skill `T<NN>-<XX>` cleanup (`#126`) applied with valid `evals/*.json` and passing `validate-skill.sh` (T43-07)
- [x] Full CI suite, grep audit, and `#125`/`#126` issue lifecycle closure audit verified (T43-09)

---

## DEC-P43-06: `MINOR` Release `v1.37.0` (`1.36.0` → `1.37.0`)

- **Date:** 2026-12-29 (Phase 43)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.37.0`
- **Related Docs:** [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-08, T43-09, T43-10, T43-11, [`DEC-P42-05`](#dec-p42-05-minor-release-v1360-1350--1360), [`spec-index.md`](spec-index.md) SPEC-253, [`risk-register.md`](risk-register.md) RSK-P43-05

### Context

Phase 43 resolves all 13 open GitHub issues (`#124`–`#136`), tightening `rules/sdd-rules.md` (`C-20` bounded exception, `D-25` Step 1.5 explicit `--phase <NN>`, numeric `T<NN>-<XX>` / `D-03` `T02-01`, Pass-4-safe lookup table, `D-08`/`D-09` vs. `D-01`/`D-02` boundary, and `###` conditional sub-headings), `modes/sdd-assistant.yaml` (Task Execution `--no-pr`/`--base`/`commit-lint`/`run_full_suite: false` fallback, Release Pipeline conditional Gate 5 `C-19` & optional `phase` / ordering, Purpose wording, Standalone Operations 5-row dispatch table, Knowledge Capture owners, Examples 1/2/4 alignment), and cross-persona/cross-skill `#125` + 21-file `#126` alignment.

### Decision

Publish Phase 43 as **`MINOR` release `v1.37.0` (`1.36.0` → `1.37.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Follows the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P42-05`); introduces new orchestration contracts (`--no-pr`/`--base` Inputs with Stage 5 `diff_range`, `scope: "commit-lint"`, Stage 2 `run_full_suite: false` fallback, Release Stage 2 conditional Gate 5 `C-19` + optional `phase`, compact 5-row Standalone Operations dispatch table, and `rules/sdd-rules.md` lookup table/`###` structure) while remaining backward compatible with existing installs and preserving all skill, persona, and rule counts.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.37.0` via `scripts/sync-skill-versions.sh`, verify all 13 issues (`#124`–`#136`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.37.0`, merge the release PR, publish tag `v1.37.0` and GitHub Release, and freeze Phase 43 in place with 7-section `specs/phases/phase-43/notes.md` via `chore/phase-43-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.36.1`)** — Rejected. Adds new orchestration contracts (`--no-pr`/`--base`, `scope: "commit-lint"`, Release Stage 2 conditional Gate 5 `C-19`, optional `phase`, Standalone Operations dispatch table) beyond pure typo/doc patches.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Backward compatible with existing global/workspace installs, all 23 skills, all 17 custom personas, and all 95 rule IDs.

### Consequences

- Version advances cleanly from `1.36.0` to `1.37.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.37.0`.
- Phase 43 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-43/notes.md` landed via `chore/phase-43-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T43-01)
- [x] Relevant `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` synchronized (T43-08)
- [x] Full CI suite (`95` rules, Pass 5 across `227` portable files), `#124`–`#136` closure audit (`13/13` closed citing SHAs), DRY/portability/OS-awareness audit, line-limit & frozen-history audits pass (T43-09)
- [x] Pre-tag gates verified, `RSK-P43-01`–`RSK-P43-05` mitigated, `VERSION` bumped to `1.37.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.37.0` passes (T43-10)
- [x] Release PR merged, tag `v1.37.0` & GitHub release published, Phase 43 frozen in place, and 7-section `notes.md` landed via `chore/phase-43-closeout` (T43-11)

---

## DEC-P44-01: Milestone Ingestion, Umbrella vs. Blocker DAG Direction, Pre-Creation `D-24` Line-Budget Formula & Portable `issue_triage_summary.py` (`#138`, `#147`)

- **Date:** 2026-12-29 (Phase 44)
- **Status:** Accepted
- **Scope:** GitHub Issue Ingestion, Planning & Triage Tooling (`agent_personas/gh-workflows-runner.md`, `skills/gh-cli-workflows/`, `skills/sdd-plan/`, `modes/sdd-assistant.yaml`) (`#138`, `#147`)
- **Related Docs:** [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-02, T44-03, T44-04, T44-07, T44-09, T44-12, [`spec-index.md`](spec-index.md) SPEC-254, SPEC-255, SPEC-256, SPEC-258, [`risk-register.md`](risk-register.md) RSK-P44-03, RSK-P44-04

### Context

Multi-issue phase planning currently lacks first-class milestone filtering, explicit disambiguation between umbrella tasklists and blocking dependencies, a pre-creation `D-24` line-budget projection before writing `plan.md`/`tasks.md`, and a portable offline triage helper:

- `#138`: Callers need `--milestone` filtering (with optional `gh project item-list` `read:project` guidance), unambiguous dependency direction (umbrella `- [ ] #<N>` vs. explicit `Blocked by`/`Depends on`/`Requires #<N>`), and a canonical pre-creation line-budget formula to split oversized issue batches before exceeding `D-24` (`1,000` lines).
- `#147`: Parsing GitHub issue JSON across milestones, label taxonomies, DAG cycles, Issue Form fields, and `D-24` budgets ad hoc in prose is error-prone and non-deterministic. A stdlib-only, read-only Python helper avoids venv/dependency friction across Linux, macOS, and Windows.

### Decision

- **`#138` — Milestone ingestion & precedence:** Add optional `milestone` (string) input and `milestone,updatedAt` fetched `--json` fields to `gh-workflows-runner.md` (preserving its 6-field JSON output and read-only boundary). When both `issue_numbers` and `milestone` are supplied, fetch `issue_numbers` and flag milestone mismatches in `issue_backlog_health`. Keep GitHub Projects v2 (`gh project item-list`) as an optional note (`read:project` scope caveat) without introducing `phase:<NN>` labels.
- **`#138` — Umbrella vs. blocker DAG direction:** Parse umbrella tasklists (`- [ ] #<N>`) as **parent depends on children** (never inverted `Depends on: <parent>`; ignore `- [x] #<N>`), separately from explicit blockers (`Blocked by` / `Depends on` / `Requires #<N>`) which make the issue depend on `#<N>`. Flag missing referenced issues and halt on dependency cycles (exit `2`).
- **`#138` — Canonical pre-creation `D-24` line-budget formula:** Record the single canonical estimate in `sdd-plan/references/schema-and-validation.md` (`plan.md`: `110 + 6*N_deliverables`, `tasks.md`: `90 + 30*N_tasks`) with thresholds `<= 850` PASS, `851–1000` WARN, and `> 1000` SPLIT (halt and propose phase split before authoring).
- **`#147` — Stdlib-only `issue_triage_summary.py`:** Add `skills/gh-cli-workflows/scripts/issue_triage_summary.py` using Python stdlib only (`argparse`, `json`, `re`, `subprocess`, `sys`; executable mode per `S-16`; exit codes `0` OK, `1` CLI/config error, `2` cycle/validation error per `S-19`). Support offline `--input -|<file.json>` and read-only `gh issue list` flags plus `--format markdown|json`, paired `python3` / `py -3` usage, offline fixture unit tests in `test_gh_scripts.sh`, and `python3 -m py_compile` in `scripts/ci-test.sh`.

### Alternatives Considered

- **Track phase scope using `phase:<NN>` GitHub labels** — Rejected. Duplicates GitHub Milestones and causes unbounded label proliferation.
- **Require third-party Python packages (`PyYAML`, `click`) for `issue_triage_summary.py`** — Rejected. Breaks zero-setup portability across global/workspace installs on Linux, macOS, and Windows.

### Consequences

- Multi-issue milestone intake becomes deterministic, cycle-safe, and bounded below `D-24` before files are generated.
- `gh-workflows-runner.md` keeps its exact 6-field JSON output and strict read-only boundary.
- `issue_triage_summary.py` runs identically on Linux/macOS (`python3`) and Windows (`py -3`) with zero external dependencies and offline unit-test coverage.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T44-01)
- [x] `gh-workflows-runner.md` updated for `milestone`, `updatedAt`, precedence & label summarization passing `ci-validate-personas.sh` (T44-02)
- [x] `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, `test_gh_scripts.sh` fixtures & `ci-test.sh` `py_compile` pass (T44-03)
- [x] `skills/gh-cli-workflows/` unified recipes/templates/SKILL.md updated and `validate-skill.sh` passes (T44-04)
- [x] `sdd-plan` canonical pre-creation `D-24` formula recorded and `validate-skill.sh` passes (T44-07)
- [x] `modes/sdd-assistant.yaml` milestone ingestion wiring passes `ci-validate-personas.sh` & `ci-lint.sh` Pass 5 (T44-09)
- [x] Full CI suite and `#138`/`#147` issue lifecycle closure audit verified (T44-12)

---

## DEC-P44-02: Safe Issue Form Extraction, 6-Column `VR-VAL-05` Traceability & `status:*`/`type:*` Label Taxonomy (`#139`, `#140`)

- **Date:** 2026-12-29 (Phase 44)
- **Status:** Accepted
- **Scope:** Issue Form Extraction, Validation Traceability & Label Taxonomy (`agent_personas/gh-workflows-runner.md`, `skills/gh-cli-workflows/`, `skills/sdd-plan/`, `skills/sdd-tasks/`, `skills/sdd-validation/`, `modes/sdd-assistant.yaml`) (`#139`, `#140`)
- **Related Docs:** [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-02, T44-04, T44-07, T44-09, T44-12, [`spec-index.md`](spec-index.md) SPEC-254, SPEC-256, SPEC-258, [`risk-register.md`](risk-register.md) RSK-P44-01, RSK-P44-02

### Context

Structured GitHub Issue Forms and lifecycle labels need consistent, safe handling across both installed target repos and this skills repository:

- `#139`: GitHub Issue Forms place reproduction steps, expected behavior, and acceptance criteria under `##`/`###` headings alongside `- [ ]` checklists that can look like `#138` sub-issues or contain unsafe shell commands/local paths. Traceability into `sdd-validation` must preserve the existing 6-column `VR-VAL-05` table without leaking hardcoded source-repo URLs (Pass 5).
- `#140`: Repositories differ in whether they use namespaced (`status:*`/`type:*`) or legacy flat (`in-progress`, `bug`, `enhancement`, `critical`) labels. Label mutations must never occur inside headless read-only subagents.

### Decision

- **`#139` — Safe Issue Form extraction & sanitization:** Match `##`/`###` `Steps to Reproduce`, `Expected Behavior`, and `Acceptance Criteria` sections plus non-sub-issue `- [ ] <criterion>` checklists (strictly disambiguated from `#138` `- [ ] #<N>` sub-issue references). Sanitize untrusted snippets: flag destructive/unsafe patterns (`rm -rf`, `curl | sh`, `sudo`, `/home/`, `/Users/`, `C:\Users\`) as `unsafe_manual_review` and render prose/unsafe criteria with `# Manual:` fallback inside `**Validation:**` blocks.
- **`#139` — 6-column `VR-VAL-05` preservation:** Preserve the exact 6-column `VR-VAL-05` table layout in `sdd-validation`, placing Pass-5-portable `#<N>` issue references (or dynamic repo-derived URLs, never hardcoded source-repo URLs) inside `Description`.
- **`#140` — `status:*`/`type:*` taxonomy with legacy fallback & parent-only mutations:** Standardize on `status:{backlog,planned,in-progress,in-review,blocked}` and `type:{bug,feature,enhancement,refactor,spec,qa}` (no `phase:<NN>` labels; use milestones). Provide idempotent `gh label create --force` bootstrapping in `gh-cli-workflows/references/issues.md` and transparent fallback detection for legacy flat labels (`in-progress`, `bug`, `enhancement`, `critical`) in both `gh-workflows-runner.md` and `issue_triage_summary.py`. Keep **all** remote label/assignee mutations strictly in the parent orchestrator behind `ask_followup_question` (`C-03`).

### Alternatives Considered

- **Add a 7th `Issue` column to `VR-VAL-05` (`#139`)** — Rejected. Breaks existing `VR-VAL-05` schema expectations and validator tooling across consumer repositories.
- **Allow `gh-workflows-runner` to apply `status:*` labels directly (`#140`)** — Rejected. Violates least-privilege read-only headless persona boundaries (`C-03`, `C-20`).

### Consequences

- Issue Form acceptance criteria flow safely from GitHub into `**Validation:**` blocks and `VR-VAL-05` without shell-injection risk, PII/path leaks, or schema churn.
- Consumer repositories work smoothly with either `status:*`/`type:*` or legacy flat labels with zero split-brain mutations.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T44-01)
- [x] `gh-workflows-runner.md` summarizes both `status:*`/`type:*` and legacy flat labels read-only (T44-02)
- [x] `skills/gh-cli-workflows/references/issues.md` & `templates/issue-remediation-plan.md` document canonical extraction, sanitization & taxonomy (T44-04)
- [x] `sdd-plan`, `sdd-tasks` & `sdd-validation` preserve 6-column `VR-VAL-05` with Pass-5-portable `#<N>` refs (T44-07)
- [x] `modes/sdd-assistant.yaml` enforces parent-only label transitions (T44-09)
- [x] Full CI suite (incl. Pass 5) and `#139`/`#140` issue lifecycle closure audit verified (T44-12)

---

## DEC-P44-03: Harmonized `## Related Issues` PR Closing Keywords, Read-Only `task-review` Audit & Post-Merge `task-merge` Reconciliation (`#141`, `#148`, `#152`)

- **Date:** 2026-12-29 (Phase 44)
- **Status:** Accepted
- **Scope:** PR Traceability, Pre-Merge Review & Post-Merge Reconciliation (`agent_personas/task-reviewer.md`, `skills/gh-cli-workflows/templates/pr-body.md`, `skills/git-workflows/`, `skills/task-review/`, `skills/task-merge/`) (`#141`, `#148`, `#152`)
- **Related Docs:** [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-02, T44-04, T44-05, T44-06, T44-12, [`spec-index.md`](spec-index.md) SPEC-254, SPEC-256, SPEC-257, [`risk-register.md`](risk-register.md) RSK-P44-02, RSK-P44-03

### Context

End-to-end PR ↔ issue traceability breaks down at three points today:

- `#141`: PR templates across `gh-cli-workflows` and `git-workflows` diverge in closing-keyword placement and omit multi-task partial-PR safety (`Refs #<N>`), `--base` default-branch auto-close caveats, deterministic `C-04` task-to-issue lookup, and paired Bash/PowerShell `--body-file` PR creation.
- `#152`: Pre-merge `task-review` / `task-reviewer` does not inspect PR `body` closing keywords, risking premature GitHub auto-closure of multi-task issues on partial PRs.
- `#148`: Post-merge `task-merge` leaves active `in-progress`/`status:in-progress` or `status:in-review` labels behind on auto-closed issues and lacks a confirmation-gated manual close fallback when merging into a non-default `--base` branch.

### Decision

- **`#141` — Harmonized `## Related Issues` across all 3 PR templates:** Align `gh-cli-workflows/templates/pr-body.md`, `git-workflows/templates/pr-body.md`, and `git-workflows/templates/pr-description.md` with a dedicated `## Related Issues` section listing one keyword per line (`Fixes #<N>` / `Closes #<N>` when the PR completes the issue; `Refs #<N>` mandatory for partial multi-task PRs). Document the GitHub default-branch auto-close caveat (`--base`), deterministic `C-04` task-to-issue lookup, and paired Bash/PowerShell `--body-file` PR creation.
- **`#152` — Read-only `task-review` / `task-reviewer` Dimension 1 audit:** Extend `task-review` and `task-reviewer.md` Dimension 1 (read-only, zero new JSON keys, offline/no-`specs/` safe) to check PR `body` closing keywords: verdict `❌ BLOCKED` on premature `Closes`/`Fixes` for incomplete multi-task issues; `⚠️` warning on syntax mistakes, `D-03` mismatch, or non-default `--base` caveat.
- **`#148` — Confirmation-gated post-merge `task-merge` reconciliation:** Add a confirmation-gated post-merge step in `task-merge` (paired Bash + PowerShell) to strip lingering active status labels (`in-progress`, `status:in-progress`, `status:in-review`) on closed issues and offer manual close fallback for issues targeting non-default `--base` branches — never closing issues linked only with `Refs #<N>`.

### Alternatives Considered

- **Auto-close `Refs #<N>` issues after merge in `task-merge` (`#148`)** — Rejected. Prematurely closes multi-task issues before dependent tasks land.
- **Add new JSON fields to `task-reviewer.md` (`#152`)** — Rejected. Unnecessary schema churn; Dimension 1 already carries blocking and warning findings cleanly.

### Consequences

- All 3 PR templates share one identical, unambiguous `## Related Issues` contract with cross-platform `--body-file` invocation.
- Premature issue closures are caught before merge (`task-review`), and post-merge label hygiene/non-default `--base` reconciliation happen safely behind confirmation (`task-merge`).

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T44-01)
- [x] `task-reviewer.md` updated with Dimension 1 read-only closing-keyword note preserving JSON schema (T44-02)
- [x] `gh-cli-workflows/templates/pr-body.md` updated with `## Related Issues` (T44-04)
- [x] `git-workflows/` PR templates, `references/pull-requests.md`, and `SKILL.md` harmonized with `--body-file` parity (T44-05)
- [x] `task-review/` audit (`#152`) and `task-merge/` post-merge reconciliation (`#148`) pass `validate-skill.sh` (T44-06)
- [x] Full CI suite and `#141`/`#148`/`#152` issue lifecycle closure audit verified (T44-12)

---

## DEC-P44-04: Active-Phase Incremental `Insert-Task` & `specs/requirements.md` + `DEC-P<NN>-<XX>` Governance Sync (`#142`, `#143`)

- **Date:** 2026-12-29 (Phase 44)
- **Status:** Accepted
- **Scope:** Active-Phase Planning, Validation Gates & Governance Sync (`agent_personas/sdd-phase-planner.md`, `skills/gh-cli-workflows/`, `skills/sdd-tasks/`, `skills/sdd-validation/`, `skills/sdd-governance/`, `skills/sdd-plan/`, `modes/sdd-assistant.yaml`) (`#142`, `#143`)
- **Related Docs:** [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-02, T44-04, T44-07, T44-09, T44-12, [`spec-index.md`](spec-index.md) SPEC-254, SPEC-256, SPEC-258, [`risk-register.md`](risk-register.md) RSK-P44-01, RSK-P44-03, RSK-P44-04

### Context

Mid-phase intake of new GitHub issues must integrate cleanly with active-phase documents without mutating completed task history or breaking governance conventions:

- `#142`: Inserting an issue into an active phase currently risks renumbering `[x]` tasks, colliding with Release validation gates, or violating `D-24` (`<= 1,000` lines) / `D-06` concurrent-phase deferral rules.
- `#143`: Issues that alter scope or lock architectural choices need an explicit pre-check against `specs/requirements.md` and an opt-in governance decision record using the repository's canonical `DEC-P<NN>-<XX>` / `DEC-<NNN>` numbering (never `ADR-NNN`), keeping runtime assets Pass-5-safe.

### Decision

- **`#142` — Atomic 3-file active-phase `Insert-Task`:** Orchestrate single-issue active-phase intake via `sdd-phase-planner` (`operation: "update"`): `sdd-plan` Update → `sdd-tasks` Workflow 2b `Insert-Task` → `sdd-validation` Update, followed by `sdd-spec-validator` and parent-only label transition. Freeze the existing `[x]` task prefix order, run leveled-BFS only over the pending subgraph, assign `T<NN>-<max+1>`, and append `V<NN>-<max+1>` as a **Pre-tag** gate without renumbering Release gates. Enforce `D-24 <= 1,000` lines and `D-06` concurrent-phase deferral; keep zero mutating git/`gh` commands inside `sdd-phase-planner`.
- **`#143` — `specs/requirements.md` pre-check & `DEC-P<NN>-<XX>` sync:** Add Mode 2 scope-change pre-checking against `specs/requirements.md` and opt-in `DEC-P<NN>-<XX>` / `DEC-<NNN>` creation (via `sdd-spec-author` with `C-05` caller-supplied `date` and `D-06` deferral; skipped cleanly in no-`specs/` repos). Use Pass-5-safe placeholder tokens (`DEC-P<NN>-<XX>` / `DEC-<NNN>`) across all runtime assets outside `skills/sdd-governance/SKILL.md`; never introduce `ADR-NNN` IDs.

### Alternatives Considered

- **Re-sort the full task list including `[x]` tasks (`#142`)** — Rejected. Destroys historical audit order and invalidates existing `**Task record:**` references.
- **Adopt `ADR-NNN` IDs for issue-driven decisions (`#143`)** — Rejected. Fragments decision history away from the canonical `DEC-P<NN>-<XX>` / `DEC-<NNN>` scheme in `specs/decisions.md`.

### Consequences

- Active phases absorb newly triaged issues safely without disrupting completed work, Release gates, `D-24`, or `D-06`.
- Architectural decisions triggered by issues land in `specs/decisions.md` using one consistent ID scheme while passing `ci-lint.sh` Pass 5.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T44-01)
- [x] `sdd-phase-planner.md` updated for `Insert-Task` active-phase intake passing `ci-validate-personas.sh` (T44-02)
- [x] `gh-cli-workflows/references/issues.md` & `templates/issue-remediation-plan.md` include `Insert-Task`, `**Requirements Impact:**`, and `**Governance Decision ID:**` (`DEC-P<NN>-<XX>`) (T44-04)
- [x] `sdd-tasks`, `sdd-validation`, `sdd-governance`, and `sdd-plan` updated and pass `validate-skill.sh` (T44-07)
- [x] `modes/sdd-assistant.yaml` wires active-phase `Insert-Task` and `sdd-spec-author` `C-05`/`D-06` hand-offs (T44-09)
- [x] Full CI suite (incl. Pass 5) and `#142`/`#143` issue lifecycle closure audit verified (T44-12)

---

## DEC-P44-05: Opt-In `--with-issues` Drift Audit, Closeout/Release Alignment, Reverse Carryover Promotion, `whenToUse` Triggers & Eval/CI Guardrails (`#146`, `#149`–`#151`)

- **Date:** 2026-12-29 (Phase 44)
- **Status:** Accepted
- **Scope:** Status, Closeout, Release Prep, Mode Triggers & Automated Evals (`skills/sdd-status/`, `skills/sdd-rotate-phase/`, `skills/release-prepare/`, `skills/gh-cli-workflows/`, `skills/task-review/`, `modes/sdd-assistant.yaml`, `skills/*/evals/evals.json`, `scripts/ci-test.sh`) (`#146`, `#149`–`#151`)
- **Related Docs:** [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-04, T44-06, T44-08, T44-09, T44-10, T44-12, [`spec-index.md`](spec-index.md) SPEC-256, SPEC-257, SPEC-258, SPEC-259, [`risk-register.md`](risk-register.md) RSK-P44-01, RSK-P44-04

### Context

Four final workflow gaps remain across observability, closeout, mode discoverability, and eval regression testing:

- `#150`: Default `/sdd-status` must stay 100% local/offline, yet operators also need an opt-in way to detect drift between local SDD state and GitHub issue/label state.
- `#151`: `release-prepare` Step 2 needs alignment with `D-25` phase paths (plus optional closed-issue enrichment), and `sdd-rotate-phase` needs an offline-safe issue/milestone closeout audit.
- `#149`: Carryovers in `notes.md`, split-phase deferrals, and accepted `⚠️` review warnings lack a confirmation-gated path back into GitHub Issues (with dedup and `--body-file` parity).
- `#140` / `#146`: `modes/sdd-assistant.yaml` `whenToUse` should discover issue-create/label/assign prompts, and `skills/*/evals/*.json` suites lack both `#138`–`#143` scenarios and automated JSON/schema checks in `scripts/ci-test.sh`.

### Decision

- **`#150` — Opt-in `--with-issues` parallel drift audit:** Keep default `/sdd-status` and `sdd-spec-validator` 100% local/offline. When `--with-issues` is explicitly passed, pair `sdd-spec-validator` + `gh-workflows-runner` in parallel (`T-07`) to report 3 drift classes (closed-in-SDD/open-on-GitHub, active-label mismatch, missing issue linkage).
- **`#151` — `release-prepare` `D-25` alignment & `sdd-rotate-phase` closeout audit:** Align `release-prepare` Step 2 with `D-25` phase paths (optional closed-issue enrichment without breaking offline runs), and add a parent-side / `gh-workflows-runner` issue & milestone closeout audit to `sdd-rotate-phase` (`rotation-checklist.md` + `templates/phase-notes.md`) keeping snapshot creation offline-safe.
- **`#149` — Confirmation-gated reverse carryover promotion:** Add a canonical, confirmation-gated SDD-to-GitHub promotion recipe in `gh-cli-workflows/references/issues.md` (open-issue deduplication, `issue-{feature,bug}.md` reuse, `#140` label fallback, paired Bash/PowerShell `--body-file`) referenced from `sdd-rotate-phase`, `task-review`, and `modes/sdd-assistant.yaml`.
- **`#140` — `whenToUse` issue triggers:** Add `"create a GitHub issue"` / `"label and assign issue"` triggers in `modes/sdd-assistant.yaml` `whenToUse`.
- **`#146` — 5-skill eval scenarios & `ci-test.sh` JSON/schema check:** Add PII-free (`D-18`), Pass-5-portable eval scenarios covering `#138`–`#143` across `skills/{gh-cli-workflows,git-workflows,sdd-plan,sdd-tasks,sdd-governance}/evals/evals.json`, and extend `scripts/ci-test.sh` to validate all `skills/*/evals/*.json` files automatically.

### Alternatives Considered

- **Add `gh` network calls directly inside `sdd-spec-validator` (`#150`)** — Rejected. Breaks least-privilege offline validator guarantees and `T-07` separation of concerns.
- **Keep eval JSON validation manual (`#146`)** — Rejected. Silent syntax/schema regressions in `evals/*.json` were already a recurring risk in earlier phases.

### Consequences

- Default `/sdd-status` and `sdd-spec-validator` remain strictly offline, while opt-in `--with-issues` delivers full SDD ↔ GitHub drift visibility.
- Release prep, phase closeout, carryover promotion, mode triggering, and automated eval validation close the loop cleanly across the full repository.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T44-01)
- [x] `gh-cli-workflows/references/issues.md` documents reverse promotion (`#149`*) (T44-04)
- [x] `task-review/SKILL.md` references reverse promotion for accepted `⚠️` warnings (`#149`*) (T44-06)
- [x] `sdd-status` (`--with-issues`), `sdd-rotate-phase` (closeout audit + carryover), and `release-prepare` (`D-25` Step 2) pass `validate-skill.sh` (T44-08)
- [x] `modes/sdd-assistant.yaml` wires `#149`–`#151` and `whenToUse` issue triggers passing `ci-validate-personas.sh` & `ci-lint.sh` Pass 5 (T44-09)
- [x] All 5 `evals/evals.json` suites updated and `scripts/ci-test.sh` validates `skills/*/evals/*.json` (`#146`) (T44-10)
- [x] Full CI suite and `#146`/`#149`–`#151` issue lifecycle closure audit verified (T44-12)

---

## DEC-P44-06: `MINOR` Release `v1.38.0` (`1.37.0` → `1.38.0`)

- **Date:** 2026-12-29 (Phase 44)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.38.0`
- **Related Docs:** [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-11, T44-12, T44-13, T44-14, [`DEC-P43-06`](#dec-p43-06-minor-release-v1370-1360--1370), [`spec-index.md`](spec-index.md) SPEC-260, [`risk-register.md`](risk-register.md) RSK-P44-05

### Context

Phase 44 delivers all **13 open GitHub enhancement issues** (`#138`–`#143`, `#146`–`#152`), adding end-to-end GitHub ↔ SDD lifecycle orchestration, a stdlib-only portable Python triage CLI (`issue_triage_summary.py`), harmonized `## Related Issues` PR closing keywords with pre-merge review & post-merge reconciliation, active-phase `Insert-Task` & `DEC-P<NN>-<XX>` sync, opt-in `--with-issues` drift auditing, closeout/release alignment, reverse carryover promotion, `whenToUse` issue triggers, and 5-skill evals with automated `ci-test.sh` JSON/schema validation.

### Decision

Publish Phase 44 as **`MINOR` release `v1.38.0` (`1.37.0` → `1.38.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Continues the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P43-06`); adds backward-compatible user-facing capabilities (`issue_triage_summary.py`, `--milestone` & `status:*`/`type:*` taxonomy with legacy fallback, `## Related Issues` PR template contract, `Insert-Task`, opt-in `--with-issues`, reverse promotion, and automated eval JSON validation) while keeping all existing skill, persona, mode, and rule counts unchanged.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.38.0` via `scripts/sync-skill-versions.sh`, verify all 13 issues (`#138`–`#143`, `#146`–`#152`) are closed citing resolving commit SHAs with `0` lingering active status/`in-progress` labels, validate `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.38.0`, merge the release PR, publish tag `v1.38.0` and GitHub Release, and freeze Phase 44 in place with 7-section `specs/phases/phase-44/notes.md` via `chore/phase-44-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.37.1`)** — Rejected. Ships a new stdlib Python CLI (`issue_triage_summary.py`), new workflow flags (`--milestone`, `--with-issues`, `Insert-Task`), and new CI eval checks beyond patch-level fixes.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Fully backward compatible with existing installs, legacy flat labels, offline `/sdd-status`, and all 23 skills / 17 custom personas / 95 rules.

### Consequences

- Version advances cleanly from `1.37.0` to `1.38.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.38.0`.
- Phase 44 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-44/notes.md` landed via `chore/phase-44-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T44-01)
- [x] All required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized (T44-11)
- [x] Full CI suite (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `13/13` issue closure audit (`#138`–`#143`, `#146`–`#152`), DRY/portability/OS-awareness, line-limit & frozen-history audits pass (T44-12)
- [x] Pre-tag gates `V44-01`–`V44-12` recorded `✅ PASS`, `RSK-P44-01`–`RSK-P44-05` mitigated, `VERSION` bumped to `1.38.0`, 23 skills synced, `README.md`, `CHANGELOG.md`, and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.38.0` passes (T44-13)
- [x] Release PR merged, tag `v1.38.0` & GitHub release published, `V44-13`–`V44-15` closed, Phase 44 frozen in place, and 7-section `notes.md` landed via `chore/phase-44-closeout` (T44-14)

---

## DEC-P45-01: Action-Named Confirmation Gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) & `D-21` Constitution `v1.27` Approval (`#162`)

- **Date:** 2026-12-31 (Phase 45)
- **Status:** Accepted
- **Scope:** Confirmation-Gate Naming, Policy & CI Guard (`specs/constitution.md` §2.6 & §7.7, `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md`, `skills/{git-workflows,task-merge,release-publish,sdd-status}/`, `scripts/ci-lint.sh`, living docs) (`#162`)
- **Related Docs:** [`phases/phase-45/plan.md`](phases/phase-45/plan.md), [`phases/phase-45/tasks.md`](phases/phase-45/tasks.md) T45-01, T45-02, T45-03, T45-04, T45-05, T45-06, T45-07, T45-08, [`constitution.md`](constitution.md) §2.6, §7.7, [`spec-index.md`](spec-index.md) SPEC-261, [`risk-register.md`](risk-register.md) RSK-P45-01, RSK-P45-02

### Context

Numbered confirmation gates (`Gate 1`–`Gate 5`) do not follow chronological execution order (`Gate 5` fires before `Gate 2`, `Gate 3`, and `Gate 4`), creating cognitive friction in prompts, workflow descriptions, and handoff payloads. Replacing the numbered labels with self-describing, action-named gate identifiers removes ordering confusion while leaving underlying rule IDs (`C-15`–`C-19`) and historical records completely intact. Because `specs/constitution.md` §2.6 and §7.7 are normative policy sections, `D-21` requires explicit maintainer approval recorded in `specs/decisions.md`.

### Decision

Adopt **action-named confirmation gates** across all active policy, rules, runtime assets, scripts, and living documentation (`#162`), while strictly preserving rule IDs `C-15`–`C-19`, the `C-03` confirmation verb, and all append-only/frozen historical files:

| Legacy Numbered Name | Canonical Named Gate | Rule ID | Action Guarded |
|---|---|---|---|
| `Gate 1` | `GATE-COMMIT` | `C-15` | Stage and commit changes |
| `Gate 5` | `GATE-PUSH` | `C-19` | Push branch (incl. `--force-with-lease` on personal task/phase branches per `C-02`) |
| `Gate 2` | `GATE-PR` | `C-16` | Create or update pull request |
| `Gate 3` | `GATE-MERGE` | `C-17` | Merge pull request into `<base-branch>` |
| `Gate 4` | `GATE-RELEASE` | `C-18` | Tag and publish release |

- **Preserve `C-15`–`C-19` rule IDs & `C-03` verb:** Only the human-readable gate label changes; rule numbering (`C-15`–`C-19`), confirmation semantics, and `C-03` phrasing remain unchanged.
- **Explicit `D-21` maintainer approval (`2026-12-31`):** Maintainer approves amending `specs/constitution.md` §2.6 and §7.7 to `v1.27` to adopt the five named confirmation gates (recorded in §9.2 Version History).
- **Permanent CI regression guard:** Add a `\bgates?\s*[1-5]\b` (case-insensitive) guard to `scripts/ci-lint.sh` Pass 5 covering active installed runtime assets so numbered gate labels cannot creep back in.
- **Append-only & frozen history untouched:** Do **not** rewrite `specs/phases/phase-01/`–`phase-44/`, historical `CHANGELOG.md` entries, or prior `specs/decisions.md` ADRs. Provide the old-to-new mapping table once in `CHANGELOG.md` (`v1.39.0`) and `DEC-P45-01` — never embed legacy `Gate 1`–`5` mapping tables inside installed runtime assets (keeping Pass 5 clean).

### Alternatives Considered

- **Renumber `Gate 1`–`Gate 5` sequentially to match execution order** — Rejected. Leaves ambiguous numeric names and silently collides with every historical citation of `Gate 2`–`Gate 5`.
- **Keep both numbered and named labels side-by-side in runtime prompts** — Rejected. Bloats `modes/sdd-assistant.yaml`, `SKILL.md` files (`S-23`), and `phase-45/` docs (`D-24`) while prolonging ambiguity.
- **Rewrite historical ADRs, frozen phases, and past `CHANGELOG.md` entries** — Rejected. Violates `specs/constitution.md` §2.6 immutability guarantees.

### Consequences

- Every active confirmation prompt immediately communicates the exact mutating action (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`).
- All rule citations (`C-15`–`C-19`, `C-02`, `C-03`, `C-14`, `D-15`) remain 100% backward compatible.
- `scripts/ci-lint.sh` Pass 5 mechanically prevents regression back to numbered gate labels in installed runtime assets.

### Verification & Exit Gates

- [x] Decision and `D-21` maintainer approval recorded in `specs/decisions.md` (T45-01)
- [x] `specs/constitution.md` amended to `v1.27` (§2.6, §7.7, §9.2) and `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, `D-15`) updated passing Pass 4 (`95` rules) (T45-02)
- [x] `modes/sdd-assistant.yaml` updated to named gates passing `ci-validate-personas.sh` & `ci-lint.sh` Pass 5 (T45-03)
- [x] `agent_personas/git-workflows-runner.md` updated to named gates passing `ci-validate-personas.sh` (T45-04)
- [x] `skills/{git-workflows,task-merge,release-publish,sdd-status}/` updated to named gates passing `validate-skill.sh` & `S-23` `<= 500` lines (T45-05)
- [x] Permanent `\bgates?\s*[1-5]\b` guard added in `scripts/ci-lint.sh` Pass 5 and verified (T45-06)
- [ ] Living governance docs (`docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md`, `specs/`) synchronized (T45-07)
- [ ] Full CI suite, zero stale active `gates? [1-5]` grep, `#162` closure, and frozen-history audits pass (T45-08)

---

## DEC-P45-02: Literal YAML Block Scalars (`|-`) in `modes/sdd-assistant.yaml` & Installer Multi-Line Round-Trip Tests (`#159`, `#160`)

- **Date:** 2026-12-31 (Phase 45)
- **Status:** Accepted
- **Scope:** Mode YAML Serialization & Installer Testing (`modes/sdd-assistant.yaml`, `scripts/tests/test_install_uninstall.sh`) (`#159`, `#160`)
- **Related Docs:** [`phases/phase-45/plan.md`](phases/phase-45/plan.md), [`phases/phase-45/tasks.md`](phases/phase-45/tasks.md) T45-01, T45-03, T45-06, T45-08, [`spec-index.md`](spec-index.md) SPEC-262, [`risk-register.md`](risk-register.md) RSK-P45-03

### Context

`modes/sdd-assistant.yaml` currently uses folded block scalars (`>-`) for `whenToUse` (`#159`) and `customInstructions` (`#160`). Under YAML folded-scalar rules, single newlines between consecutive lines collapse into spaces — silently flattening Markdown lists, headings, code fences, and structured paragraphs into malformed single-line text when parsed by Bob or serialized by the installers.

### Decision

- **Switch `whenToUse` and `customInstructions` to literal block scalars (`|-`):** Change both `whenToUse: >-` (`#159`) and `customInstructions: >-` (`#160`) in `modes/sdd-assistant.yaml` to `|-`, preserving exact Markdown newlines and indentation while keeping a clean stripped trailing newline.
- **Keep `description: >-` folded:** Leave the short summary `description:` field as a folded block scalar (`>-`) because it represents a single prose paragraph rather than structured Markdown.
- **Add installer YAML round-trip multi-line assertions:** Extend `scripts/tests/test_install_uninstall.sh` with assertions verifying that installing (and re-installing/updating) `modes/sdd-assistant.yaml` preserves multi-line literal newlines in both `whenToUse` and `customInstructions` without collapsing them into spaces.

### Alternatives Considered

- **Keep `>-` and insert blank lines between every Markdown line** — Rejected. Inflates `modes/sdd-assistant.yaml` dramatically, breaks fenced code blocks and tight Markdown lists, and remains fragile against future edits.
- **Convert `description:` to `|-` as well** — Rejected. Introduces unintended hard line breaks into a short UI summary field that should wrap naturally.

### Consequences

- Markdown headings, bullet lists, tables, code blocks, and numbered steps in `whenToUse` and `customInstructions` parse verbatim without folded-scalar corruption.
- Installer regressions that collapse or mangle multi-line YAML fields are caught automatically by `scripts/tests/test_install_uninstall.sh` in CI.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T45-01)
- [x] `modes/sdd-assistant.yaml` switches `whenToUse` and `customInstructions` to `|-` (keeping `description: >-`) with zero unintended line-wrap breakage (T45-03)
- [x] `scripts/tests/test_install_uninstall.sh` adds and passes multi-line YAML round-trip assertions for `whenToUse` and `customInstructions` (T45-06)
- [ ] Full CI suite and `#159`/`#160` closure audits pass (T45-08)

---

## DEC-P45-03: Option A for `sdd-snapshot-agent` Step 1.5 Branch Inference & Mode A JSON Halt Contract (`#158`)

- **Date:** 2026-12-31 (Phase 45)
- **Status:** Accepted
- **Scope:** Phase Rotation Persona, Mode Input Derivation & Skill Sync (`agent_personas/sdd-snapshot-agent.md`, `modes/sdd-assistant.yaml`, `skills/sdd-rotate-phase/SKILL.md`) (`#158`)
- **Related Docs:** [`phases/phase-45/plan.md`](phases/phase-45/plan.md), [`phases/phase-45/tasks.md`](phases/phase-45/tasks.md) T45-01, T45-03, T45-04, T45-05, T45-08, [`spec-index.md`](spec-index.md) SPEC-263, [`risk-register.md`](risk-register.md) RSK-P45-04

### Context

`agent_personas/sdd-snapshot-agent.md` omits `execute` under least-privilege scoping (`[read, edit, skill]`), yet its Step 1.5 branch-name phase inference references inferring the phase from the current git branch — something the persona cannot run itself without shell access. In addition, `post-merge` and `chore/phase-<NN>-closeout` branches cannot be inferred via `^(feature/)?phase[-/]?0*([0-9]+)` (`D-25`) and require an explicit `phase: "<NN>"` input.

### Decision

Adopt **Option A** — preserve strict least-privilege scoping on `sdd-snapshot-agent` and shift branch detection to the caller (`#158`):

- **Keep least-privilege `[read, edit, skill]` (no `execute`):** Do **not** grant `execute` to `agent_personas/sdd-snapshot-agent.md`.
- **Caller-supplied `branch` derivation for `phase/*` branches:** Update `Runner Input Derivation` in `modes/sdd-assistant.yaml` to run cross-platform `git branch --show-current` and pass `branch` into `sdd-snapshot-agent` on `phase/*` (or `feature/phase-*`) branches.
- **Mandatory explicit `phase: "<NN>"` for `post-merge` / `chore/phase-<NN>-closeout`:** Enforce `D-25` explicitly — callers must supply `phase: "<NN>"` on `post-merge` runs or `chore/phase-<NN>-closeout` branches rather than attempting branch-name inference.
- **Deterministic Mode A JSON halt contract:** When neither valid `phase` nor inferable `branch` is supplied (or `branch` does not match `^(feature/)?phase[-/]?0*([0-9]+)`), `sdd-snapshot-agent` halts cleanly without writing any files and returns a deterministic Mode A JSON error/halt payload.
- **Sync `skills/sdd-rotate-phase/SKILL.md`:** Align `skills/sdd-rotate-phase/SKILL.md` headless caller inputs with `branch` (for `phase/*`) and explicit `phase: "<NN>"` (for `post-merge` / `chore/phase-<NN>-closeout`).

### Alternatives Considered

- **Option B — Grant `execute` to `sdd-snapshot-agent.md` with an allow-list** — Rejected. Unnecessarily expands tool privilege on a file-writing snapshot persona when the parent orchestrator already has shell access and supplies `date` under the same caller-derivation pattern (`C-05`).
- **Widen the Step 1.5 regex to match `chore/phase-<NN>-closeout`** — Rejected. Violates `D-25` and risks accidentally triggering phase-PR completion gates in `task-review`/`task-merge` (`DEC-P43-02` / `RSK-P43-02`).

### Consequences

- `sdd-snapshot-agent.md` retains minimal `[read, edit, skill]` permissions with zero shell surface.
- Branch inference works deterministically across Linux, macOS, and Windows via caller-supplied `branch`, while `post-merge` / `chore/phase-<NN>-closeout` remain explicitly guarded by `phase: "<NN>"`.
- Missing or ambiguous inputs fail fast via a predictable Mode A JSON halt instead of silent mis-targeting.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T45-01)
- [x] `modes/sdd-assistant.yaml` adds cross-platform `branch` (`git branch --show-current`) to `Runner Input Derivation` for `phase/*` and mandates explicit `phase: "<NN>"` for `post-merge` / `chore/phase-<NN>-closeout` (T45-03)
- [x] `agent_personas/sdd-snapshot-agent.md` keeps `[read, edit, skill]` (no `execute`) and implements Option A Step 1.5 + Mode A JSON halt contract passing `ci-validate-personas.sh` (T45-04)
- [x] `skills/sdd-rotate-phase/SKILL.md` synced with headless caller inputs passing `validate-skill.sh` (T45-05)
- [ ] Full CI suite and `#158` closure audits pass (T45-08)

---

## DEC-P45-04: `sdd-plan` Multi-Persona Delegation Tag (`#157`) & Code Review STEP 3 JSON Field Parity (`#161`)

- **Date:** 2026-12-31 (Phase 45)
- **Status:** Accepted
- **Scope:** Mode Skill Taxonomy & Code Review Field Parity (`modes/sdd-assistant.yaml`) (`#157`, `#161`)
- **Related Docs:** [`phases/phase-45/plan.md`](phases/phase-45/plan.md), [`phases/phase-45/tasks.md`](phases/phase-45/tasks.md) T45-01, T45-03, T45-08, [`spec-index.md`](spec-index.md) SPEC-264, SPEC-265

### Context

Two targeted inaccuracies exist in `modes/sdd-assistant.yaml`:

- `#157`: The inline `AVAILABLE SKILLS` taxonomy tag for `sdd-plan` must accurately distinguish its two persona targets without mislabeling it as `[dual: ...]`, which is reserved specifically for persona + parent split ownership (`C-20`).
- `#161`: Code Review Workflow STEP 3 references inconsistent finding field names instead of the canonical JSON output keys returned by `task-reviewer`.

### Decision

- **`#157` — Retain explicit multi-persona `[delegated: ...]` tag on `sdd-plan`:** Keep `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]` for `sdd-plan` in `modes/sdd-assistant.yaml`, preserving `[dual: <persona> / parent]` strictly for skills that split work between a subagent persona and the parent orchestrator (`C-20`).
- **`#161` — Align Code Review STEP 3 JSON field names:** Update Code Review Workflow STEP 3 in `modes/sdd-assistant.yaml` to reference `` `blocking_findings` `` and `` `non_blocking_findings` `` verbatim, matching `task-reviewer`'s output schema.

### Alternatives Considered

- **Tag `sdd-plan` as `[dual: ...]` (`#157`)** — Rejected. Misleads readers into thinking parent mode edits `plan.md` inline rather than delegating to either `sdd-spec-author` or `sdd-phase-planner`.
- **Rename `task-reviewer` JSON keys to match old mode prose (`#161`)** — Rejected. Unnecessary breaking schema churn in `agent_personas/task-reviewer.md` when fixing the single mode reference restores parity cleanly.

### Consequences

- `[dual: <persona> / parent]` retains one unambiguous meaning across all 23 skills in `modes/sdd-assistant.yaml`.
- Code Review STEP 3 matches `task-reviewer`'s exact JSON contract (`blocking_findings` / `non_blocking_findings`), eliminating silent key-name mismatch during orchestration.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T45-01)
- [x] `modes/sdd-assistant.yaml` retains `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]` for `sdd-plan` (`#157`) and aligns Code Review STEP 3 to `` `blocking_findings` `` / `` `non_blocking_findings` `` (`#161`) (T45-03)
- [ ] Full CI suite and `#157`/`#161` closure audits pass (T45-08)

---

## DEC-P45-05: `MINOR` Release `v1.39.0` (`1.38.0` → `1.39.0`)

- **Date:** 2026-12-31 (Phase 45)
- **Status:** Accepted
- **Scope:** Versioning, Release Notes, Inventory Counts & Release `v1.39.0`
- **Related Docs:** [`phases/phase-45/plan.md`](phases/phase-45/plan.md), [`phases/phase-45/tasks.md`](phases/phase-45/tasks.md) T45-01, T45-07, T45-08, T45-09, T45-10, [`DEC-P44-06`](#dec-p44-06-minor-release-v1380-1370--1380), [`spec-index.md`](spec-index.md) SPEC-266, [`risk-register.md`](risk-register.md) RSK-P45-05

### Context

Phase 45 resolves all **6 open GitHub issues (`#157`–`#162`)**, introducing action-named confirmation gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) with `constitution.md` `v1.27` (`D-21`) and a permanent `ci-lint.sh` Pass 5 `\bgates?\s*[1-5]\b` guard, literal YAML block scalars (`|-`) for `whenToUse`/`customInstructions` with installer multi-line round-trip tests, Option A Step 1.5 branch inference and Mode A JSON halt for `sdd-snapshot-agent`, clarified `sdd-plan` multi-persona `[delegated: ...]` tagging, and Code Review STEP 3 JSON field parity.

### Decision

Publish Phase 45 as **`MINOR` release `v1.39.0` (`1.38.0` → `1.39.0`)** with canonical inventory totals remaining **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore`/`general` = **19** `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 mode** (`sdd-assistant`):

- **SemVer rationale:** Continues the repository's `1.x` minor cadence (`DEC-P32-06`–`DEC-P44-06`); introduces user-visible confirmation-gate naming (`GATE-*` with old-to-new mapping documented in `CHANGELOG.md` and `RELEASE_NOTES.md`), literal YAML serialization fixes, caller-supplied `branch` / Mode A JSON halt contract, and new CI/installer regression guards while preserving all `C-15`–`C-19` rule IDs and inventory counts.
- **Release hygiene:** Sync all 23 `skills/*/SKILL.md` `metadata.version` fields to `1.39.0` via `scripts/sync-skill-versions.sh`, verify all 6 issues (`#157`–`#162`) are closed citing resolving commit SHAs with `0` lingering active status/`in-progress` labels, validate `CHANGELOG.md` (incl. `GATE-*` mapping table) and `release-notes/RELEASE_NOTES.md`, rehearse via `./scripts/release.sh --dry-run 1.39.0`, merge the release PR, publish tag `v1.39.0` and GitHub Release, and freeze Phase 45 in place with 7-section `specs/phases/phase-45/notes.md` via `chore/phase-45-closeout`.

### Alternatives Considered

- **`PATCH` bump (`v1.38.1`)** — Rejected. Replaces all five confirmation-gate names across user-facing prompts/policy, adds new `ci-lint.sh` Pass 5 and installer round-trip guards, and introduces the Option A caller-supplied `branch` + Mode A JSON halt contract beyond patch-only scope.
- **`MAJOR` bump (`v2.0.0`)** — Rejected. Fully backward compatible with existing installs, all `C-15`–`C-19` rule IDs, `description: >-`, `[read, edit, skill]` persona permissions, and all 23 skills / 17 custom personas / 95 rules.

### Consequences

- Version advances cleanly from `1.38.0` to `1.39.0` across `VERSION`, all 23 `SKILL.md` files, `README.md`, `CHANGELOG.md`, and GitHub Release `v1.39.0`.
- Phase 45 closes via freeze-in-place (`Status: 🔒 Frozen`) with 7-section `specs/phases/phase-45/notes.md` landed via `chore/phase-45-closeout`.

### Verification & Exit Gates

- [x] Decision recorded in `specs/decisions.md` (T45-01)
- [ ] All required governance files (`docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized (T45-07)
- [ ] Full CI suite (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `6/6` issue closure audit (`#157`–`#162`), zero stale `gates? [1-5]`, DRY/portability/OS-awareness & frozen-history audits pass (T45-08)
- [ ] Pre-tag gates `V45-01`–`V45-08` recorded `✅ PASS`, `RSK-P45-01`–`RSK-P45-05` mitigated, `VERSION` bumped to `1.39.0`, `23` skills synced, `README.md`, `CHANGELOG.md` (with gate mapping), and `RELEASE_NOTES.md` validated, and `release.sh --dry-run 1.39.0` passes (T45-09)
- [ ] Release PR merged, tag `v1.39.0` & GitHub Release published, `V45-09`–`V45-11` closed, Phase 45 frozen in place, and 7-section `notes.md` landed via `chore/phase-45-closeout` (T45-10)
