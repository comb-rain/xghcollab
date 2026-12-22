#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 2 ]; then
  echo "usage: $0 <ruleset.json> <owner/repo>..." >&2
  exit 2
fi
ruleset="$1"; shift
for repo in "$@"; do
  echo "applying $(basename "$ruleset") to ${repo}"
  gh api --method POST "repos/${repo}/rulesets" --input "$ruleset" >/dev/null
done