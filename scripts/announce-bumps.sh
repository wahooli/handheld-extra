#!/usr/bin/env bash
# Open an issue with the release notes for each package in $BUMPED whose
# upstream.env sets NOTIFY=yes. Assigning the owner is what sends the mail: a
# bot's commits and issues notify nobody by themselves.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${HERE}"

for pkg in ${BUMPED:-}; do
    NOTIFY=; GITHUB_REPO=; CURRENT=
    # shellcheck source=/dev/null
    source "packages/${pkg}/upstream.env"
    [ "${NOTIFY}" = yes ] || continue
    notes="$(gh release view "${CURRENT}" -R "${GITHUB_REPO}" --json body --jq .body || true)"
    # Upstream's @names must not notify strangers from here.
    notes="$(printf '%s' "${notes:-No release notes.}" | sed 's/@\([A-Za-z0-9]\)/\1/g' | head -c 50000)"
    gh issue create --title "${pkg} ${CURRENT} is on its way to devices" \
        --assignee "${GITHUB_REPOSITORY_OWNER}" \
        --body "$(printf 'Bumped automatically and building now; devices install it with their next update.\n\nhttps://github.com/%s/releases/tag/%s\n\n---\n\n%s\n' \
            "${GITHUB_REPO}" "${CURRENT}" "${notes}")"
done
