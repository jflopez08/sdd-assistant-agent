# Troubleshooting — `skill-creator`

Common failure modes encountered when authoring, validating, evaluating, or packaging skills
with the `skill-creator` skill, with diagnostic steps and remediation actions for each.

---

## Contents

- [Failure Mode 1 — Self-Reference Loop Guard Triggered on `skill-creator`](#failure-mode-1--self-reference-loop-guard-triggered-on-skill-creator)
- [Failure Mode 2 — Colon in YAML `description` Breaks Frontmatter Parsing](#failure-mode-2--colon-in-yaml-description-breaks-frontmatter-parsing)
- [Failure Mode 3 — `SKILL.md` Exceeds the 500-Line Budget](#failure-mode-3--skillmd-exceeds-the-500-line-budget)
- [Failure Mode 4 — Packaging Fails or Writes Inside `.bob/`](#failure-mode-4--packaging-fails-or-writes-inside-bob)
- [Failure Mode 5 — Eval Scripts or Review Viewer Fail in Headless Environments](#failure-mode-5--eval-scripts-or-review-viewer-fail-in-headless-environments)
- [See Also](#see-also)

---

## Failure Mode 1 — Self-Reference Loop Guard Triggered on `skill-creator`

**Symptom**

A request tries to invoke `skill-creator` on itself, target `skills/skill-creator/`, or run
evals against `skill-creator`, risking an infinite recursion loop.

**Diagnosis**

1. Inspect the target skill name and directory path requested by the user.
2. Check whether the path resolves inside `skills/skill-creator/` or targets `name: skill-creator`.

**Remediation**

- Stop immediately and do **not** invoke `use_skill("skill-creator")` on itself.
- State clearly: *"I cannot use the skill-creator skill on itself as this would create an infinite loop. I can help you manually edit the skill-creator files directly, or create a different skill instead."*
- When editing `skills/skill-creator/` directly, apply normal file edits and verify line counts and frontmatter manually.

---

## Failure Mode 2 — Colon in YAML `description` Breaks Frontmatter Parsing

**Symptom**

`scripts/package_skill.py` or a YAML parser throws a `ScannerError` or mapping error pointing
at the `description` field inside `SKILL.md`.

**Diagnosis**

1. Inspect the YAML frontmatter header lines:
   ```bash
   sed -n '1,25p' path/to/my-skill/SKILL.md
   ```
2. Check for literal colons (`:`) inside the `description` value:
   ```bash
   python3 -c 'import sys,re; t=open(sys.argv[1]).read(); m=re.search(r"description:\s*(.*?)(?=\nmetadata:|\n---)", t, re.S); print("COLON FOUND" if m and ":" in m.group(1) else "OK")' path/to/my-skill/SKILL.md
   ```

**Remediation**

- Remove all colons (`:`) from the `description` text; replace them with semicolons (`;`), dashes (`-`), or rephrased prose.
- Keep `description` clear on both what the skill does and when to trigger it.
- Write `description` as a single-line inline string; do not use `>-` / `>` / `|` block scalars (see the Bob skills docs examples).
- Re-run the YAML check or `scripts/quick_validate.py` afterward.

---

## Failure Mode 3 — `SKILL.md` Exceeds the 500-Line Budget

**Symptom**

Validation warns or fails because `SKILL.md` grew past 500 lines, degrading progressive
disclosure and blowing up context usage whenever the skill activates.

**Diagnosis**

1. Measure the current line count:
   ```bash
   wc -l path/to/my-skill/SKILL.md
   ```
2. Identify bulky tables, templates, or multi-screen examples embedded inline:
   ```bash
   grep -n '^##' path/to/my-skill/SKILL.md
   ```

**Remediation**

- Move verbose reference blocks, schemas, config templates, and extended examples into focused files under `references/` (each with a `## Contents` table of contents).
- Replace moved sections in `SKILL.md` with concise summaries and relative Markdown links pointing to the new `references/` files.
- Verify `wc -l path/to/my-skill/SKILL.md` is 500 lines or fewer and every relative link resolves on disk.

---

## Failure Mode 4 — Packaging Fails or Writes Inside `.bob/`

**Symptom**

`python -m scripts.package_skill my-skill/` fails with `ModuleNotFoundError`, permission
errors, or attempts to scaffold the new skill inside `.bob/`.

**Diagnosis**

1. Verify you are running `package_skill` from the parent directory where `scripts/` is importable:
   ```bash
   ls -la skills/skill-creator/scripts/
   ```
2. Confirm the target workspace path is outside `.bob/`:
   ```bash
   pwd
   ```

**Remediation**

- Never scaffold new skills inside `.bob/` — create them in the configured workspace root, `~/Desktop/`, or another user-specified path.
- Confirm the generated `my-skill.skill` archive exists and has a non-zero size (`ls -lh my-skill.skill`).
- Ask the user via `ask_followup_question` before copying the archive to `~/.bob/skills/`.

---

## Failure Mode 5 — Eval Scripts or Review Viewer Fail in Headless Environments

**Symptom**

`eval-viewer/generate_review.py` cannot launch a local browser window, or grading scripts fail
due to malformed `evals.json` or `grading.json` files.

**Diagnosis**

1. Check platform capabilities and read the matching platform guide (for example [`platform-generic-without-subagents.md`](platform-generic-without-subagents.md) or [`platform-bob-fallback.md`](platform-bob-fallback.md)).
2. Validate JSON files used by the eval loop:
   ```bash
   python3 -m json.tool path/to/evals.json > /dev/null
   ```

**Remediation**

- Pass `--static review.html` to `eval-viewer/generate_review.py` when running headless or without browser automation.
- Verify eval JSON structure against [`schemas.md`](schemas.md).
- Follow [`testing-workflow.md`](testing-workflow.md) for the full grading and iteration loop, noting baseline contamination risks when clean subagent isolation is unavailable.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `skill-creator`
- [`authoring-and-packaging.md`](authoring-and-packaging.md) — skill anatomy, progressive disclosure, and packaging walkthrough
- [`testing-workflow.md`](testing-workflow.md) — eval testing and iteration workflow
- [`schemas.md`](schemas.md) — JSON structures for eval and grading artifacts
- [`workflows.md`](workflows.md) — workflow organization patterns
- [`output-patterns.md`](output-patterns.md) — template and output formatting patterns
