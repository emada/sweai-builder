#!/usr/bin/env bash

# Publish the mandatory SWEAI Builder semantic-review evidence to GitHub.
#
# Contract:
# - the commit status is published against the exact reviewed head SHA;
# - a pass or fail report is rejected unless its `Reviewed head:` field is the
#   current head, so a verdict reached at an earlier commit can never be
#   published as this head's result;
# - the verdict is read from the first `Verdict:` line and must match the
#   action, so a verdict quoted later in the body cannot override it;
# - the published states are pending, success, and failure;
# - one English pull-request comment is maintained in place through a marker
#   rather than appending unlimited comments;
# - the report file is published verbatim, so it must contain no secrets and no
#   raw internal reasoning.

set -euo pipefail

readonly ACTION="${1:-}"
readonly REPORT_FILE="${2:-}"
readonly EXPLICIT_PR_NUMBER="${3:-}"
readonly STATUS_CONTEXT='SWEAI Review / Claude'
readonly COMMENT_MARKER='<!-- sweai-builder-claude-review -->'

if [[ "${ACTION}" != 'pending' && "${ACTION}" != 'pass' && "${ACTION}" != 'fail' && "${ACTION}" != 'check' ]]; then
  echo 'Usage: publish-claude-review.sh pending|pass|fail [REPORT_FILE] [PR_NUMBER]' >&2
  echo '       publish-claude-review.sh check REPORT_FILE HEAD_SHA pass|fail' >&2
  exit 64
fi

# The verdict must be the one the reviewer reached *for this head*. Searching
# the whole report for the head SHA is not enough: a report whose `Reviewed
# head:` names an earlier commit still mentions the current SHA when it says a
# finding was fixed there, and it would publish a success for a head nobody
# reviewed.
validate_report() {
  local report="$1" expected_head="$2" action="$3" reported_head verdict_line expected_verdict

  if [[ -z "${report}" || ! -f "${report}" ]]; then
    echo 'A review report file is required for pass or fail.' >&2
    return 1
  fi

  # `|| true`: a report with no header must reach the explanatory branch below
  # instead of dying on pipefail. Underscores are preserved; stripping them
  # would turn CHANGES_REQUIRED into a value that never matches.
  reported_head="$(grep -Ei '^[[:space:]]*Reviewed head:' "${report}" 2>/dev/null | head -1 |
    sed -E 's/^[[:space:]]*[Rr]eviewed [Hh]ead:[[:space:]]*//' | tr -d '[:space:]`*' || true)"

  if [[ -z "${reported_head}" ]]; then
    echo "Review report has no 'Reviewed head:' line. The required header is:" >&2
    echo '  Reviewed base: BASE_SHA' >&2
    echo '  Reviewed head: HEAD_SHA' >&2
    echo '  Verdict: PASS | CHANGES_REQUIRED' >&2
    return 1
  fi

  if [[ ! "${reported_head}" =~ ^[0-9a-fA-F]{7,40}$ ]]; then
    echo "Reviewed head '${reported_head}' is not a commit SHA of at least 7 hexadecimal characters." >&2
    return 1
  fi

  if [[ "${expected_head}" != "${reported_head}"* ]]; then
    echo "Review report was written for ${reported_head} but the current head is ${expected_head}." >&2
    echo 'A verdict on an obsolete commit is not evidence. Re-run the reviewer against this head.' >&2
    return 1
  fi

  if [[ "${action}" == 'pass' ]]; then
    expected_verdict='PASS'
  else
    expected_verdict='CHANGES_REQUIRED'
  fi

  # `tr` rather than the ^^ operator: bash 3.2 ships as /bin/bash on macOS and
  # does not support case-modification expansion.
  verdict_line="$(grep -Ei '^[[:space:]]*Verdict:' "${report}" 2>/dev/null | head -1 |
    sed -E 's/^[[:space:]]*[Vv]erdict:[[:space:]]*//' | tr -d '[:space:]`*' |
    tr '[:lower:]' '[:upper:]' || true)"

  if [[ "${verdict_line}" != "${expected_verdict}" ]]; then
    echo "Action '${action}' requires the report verdict to be ${expected_verdict}, found '${verdict_line:-none}'." >&2
    return 1
  fi
}

# `check` validates a report offline so the guard itself can be probed without
# touching GitHub.
if [[ "${ACTION}" == 'check' ]]; then
  if [[ -z "${EXPLICIT_PR_NUMBER}" ]]; then
    echo 'Usage: publish-claude-review.sh check REPORT_FILE HEAD_SHA pass|fail' >&2
    exit 64
  fi
  validate_report "${REPORT_FILE}" "${EXPLICIT_PR_NUMBER}" "${4:-pass}"
  echo "Report is valid for head ${EXPLICIT_PR_NUMBER}."
  exit 0
fi

if ! command -v gh >/dev/null 2>&1 || ! gh auth status >/dev/null 2>&1; then
  echo 'Authenticated GitHub CLI (gh) is required.' >&2
  exit 1
fi

repository="$(gh repo view --json nameWithOwner --jq '.nameWithOwner')"
pr_number="${EXPLICIT_PR_NUMBER}"
if [[ -z "${pr_number}" ]]; then
  pr_number="$(gh pr view --json number --jq '.number')"
fi

head_sha="$(gh pr view "${pr_number}" --json headRefOid --jq '.headRefOid')"
pr_url="$(gh pr view "${pr_number}" --json url --jq '.url')"

if [[ "${ACTION}" == 'pass' || "${ACTION}" == 'fail' ]]; then
  validate_report "${REPORT_FILE}" "${head_sha}" "${ACTION}"
fi

case "${ACTION}" in
  pending)
    github_state='pending'
    verdict='PENDING'
    description='Claude semantic review is pending.'
    ;;
  pass)
    github_state='success'
    verdict='PASS'
    description='Claude semantic review passed.'
    ;;
  fail)
    github_state='failure'
    verdict='CHANGES_REQUIRED'
    description='Claude semantic review requires changes.'
    ;;
esac

gh api \
  --method POST \
  -H 'Accept: application/vnd.github+json' \
  "repos/${repository}/statuses/${head_sha}" \
  -f state="${github_state}" \
  -f context="${STATUS_CONTEXT}" \
  -f description="${description}" \
  -f target_url="${pr_url}" \
  --silent

temporary_body="$(mktemp)"
trap 'rm -f "${temporary_body}"' EXIT

{
  echo "${COMMENT_MARKER}"
  echo '## Claude semantic review'
  echo
  echo "- **Reviewed head:** \`${head_sha}\`"
  echo "- **Verdict:** \`${verdict}\`"
  if [[ -n "${REPORT_FILE}" && -f "${REPORT_FILE}" ]]; then
    echo
    cat "${REPORT_FILE}"
  fi
} > "${temporary_body}"

viewer="$(gh api user --jq '.login')"
comment_id="$({
  gh api --paginate "repos/${repository}/issues/${pr_number}/comments" \
    --jq ".[] | select(.user.login == \"${viewer}\" and (.body | contains(\"${COMMENT_MARKER}\"))) | .id"
} | tail -1)"

if [[ -n "${comment_id}" ]]; then
  gh api \
    --method PATCH \
    "repos/${repository}/issues/comments/${comment_id}" \
    -F body="@${temporary_body}" \
    --silent
else
  gh pr comment "${pr_number}" --body-file "${temporary_body}" >/dev/null
fi

echo "Published ${STATUS_CONTEXT}=${github_state} for ${head_sha}."
