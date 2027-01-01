# Contributing to SDD Assistant (`sdd-assistant-agent`)

## Version Management Policy

### Source of Truth

The `VERSION` file in the repository root is the single authoritative version source.
All other version references must match it exactly.

**Format:** `MAJOR.MINOR.PATCH` without a `v` prefix — e.g., `1.0.0`.

### Where Versions Appear

| Location | Format | How it gets its value |
|----------|--------|----------------------|
| `VERSION` | `1.0.0` | **Authoritative — edited manually on release** |
| `README.md` | `v1.0.0` | Updated manually; should match VERSION |
| `*/SKILL.md` `metadata.version` | `"1.0"` | Updated by `release-prepare` skill before tagging |

### Skill Metadata Version Rule

Every `SKILL.md` in this workspace carries `metadata.version: "MAJOR.MINOR"`.
The version is bumped to match the workspace git tag whenever a new release is cut.

**Pattern:** Strip the `v` prefix and the patch segment from the tag:
- Tag `v1.0.0` → metadata version `"1.0"`
- Tag `v1.3.0` → metadata version `"1.3"`
- Tag `v2.0.0` → metadata version `"2.0"`

### Branching & Release Checklist

Canonical branch patterns (`S-25` / `D-23`):
- Task/phase work: `feature/<task-id-lowercase>` (per-task PR) or `phase/<NN>-<slug>` /
  `feature/phase-<NN>` (branch-per-phase PR).
- Non-task work: `docs/<slug>` (specs, docs, bootstrap, knowledge capture),
  `chore/phase-<NN>-closeout` (post-merge phase closeout), and `release/v<X.Y.Z>` (release
  preparation).

When cutting a new release (Two-Phase Release Pipeline):

1. Run baseline clean-tree preflight on `<base-branch>` (resolved per `D-22`).
2. Cut `release/v<VERSION>` from `<base-branch>`, update `VERSION` (no `v` prefix), update
   the `| **Current Version** |` row in `README.md` (when present), sync `metadata.version` in
   every `*/SKILL.md`, and write `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md` (sole
   writer: `release-prepare`) in Keep a Changelog format.
3. Commit: `chore(release): bump version to v<VERSION>` and land `release/v<VERSION>` via PR
   (`GATE-COMMIT`/`GATE-PUSH`/`GATE-PR`/`GATE-MERGE`, plus conditional `GATE-PUSH` `C-19` paired with `GATE-MERGE` `C-17` for `--strategy rebase`;
   direct `<base-branch>` push only with explicit `C-01` approval).
4. Re-run final pre-tag preflight on updated `<base-branch>` and confirm `GATE-RELEASE` (`C-18`) +
   `GATE-PUSH` (`C-19`).
5. Tag and push: `git tag -a v<VERSION> -m "Release v<VERSION>" && git push origin v<VERSION>`.
6. Create the GitHub release:
   ```bash
   gh release create v<VERSION> \
     --title "Release v<VERSION>" \
     --notes-file release-notes/RELEASE_NOTES.md
   ```
7. Run cleanup — idempotent (`[vX.Y.Z]` skip); prepends release notes into `CHANGELOG.md`
   only if not already added during Stage 1 (`release-prepare`):
   ```bash
   ./scripts/cleanup.sh
   ```

The `/release-prepare` and `/release-publish` skills automate preparation and publishing. For
the full repo-agnostic two-phase release pipeline, use the `sdd-assistant` mode
(`modes/sdd-assistant.yaml`).

---

## License

This repository is licensed under the **Apache License, Version 2.0** — see the root
[`LICENSE`](LICENSE) file for the full text.

- Do not add duplicate license files inside skill directories.
- `skills/skill-creator/LICENSE.txt` is intentionally retained for Apache 2.0 §4(a) standalone
  packaging (duplicate `skills/subagent-creator/LICENSE.txt` was removed in Phase 36).
- All contributions are submitted under the same Apache License 2.0 terms.

---

## Development Workflow

### Adding a New Skill

1. Create a new folder: `<skill-name>/SKILL.md`
2. Follow the frontmatter standard in `specs/skill-metadata-standard.md`.
3. Set `metadata.version: "1.0"` for initial creation.
4. Add the skill to the inventory table in `README.md`.
5. If the skill is part of the SDD core cycle, update `specs/specs-folder-conventions.md` or
   `specs/docs-folder-conventions.md` if it introduces new layout conventions.

### Modifying an Existing Skill

1. Edit the skill's `SKILL.md` directly.
2. The `metadata.version` is only updated at release time — do not bump it manually for
   individual edits. It reflects the workspace release version, not the skill's own edit history.

### Validation Before PR

Run the CI lint and test suites before opening a pull request targeting `<base-branch>` (resolved per `D-22`):

```bash
bash scripts/ci-lint.sh
bash scripts/ci-test.sh all
```

`ci-lint.sh` runs **Passes 1–5**: `SKILL.md` YAML/metadata (Pass 1), skill structure &
subagent-free checks (Pass 2), universal `<= 1,000`-line cap on `NN >= 32` and non-frozen
phase specs (Pass 3), `rules/sdd-rules.md` prefix format / 95 rules / zero stray files
(Pass 4), and **3-class post-install portability scan** across **227 files** (Pass 5:
`42` primary runtime assets + `185` skill support files: `README.md`, `references/*.md`,
`templates/*.md` incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`,
`evals/*.json`, blocking `"Phase 32+"`, `specs/root-files-conventions.md`,
unguarded `agent_personas/`, unguarded `rules/sdd-rules.md`, and unguarded
`"this repository('s)? root"`).

`ci-test.sh all` runs:
- `validate` — `ci-validate.sh` (all 23 skills), automated `37`-file `skills/*/evals/*.json` JSON/schema validation (supporting both list & dict `evals.json` and `trigger`/`should_trigger` `train.json`), `skills/gh-cli-workflows/scripts/test_gh_scripts.sh` (`21/21` offline unit tests), `skills/git-workflows/scripts/test_validate_commit.sh` (24/24 dual-validator tests for all 11 Conventional Commits types per `S-26`), `skills/git-workflows/scripts/test_clean_branches.sh` (14/14 branch-cleanup unit tests), and `scripts/tests/test_install_uninstall.sh` (6 offline scenarios, 74 assertions covering surgical `--uninstall`/`-u` and workspace+global `sdd-rules.md` fallback isolation).
- `personas` — `ci-validate-personas.sh` (incl. Check 4 parity across the 17 custom personas + allow-listed IBM Bob built-ins `explore` and `general` in `modes/sdd-assistant.yaml`) and `test_validate_agent.py`.
- `syntax` — `bash -n` on `scripts/*.sh`, `scripts/tests/test_install_uninstall.sh`, `skills/gh-cli-workflows/scripts/*.sh`, `skills/git-workflows/scripts/*.sh`, and `install.sh`, `python3 -m py_compile` on `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, plus conditional `pwsh` AST syntax check on `install.ps1`.

### Code Style

- All SKILL.md and agent persona `description` values are single-line inline strings — do not
  use `>-` / `>` / `|` block scalars (`DEC-047`, aligned with the IBM Bob docs examples).
- No colons (`:`) in the `description` or `short_description` fields — use semicolons or dashes.
- Icon names use kebab-case from the approved list in `specs/skill-metadata-standard.md`.
- Example prompts are realistic user phrases, not meta-descriptions.

---

## Spec Folder

The `specs/` folder contains the normative conventions for this workspace. Read them before
adding new skills or changing existing layout conventions:

- [`specs/skill-metadata-standard.md`](specs/skill-metadata-standard.md)
- [`specs/specs-folder-conventions.md`](specs/specs-folder-conventions.md)
- [`specs/docs-folder-conventions.md`](specs/docs-folder-conventions.md)
- [`specs/root-files-conventions.md`](specs/root-files-conventions.md)
- [`specs/release-scripts-conventions.md`](specs/release-scripts-conventions.md)
