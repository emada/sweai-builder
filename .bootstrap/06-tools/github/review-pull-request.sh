#!/usr/bin/env bash

set -euo pipefail

readonly COMMAND="${1:-unresolved}"
readonly ARGUMENT="${2:-}"
readonly OPTIONAL_PR="${3:-}"
readonly OPTIONAL_REPOSITORY="${4:-}"
readonly API_VERSION="${GITHUB_API_VERSION:-2026-03-10}"

usage() {
  cat <<'EOF'
Usage:
  review-pull-request.sh list [PR_NUMBER] [OWNER/REPO]
  review-pull-request.sh unresolved [PR_NUMBER] [OWNER/REPO]
  review-pull-request.sh request-copilot [PR_NUMBER] [OWNER/REPO]
  review-pull-request.sh reply COMMENT_DATABASE_ID "BODY" [PR_NUMBER] [OWNER/REPO]
  review-pull-request.sh resolve THREAD_NODE_ID

Defaults to the pull request for the current branch and the current repository.
Resolving a thread is a state-changing operation. Do it only after the finding has
been fixed, disproven with evidence, or explicitly deferred under approved policy.
EOF
}

if [[ "${COMMAND}" == '-h' || "${COMMAND}" == '--help' || "${COMMAND}" == 'help' ]]; then
  usage
  exit 0
fi

if ! command -v gh >/dev/null 2>&1; then
  echo 'GitHub CLI (gh) is required.' >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo 'GitHub CLI is not authenticated.' >&2
  exit 1
fi

repository_for() {
  local explicit_repository="${1:-}"

  if [[ -n "${explicit_repository}" ]]; then
    printf '%s\n' "${explicit_repository}"
  else
    gh repo view --json nameWithOwner --jq '.nameWithOwner'
  fi
}

pr_for() {
  local explicit_pr="${1:-}"

  if [[ -n "${explicit_pr}" ]]; then
    printf '%s\n' "${explicit_pr}"
  else
    gh pr view --json number --jq '.number'
  fi
}

query_threads() {
  local filter="${1}"
  local pr_number="${2}"
  local repository="${3}"
  local owner="${repository%%/*}"
  local name="${repository#*/}"

  if [[ "${repository}" != */* ]]; then
    echo 'Repository must use OWNER/REPO form.' >&2
    exit 1
  fi

  # GraphQL variables are expanded by GitHub, not by the shell.
  # shellcheck disable=SC2016
  gh api graphql \
    --paginate \
    --slurp \
    -F owner="${owner}" \
    -F name="${name}" \
    -F number="${pr_number}" \
    -f query='query($owner:String!,$name:String!,$number:Int!,$endCursor:String){repository(owner:$owner,name:$name){pullRequest(number:$number){headRefOid reviewThreads(first:100,after:$endCursor){totalCount pageInfo{hasNextPage endCursor} nodes{id isResolved isOutdated path line comments(first:100){nodes{databaseId author{login}body url createdAt}}}}}}}' \
    --jq ".[0].data.repository.pullRequest as \$first | {headRefOid: \$first.headRefOid, totalCount: \$first.reviewThreads.totalCount, threads: [.[].data.repository.pullRequest.reviewThreads.nodes[] ${filter} | {id, isResolved, isOutdated, path, line, comments: [.comments.nodes[] | {databaseId, author: .author.login, body, url, createdAt}]}]}"
}

case "${COMMAND}" in
  list)
    pr_number="$(pr_for "${ARGUMENT}")"
    repository="$(repository_for "${OPTIONAL_PR}")"
    query_threads '' "${pr_number}" "${repository}"
    ;;
  unresolved)
    pr_number="$(pr_for "${ARGUMENT}")"
    repository="$(repository_for "${OPTIONAL_PR}")"
    query_threads '| select(.isResolved == false)' "${pr_number}" "${repository}"
    ;;
  request-copilot)
    pr_number="$(pr_for "${ARGUMENT}")"
    repository="$(repository_for "${OPTIONAL_PR}")"
    gh api \
      --method POST \
      -H 'Accept: application/vnd.github+json' \
      -H "X-GitHub-Api-Version: ${API_VERSION}" \
      "repos/${repository}/pulls/${pr_number}/requested_reviewers" \
      -f 'reviewers[]=copilot-pull-request-reviewer[bot]'
    ;;
  reply)
    comment_id="${ARGUMENT}"
    body="${OPTIONAL_PR}"
    pr_number="$(pr_for "${OPTIONAL_REPOSITORY}")"
    repository="$(repository_for "${5:-}")"

    if [[ -z "${comment_id}" || -z "${body}" ]]; then
      usage >&2
      exit 2
    fi

    gh api \
      --method POST \
      -H 'Accept: application/vnd.github+json' \
      -H "X-GitHub-Api-Version: ${API_VERSION}" \
      "repos/${repository}/pulls/${pr_number}/comments/${comment_id}/replies" \
      -f body="${body}"
    ;;
  resolve)
    thread_id="${ARGUMENT}"

    if [[ -z "${thread_id}" ]]; then
      usage >&2
      exit 2
    fi

    # GraphQL variables are expanded by GitHub, not by the shell.
    # shellcheck disable=SC2016
    gh api graphql \
      -F thread="${thread_id}" \
      -f query='mutation($thread:ID!){resolveReviewThread(input:{threadId:$thread}){thread{id isResolved}}}' \
      --jq '.data.resolveReviewThread.thread'
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
