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

### Release Checklist

When cutting a new release:

1. Update `VERSION` with the new version (no `v` prefix).
2. Update the `| **Current Version** |` row in `README.md` to `v<VERSION>`.
3. Update `metadata.version` in every `*/SKILL.md` to `"MAJOR.MINOR"` (strip patch).
4. Write `release-notes/RELEASE_NOTES.md` in Keep a Changelog format.
5. Commit: `chore(release): bump version to v<VERSION>`.
6. Push and confirm CI passes.
7. Tag: `git tag -a v<VERSION> -m "Release v<VERSION>"`.
8. Push the tag: `git push origin v<VERSION>`.
9. Create the GitHub release:
   ```bash
   gh release create v<VERSION> \
     --title "Release v<VERSION>" \
     --notes-file release-notes/RELEASE_NOTES.md
   ```
10. Run cleanup — prepend release notes into CHANGELOG.md:
    ```bash
    ./scripts/cleanup.sh
    ```
    (or manually prepend `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md`)

The `/release-prepare` and `/release-publish` skills automate steps 1–10. For the full end-to-end release pipeline, use the `sdd-assistant` mode (`modes/sdd-assistant.yaml`).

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

Run the CI test runner before opening a pull request targeting `<base-branch>` (default: `main`):

```bash
bash scripts/ci-test.sh all
```

This runs:
- `validate` — `ci-validate.sh` (all 23 skills), `skills/gh-cli-workflows/scripts/test_gh_scripts.sh` offline unit tests, and `scripts/tests/test_install_uninstall.sh` (4 offline scenarios, 54 assertions covering surgical `--uninstall`/`-u`).
- `personas` — `ci-validate-personas.sh` (incl. Check 4 parity across the 17 custom personas + allow-listed IBM Bob built-ins `explore` and `general` in `modes/sdd-assistant.yaml`) and `test_validate_agent.py`.
- `syntax` — `bash -n` on `scripts/*.sh`, `scripts/tests/test_install_uninstall.sh`, `skills/gh-cli-workflows/scripts/*.sh`, and `install.sh`, plus conditional `pwsh` AST syntax check on `install.ps1`.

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
