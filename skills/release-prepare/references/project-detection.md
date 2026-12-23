# Project Detection Guide — `release-prepare` skill

Authoritative reference for the Step 0 detection logic used by the `release-prepare` skill.
Defines how to identify project type from repository signals, what order the checks run in,
and how the result adapts subsequent pipeline steps.

---

## Contents

- [Detection signals by project type](#detection-signals-by-project-type)
- [Detection algorithm](#detection-algorithm)
- [Adaptation table](#adaptation-table)
- [Version file priority rules](#version-file-priority-rules)
- [Fallback for unknown/mixed projects](#fallback-for-unknownmixed-projects)

---

## Detection signals by project type

Each project type is identified by the presence (or absence) of specific sentinel files.
A signal is "present" when the file or directory exists in the repository root unless stated
otherwise.

### Skill repo

| Signal | Condition |
|---|---|
| `SKILL.md` | At least one `SKILL.md` file found anywhere in the repo (`find . -name 'SKILL.md' -not -path './.git/*'`) |
| `scripts/sync-skill-versions.sh` | Exists at repo root under `scripts/` |
| `VERSION` | Plain-text version file at repo root |

A repository is classified **skill-repo** when a `SKILL.md` exists anywhere outside `.git/`.
The presence of `scripts/sync-skill-versions.sh` strengthens the signal but is not required.

### Go binary

| Signal | Condition |
|---|---|
| `go.mod` | Exists at repo root |
| `go.sum` | Exists at repo root (corroborating; not required alone) |
| No `SKILL.md` | Absence distinguishes from skill-repo |

A repository is classified **Go binary** when `go.mod` is present and no `SKILL.md` exists.

### Node.js

| Signal | Condition |
|---|---|
| `package.json` | Exists at repo root |
| No `go.mod` | Absence distinguishes from a Go project with a bundled frontend |
| No `SKILL.md` | Absence distinguishes from skill-repo |

A repository is classified **Node.js** when `package.json` is present and neither `go.mod`
nor any `SKILL.md` exists.

### Python

| Signal | Condition |
|---|---|
| `pyproject.toml` OR `setup.py` OR `setup.cfg` | Any one of these exists at repo root |
| No `go.mod`, `package.json`, `SKILL.md` | Absence distinguishes from prior types |

A repository is classified **Python** when a Python package descriptor is present and no
higher-priority signal (`SKILL.md`, `go.mod`, `package.json`) is found.

### Docs-only

| Signal | Condition |
|---|---|
| No code-project sentinel | None of `SKILL.md`, `go.mod`, `package.json`, `pyproject.toml`, `setup.py`, `setup.cfg` present |
| Documentation files present | One or more of `docs/`, `README.md`, `*.md` files at root |

A repository is classified **docs-only** when no code-project sentinel file is found.

---

## Detection algorithm

Checks are evaluated **in order**; the first match wins. Only one project type is assigned
per run.

```
1. Skill repo check
   └─ find . -name 'SKILL.md' -not -path './.git/*' | grep -q .
      → MATCH  → PROJECT_TYPE=skill-repo

2. Go binary check
   └─ [ -f go.mod ]
      → MATCH  → PROJECT_TYPE=go

3. Node.js check
   └─ [ -f package.json ]
      → MATCH  → PROJECT_TYPE=node

4. Python check
   └─ [ -f pyproject.toml ] || [ -f setup.py ] || [ -f setup.cfg ]
      → MATCH  → PROJECT_TYPE=python

5. Docs-only / fallback
   └─ none of the above matched
      → PROJECT_TYPE=docs-only  (or unknown — see §Fallback)
```

**Why this order?**

- `SKILL.md` is the most specific sentinel: it uniquely identifies a Bob skill repository.
  A skill repo may also contain a `package.json` (e.g. for tooling) so it must win first.
- `go.mod` is checked before `package.json` because some Go projects vendor a JS frontend
  inside the same repository; the primary language is Go.
- `package.json` before Python descriptors because Node projects almost never co-locate a
  `pyproject.toml`, but the reverse is occasionally true (e.g. a Python CLI with a JS config
  file would be mis-classified if Python were checked first).
- Docs-only is the catch-all: any repo with no code sentinel is treated as documentation.

---

## Adaptation table

Once `PROJECT_TYPE` is set, the table below determines which concrete tool or file to use in
each pipeline step. Use this table to resolve any step whose behaviour is ambiguous.

| Step | Column | skill-repo | go | node | python | docs-only |
|---|---|---|---|---|---|---|
| Test | Test command | `./scripts/ci-test.sh` | `go test ./...` | `npm test` | `pytest` | _(none)_ |
| Lint | Lint command | `./scripts/ci-lint.sh` | `go vet ./...` | `npm run lint` | `ruff check .` or `flake8` | _(none)_ |
| Build | Build step | _(none — no compile)_ | `go build ./...` | `npm run build` | `hatch build` or `python -m build` | _(none)_ |
| Archive | Archive format | _(none — GitHub release uses tag only)_ | `goreleaser` or `tar.gz` binary | `npm pack` or tarball | `dist/*.whl` / `dist/*.tar.gz` | _(none)_ |
| Release script | Entry point | `./scripts/release.sh` | adapt `release.sh` or use `goreleaser` | adapt `release.sh` or `npm publish` | adapt `release.sh` or `hatch publish` | adapt `release.sh` (tag + notes only) |
| Skill version sync | Sync step | `./scripts/sync-skill-versions.sh` | — | — | — | — |
| Post-release cleanup | Cleanup step | `./scripts/cleanup.sh` | `./scripts/cleanup.sh` | `./scripts/cleanup.sh` | `./scripts/cleanup.sh` | `./scripts/cleanup.sh` |

**Column definitions:**

- **Test command** — the command to run the automated test suite before tagging.
- **Lint command** — the static analysis / lint pass to run before tagging.
- **Build step** — any compile or bundle step required to produce releasable artefacts.
- **Archive step** — how to package artefacts for the GitHub release assets (if any).
- **Release script** — the script or tool that commits, tags, pushes, and creates the GitHub release.
- **Skill version sync** — only relevant for skill-repo: runs `sync-skill-versions.sh` to patch `metadata.version` in every `SKILL.md`.
- **Post-release cleanup** — runs `cleanup.sh` to prepend release notes into `CHANGELOG.md`.

### Notes by project type

**skill-repo** — All `scripts/` tooling is used as-is. `sync-skill-versions.sh` is the only
skill-repo-exclusive step; it has no equivalent in other project types.

**go** — Replace the SKILL.md checks with `go test ./...` and `go vet ./...`. For multi-platform
releases consider `goreleaser`. `cleanup.sh` runs unchanged (CHANGELOG-only concern).

**node** — Replace SKILL.md checks with `npm test` / `npm run build`. If the package is
published to a registry add `npm publish` after the GitHub release. `cleanup.sh` unchanged.

**python** — Replace SKILL.md checks with `pytest` / `hatch build`. If the package is published
to PyPI add `hatch publish` or `twine upload dist/*` after the GitHub release. `cleanup.sh`
unchanged.

**docs-only** — No test, lint, or build step. `release.sh` reduces to preflight → tag → push →
GitHub release (with release notes). `cleanup.sh` unchanged.

---

## Version file priority rules

When multiple version sources are present, apply these rules in priority order:

| Priority | Source | Condition | Notes |
|:---:|---|---|---|
| 1 | `VERSION` (repo root) | File exists and is non-empty | Used by `release.sh` and `sync-skill-versions.sh` as the authoritative semver string. |
| 2 | `package.json` `.version` field | `package.json` present, no `VERSION` file | Parse with `node -p "require('./package.json').version"` or `jq -r '.version' package.json`. |
| 3 | `pyproject.toml` `[project] version` | `pyproject.toml` present, no `VERSION` file | Parse with `python3 -c "import tomllib; ..."` (Python 3.11+) or `grep`. |
| 4 | `go.mod` `module` line + latest git tag | `go.mod` present, no `VERSION` file | Go modules derive version from tags; read latest tag with `git describe --tags --abbrev=0`. |
| 5 | Latest git tag | No other source found | `git describe --tags --abbrev=0`, strip leading `v`. |

**Rules:**

1. Always prefer an explicit `VERSION` file when it exists — it is the single source of truth
   for scripts in this repo.
2. If a `VERSION` file is absent and a `package.json` is present, treat `package.json`
   `.version` as the version source. Keep `package.json` and any git tag in sync manually.
3. For Python projects without a `VERSION` file, read from `pyproject.toml`. If both
   `pyproject.toml` and `setup.cfg` define a version, `pyproject.toml` wins.
4. For Go projects the canonical version is the git tag. A `VERSION` file is recommended but
   not required; if present it must match the tag being created.
5. When two sources disagree (e.g. `VERSION` says `1.3.0` but `package.json` says `1.2.9`),
   stop and surface the conflict to the user with `ask_followup_question` before proceeding.

---

## Fallback for unknown/mixed projects

When none of the five project-type checks match, or when two or more signals of equal
priority conflict (e.g. both `go.mod` and `package.json` present alongside `SKILL.md` absent),
**do not guess**. Use `ask_followup_question` to surface the ambiguity to the user.

### Suggested prompt

```
ask_followup_question(
  question: "I could not confidently detect the project type from the repository signals. Which type best describes this project?",
  suggestion_a: "skill-repo — this is a Bob skill repository (contains SKILL.md files)",
  suggestion_b: "go — primary language is Go (go.mod is present)",
  suggestion_c: "node — primary language is Node.js / JavaScript (package.json is present)",
  suggestion_d: "python — primary language is Python (pyproject.toml or setup.py present)",
)
```

Add a fifth option in free-text if needed: `"docs-only — no code, documentation repository only"`.

### After the user responds

1. Set `PROJECT_TYPE` to the user-confirmed value.
2. Log the override: `"Project type set to <type> by user (auto-detection was ambiguous)"`.
3. Continue with the adaptation table as normal.

### Mixed-language repositories

If the user confirms a mixed-language repository (e.g. a Go API with an embedded Node.js
frontend), treat the **primary deliverable** as the project type. Use the adaptation table for
that type and note any secondary commands (e.g. `npm run build` for the frontend) in the
release checklist as manual steps.
