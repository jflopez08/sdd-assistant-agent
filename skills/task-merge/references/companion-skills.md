# Companion skills

These skills extend `task-merge` at specific pipeline phases. Activate the relevant skill before
carrying out the work described in each entry.

---

## Contents

- [git-workflows](#git-workflows)
- [github-cli](#github-cli)
- [qa-go](#qa-go)
- [qa-rust](#qa-rust)
- [qa-python](#qa-python)
- [release-prepare](#release-prepare)
- [release-publish](#release-publish)

---

## git-workflows

**When to invoke:** Activate during Phase 4 (rebase and push) when you need guidance on local Git
operations — rebasing the feature branch onto `main`, resolving rebase conflicts interactively, or
applying safe force-push patterns. Also use for general branch hygiene tasks: cleaning up stale
local branches, validating commit message format, or understanding branching strategy conventions.

**Pipeline phase:** Phase 4 — Rebase Locally, then Merge via GitHub API

**Example invocation patterns:**
- "I have a rebase conflict in Phase 4 — what should I do?"
- "Run `git-workflows` to check the branch hygiene before the merge."
- "Validate this commit message against the Conventional Commits spec."

---

## github-cli

**When to invoke:** Activate when interacting with GitHub through the `gh` CLI — fetching PR
status, reviewing PR metadata, executing the merge via `gh pr merge`, or diagnosing a failed
`--force-with-lease` push. Also use when `gh` is unavailable and you need the manual fallback
sequence, or when the PR state (open vs. merged vs. closed) is ambiguous after merge.

**Pipeline phase:** Phase 1 (surface PR details), Phase 4 (merge via `gh pr merge --rebase`),
Phase 5 (confirm PR state)

**Example invocation patterns:**
- "Use `github-cli` to fetch the current PR state for this branch."
- "Activate `github-cli` — `gh` is not authenticated and I need to fall back to a manual merge."
- "Show the PR URL and number for the current feature branch."

---

## qa-go

**When to invoke:** Activate when the repository uses Go and the Phase 2 test suite needs to be
re-run as part of the review. Use this skill to run `go test ./...`, interpret test output, and
confirm that no regressions were introduced by the feature branch.

**Pipeline phase:** Phase 2 — Thorough Code Review (Tests dimension)

**Example invocation patterns:**
- "Run `qa-go` to re-confirm the test suite is green before approving the merge."
- "The Phase 2 test check was skipped — use `qa-go` to run `go test ./...` now."

---

## qa-rust

**When to invoke:** Activate when the repository uses Rust and the Phase 2 test suite needs to be
re-run as part of the review. Use this skill to run `cargo test`, interpret test output, and
confirm that no regressions were introduced by the feature branch.

**Pipeline phase:** Phase 2 — Thorough Code Review (Tests dimension)

**Example invocation patterns:**
- "Run `qa-rust` to verify the test suite passes before merging."
- "Re-run `cargo test` via `qa-rust` — there were new Rust files in the diff."

---

## qa-python

**When to invoke:** Activate when the repository uses Python and the Phase 2 test suite needs to
be re-run as part of the review. Use this skill to run `pytest` (or the project's configured test
command), interpret output, and confirm no regressions were introduced.

**Pipeline phase:** Phase 2 — Thorough Code Review (Tests dimension)

**Example invocation patterns:**
- "Run `qa-python` to confirm the Python test suite is green before the merge gate."
- "Activate `qa-python` — there are new `.py` files in the diff that need test coverage checked."

---

## release-prepare

**When to invoke:** Activate after a successful merge when the merged task completes a workstream
or milestone and a new release should be prepared. Use this skill to analyse the git history since
the last tag, determine the next semantic version, and draft `release-notes/RELEASE_NOTES.md`.

**Pipeline phase:** Post-Phase 5 (after merge is confirmed)

**Example invocation patterns:**
- "The merge is done and this workstream is complete — run `release-prepare` to draft release notes."
- "Activate `release-prepare` to decide whether this merge warrants a patch, minor, or major bump."
- "What version should come after the last tag? Use `release-prepare`."

---

## release-publish

**When to invoke:** Activate after `release-prepare` has produced `release-notes/RELEASE_NOTES.md`
and the version has been agreed. This skill executes the full mechanical release pipeline: git tag,
build, package, GitHub release creation, and cleanup.

**Pipeline phase:** Post-Phase 5 (after `release-prepare` is complete and the version is confirmed)

**Example invocation patterns:**
- "Notes are ready and the version is confirmed — run `release-publish v1.15.0`."
- "Tag and publish the release using `release-publish`."
- "Cut the release now that the merge is on `main`."
