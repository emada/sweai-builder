#!/usr/bin/env bash

set -euo pipefail

readonly RULESET_NAME='SWEAI Builder: protect default branch'
export RULESET_NAME
readonly RULESET_FILE="${1:-.github/rulesets/protect-main.json}"
readonly EXPLICIT_REPOSITORY="${2:-}"
readonly API_VERSION="${GITHUB_API_VERSION:-2026-03-10}"

if ! command -v gh >/dev/null 2>&1; then
  echo 'GitHub CLI (gh) is required.' >&2
  exit 1
fi

if [[ ! -f "${RULESET_FILE}" ]]; then
  echo "Ruleset desired-state file not found: ${RULESET_FILE}" >&2
  exit 1
fi

desired_copilot_review='false'
if grep -Eq '"type"[[:space:]]*:[[:space:]]*"copilot_code_review"' "${RULESET_FILE}"; then
  desired_copilot_review='true'
fi

if ! gh auth status >/dev/null 2>&1; then
  echo 'GitHub CLI is not authenticated. Run gh auth login in an authorized session.' >&2
  exit 1
fi

repository="${EXPLICIT_REPOSITORY}"
if [[ -z "${repository}" ]]; then
  repository="$(gh repo view --json nameWithOwner --jq '.nameWithOwner')"
fi

if [[ "${repository}" != */* ]]; then
  echo 'Repository must use OWNER/REPO form.' >&2
  exit 1
fi

existing_id="$(
  gh api \
    --paginate \
    -H 'Accept: application/vnd.github+json' \
    -H "X-GitHub-Api-Version: ${API_VERSION}" \
    "repos/${repository}/rulesets" \
    --jq '.[] | select(.name == env.RULESET_NAME) | .id'
)"

if [[ "${existing_id}" == *$'\n'* ]]; then
  echo "Multiple rulesets named '${RULESET_NAME}' exist in ${repository}; resolve duplicates first." >&2
  exit 1
fi

if [[ -n "${existing_id}" ]]; then
  method='PUT'
  endpoint="repos/${repository}/rulesets/${existing_id}"
  action='updated'
else
  method='POST'
  endpoint="repos/${repository}/rulesets"
  action='created'
fi

gh api \
  --method "${method}" \
  -H 'Accept: application/vnd.github+json' \
  -H "X-GitHub-Api-Version: ${API_VERSION}" \
  "${endpoint}" \
  --input "${RULESET_FILE}" \
  --silent

if [[ -z "${existing_id}" ]]; then
  existing_id="$(
    gh api \
      -H 'Accept: application/vnd.github+json' \
      -H "X-GitHub-Api-Version: ${API_VERSION}" \
      "repos/${repository}/rulesets" \
      --jq '.[] | select(.name == env.RULESET_NAME) | .id'
  )"
fi

if [[ -z "${existing_id}" ]]; then
  echo 'Ruleset apply returned without a verifiable live ruleset.' >&2
  exit 1
fi

live_summary="$(
  gh api \
    -H 'Accept: application/vnd.github+json' \
    -H "X-GitHub-Api-Version: ${API_VERSION}" \
    "repos/${repository}/rulesets/${existing_id}" \
    --jq '{id, name, enforcement, target, rule_types: [.rules[].type], copilot_review: [.rules[] | select(.type == "copilot_code_review") | .parameters], required_status_contexts: [.rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context], html_url: ._links.html.href}'
)"

verified_id="$(
  gh api \
    -H 'Accept: application/vnd.github+json' \
    -H "X-GitHub-Api-Version: ${API_VERSION}" \
    "repos/${repository}/rulesets/${existing_id}" \
    --jq 'select(.name == env.RULESET_NAME and .enforcement == "active" and .target == "branch" and ([.rules[].type] | index("deletion") != null) and ([.rules[].type] | index("non_fast_forward") != null) and ([.rules[].type] | index("pull_request") != null)) | .id'
)"

if [[ "${verified_id}" != "${existing_id}" ]]; then
  echo 'Live ruleset did not satisfy the baseline protection assertions.' >&2
  exit 1
fi

if [[ "${desired_copilot_review}" == 'true' ]]; then
  verified_copilot_review="$(
    gh api \
      -H 'Accept: application/vnd.github+json' \
      -H "X-GitHub-Api-Version: ${API_VERSION}" \
      "repos/${repository}/rulesets/${existing_id}" \
      --jq 'select([.rules[].type] | index("copilot_code_review") != null) | .id'
  )"

  if [[ "${verified_copilot_review}" != "${existing_id}" ]]; then
    echo 'Desired automatic Copilot review rule was not present in the live ruleset.' >&2
    exit 1
  fi
fi

echo "Ruleset ${action}, read back, and baseline-verified for ${repository}:"
echo "${live_summary}"
