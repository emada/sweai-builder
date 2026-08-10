#!/usr/bin/env bash

# Publish the mandatory SWEAI Builder semantic-review evidence to GitHub.
#
# Contract:
# - the commit status is published against the exact reviewed head SHA;
# - a pass or fail report is rejected unless it contains the current head SHA,
#   so a review can never be claimed for an obsolete head;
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

if [[ "${ACTION}" != 'pending' && "${ACTION}" != 'pass' && "${ACTION}" != 'fail' ]]; then
  echo 'Usage: publish-claude-review.sh pending|pass|fail [REPORT_FILE] [PR_NUMBER]' >&2
  exit 64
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
  if [[ -z "${REPORT_FILE}" || ! -f "${REPORT_FILE}" ]]; then
    echo 'A review report file is required for pass or fail.' >&2
    exit 1
  fi

  if ! grep -Fq "${head_sha}" "${REPORT_FILE}"; then
    echo "Review report does not identify the current pull-request head ${head_sha}." >&2
    exit 1
  fi
fi

case "${ACTION}" in
  pending)
    github_state='pending'
    verdict='PENDING'
    description='Claude semantic review is pending.'
    ;;
  pass)
    if ! grep -Eiq '^Verdict:[[:space:]]*PASS[[:space:]]*$' "${REPORT_FILE}"; then
      echo 'Pass requires a report containing Verdict: PASS.' >&2
      exit 1
    fi
    github_state='success'
    verdict='PASS'
    description='Claude semantic review passed.'
    ;;
  fail)
    if ! grep -Eiq '^Verdict:[[:space:]]*CHANGES_REQUIRED[[:space:]]*$' "${REPORT_FILE}"; then
      echo 'Fail requires a report containing Verdict: CHANGES_REQUIRED.' >&2
      exit 1
    fi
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
