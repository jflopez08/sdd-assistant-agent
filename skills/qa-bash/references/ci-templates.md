# CI/CD, Pre-commit, and Makefile Templates

## Contents

- [GitHub Actions workflow](#github-actions-workflow)
- [GitLab CI configuration](#gitlab-ci-configuration)
- [Pre-commit configuration](#pre-commit-configuration)
- [Makefile targets](#makefile-targets)
- [Handling optional tools cleanly](#handling-optional-tools-cleanly)

## GitHub Actions workflow

Save as `.github/workflows/shell-qa.yml`:

```yaml
name: Shell QA

on:
  pull_request:
    paths:
      - "**/*.sh"
      - "**/*.bash"
      - "**/*.bats"
      - ".shellcheckrc"
      - ".editorconfig"
  push:
    branches: [main]

jobs:
  shell-qa:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Syntax check (bash -n)
        run: |
          find . -path '*/.git' -prune -o -type f -name '*.sh' -print0 \
            | xargs -0 -r -n1 bash -n

      - name: Install shfmt and bats
        run: |
          sudo apt-get update
          sudo apt-get install -y --no-install-recommends bats shfmt shellcheck

      - name: ShellCheck
        run: |
          find . -path '*/.git' -prune -o -type f -name '*.sh' -print0 \
            | xargs -0 -r shellcheck -x

      - name: Format check (shfmt)
        run: |
          find . -path '*/.git' -prune -o -type f -name '*.sh' -print0 \
            | xargs -0 -r shfmt -d -i 2 -ci

      - name: Unit tests (bats)
        run: |
          if find . -path '*/.git' -prune -o -type f -name '*.bats' -print -quit | grep -q .; then
            bats tests/
          else
            echo "No .bats test files found."
          fi
```

## GitLab CI configuration

```yaml
shell-qa:
  image: debian:bookworm-slim
  stage: test
  before_script:
    - apt-get update -qq && apt-get install -y -qq --no-install-recommends bash shellcheck shfmt bats findutils
  script:
    - find . -path '*/.git' -prune -o -type f -name '*.sh' -print0 | xargs -0 -r -n1 bash -n
    - find . -path '*/.git' -prune -o -type f -name '*.sh' -print0 | xargs -0 -r shellcheck -x
    - find . -path '*/.git' -prune -o -type f -name '*.sh' -print0 | xargs -0 -r shfmt -d -i 2 -ci
    - bats tests/
```

## Pre-commit configuration

Save as `.pre-commit-config.yaml` and run `pre-commit install`:

```yaml
repos:
  - repo: local
    hooks:
      - id: bash-syntax
        name: bash -n syntax check
        entry: bash -c 'for f in "$@"; do bash -n "$f" || exit 1; done' --
        language: system
        types: [shell]

  - repo: https://github.com/shellcheck-py/shellcheck-py
    rev: v0.10.0.1
    hooks:
      - id: shellcheck
        args: [-x]

  - repo: https://github.com/scop/pre-commit-shfmt
    rev: v3.10.0-1
    hooks:
      - id: shfmt
        args: [-d, -i, "2", -ci]
```

## Makefile targets

```makefile
SHELL_FILES := $(shell find . -path '*/.git' -prune -o -type f -name '*.sh' -print)

.PHONY: shell-syntax shell-lint shell-format shell-test shell-qa

shell-syntax:
	@for f in $(SHELL_FILES); do bash -n "$$f" || exit 1; done

shell-lint:
	shellcheck -x $(SHELL_FILES)

shell-format:
	shfmt -d -i 2 -ci $(SHELL_FILES)

shell-test:
	bats tests/

shell-qa: shell-syntax shell-lint shell-format shell-test
```

## Handling optional tools cleanly

On developer machines where `shellcheck`, `shfmt`, or `bats` may not be installed, use the bundled read-only runner:

```bash
./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope syntax
./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope all
```

Always fail loudly in CI when a required tool is missing rather than silently skipping the check.
