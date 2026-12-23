# Troubleshooting — `python-qa`

Common failure modes encountered when running Python testing, linting, type checking, and
formatting checks through the `python-qa` skill, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — `qa-runner-python` Persona Missing or Subagent Output Malformed](#failure-mode-1--qa-runner-python-persona-missing-or-subagent-output-malformed)
- [Failure Mode 2 — Wrong Virtual Environment or Missing QA Tools](#failure-mode-2--wrong-virtual-environment-or-missing-qa-tools)
- [Failure Mode 3 — `pytest` Import Errors or `ModuleNotFoundError`](#failure-mode-3--pytest-import-errors-or-modulenotfounderror)
- [Failure Mode 4 — `ruff` Config Conflicts or Formatting Drift](#failure-mode-4--ruff-config-conflicts-or-formatting-drift)
- [Failure Mode 5 — `mypy` or `pyright` Reports Missing Stubs or Strictness Errors](#failure-mode-5--mypy-or-pyright-reports-missing-stubs-or-strictness-errors)
- [See Also](#see-also)

---

## Failure Mode 1 — `qa-runner-python` Persona Missing or Subagent Output Malformed

**Symptom**

Delegation fails because `qa-runner-python.md` is absent from `~/.bob/agents/`, or the spawned
subagent returns prose instead of the JSON contract documented in
[`subagent-guide.md`](subagent-guide.md).

**Diagnosis**

1. Verify the persona file exists:
   ```bash
   ls -la "$HOME/.bob/agents/qa-runner-python.md"
   ```
2. Validate that the returned message parses as JSON and includes the required status and per-check fields.

**Remediation**

- On malformed or failed output, re-delegate **once** with the specific schema corrections.
- If the persona is missing or the second attempt also fails, run the read-only QA checks inline with the same rules (`pytest`, `ruff check`, `ruff format --check`, `mypy`/`pyright`) and tell the user that delegation did not complete along with the reason.
- Never make a third delegation attempt.

---

## Failure Mode 2 — Wrong Virtual Environment or Missing QA Tools

**Symptom**

`pytest`, `ruff`, `mypy`, or `pyright` exits with `command not found`, or runs against system
Python without project dependencies installed.

**Diagnosis**

1. Inspect which Python and tool binaries resolve on `PATH`:
   ```bash
   which python3 pytest ruff mypy pyright 2>&1 || true
   ```
2. Check for local virtual environments in the project root:
   ```bash
   ls -d .venv venv env 2>/dev/null || echo "No local venv directory found"
   ```

**Remediation**

- Prefer invoking tools from the project's virtual environment (for example `.venv/bin/pytest` or `uv run pytest` when `uv.lock` is present).
- If a requested tool is genuinely not installed, report it clearly as unavailable instead of skipping the check silently or mutating the user's global Python environment.
- Present installation options to the user via `ask_followup_question` when dependencies are missing.

---

## Failure Mode 3 — `pytest` Import Errors or `ModuleNotFoundError`

**Symptom**

Test collection fails with `ModuleNotFoundError: No module named 'src_pkg'` or
`ImportError` on `conftest.py` before any test executes.

**Diagnosis**

1. Run collection only to see the exact failing imports:
   ```bash
   pytest --collect-only -q
   ```
2. Compare test invocation against package layout (`src/` layout vs flat layout) and `pyproject.toml`:
   ```bash
   ls -la
   grep -n -A 6 '\[tool.pytest' pyproject.toml pytest.ini 2>/dev/null || true
   ```

**Remediation**

- Try `python3 -m pytest` so the current working directory is on `sys.path`.
- For `src/` layouts, confirm the package is installed editable (`pip install -e .`) in the active environment or `pythonpath = ["src"]` is configured in `[tool.pytest.ini_options]`.
- Do not modify `sys.path` in production files or add `@pytest.mark.skip` to hide collection errors.

---

## Failure Mode 4 — `ruff` Config Conflicts or Formatting Drift

**Symptom**

`ruff check .` reports deprecated rule codes or conflicts with `black`/`flake8`, or
`ruff format --check .` exits `1` listing unformatted files.

**Diagnosis**

1. Identify active configuration sources:
   ```bash
   ls -la ruff.toml .ruff.toml pyproject.toml 2>/dev/null
   ruff check --show-settings . | head -n 40
   ```
2. Preview formatting drift without modifying files:
   ```bash
   ruff format --check --diff .
   ```

**Remediation**

- During read-only QA runs, report failing rule codes and files needing formatting without running `ruff check --fix` or `ruff format .`.
- When configuration conflicts arise (for example overlapping `ruff.toml` and `[tool.ruff]` in `pyproject.toml`), report both files and consult [`linting-config.md`](linting-config.md) before proposing consolidation.
- Never scatter blanket `# noqa` comments to silence failing rules without explicit user approval.

---

## Failure Mode 5 — `mypy` or `pyright` Reports Missing Stubs or Strictness Errors

**Symptom**

`mypy` fails with `Cannot find implementation or library stub for module named ...` (`import-untyped`),
or `pyright` reports dozens of errors on untyped third-party dependencies.

**Diagnosis**

1. Run `mypy` with error codes enabled so each issue is categorized cleanly:
   ```bash
   mypy --show-error-codes .
   ```
2. Check active type-checker configuration files:
   ```bash
   ls -la mypy.ini setup.cfg pyrightconfig.json pyproject.toml 2>/dev/null
   ```

**Remediation**

- Distinguish missing third-party stub errors (`import-untyped` / `reportMissingTypeStubs`) from real type mismatches in project code.
- Recommend targeted `types-*` stub packages or per-module `[[tool.mypy.overrides]]` entries rather than disabling strict mode globally (see [`type-annotation-guide.md`](type-annotation-guide.md) and [`linting-config.md`](linting-config.md)).
- Never suppress type failures with blanket `# type: ignore` comments without explicit user approval.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `python-qa`
- [`subagent-guide.md`](subagent-guide.md) — `qa-runner-python` call pattern, schema, and fallback rules
- [`testing-patterns.md`](testing-patterns.md) — parametrize, fixtures, async, and snapshot patterns
- [`linting-config.md`](linting-config.md) — full `ruff.toml` and `mypy.ini` guidance
- [`type-annotation-guide.md`](type-annotation-guide.md) — `Protocol`, `TypeVar`, and typing patterns
- [`ci-templates.md`](ci-templates.md) — GitHub Actions and GitLab CI templates
- [`quick-reference-details.md`](quick-reference-details.md) — concise pytest, ruff, mypy, and pyright snippets
