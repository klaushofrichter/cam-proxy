#!/usr/bin/env bash
# Release notes from the commit messages since the previous release (baseline requirement 8,
# kube-setup docs/repository-baseline.md). Canonical copy: kube-setup docs/release-notes/;
# adapted from klaushofrichter/tasker scripts/release-notes.sh. Copy it into a repo as
# scripts/release-notes.sh.
#
#   scripts/release-notes.sh <previous tag or ""> <new tag>
#
# Lists the commits from the previous tag to the new tag, or to HEAD while the new tag
# doesn't exist yet (the release workflow makes the tag with the release). Each commit is its
# subject in bold, with the message body indented below it. Left out: merge commits (the
# main -> production release merges), the bot's housekeeping commits marked [skip ci] (e.g.
# "Clear the changelog after ..."), and trailer lines (Co-Authored-By, Claude-Session,
# Signed-off-by) and the "---------" line GitHub puts between squashed commits. Ends with a compare link. Needs the full history: actions/checkout with
# fetch-depth: 0.
set -euo pipefail
PREV=${1:-}
NEW=${2:-}
END=HEAD
if [ -n "$NEW" ] && git rev-parse -q --verify "refs/tags/$NEW" >/dev/null; then END=$NEW; fi
RANGE=${PREV:+$PREV..}$END

out=""
while read -r sha; do
  [ -n "$sha" ] || continue
  subject=$(git log -1 --format=%s "$sha")
  case "$subject" in *"[skip ci]"*) continue ;; esac
  # Dependabot's bodies are long machine text; its subject ("bump X from 1 to 2") says it all.
  if git log -1 --format=%an "$sha" | grep -qi 'dependabot'; then
    body=""
  else
    body=$(git log -1 --format=%b "$sha" \
      | grep -viE '^(Co-Authored-By|Claude-Session|Signed-off-by):' \
      | grep -vE '^-{5,}$' \
      | cat -s \
      | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' || true)
  fi
  out+="- **${subject}**"$'\n'
  if [ -n "$body" ]; then
    # Indented under the bullet; blank lines kept as paragraph breaks.
    out+=$(printf '%s\n' "$body" | sed -e 's/^/  /' -e 's/^  $//')$'\n'
  fi
done < <(git log --no-merges --reverse --format=%H "$RANGE")

printf '## What changed\n\n'
if [ -n "$out" ]; then printf '%s\n' "$out"; else printf -- '- No changes since the previous release apart from maintenance commits.\n\n'; fi
if [ -n "$PREV" ] && [ -n "$NEW" ]; then
  echo "All commits: https://github.com/${GITHUB_REPOSITORY:?set GITHUB_REPOSITORY=owner/repo}/compare/${PREV}...${NEW}"
fi
