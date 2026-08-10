#!/usr/bin/env bash

# Negative probes for the review-report guard.
#
# The guard decides whether a semantic-review verdict may be published against a
# pull-request head. Its whole job is refusing a verdict that belongs to another
# commit, so it is probed offline through the `check` action and never touches
# GitHub.
#
# Probe 2 is a regression test. The original guard searched the whole report for
# the head SHA, so a report whose `Reviewed head:` named an earlier commit but
# which mentioned the current SHA in a "fixed at" line published a success for a
# head nobody had reviewed.

set -uo pipefail

PUBLISHER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/publish-claude-review.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

PASS=0
FAIL=0
ok() { printf '  PASS  %s\n' "$1"; PASS=$((PASS + 1)); }
no() { printf '  FAIL  %s — %s\n' "$1" "${2:-}"; FAIL=$((FAIL + 1)); }

HEAD='01fd87a2ed5c57d1a83895caad75cd4a2850509f'
OLD='2cfa559a283ab0927b6189f5e6ea5c0131d9b8df'
BASE='aaaaaaa1111111111111111111111111111111111'

# report FILE REVIEWED_HEAD VERDICT [EXTRA_BODY]
report() {
  local file="${WORK}/$1"
  cat > "${file}" <<EOF
Reviewed base: ${BASE}
Reviewed head: $2
Verdict: $3

${4:-No findings.}
EOF
  printf '%s' "${file}"
}

check() { bash "${PUBLISHER}" check "$1" "$2" "${3:-pass}" >/dev/null 2>&1; }

echo '--- probe 1: a report for the current head is accepted ---'
R="$(report current.md "${HEAD}" PASS)"
check "${R}" "${HEAD}" pass && ok 'accepts a PASS whose reviewed head is the current head' || no 'accepts valid report'

echo
echo '--- probe 2: REGRESSION — a stale verdict that merely mentions the head is refused ---'
R="$(report stale.md "${OLD}" PASS "No findings.

One P3 was fixed at ${HEAD} after this review.")"
if check "${R}" "${HEAD}" pass; then
  no 'refuses a verdict reached at an earlier commit' 'published a PASS for an unreviewed head'
else
  ok 'refuses a verdict reached at an earlier commit'
fi
out="$(bash "${PUBLISHER}" check "${R}" "${HEAD}" pass 2>&1)"
grep -q 'A verdict on an obsolete commit is not evidence' <<< "${out}" && ok 'names the obsolete-commit reason' || no 'obsolete reason' "${out}"
grep -q "written for ${OLD}" <<< "${out}" && ok 'reports which commit was actually reviewed' || no 'names reviewed commit'

echo
echo '--- probe 3: an abbreviated reviewed head is accepted only as a prefix of this head ---'
R="$(report abbrev.md "${HEAD:0:7}" PASS)"
check "${R}" "${HEAD}" pass && ok 'accepts a 7-character abbreviation of the current head' || no 'abbreviation accepted'
R="$(report short.md "${HEAD:0:5}" PASS)"
check "${R}" "${HEAD}" pass && no 'refuses an abbreviation shorter than 7 characters' 'accepted' || ok 'refuses an abbreviation shorter than 7 characters'
R="$(report otherprefix.md "${OLD:0:8}" PASS)"
check "${R}" "${HEAD}" pass && no 'refuses an abbreviation of a different commit' 'accepted' || ok 'refuses an abbreviation of a different commit'

echo
echo '--- probe 4: a missing or malformed header is refused ---'
printf 'Verdict: PASS\n\nNo findings.\n' > "${WORK}/noheader.md"
check "${WORK}/noheader.md" "${HEAD}" pass && no 'refuses a report with no Reviewed head line' 'accepted' || ok 'refuses a report with no Reviewed head line'
out="$(bash "${PUBLISHER}" check "${WORK}/noheader.md" "${HEAD}" pass 2>&1)"
grep -q 'Reviewed head:' <<< "${out}" && ok 'prints the required header' || no 'prints required header'
R="$(report notasha.md 'the-current-head' PASS)"
check "${R}" "${HEAD}" pass && no 'refuses a non-SHA reviewed head' 'accepted' || ok 'refuses a non-SHA reviewed head'

echo
echo '--- probe 5: the verdict must match the action ---'
R="$(report wrongverdict.md "${HEAD}" CHANGES_REQUIRED)"
check "${R}" "${HEAD}" pass && no 'refuses pass when the report requires changes' 'accepted' || ok 'refuses pass when the report requires changes'
R="$(report passverdict.md "${HEAD}" PASS)"
check "${R}" "${HEAD}" fail && no 'refuses fail when the report passed' 'accepted' || ok 'refuses fail when the report passed'
R="$(report changes.md "${HEAD}" CHANGES_REQUIRED)"
check "${R}" "${HEAD}" fail && ok 'accepts a CHANGES_REQUIRED report for fail' || no 'accepts valid fail report'

echo
echo '--- probe 6: a verdict elsewhere in the body does not override the header ---'
R="$(report buried.md "${HEAD}" CHANGES_REQUIRED "P1 finding.

Verdict: PASS was reached in an earlier round.")"
check "${R}" "${HEAD}" pass && no 'reads the first Verdict line, not any later mention' 'accepted' || ok 'reads the first Verdict line, not any later mention'

echo
echo '--- probe 7: a missing report file is refused ---'
check "${WORK}/does-not-exist.md" "${HEAD}" pass && no 'refuses a missing report file' 'accepted' || ok 'refuses a missing report file'

echo
echo '--- probe 8: check never contacts GitHub ---'
R="$(report offline.md "${HEAD}" PASS)"
PATH=/usr/bin:/bin bash "${PUBLISHER}" check "${R}" "${HEAD}" pass >/dev/null 2>&1 &&
  ok 'validates with gh absent from PATH' || no 'offline validation' 'needed gh'

echo
echo "RESULT: ${PASS} passed, ${FAIL} failed"
[[ ${FAIL} -eq 0 ]]
