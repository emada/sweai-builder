#!/usr/bin/env bash

# Install SWEAI Builder into a product repository as a pinned Git submodule.
#
# The submodule is the complete sweai-builder repository mounted at
# .ai-engineering. The operating contract is then reachable at
# .ai-engineering/.bootstrap/AGENTS.md through the source loader at
# .ai-engineering/AGENTS.md.
#
# This installer never creates a remote, a commit, a push, a pull request, or
# any other external resource on the user's behalf.

set -euo pipefail

BOOTSTRAP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly BOOTSTRAP_ROOT
readonly TARGET_DIRECTORY="${1:-}"
readonly SWEAI_BUILDER_REPOSITORY_URL="${2:-}"
readonly SWEAI_BUILDER_BRANCH="${3:-main}"

if [[ -z "${TARGET_DIRECTORY}" || -z "${SWEAI_BUILDER_REPOSITORY_URL}" ]]; then
  cat >&2 <<'USAGE'
Usage: install-project.sh TARGET_DIRECTORY SWEAI_BUILDER_REPOSITORY_URL [SWEAI_BUILDER_BRANCH]

  TARGET_DIRECTORY              Product repository to install into.
  SWEAI_BUILDER_REPOSITORY_URL  Canonical sweai-builder repository URL.
  SWEAI_BUILDER_BRANCH          Tracked branch. Defaults to main.
USAGE
  exit 64
fi

mkdir -p "${TARGET_DIRECTORY}"

if ! git -C "${TARGET_DIRECTORY}" rev-parse --git-dir >/dev/null 2>&1; then
  git -C "${TARGET_DIRECTORY}" init -b main
  echo "Initialized Git repository with branch main in ${TARGET_DIRECTORY}."
fi

if [[ -n "$(git -C "${TARGET_DIRECTORY}" ls-files -- '.bootstrap' '.bootstrap/**')" ]]; then
  echo 'Refusing installation: the product tracks .bootstrap. Remove the vendored or symbolic-link installation first.' >&2
  exit 1
fi

if [[ -e "${TARGET_DIRECTORY}/.bootstrap" ]]; then
  echo 'Refusing installation: a product-owned .bootstrap path exists. SWEAI Builder is installed only at .ai-engineering.' >&2
  exit 1
fi

if [[ -L "${TARGET_DIRECTORY}/.ai-engineering" ]]; then
  echo 'Refusing installation: .ai-engineering is a symbolic link. Git mode 120000 is an invalid installation.' >&2
  exit 1
fi

if [[ -e "${TARGET_DIRECTORY}/.ai-engineering" && ! -f "${TARGET_DIRECTORY}/.ai-engineering/AGENTS.md" ]]; then
  echo 'Refusing installation: .ai-engineering exists but is not an initialized SWEAI Builder checkout.' >&2
  exit 1
fi

if [[ ! -f "${TARGET_DIRECTORY}/.gitmodules" ]] ||
  ! git -C "${TARGET_DIRECTORY}" config --file .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null | grep -Fq ' .ai-engineering'; then
  git -C "${TARGET_DIRECTORY}" submodule add -b "${SWEAI_BUILDER_BRANCH}" "${SWEAI_BUILDER_REPOSITORY_URL}" .ai-engineering
  echo "Added SWEAI Builder submodule at .ai-engineering tracking branch ${SWEAI_BUILDER_BRANCH}."
else
  git -C "${TARGET_DIRECTORY}" submodule update --init --recursive .ai-engineering
  echo 'Initialized the already declared .ai-engineering submodule recursively.'
fi

mode="$(git -C "${TARGET_DIRECTORY}" ls-files --stage -- .ai-engineering | awk 'NR == 1 { print $1 }')"
if [[ "${mode}" != '160000' ]]; then
  echo "Installation failed: expected .ai-engineering index mode 160000, found ${mode:-untracked}." >&2
  exit 1
fi

if [[ ! -f "${TARGET_DIRECTORY}/.ai-engineering/AGENTS.md" ]]; then
  echo 'Installation failed: .ai-engineering/AGENTS.md is not readable after initialization.' >&2
  exit 1
fi

if [[ ! -f "${TARGET_DIRECTORY}/.ai-engineering/.bootstrap/AGENTS.md" ]]; then
  echo 'Installation failed: the source loader does not reach .ai-engineering/.bootstrap/AGENTS.md.' >&2
  exit 1
fi

copy_if_missing() {
  local source_file="$1"
  local target_file="$2"

  if [[ -e "${target_file}" ]]; then
    echo "Preserved existing file: ${target_file}"
    return
  fi

  cp "${source_file}" "${target_file}"
  echo "Created: ${target_file}"
}

copy_if_missing "${BOOTSTRAP_ROOT}/templates/project-root/AGENTS.md" "${TARGET_DIRECTORY}/AGENTS.md"
copy_if_missing "${BOOTSTRAP_ROOT}/templates/project-root/CLAUDE.md" "${TARGET_DIRECTORY}/CLAUDE.md"
copy_if_missing "${BOOTSTRAP_ROOT}/templates/project-root/GOAL.md" "${TARGET_DIRECTORY}/GOAL.md"

mkdir -p "${TARGET_DIRECTORY}/.claude/agents"
copy_if_missing \
  "${BOOTSTRAP_ROOT}/templates/project-root/.claude/agents/semantic-reviewer.md" \
  "${TARGET_DIRECTORY}/.claude/agents/semantic-reviewer.md"

touch "${TARGET_DIRECTORY}/.gitignore"
while IFS= read -r pattern; do
  if [[ -n "${pattern}" ]] && ! grep -Fqx "${pattern}" "${TARGET_DIRECTORY}/.gitignore"; then
    printf '%s\n' "${pattern}" >> "${TARGET_DIRECTORY}/.gitignore"
  fi
done < "${BOOTSTRAP_ROOT}/templates/project-root/.gitignore"

echo
echo 'SWEAI Builder installed as a pinned submodule at .ai-engineering.'
echo 'The product tracks only .gitmodules, the .ai-engineering gitlink, and its own product-local files.'
echo 'No remote, commit, push, or external resource was created.'
echo 'Review the generated files, fill GOAL.md, then tell the agent: run'
