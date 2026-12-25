# Release & Direct API Operations (`gh release`, `gh api`)

Complete reference for GitHub CLI release management, tags, assets, idempotent release workflows,
and direct REST/GraphQL automation via `gh api`.

> **Safety reminder:** Always confirm tag name, target commit/branch, `--draft` / `--prerelease`
> flags, asset paths, and notes before publishing a release. Confirm method, endpoint, and payload
> before running any non-GET `gh api` request. Never delete a release without explicit user
> confirmation.

## Contents

- [List and View Releases](#list-and-view-releases)
- [Create Draft and Published Releases](#create-draft-and-published-releases)
- [Tags, Target Refs, and Release Notes Files](#tags-target-refs-and-release-notes-files)
- [Manage Release Assets and Checksums](#manage-release-assets-and-checksums)
- [Edit, Promote, and Delete Releases](#edit-promote-and-delete-releases)
- [Idempotent Release Creation Patterns](#idempotent-release-creation-patterns)
- [Direct REST API Calls (`gh api`)](#direct-rest-api-calls-gh-api)
- [GraphQL Queries and Pagination](#graphql-queries-and-pagination)
- [See Also](#see-also)

---

## List and View Releases

```bash
# List recent releases (default limit: 30)
gh release list --limit 10

# Exclude drafts or prereleases
gh release list --exclude-drafts --exclude-pre-releases

# JSON output for scripting
gh release list --limit 20 --json tagName,name,isDraft,isPrerelease,publishedAt

# View latest published release
gh release view

# View a specific release by tag
gh release view v1.30.0

# View metadata and assets as JSON
gh release view v1.30.0 --json tagName,name,body,isDraft,isPrerelease,assets,url

# Open release in browser
gh release view v1.30.0 --web
```

---

## Create Draft and Published Releases

Prefer creating a `--draft` release first when notes or binary assets need review before going live.

```bash
# Create a draft release from a notes file (recommended)
gh release create v1.30.0 \
  --title "v1.30.0" \
  --notes-file RELEASE_NOTES.md \
  --draft

# Create a draft release with assets attached
gh release create v1.30.0 \
  --title "v1.30.0" \
  --notes-file RELEASE_NOTES.md \
  --draft \
  dist/app-linux-amd64.tar.gz \
  dist/SHA256SUMS.txt

# Create a prerelease (e.g. RC or beta)
gh release create v1.30.0-rc.1 \
  --title "v1.30.0-rc.1" \
  --notes-file RELEASE_NOTES.md \
  --prerelease

# Publish directly from a verified tag (confirm before executing)
gh release create v1.30.0 \
  --title "v1.30.0" \
  --notes-file RELEASE_NOTES.md \
  --verify-tag
```

Add `--repo owner/repo` when running outside the target repository, and `--hostname <host>` (via
`GH_HOST=<host>`) for GitHub Enterprise Server.

---

## Tags, Target Refs, and Release Notes Files

```bash
# Create release pointing to a specific branch or commit SHA
gh release create v1.30.0 \
  --target main \
  --title "v1.30.0" \
  --notes-file RELEASE_NOTES.md \
  --draft

# Fail if the Git tag does not already exist on the remote
gh release create v1.30.0 --verify-tag --notes-file RELEASE_NOTES.md

# Auto-generate release notes from merged PRs since the previous tag
gh release create v1.30.0 \
  --title "v1.30.0" \
  --generate-notes \
  --notes-start-tag v1.29.0 \
  --draft

# Combine a custom header file with auto-generated notes
gh release create v1.30.0 \
  --title "v1.30.0" \
  --notes-file release-header.md \
  --generate-notes \
  --draft

# Draft notes offline using the repository template
gh release create v1.30.0 \
  --notes-from-tag \
  --draft
```

Use `skills/gh-cli-workflows/templates/release-notes.md` to structure human-facing notes with
highlights, breaking changes, migration guidance, and verification details.

---

## Manage Release Assets and Checksums

```bash
# Generate SHA-256 checksums before uploading
sha256sum dist/*.tar.gz > dist/SHA256SUMS.txt

# Upload assets to an existing release
gh release upload v1.30.0 dist/app-linux-amd64.tar.gz dist/SHA256SUMS.txt

# Replace an existing asset with the same filename (confirm before overwriting)
gh release upload v1.30.0 dist/SHA256SUMS.txt --clobber

# Download all assets from a release
gh release download v1.30.0 --dir ./downloads

# Download matching assets only
gh release download v1.30.0 --pattern "*.tar.gz" --dir ./downloads

# Delete a single asset (confirm before executing)
gh release delete-asset v1.30.0 old-artifact.tar.gz --yes
```

---

## Edit, Promote, and Delete Releases

```bash
# Update title or notes from a file
gh release edit v1.30.0 --title "v1.30.0 — Workspace Install" --notes-file RELEASE_NOTES.md

# Promote a draft release to published (confirm before executing)
gh release edit v1.30.0 --draft=false

# Mark a prerelease as the latest stable release (confirm before executing)
gh release edit v1.30.0 --prerelease=false --latest

# Delete a release (destructive — explicit confirmation required)
gh release delete v1.30.0 --yes

# Delete both release and remote Git tag (destructive — explicit confirmation required)
gh release delete v1.30.0 --cleanup-tag --yes
```

---

## Idempotent Release Creation Patterns

Safe rerun logic prevents partial failures from duplicating or aborting a release workflow:

```bash
TAG="v1.30.0"
NOTES_FILE="RELEASE_NOTES.md"

if gh release view "${TAG}" >/dev/null 2>&1; then
  echo "Release ${TAG} already exists — updating notes in place."
  gh release edit "${TAG}" --title "${TAG}" --notes-file "${NOTES_FILE}"
else
  echo "Creating draft release ${TAG}."
  gh release create "${TAG}" --title "${TAG}" --notes-file "${NOTES_FILE}" --draft
fi
```

For CI pipelines that also verify tags exist before publishing:

```bash
git fetch --tags origin
git rev-parse --verify "refs/tags/${TAG}" >/dev/null
gh release view "${TAG}" --json tagName,isDraft,isPrerelease,url
```

---

## Direct REST API Calls (`gh api`)

Use read-only `GET` calls freely for inspection and scripting. Always confirm HTTP method,
endpoint, and request body before running mutating calls (`-X POST`, `-X PUT`, `-X PATCH`,
`-X DELETE`).

### Release REST Endpoints

```bash
# List releases with pagination
gh api --paginate repos/<owner>/<repo>/releases \
  --jq '.[] | {tag: .tag_name, draft: .draft, prerelease: .prerelease, url: .html_url}'

# Get a specific release by tag
gh api repos/<owner>/<repo>/releases/tags/v1.30.0

# Get latest published release
gh api repos/<owner>/<repo>/releases/latest

# Preview auto-generated release notes without creating a release (POST, read-only effect)
gh api -X POST repos/<owner>/<repo>/releases/generate-notes \
  -f tag_name="v1.30.0" \
  -f previous_tag_name="v1.29.0" \
  --jq '.body'

# Create a draft release via REST API (mutating — confirm before executing)
gh api -X POST repos/<owner>/<repo>/releases \
  -f tag_name="v1.30.0" \
  -f name="v1.30.0" \
  -F draft=true \
  -F prerelease=false \
  -f body="$(cat RELEASE_NOTES.md)"

# Update a release by numeric release ID (mutating — confirm before executing)
gh api -X PATCH repos/<owner>/<repo>/releases/<release-id> \
  -F draft=false
```

### Rate Limits & General Inspection

```bash
# Check REST and GraphQL rate-limit headroom
gh api rate_limit --jq '{core: .resources.core, graphql: .resources.graphql}'

# Query current repo metadata
gh api repos/<owner>/<repo> --jq '{full_name, default_branch, visibility, pushed_at}'

# Download a release asset by asset ID
gh api -H "Accept: application/octet-stream" \
  repos/<owner>/<repo>/releases/assets/<asset-id> > artifact.tar.gz
```

Note: `-f` sends a string field; `-F` converts booleans, integers, and `@file` reads automatically.
Use `--input payload.json` for nested JSON objects.

---

## GraphQL Queries and Pagination

```bash
# Query latest 10 releases via GraphQL
gh api graphql -f query='
  query($owner: String!, $repo: String!) {
    repository(owner: $owner, name: $repo) {
      releases(first: 10, orderBy: {field: CREATED_AT, direction: DESC}) {
        nodes {
          tagName
          name
          isDraft
          isPrerelease
          publishedAt
          url
        }
      }
    }
  }
' -F owner="<owner>" -F repo="<repo>"

# Paginate all open PRs via REST
gh api --paginate 'repos/<owner>/<repo>/pulls?state=open&per_page=100' \
  --jq '.[] | {number, title, head: .head.ref, base: .base.ref}'

# Slurp all paginated pages into a single JSON array before filtering
gh api --paginate --slurp 'repos/<owner>/<repo>/releases?per_page=100' \
  --jq 'add | map({tag: .tag_name, draft: .draft})'
```

---

## See Also

- [`pull-requests.md`](pull-requests.md) — pull request lifecycle and merge flags
- [`workflows.md`](workflows.md) — Actions workflows that build or publish releases
- [`repositories.md`](repositories.md) — repository defaults, visibility, and secrets/variables
- [`troubleshooting.md`](troubleshooting.md) — auth, scope, and rate-limit remediation
- [GitHub REST API — Releases](https://docs.github.com/en/rest/releases/releases)
