#!/usr/bin/env bash
# List the PRs merged since a tag, one JSON object per line, oldest first:
#   {"author":"…","labels":["…"],"number":1,"title":"…","url":"…"}
#
# Usage:   collect-prs.sh [<last-tag>]     (default: latest tag reachable from HEAD)
# Offline: COLLECT_PRS_FIXTURE=<file> collect-prs.sh   prints the file, no git or gh needed.
set -euo pipefail

if [[ -n "${COLLECT_PRS_FIXTURE:-}" ]]; then
  cat "$COLLECT_PRS_FIXTURE"
  exit 0
fi

command -v gh >/dev/null || { echo "collect-prs: the gh CLI is required" >&2; exit 2; }

tag="${1:-$(git describe --tags --abbrev=0)}"

# The PRs that shipped are the ones whose merge commit sits between the tag and HEAD.
shas="$(git rev-list "${tag}..HEAD" | tr '\n' ' ')"

prs="$(SHAS="$shas" gh pr list --state merged --limit 200 \
  --json number,title,url,labels,author,mergeCommit \
  --jq '($ENV.SHAS | split(" ")) as $shas
        | [ .[] | select(.mergeCommit.oid as $sha | $shas | index($sha))
            | {number, title, url, labels: [.labels[].name], author: .author.login} ]
        | sort_by(.number) | .[]')"

if [[ -n "$prs" ]]; then printf '%s\n' "$prs"; fi
echo "collect-prs: $(printf '%s' "$prs" | grep -c . || true) PR(s) merged since ${tag}" >&2
