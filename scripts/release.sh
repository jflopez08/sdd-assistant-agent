#!/usr/bin/env bash
#
# release.sh — Full release pipeline for sdd-assistant-agent
#
# Runs in order:
#   1. Preflight checks     — clean tree, tag absent, VERSION matches
#   2. Validate             — run ci-validate.sh (all SKILL.md files must pass)
#   3. Version sync         — run sync-skill-versions.sh
#   4. Commit               — commit version sync changes
#   5. Tag                  — create annotated git tag v<VERSION>
#   6. Push tag             — push tag to origin
#   7. GitHub release       — gh release create with RELEASE_NOTES.md
#
# Usage:
#   ./scripts/release.sh [--dry-run] <version>
#   ./scripts/release.sh -h | --help
#
# Flags:
#   --dry-run         Skip commit, tag, push, and release creation steps
#   -h, --help        Print this usage text and exit
#
# Examples:
#   ./scripts/release.sh 1.3.0
#   ./scripts/release.sh --dry-run 1.3.0     # skip commit/tag/push/release
#   DRY_RUN=true ./scripts/release.sh 1.3.0  # skip commit/tag/push/release
#
# Environment variables:
#   DRY_RUN=true      Skip commit, tag, push, and release creation steps
#   GH_HOST           GitHub host (default: github.com)
#   GITHUB_TOKEN      Personal access token for gh CLI authentication (optional)

set -euo pipefail

# ─── Colours ─────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ─── Directories ─────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# ─── Arguments ───────────────────────────────────────────────────────────────
print_usage() {
    cat <<EOF
Usage: $0 [--dry-run] <version>
       $0 -h | --help

Flags:
  --dry-run   Skip commit, tag, push, and release creation steps
  -h, --help  Print this usage text and exit

Examples:
  $0 1.3.0
  $0 --dry-run 1.3.0
  $0 1.3.0 --dry-run
  DRY_RUN=true $0 1.3.0

Environment variables:
  DRY_RUN=true  Skip commit, tag, push, and release creation steps
  GH_HOST       GitHub host (default: github.com)
  GITHUB_TOKEN  Personal access token for gh CLI authentication (optional)
EOF
}

DRY_RUN="${DRY_RUN:-false}"
GH_HOST="${GH_HOST:-github.com}"
VERSION=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        -*)
            echo -e "${RED}[ERROR]${NC}   Unknown flag: $1" >&2
            print_usage >&2
            exit 1
            ;;
        *)
            if [ -n "${VERSION}" ]; then
                echo -e "${RED}[ERROR]${NC}   Unexpected extra argument: $1" >&2
                print_usage >&2
                exit 1
            fi
            VERSION="$1"
            shift
            ;;
    esac
done

if [ -z "${VERSION}" ]; then
    echo -e "${RED}[ERROR]${NC}   Version argument is required." >&2
    print_usage >&2
    exit 1
fi

# Strip leading 'v' if provided; tag will always be created as "v$VERSION"
VERSION="${VERSION#v}"
TAG="v${VERSION}"

# ─── Helpers ─────────────────────────────────────────────────────────────────
log_info()    { echo -e "${BLUE}[INFO]${NC}    $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}    $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC}   $*" >&2; }
log_step()    {
    echo ""
    echo -e "${BLUE}══════════════════════════════════════════${NC}"
    echo -e "${BLUE} $*${NC}"
    echo -e "${BLUE}══════════════════════════════════════════${NC}"
}

die() {
    log_error "$*"
    exit 1
}

# ─── Step 0: Preflight ───────────────────────────────────────────────────────
preflight() {
    log_step "Preflight checks"

    command -v git >/dev/null 2>&1 || die "git not found in PATH"

    # Confirm working tree has no staged or modified tracked files
    local dirty
    dirty=$(git -C "${PROJECT_ROOT}" status --porcelain | grep -E '^[MADRCU]' || true)
    if [ -n "${dirty}" ]; then
        die "Working tree has uncommitted changes. Commit or stash before releasing."
    fi

    # Ensure the tag does not already exist
    if git -C "${PROJECT_ROOT}" rev-parse "${TAG}" >/dev/null 2>&1; then
        die "Tag ${TAG} already exists. Delete it first if you want to re-release."
    fi

    # Check VERSION file
    if [ ! -f "${PROJECT_ROOT}/VERSION" ]; then
        die "VERSION file not found at ${PROJECT_ROOT}/VERSION"
    fi

    local file_version
    file_version=$(cat "${PROJECT_ROOT}/VERSION" | tr -d '[:space:]')
    if [ "${file_version}" != "${VERSION}" ]; then
        log_warn "VERSION file contains '${file_version}' but you are releasing '${VERSION}'."
        log_warn "Update VERSION before releasing to keep the source of truth in sync."
        if "${DRY_RUN}"; then
            log_warn "[DRY_RUN] Skipping prompt — continuing with version mismatch."
        else
            read -r -p "Continue anyway? [y/N] " _confirm
            [[ "${_confirm}" =~ ^[Yy]$ ]] || die "Aborted."
        fi
    fi

    log_success "Preflight passed"
}

# ─── Step 1: Version sync ────────────────────────────────────────────────────
# Version sync runs before validate so that validate sees up-to-date versions.
run_sync() {
    log_step "Step 1 / 5 — Version sync"
    if "${DRY_RUN}"; then
        "${SCRIPT_DIR}/sync-skill-versions.sh" --dry-run || {
            log_error "sync-skill-versions.sh --dry-run failed"
            exit 2
        }
        log_warn "[DRY_RUN] sync-skill-versions.sh ran in dry-run mode — no SKILL.md files were modified"
    else
        "${SCRIPT_DIR}/sync-skill-versions.sh" || {
            log_error "sync-skill-versions.sh failed"
            exit 2
        }
        log_success "sync-skill-versions.sh finished — all SKILL.md files updated to ${VERSION}"
    fi
}

# ─── Step 2: Validate ────────────────────────────────────────────────────────
run_validate() {
    log_step "Step 2 / 5 — Metadata validation (ci-validate.sh)"
    "${SCRIPT_DIR}/ci-validate.sh"
    log_success "ci-validate.sh passed — all SKILL.md files are valid"
}

# ─── Step 3: Commit ──────────────────────────────────────────────────────────
commit_sync() {
    log_step "Step 3 / 5 — Commit version sync"

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run: git add 'skills/*/SKILL.md' VERSION && git commit -m 'chore: sync skill versions to ${TAG}'"
        return
    fi

    cd "${PROJECT_ROOT}"

    # Only stage SKILL.md files and VERSION — nothing else
    git add $(find skills -name 'SKILL.md' -not -path './.git/*' | sort) VERSION

    # Check if there is anything to commit (sync may be a no-op if already at this version)
    if git diff --cached --quiet; then
        log_warn "No changes to commit (SKILL.md files already at version ${VERSION})"
        return
    fi

    git commit -m "chore: sync skill versions to ${TAG}"
    log_success "Committed version sync"
}

# ─── Step 4: Tag ─────────────────────────────────────────────────────────────
create_tag() {
    log_step "Step 4 / 5 — Create annotated git tag ${TAG}"

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run: git tag -a '${TAG}' -m 'Release ${TAG}'"
        return
    fi

    git -C "${PROJECT_ROOT}" tag -a "${TAG}" -m "Release ${TAG}"
    log_success "Created tag ${TAG}"
}

# ─── Step 5: Push tag ────────────────────────────────────────────────────────
push_tag() {
    log_step "Step 5 / 5 — Push tag ${TAG} to origin"

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run: git push origin '${TAG}'"
        return
    fi

    git -C "${PROJECT_ROOT}" push origin "${TAG}" || {
        log_error "git push origin ${TAG} failed"
        exit 3
    }
    log_success "Pushed tag ${TAG} to origin"
}

# ─── GitHub release ──────────────────────────────────────────────────────────
create_gh_release() {
    log_step "Create GitHub release ${TAG}"

    # Determine notes file
    local notes_file="${PROJECT_ROOT}/release-notes/RELEASE_NOTES.md"
    local notes_flag=()
    if [ -f "${notes_file}" ]; then
        notes_flag=(--notes-file "${notes_file}")
    else
        log_warn "No release-notes/RELEASE_NOTES.md found — release will use auto-generated notes"
        notes_flag=(--generate-notes)
    fi

    local gh_cmd=(
        gh release create "${TAG}"
        --title "Release ${TAG}"
        "${notes_flag[@]}"
    )

    if [ -n "${GITHUB_TOKEN:-}" ]; then
        export GITHUB_TOKEN="${GITHUB_TOKEN}"
    fi

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run:"
        log_warn "  GH_HOST=${GH_HOST} ${gh_cmd[*]}"
        return
    fi

    if ! command -v gh >/dev/null 2>&1; then
        log_warn "gh CLI not found. To publish the release manually, run:"
        echo ""
        echo "  GH_HOST=${GH_HOST} gh release create ${TAG} \\"
        echo "    --title 'Release ${TAG}' \\"
        if [ -f "${notes_file}" ]; then
            echo "    --notes-file release-notes/RELEASE_NOTES.md"
        else
            echo "    --generate-notes"
        fi
        echo ""
        return
    fi

    if GH_HOST="${GH_HOST}" gh release view "${TAG}" >/dev/null 2>&1; then
        log_warn "GitHub release ${TAG} already exists — skipping creation"
        return
    fi

    if ! GH_HOST="${GH_HOST}" "${gh_cmd[@]}"; then
        if GH_HOST="${GH_HOST}" gh release view "${TAG}" >/dev/null 2>&1; then
            log_warn "GitHub release ${TAG} was created concurrently (e.g. by GitHub Actions) — continuing"
            return
        fi
        log_error "gh release create failed"
        exit 4
    fi
    log_success "GitHub release ${TAG} created"
}

# ─── Summary ─────────────────────────────────────────────────────────────────
print_summary() {
    echo ""
    log_step "Release ${TAG} complete"
    echo "  Tag:     ${TAG}"
    echo "  Version: ${VERSION}"
    echo ""
    echo "Next steps:"
    echo "  1. Verify the release on GitHub: https://${GH_HOST}"
    echo "  2. Run ./scripts/cleanup.sh to update CHANGELOG.md."
    echo ""
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    log_info "release.sh — release pipeline for sdd-assistant-agent"
    log_info "Version: ${TAG}"
    if "${DRY_RUN}"; then
        log_warn "DRY_RUN=true — commit/tag/push/release steps will be skipped"
    fi
    echo ""

    cd "${PROJECT_ROOT}"

    preflight
    run_sync
    run_validate
    commit_sync
    create_tag
    push_tag
    create_gh_release
    print_summary
}

main "$@"

# Made with Bob
