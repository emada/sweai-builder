#!/usr/bin/env bash

# Verify every "N ways/things ... — all N" count in the contract against the
# list it introduces.
#
# `02-quality/06-claim-accuracy.md` tells a product to derive a count rather
# than write it, and `01-operating-model/07-engineering-learning-loop.md`
# requires the learning log's own totals to be derived by a test. The contract
# did not apply either rule to itself: the probe-hygiene list went from four
# entries to five and the two sentences above it had to be edited by hand, with
# nothing to catch the edit that was forgotten.
#
# Usage: 06-tools/check-contract-counts.sh [BOOTSTRAP_DIR]
# Exits non-zero and names every sentence that disagrees with its list.

set -euo pipefail

ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

if [[ ! -f "$ROOT/AGENTS.md" ]]; then
  echo "not a bootstrap directory: $ROOT" >&2
  exit 2
fi

wrong=0
checked=0

# The list a count introduces is the run of `- ` bullets that follows it, after
# any blank line. A count with no list under it is itself a finding: the
# sentence would otherwise be checked against nothing and pass.
while IFS= read -r hit; do
  file="${hit%%:*}"
  rest="${hit#*:}"
  line="${rest%%:*}"

  text=$(sed -n "${line}p" "$file")
  words='one|two|three|four|five|six|seven|eight|nine|ten'
  # Both halves of the sentence, because the edit that forgets one usually
  # remembers the other. A backreference would express this in one pattern;
  # ERE has none, so the two are read separately and compared here.
  stated=$(printf '%s' "$text" | grep -oiE "— all ($words)\b" | head -1 | awk '{print tolower($NF)}')
  lead=$(printf '%s' "$text" | grep -oiE "\b($words) (ways?|things?|reasons?|kinds?)\b" | head -1 |
    awk '{print tolower($1)}')

  [[ -z "$stated" ]] && continue
  checked=$((checked + 1))

  actual=$(awk -v start="$line" '
    NR > start {
      if ($0 ~ /^- /) { found++; next }
      if ($0 ~ /^[[:space:]]*$/) { if (found) exit; next }
      exit
    }
    END { print found + 0 }
  ' "$file")

  spelled=$(awk -v n="$actual" 'BEGIN {
    split("zero one two three four five six seven eight nine ten", w, " ")
    print (n <= 10) ? w[n + 1] : n
  }')

  if [[ "$stated" != "$spelled" ]]; then
    echo "$file:$line: \"all $stated\", the list under it holds $actual"
    wrong=$((wrong + 1))
  elif [[ -n "$lead" && "$lead" != "$spelled" ]]; then
    echo "$file:$line: opens with \"$lead\" and closes with \"all $stated\""
    wrong=$((wrong + 1))
  fi
done < <(grep -rniE '— all (one|two|three|four|five|six|seven|eight|nine|ten)\b' "$ROOT" --include='*.md')

if ((checked == 0)); then
  echo "no counted list found — this check would pass on an empty contract" >&2
  exit 2
fi

if ((wrong > 0)); then
  echo "$wrong of $checked counted list(s) disagree with what follows them" >&2
  exit 1
fi

echo "ok    $checked counted list(s) match their bullets"
