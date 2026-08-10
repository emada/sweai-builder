#!/usr/bin/env bash

# Negative probes for the evidence generator.
#
# A control that has never demonstrated failure is not trusted. These probes
# assert that the generator refuses the specific ways evidence goes wrong:
# a stale commit, a dirty worktree, a gate that cannot run, zero gates, and
# publishing captured output that may contain secrets.
#
# Uses only temporary local Git repositories. Creates no remote.

set -uo pipefail

GENERATOR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/generate-evidence.mjs"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

PASS=0
FAIL=0
SENTINEL='SENTINEL-DO-NOT-PUBLISH-abc123'

ok() { printf '  PASS  %s\n' "$1"; PASS=$((PASS + 1)); }
no() { printf '  FAIL  %s — %s\n' "$1" "${2:-}"; FAIL=$((FAIL + 1)); }

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid

# make_project NAME GATES_JSON SCRIPTS_JSON
#
# Evidence is a generated artifact, never a tracked file: writing it must not
# dirty the worktree it describes, and committing it would change the very head
# it is stamped with. The template .gitignore reflects the same rule.
make_project() {
  local dir="${WORK}/$1"
  mkdir -p "${dir}"
  cat > "${dir}/package.json" <<EOF
{
  "name": "$1",
  "version": "0.0.0",
  "private": true,
  "scripts": $3,
  "sweai": { "gates": $2 }
}
EOF
  printf 'evidence.json\nreport.md\n' > "${dir}/.gitignore"
  git -C "${dir}" init -q -b main
  git -C "${dir}" add -A
  git -C "${dir}" commit -qm 'initial'
  printf '%s' "${dir}"
}

echo '--- probe 1: all gates pass ---'
P="$(make_project all-pass '["good","also-good"]' '{"good":"exit 0","also-good":"exit 0"}')"
node "${GENERATOR}" run --cwd "${P}" --markdown report.md >/dev/null 2>&1
rc=$?
[[ ${rc} -eq 0 ]] && ok 'exit 0 when every gate passes' || no 'exit 0 when every gate passes' "rc=${rc}"
result="$(node -e "console.log(require('${P}/evidence.json').result)")"
[[ "${result}" == 'PASS' ]] && ok 'result is PASS' || no 'result is PASS' "got ${result}"
head="$(git -C "${P}" rev-parse HEAD)"
stamped="$(node -e "console.log(require('${P}/evidence.json').commit)")"
[[ "${stamped}" == "${head}" ]] && ok 'evidence is stamped with the current commit' || no 'commit stamp' "got ${stamped}"
clean="$(git -C "${P}" status --porcelain)"
[[ -z "${clean}" ]] && ok 'generating evidence leaves the worktree clean' || no 'worktree stayed clean' "${clean}"

echo
echo '--- probe 2: a failing gate does not hide the gates after it ---'
P="$(make_project no-shortcircuit '["first-fails","second-runs","third-runs"]' '{"first-fails":"exit 1","second-runs":"exit 0","third-runs":"exit 0"}')"
node "${GENERATOR}" run --cwd "${P}" --markdown report.md >/dev/null 2>&1
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 when a gate fails' || no 'exit 1 when a gate fails' "rc=${rc}"
count="$(node -e "console.log(require('${P}/evidence.json').gates.length)")"
[[ "${count}" == '3' ]] && ok 'all 3 gates reported despite an early failure' || no 'no short-circuit' "reported ${count}"
later="$(node -e "const g=require('${P}/evidence.json').gates; console.log(g[1].result+','+g[2].result)")"
[[ "${later}" == 'PASS,PASS' ]] && ok 'gates after the failure still ran' || no 'gates after failure' "got ${later}"

echo
echo '--- probe 3: captured gate output is never published ---'
P="$(make_project no-secret-leak '["leaky"]' "{\"leaky\":\"echo ${SENTINEL} && exit 1\"}")"
node "${GENERATOR}" run --cwd "${P}" --markdown report.md >/dev/null 2>&1
grep -Fq "${SENTINEL}" "${P}/evidence.json" && ok 'local evidence file retains the failure output' || no 'local retention'
grep -Fq "${SENTINEL}" "${P}/report.md" && no 'published report leaks gate output' 'sentinel found in report.md' || ok 'published report does not leak gate output'

echo
echo '--- probe 4: fail closed on a gate whose script does not exist ---'
P="$(make_project missing-script '["ghost"]' '{"real":"exit 0"}')"
out="$(node "${GENERATOR}" run --cwd "${P}" 2>&1)"
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 when a gate names a missing script' || no 'missing script rejected' "rc=${rc}"
grep -q 'do not exist' <<< "${out}" && ok 'explains which gate cannot run' || no 'explains missing gate'
[[ ! -f "${P}/evidence.json" ]] && ok 'writes no evidence when the declaration is invalid' || no 'no evidence on invalid declaration'

echo
echo '--- probe 5: fail closed on zero declared gates ---'
P="$(make_project zero-gates '[]' '{"real":"exit 0"}')"
out="$(node "${GENERATOR}" run --cwd "${P}" 2>&1)"
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 when no gate is declared' || no 'zero gates rejected' "rc=${rc}"
grep -q 'zero gates' <<< "${out}" && ok 'refuses to report a result for zero gates' || no 'zero-gate message'

echo
echo '--- probe 6: fail closed outside a Git repository ---'
mkdir -p "${WORK}/no-git"
printf '{"name":"x","scripts":{"good":"exit 0"},"sweai":{"gates":["good"]}}' > "${WORK}/no-git/package.json"
node "${GENERATOR}" run --cwd "${WORK}/no-git" >/dev/null 2>&1
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 without a commit to describe' || no 'no-git rejected' "rc=${rc}"

echo
echo '--- probe 7: verify accepts current, clean, passing evidence ---'
P="$(make_project verify-ok '["good"]' '{"good":"exit 0"}')"
node "${GENERATOR}" run --cwd "${P}" >/dev/null 2>&1
out="$(node "${GENERATOR}" verify --cwd "${P}" 2>&1)"
rc=$?
[[ ${rc} -eq 0 ]] && ok 'verify accepts current clean passing evidence' || no 'verify accepts valid evidence' "rc=${rc} ${out}"

echo
echo '--- probe 8: verify rejects evidence for an older head ---'
git -C "${P}" commit -q --allow-empty -m 'a new head'
out="$(node "${GENERATOR}" verify --cwd "${P}" 2>&1)"
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 when evidence describes an older commit' || no 'stale head rejected' "rc=${rc}"
grep -q 'current head is' <<< "${out}" && ok 'names both commits in the refusal' || no 'refusal message' "${out}"

echo
echo '--- probe 9: verify rejects a dirty worktree ---'
node "${GENERATOR}" run --cwd "${P}" >/dev/null 2>&1
printf 'uncommitted\n' > "${P}/tracked-change.txt"
git -C "${P}" add tracked-change.txt
out="$(node "${GENERATOR}" verify --cwd "${P}" 2>&1)"
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 when the worktree is dirty' || no 'dirty worktree rejected' "rc=${rc}"
grep -q 'dirty' <<< "${out}" && ok 'explains the dirty worktree' || no 'dirty message' "${out}"

echo
echo '--- probe 10: verify rejects failing evidence ---'
P="$(make_project verify-fail '["bad"]' '{"bad":"exit 1"}')"
node "${GENERATOR}" run --cwd "${P}" >/dev/null 2>&1
out="$(node "${GENERATOR}" verify --cwd "${P}" 2>&1)"
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 when the evidence result is FAIL' || no 'failing evidence rejected' "rc=${rc}"
grep -q 'Failing gates: bad' <<< "${out}" && ok 'names the failing gate' || no 'names failing gate' "${out}"

echo
echo '--- probe 11: verify rejects a foreign schema ---'
P="$(make_project bad-schema '["good"]' '{"good":"exit 0"}')"
node "${GENERATOR}" run --cwd "${P}" >/dev/null 2>&1
node -e "
const f='${P}/evidence.json';
const e=require(f); e.schema='someone-else/evidence@9';
require('fs').writeFileSync(f, JSON.stringify(e));
"
node "${GENERATOR}" verify --cwd "${P}" >/dev/null 2>&1
rc=$?
[[ ${rc} -eq 1 ]] && ok 'exit 1 on an unsupported evidence schema' || no 'schema rejected' "rc=${rc}"

echo
echo '--- probe 12: --gate overrides the declared list ---'
P="$(make_project override '["good"]' '{"good":"exit 0","other":"exit 0"}')"
node "${GENERATOR}" run --cwd "${P}" --gate other >/dev/null 2>&1
ids="$(node -e "console.log(require('${P}/evidence.json').gates.map(g=>g.id).join(','))")"
[[ "${ids}" == 'other' ]] && ok '--gate overrides package.json' || no '--gate override' "got ${ids}"

echo
echo "RESULT: ${PASS} passed, ${FAIL} failed"
[[ ${FAIL} -eq 0 ]]
