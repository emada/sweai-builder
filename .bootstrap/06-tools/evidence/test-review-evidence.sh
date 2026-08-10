#!/usr/bin/env bash

# Negative probes for the review-evidence collector.
#
# The collector emits hand-written JSON, so every probe validates that the
# output actually parses. It also asserts the refusals that keep a review
# packet honest: no diff to review, no repository, and gate evidence that
# describes a different commit.
#
# Uses only temporary local Git repositories. Creates no remote.

set -uo pipefail

COLLECTOR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/collect-review-evidence.sh"
GENERATOR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generate-evidence.mjs"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

PASS=0
FAIL=0
ok() { printf '  PASS  %s\n' "$1"; PASS=$((PASS + 1)); }
no() { printf '  FAIL  %s — %s\n' "$1" "${2:-}"; FAIL=$((FAIL + 1)); }

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid

json_ok() { node -e "JSON.parse(require('fs').readFileSync('$1','utf8'))" 2>/dev/null; }

make_repo() {
  local dir="${WORK}/$1"
  mkdir -p "${dir}"
  git -C "${dir}" init -q -b main
  printf '{"name":"%s","scripts":{"good":"exit 0"},"sweai":{"gates":["good"]}}' "$1" > "${dir}/package.json"
  printf 'evidence.json\nreview-evidence/\n' > "${dir}/.gitignore"
  git -C "${dir}" add -A
  git -C "${dir}" commit -qm 'base commit'
  # A review packet describes a feature branch against a base, as a pull
  # request does. Collecting while standing on the base branch correctly
  # yields no diff.
  git -C "${dir}" checkout -q -b feature
  printf '%s' "${dir}"
}

echo '--- probe 1: fixed-schema packet is produced ---'
P="$(make_repo packet)"
printf 'feature\n' > "${P}/src.txt"
git -C "${P}" add -A && git -C "${P}" commit -qm 'add a feature'
( cd "${P}" && bash "${COLLECTOR}" main >/dev/null 2>&1 )
HEAD_SHA="$(git -C "${P}" rev-parse HEAD)"
OUT="${P}/review-evidence/${HEAD_SHA}"
for f in manifest.json commits.txt changed-files.txt diff.patch submodule.json artifacts.json checks.json; do
  [[ -f "${OUT}/${f}" ]] && ok "emits ${f}" || no "emits ${f}" 'missing'
done

echo
echo '--- probe 2: every emitted JSON parses ---'
for f in manifest.json submodule.json artifacts.json checks.json; do
  json_ok "${OUT}/${f}" && ok "${f} is valid JSON" || no "${f} is valid JSON" 'parse error'
done

echo
echo '--- probe 3: manifest describes the real head and counts ---'
m_head="$(node -e "console.log(require('${OUT}/manifest.json').head)")"
[[ "${m_head}" == "${HEAD_SHA}" ]] && ok 'manifest head matches HEAD' || no 'manifest head' "got ${m_head}"
m_files="$(node -e "console.log(require('${OUT}/manifest.json').changedFileCount)")"
real_files="$(wc -l < "${OUT}/changed-files.txt" | tr -d ' ')"
[[ "${m_files}" == "${real_files}" ]] && ok 'changed-file count matches the file list' || no 'changed-file count' "manifest ${m_files} vs ${real_files}"
grep -q 'src.txt' "${OUT}/changed-files.txt" && ok 'the changed file appears in the packet' || no 'changed file listed'
grep -q '^+feature' "${OUT}/diff.patch" && ok 'the diff contains the actual change' || no 'diff content'

echo
echo '--- probe 4: refuses when base and head are the same commit ---'
P="$(make_repo no-diff)"
git -C "${P}" checkout -q main
out="$( cd "${P}" && bash "${COLLECTOR}" main 2>&1 )"
rc=$?
[[ ${rc} -ne 0 ]] && ok 'exit non-zero when there is no diff to review' || no 'same-commit refused' "rc=${rc}"
grep -q 'no diff to review' <<< "${out}" && ok 'explains why' || no 'explains same-commit' "${out}"

echo
echo '--- probe 5: refuses outside a Git repository ---'
mkdir -p "${WORK}/no-git"
out="$( cd "${WORK}/no-git" && bash "${COLLECTOR}" 2>&1 )"
rc=$?
[[ ${rc} -ne 0 ]] && ok 'exit non-zero without a repository' || no 'no-git refused' "rc=${rc}"

echo
echo '--- probe 6: refuses an unresolvable base ---'
P="$(make_repo bad-base)"
printf 'x\n' > "${P}/x.txt"; git -C "${P}" add -A; git -C "${P}" commit -qm 'second'
out="$( cd "${P}" && bash "${COLLECTOR}" does-not-exist 2>&1 )"
rc=$?
[[ ${rc} -ne 0 ]] && ok 'exit non-zero when the base cannot be resolved' || no 'bad base refused' "rc=${rc}"
grep -q 'Refusing to substitute a different base' <<< "${out}" && ok 'refuses to silently substitute another base' || no 'no silent substitution' "${out}"

echo
echo '--- probe 7: gate evidence for another commit is excluded ---'
P="$(make_repo stale-gates)"
printf 'a\n' > "${P}/a.txt"; git -C "${P}" add -A; git -C "${P}" commit -qm 'first change'
node "${GENERATOR}" run --cwd "${P}" >/dev/null 2>&1
printf 'b\n' > "${P}/b.txt"; git -C "${P}" add -A; git -C "${P}" commit -qm 'second change'
( cd "${P}" && bash "${COLLECTOR}" main >/dev/null 2>&1 )
OUT="${P}/review-evidence/$(git -C "${P}" rev-parse HEAD)"
state="$(node -e "console.log(require('${OUT}/manifest.json').gateEvidence)")"
[[ "${state}" == 'stale' ]] && ok 'manifest records gate evidence as stale' || no 'stale detection' "got ${state}"
[[ ! -f "${OUT}/gates.json" ]] && ok 'stale gate evidence is not copied into the packet' || no 'stale gates excluded'

echo
echo '--- probe 8: current gate evidence is included ---'
node "${GENERATOR}" run --cwd "${P}" >/dev/null 2>&1
rm -rf "${P}/review-evidence"
( cd "${P}" && bash "${COLLECTOR}" main >/dev/null 2>&1 )
state="$(node -e "console.log(require('${OUT}/manifest.json').gateEvidence)")"
[[ "${state}" == 'current' ]] && ok 'manifest records gate evidence as current' || no 'current detection' "got ${state}"
[[ -f "${OUT}/gates.json" ]] && ok 'current gate evidence is copied into the packet' || no 'current gates included'
json_ok "${OUT}/gates.json" && ok 'gates.json is valid JSON' || no 'gates.json parse'

echo
echo '--- probe 9: a missing submodule is reported, not assumed valid ---'
valid="$(node -e "console.log(require('${OUT}/submodule.json').modeValid)")"
mode="$(node -e "console.log(require('${OUT}/submodule.json').indexMode)")"
[[ "${valid}" == 'false' ]] && ok 'modeValid is false when .ai-engineering is absent' || no 'modeValid' "got ${valid}"
[[ "${mode}" == 'untracked' ]] && ok 'indexMode reports untracked rather than empty' || no 'indexMode' "got ${mode}"

echo
echo '--- probe 10: absent product artifacts are recorded as absent ---'
count="$(node -e "console.log(require('${OUT}/artifacts.json').artifacts.length)")"
[[ "${count}" == '8' ]] && ok 'all 8 expected artifact paths are inventoried' || no 'artifact inventory' "got ${count}"
absent="$(node -e "console.log(require('${OUT}/artifacts.json').artifacts.every(a=>a.present===false))")"
[[ "${absent}" == 'true' ]] && ok 'absent artifacts are marked present:false' || no 'absent marking' "got ${absent}"

echo
echo '--- probe 11: the collector never invokes a model or writes outside its packet ---'
if grep -nE '(^|[;&|]|\$\()[[:space:]]*(curl|wget|claude|codex|npx|ssh|nc)\b' "${COLLECTOR}"; then
  no 'no model or network invocation' 'found a model/network command in command position'
else
  ok 'no model or network invocation'
fi
tracked="$(git -C "${P}" status --porcelain)"
[[ -z "${tracked}" ]] && ok 'collecting leaves the worktree clean' || no 'worktree clean' "${tracked}"

echo
echo "RESULT: ${PASS} passed, ${FAIL} failed"
[[ ${FAIL} -eq 0 ]]
