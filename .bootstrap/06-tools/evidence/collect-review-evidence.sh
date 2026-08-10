#!/usr/bin/env bash

# Collect a fixed-schema evidence packet for the mandatory semantic reviewer.
#
# The reviewer must start from the same packet every round. When the lead agent
# assembles context ad hoc, round 3 and round 5 are not comparable and the
# review cannot be reconstructed afterwards. This collector runs allowlisted
# read-only commands and writes a known directory before any model is involved.
#
# It gathers evidence. It does not judge, and it never invokes a model.
#
# Usage:
#   collect-review-evidence.sh [BASE_REF] [--cwd DIR] [--output DIR]
#
# BASE_REF defaults to origin/HEAD, then origin/main, then main.
#
# Output: OUTPUT_DIR/<head-sha>/
#   manifest.json      schema, base, head, generation time, inventory
#   commits.txt        base..head, oldest first
#   changed-files.txt  paths changed between base and head
#   diff.patch         the actual base-to-head diff
#   gates.json         derived gate evidence, when present and current
#   submodule.json     .ai-engineering installation integrity
#   checks.json        provider check status for the head, when reachable
#   artifacts.json     which approved product artifacts exist, by path
#   dependency-update.json     when the .ai-engineering gitlink moved
#   dependency-commits.txt     the engine commits that move introduced
#   dependency-update.patch    the engine diff behind the one-line pointer move

set -euo pipefail

CWD='.'
OUTPUT_ROOT='review-evidence'
BASE_REF=''

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cwd) CWD="${2:?--cwd requires a directory}"; shift 2 ;;
    --output) OUTPUT_ROOT="${2:?--output requires a directory}"; shift 2 ;;
    -h|--help) sed -n '3,25p' "${BASH_SOURCE[0]}"; exit 0 ;;
    --*) echo "Unknown argument: $1" >&2; exit 64 ;;
    *) BASE_REF="$1"; shift ;;
  esac
done

cd "${CWD}"

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo 'Not a Git repository. Review evidence must describe a commit.' >&2
  exit 1
fi

head_sha="$(git rev-parse HEAD)"
head_branch="$(git rev-parse --abbrev-ref HEAD)"

resolve_base() {
  local candidate
  for candidate in "$@"; do
    if git rev-parse --verify --quiet "${candidate}^{commit}" >/dev/null; then
      git merge-base "${candidate}" HEAD 2>/dev/null && return 0
    fi
  done
  return 1
}

# An explicit base is honoured or refused. Falling back to a different ref
# would produce a packet describing a comparison the caller did not request.
if [[ -n "${BASE_REF}" ]]; then
  base_sha="$(resolve_base "${BASE_REF}" || true)"
  if [[ -z "${base_sha}" ]]; then
    echo "Base ref '${BASE_REF}' does not resolve to a commit in this repository." >&2
    echo 'Refusing to substitute a different base.' >&2
    exit 1
  fi
else
  base_sha="$(resolve_base 'origin/HEAD' 'origin/main' 'main' || true)"
  if [[ -z "${base_sha}" ]]; then
    echo 'Could not resolve a base commit from origin/HEAD, origin/main, or main.' >&2
    echo 'Pass BASE_REF explicitly.' >&2
    exit 1
  fi
fi

if [[ "${base_sha}" == "${head_sha}" ]]; then
  echo "Base and head are the same commit (${head_sha}); there is no diff to review." >&2
  exit 1
fi

out="${OUTPUT_ROOT}/${head_sha}"
mkdir -p "${out}"

git log --reverse --format='%H%x09%an%x09%ad%x09%s' --date=iso-strict "${base_sha}..HEAD" > "${out}/commits.txt"
git diff --name-only "${base_sha}...HEAD" > "${out}/changed-files.txt"
git diff "${base_sha}...HEAD" > "${out}/diff.patch"

# Gate evidence is copied only when it describes this exact head. Stale gate
# results in a review packet are worse than absent ones.
gates_state='absent'
if [[ -f evidence.json ]]; then
  if command -v node >/dev/null 2>&1 &&
    node -e "process.exit(require('./evidence.json').commit === '${head_sha}' ? 0 : 1)" 2>/dev/null; then
    cp evidence.json "${out}/gates.json"
    gates_state='current'
  else
    gates_state='stale'
  fi
fi

# Installation integrity, so the reviewer does not have to derive it.
submodule_mode="$(git ls-files --stage -- .ai-engineering 2>/dev/null | awk 'NR==1 {print $1}')"
submodule_commit="$(git ls-files --stage -- .ai-engineering 2>/dev/null | awk 'NR==1 {print $2}')"
tracked_inside="$(git ls-files -- '.ai-engineering/*' 2>/dev/null | wc -l | tr -d ' ')"
tracked_bootstrap="$(git ls-files -- '.bootstrap' '.bootstrap/**' 2>/dev/null | wc -l | tr -d ' ')"
loader_source='absent'
loader_contract='absent'
[[ -f .ai-engineering/AGENTS.md ]] && loader_source='readable'
[[ -f .ai-engineering/.bootstrap/AGENTS.md ]] && loader_contract='readable'

cat > "${out}/submodule.json" <<EOF
{
  "mountPath": ".ai-engineering",
  "indexMode": "${submodule_mode:-untracked}",
  "pinnedCommit": "${submodule_commit:-null}",
  "expectedMode": "160000",
  "modeValid": $([[ "${submodule_mode}" == '160000' ]] && echo true || echo false),
  "parentTrackedFilesInsideMount": ${tracked_inside},
  "parentTrackedBootstrapPaths": ${tracked_bootstrap},
  "sourceLoader": "${loader_source}",
  "operatingContract": "${loader_contract}"
}
EOF

# A dependency update appears in the parent diff as a one-line gitlink move.
# Without the submodule's own diff, a reviewer sees that the pointer changed and
# nothing about what changed, so engine changes would be reviewed more weakly
# than product changes. Emit the real evidence.
dependency_state='unchanged'
base_gitlink="$(git ls-tree "${base_sha}" -- .ai-engineering 2>/dev/null | awk '{print $3}')"
head_gitlink="$(git ls-tree HEAD -- .ai-engineering 2>/dev/null | awk '{print $3}')"
dependency_note=''
reachable='false'

if [[ -z "${base_gitlink}" && -n "${head_gitlink}" ]]; then
  dependency_state='added'
  dependency_note='The dependency is introduced by this change. There is no previous commit to diff against; review the pinned commit itself and the installation integrity in submodule.json.'
elif [[ -n "${base_gitlink}" && -z "${head_gitlink}" ]]; then
  dependency_state='removed'
  dependency_note='The dependency is REMOVED by this change. Confirm this is intended and that no vendored or symlinked replacement was introduced.'
elif [[ -n "${base_gitlink}" && "${base_gitlink}" != "${head_gitlink}" ]]; then
  dependency_state='changed'
  dependency_note='The parent diff shows only the pointer move. dependency-update.patch holds the actual change and dependency-commits.txt lists it commit by commit.'

  if [[ -d .ai-engineering ]] &&
    git -C .ai-engineering cat-file -e "${base_gitlink}^{commit}" 2>/dev/null &&
    git -C .ai-engineering cat-file -e "${head_gitlink}^{commit}" 2>/dev/null; then
    reachable='true'
    git -C .ai-engineering log --reverse --format='%H%x09%an%x09%ad%x09%s' --date=iso-strict \
      "${base_gitlink}..${head_gitlink}" > "${out}/dependency-commits.txt" 2>/dev/null || true
    git -C .ai-engineering diff "${base_gitlink}" "${head_gitlink}" \
      > "${out}/dependency-update.patch" 2>/dev/null || true
    dependency_state='collected'
  else
    dependency_note='Both commits are not reachable locally, so the engine change is UNREVIEWED and must not be treated as inspected. Run `git submodule update --init --recursive` and collect again.'
  fi
fi

if [[ "${dependency_state}" != 'unchanged' ]]; then
  cat > "${out}/dependency-update.json" <<EOF
{
  "mountPath": ".ai-engineering",
  "state": "${dependency_state}",
  "previousCommit": $([[ -n "${base_gitlink}" ]] && printf '"%s"' "${base_gitlink}" || echo null),
  "newCommit": $([[ -n "${head_gitlink}" ]] && printf '"%s"' "${head_gitlink}" || echo null),
  "bothCommitsReachableLocally": ${reachable},
  "note": "${dependency_note}"
}
EOF
fi

# Provider check status is best-effort: absent evidence is recorded as absent
# rather than silently omitted.
checks_state='unavailable'
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  if gh pr view --json number >/dev/null 2>&1; then
    if gh pr checks --json name,state,link > "${out}/checks.json" 2>/dev/null; then
      checks_state='collected'
    else
      checks_state='no-checks-reported'
    fi
  else
    checks_state='no-pull-request'
  fi
fi
[[ -f "${out}/checks.json" ]] || printf '[]\n' > "${out}/checks.json"

artifact_entries=''
for artifact in GOAL.md SPEC.md PLAN.md EXECUTION.md docs/quality/gates.md \
  docs/security/threat-model.md docs/privacy/assessment.md .claude/agents/semantic-reviewer.md; do
  present=$([[ -e "${artifact}" ]] && echo true || echo false)
  artifact_entries="${artifact_entries}    { \"path\": \"${artifact}\", \"present\": ${present} },
"
done

cat > "${out}/artifacts.json" <<EOF
{
  "note": "Paths are relative to the product repository root. The reviewer reads them in place; they are not copied here.",
  "artifacts": [
${artifact_entries%,
}
  ]
}
EOF

worktree_clean=$([[ -z "$(git status --porcelain)" ]] && echo true || echo false)

cat > "${out}/manifest.json" <<EOF
{
  "schema": "sweai-builder/review-evidence@1",
  "generatedAt": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "base": "${base_sha}",
  "head": "${head_sha}",
  "branch": "${head_branch}",
  "worktreeClean": ${worktree_clean},
  "commitCount": $(wc -l < "${out}/commits.txt" | tr -d ' '),
  "changedFileCount": $(wc -l < "${out}/changed-files.txt" | tr -d ' '),
  "gateEvidence": "${gates_state}",
  "providerChecks": "${checks_state}",
  "dependencyUpdate": "${dependency_state}",
  "files": [
    "commits.txt",
    "changed-files.txt",
    "diff.patch",
    "submodule.json",
    "artifacts.json",
    "checks.json"$([[ "${gates_state}" == 'current' ]] && printf ',\n    "gates.json"')$([[ "${dependency_state}" != 'unchanged' ]] && printf ',\n    "dependency-update.json"')$([[ "${dependency_state}" == 'collected' ]] && printf ',\n    "dependency-commits.txt",\n    "dependency-update.patch"')
  ]
}
EOF

echo "Review evidence written to ${out}"
echo "  base ${base_sha:0:7} → head ${head_sha:0:7}"
echo "  $(wc -l < "${out}/changed-files.txt" | tr -d ' ') changed file(s), gate evidence: ${gates_state}, provider checks: ${checks_state}"

if [[ "${gates_state}" == 'stale' ]]; then
  echo '  Gate evidence describes another commit and was deliberately excluded.' >&2
fi

case "${dependency_state}" in
  collected)
    echo "  Dependency update: ${base_gitlink:0:7} → ${head_gitlink:0:7}, engine diff collected." ;;
  changed)
    echo "  Dependency update ${base_gitlink:0:7} → ${head_gitlink:0:7} could NOT be diffed locally." >&2
    echo '  Run: git submodule update --init --recursive, then collect again. Otherwise the engine change is unreviewed.' >&2 ;;
  added)
    echo "  Dependency added at ${head_gitlink:0:7}." ;;
  removed)
    echo "  Dependency REMOVED (was ${base_gitlink:0:7}). Confirm this is intended." >&2 ;;
esac
