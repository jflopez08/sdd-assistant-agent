#!/usr/bin/env bash
#
# Stage 1 changelog helper for sdd-assistant-agent (idempotent)
# Prepends release-notes/RELEASE_NOTES.md into CHANGELOG.md when its version
# token (e.g. [v1.33.0]) is not already present in CHANGELOG.md.
#
# Usage:
#   ./scripts/cleanup.sh [--dry-run]
#
# release-notes/RELEASE_NOTES.md is intentionally preserved — it is
# human-authored content tracked in git.
#
# Example:
#   ./scripts/cleanup.sh
#   ./scripts/cleanup.sh --dry-run   # preview without modifying anything

set -euo pipefail

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

NOTES_FILE="${PROJECT_ROOT}/release-notes/RELEASE_NOTES.md"
CHANGELOG="${PROJECT_ROOT}/CHANGELOG.md"

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

log_info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_dry()     { echo -e "${YELLOW}[DRY-RUN]${NC} $*"; }

# Prepend release-notes/RELEASE_NOTES.md into CHANGELOG.md before the
# first "## [" version entry.
prepend_changelog() {
    if [ ! -f "${NOTES_FILE}" ]; then
        log_warn "${NOTES_FILE} not found — skipping changelog update"
        return
    fi
    if [ ! -f "${CHANGELOG}" ]; then
        log_warn "${CHANGELOG} not found — skipping changelog update"
        return
    fi

    # Find the line number of the first "## [" version heading
    local insert_line
    insert_line=$(grep -n "^## \[" "${CHANGELOG}" | head -1 | cut -d: -f1)

    if [ -z "${insert_line}" ]; then
        log_warn "No existing version entry found in ${CHANGELOG} — appending at end"
        insert_line=$(wc -l < "${CHANGELOG}")
        insert_line=$((insert_line + 1))
    fi

    if "${DRY_RUN}"; then
        log_dry "would prepend ${NOTES_FILE} into ${CHANGELOG} before line ${insert_line}"
        return
    fi

    # Build the new CHANGELOG: header block + blank line + notes + blank line + existing entries
    local header_lines=$((insert_line - 1))
    local tmp
    tmp=$(mktemp)

    head -n "${header_lines}" "${CHANGELOG}"  >  "${tmp}"
    echo ""                                   >> "${tmp}"
    cat "${NOTES_FILE}"                       >> "${tmp}"
    echo ""                                   >> "${tmp}"
    tail -n +"${insert_line}" "${CHANGELOG}"  >> "${tmp}"

    mv "${tmp}" "${CHANGELOG}"
    log_success "Prepended release notes into ${CHANGELOG}"
}

# Extract the bracketed version token (e.g. "[v1.33.0]") from the first
# non-blank line of release-notes/RELEASE_NOTES.md.
extract_notes_version() {
    if [ ! -f "${NOTES_FILE}" ]; then
        return 0
    fi

    local first_line=""
    local line=""
    while IFS= read -r line || [[ -n "${line}" ]]; do
        line="${line%$'\r'}"
        if [[ -n "${line}" ]]; then
            first_line="${line}"
            break
        fi
    done < "${NOTES_FILE}"

    if [[ "${first_line}" =~ (\[v[0-9]+\.[0-9]+\.[0-9]+\]) ]]; then
        printf '%s\n' "${BASH_REMATCH[1]}"
    fi
}

# Return 0 if CHANGELOG.md exists and already contains the version token on a
# "## [" heading line (head entry or any matching heading).
changelog_has_version() {
    local token="$1"
    if [ -z "${token}" ] || [ ! -f "${CHANGELOG}" ]; then
        return 1
    fi
    local escaped_token
    escaped_token="${token//[/\\[}"
    escaped_token="${escaped_token//]/\\]}"
    escaped_token="${escaped_token//./\\.}"
    grep -qE "^## ${escaped_token}( |$)" "${CHANGELOG}"
}

main() {
    log_info "Changelog update helper (idempotent)"
    if "${DRY_RUN}"; then
        log_warn "Dry-run mode — no files will be modified"
    fi
    echo ""

    # Idempotency check: skip validation and prepend when version is already in CHANGELOG.md
    local version_token
    version_token=$(extract_notes_version)
    if [[ -n "${version_token}" ]] && changelog_has_version "${version_token}"; then
        if "${DRY_RUN}"; then
            log_dry "${version_token} is already present in ${CHANGELOG} — would skip validation and prepend"
        else
            log_info "${version_token} is already present in ${CHANGELOG} — skipping validation and prepend"
        fi
        exit 0
    fi

    # Pre-flight: validate release notes format before touching CHANGELOG.md
    if ! "${SCRIPT_DIR}/validate-changelog.sh" "${NOTES_FILE}" "${CHANGELOG}"; then
        echo "CHANGELOG validation failed. Fix the release notes format before running cleanup.sh. See skills/release-prepare/references/changelog-format.md for the required format." >&2
        exit 1
    fi

    prepend_changelog

    echo ""
    if "${DRY_RUN}"; then
        log_info "Dry run complete. Re-run without --dry-run to apply."
    else
        log_success "Cleanup complete. CHANGELOG.md updated."
        log_info "release-notes/RELEASE_NOTES.md preserved."
    fi
}

main "$@"

# Made with Bob
